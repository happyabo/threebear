local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/recordpart/public_recordpart.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local class = require('lib.middleclass')
local recodepart_sssmp = class("recodepart_sssmp")

local json = require("cjson")

recodepart_sssmp.mapaicolor=Color.New(184/255,255/255,196/255,1)
recodepart_sssmp.baibiancolor=Color.New(255/255,210/255,210/255,1)
--创建item 并初始化
function recodepart_sssmp:initialize(list, index)
    self.info = list
    self.index = index
    self.root = ModuleCache.FunctionManager.InitGameObject("public/module/recordpart/playeritem_sssmp.prefab", "playerItem_SSSMP", self.view.gamerecordParent)
    self.view:InitItemNormal(self.root, list, index)
    self:InitDetail()
    self.root.name = tostring(index)
end



--初始化具体的
function recodepart_sssmp:InitDetail()
    self.btnDetail = GetComponentWithPath(self.root, "btnDetail", ComponentTypeName.Button)
    self.btnNormal = GetComponentWithPath(self.root, "btnNormal", ComponentTypeName.Button)
    self.objNormal = GetComponentWithPath(self.root, "normal", ComponentTypeName.Transform).gameObject
    self.objDetail = GetComponentWithPath(self.root, "detail", ComponentTypeName.Transform).gameObject

    --详细按钮
    self.btnDetail.onClick:RemoveAllListeners()
    self.btnDetail.onClick:AddListener(function()
        ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
        self:OnClickBtnDetail()
    end)

    --收回详细按钮
    self.btnNormal.onClick:RemoveAllListeners()
    self.btnNormal.onClick:AddListener(function()
        ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
        self:OnClickBtnNormal()
    end)
end

--点击详细按钮事件
function recodepart_sssmp:OnClickBtnDetail( )
    --Http请求获取详细信息
    local param = string.format("roomid=%s&roundnum=%d",self.view.module.roomid, self.index)
    if self.isloadingdata then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("数据加载中，请稍后再试")
        return
    end

    if self.bInitDetailOK then
        self:ShowDetailPanel()
        return
    end

    self.isloadingdata=true
    Util.GetRestResult("combatgains/detail", nil, param,"",function(ret)
        self.isloadingdata=false
        if ret == nil or ret == "" then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请求过快，请稍后再试")
            return
        end
        local data = ModuleCache.Json.decode(ret)
        if data.error_info ~= nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(data.error_info.message)
        else
            self:ShowDetailPanel(data)
        end
    end)
end

--详细面板
function recodepart_sssmp:ShowDetailPanel(data)
    self.btnDetail.gameObject:SetActive(false)
    self.btnNormal.gameObject:SetActive(true)
    self.objNormal.gameObject:SetActive(false)
    self.objDetail.gameObject:SetActive(true)

    --设置背景图尺寸 并重置列表
    local nPlayerCount = #self.info.plist
    local size = 110 * nPlayerCount + 80
    self:SetSize(size)       --2人

    --如果已经生成 则退出
    if self.bInitDetailOK then
        return
    end

    local playerItem = GetComponentWithPath(self.root, "detail/temp", ComponentTypeName.Transform).gameObject
    playerItem:SetActive(false)
    local ItemParent =  GetComponentWithPath(self.root, "detail/PlayerList", ComponentTypeName.Transform).gameObject

    for i=1,#data.items do
        local plitem = ModuleCache.ComponentUtil.InstantiateLocal(playerItem, ItemParent)
        if plitem then
            plitem.name = tostring(i)
            local headImage = GetComponentWithPath(plitem, "head/icon/icon", ComponentTypeName.Image)
            HelpFun.DownLoadAndSetImage(data.items[i].userhead, headImage)
            local nameText = GetComponentWithPath(plitem, "head/name", ComponentTypeName.Text)
            nameText.text = data.items[i].usernick
            if tonumber(data.items[i].userid) == self.modelData.userInfo.id then
                nameText.text = string.format('<color=#DA0909FF>%s</color>', nameText.text)
            else
                nameText.text = string.format('<color=#004E7FFF>%s</color>', nameText.text)
            end
            
            local goldText = GetComponentWithPath(plitem, "head/point", ComponentTypeName.Text) 
            local gold = tonumber(data.items[i].point)
            local str = ""
            if gold >= 0  then
                str = string.format('<color=#DA0909FF>+%s</color>',gold )
            else
                str = string.format('<color=#1B5803FF>%s</color>',gold )
            end
            goldText.text = str
            ModuleCache.ComponentManager.SafeSetActive(plitem.gameObject, true) 

            --先手
            if data.items[i].nFirstOperationCard == 0 then
                local objFirst = GetComponentWithPath(plitem, "head/first", ComponentTypeName.Transform).gameObject
                objFirst:SetActive(true)
            end

            --设置牌
            local arrCards = string.split(data.items[i].Cards, "|")
            local cardParent = GetComponentWithPath(plitem, "cards", ComponentTypeName.Transform).gameObject
            local nIndex = 0
            local  mapainum=0

            for n=1, #arrCards do
                local oneCards = string.split(arrCards[n], ",")
                for m=1, #oneCards do
                    nIndex = nIndex + 1
                    local objCard = GetComponentWithPath(plitem, "cards/card" .. nIndex, ComponentTypeName.Transform).gameObject
                    local img = GetComponentWithPath(objCard, "", ComponentTypeName.Image)
                    img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("publictable/module/poker/publictable_poker.atlas", "card_" .. oneCards[m])
                    objCard:SetActive(true)
                    
                    local jiaoimg=GetComponentWithPath(objCard, "jiao", ComponentTypeName.Image)
                    jiaoimg.gameObject:SetActive(false)
                    img.color=Color.white
                    if oneCards[m]==data.maCard then
						mapainum=mapainum+1
                        img.color=self.mapaicolor
                        jiaoimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/recordpart/public_recordpart.atlas", "ico_jiaobiao_mapai")
                        jiaoimg.gameObject:SetActive(true)
                    end

					if data.baibianCard~=nil and data.baibianCard~=json.null then
						local baibianstr = string.sub(data.baibianCard, 2, 3)
						if string.find(oneCards[m],baibianstr,1) ~=nil then
                            img.color=self.baibiancolor
                            jiaoimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/recordpart/public_recordpart.atlas", "ico_jiaobiao_wangpai")
                            jiaoimg.gameObject:SetActive(true)
                        end
					end


                end
            end
            local mapaifanimg = GetComponentWithPath(plitem, "mafan", ComponentTypeName.Image)
            if mapainum==1 then
                mapaifanimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/recordpart/public_recordpart.atlas", "ico_mapaix2")
                mapaifanimg.gameObject:SetActive(true)
            elseif mapainum==2 then
                mapaifanimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/recordpart/public_recordpart.atlas", "ico_mapaix4")
                mapaifanimg.gameObject:SetActive(true)
            else
                mapaifanimg.gameObject:SetActive(false)
            end
            

            --设置解散与破产标记
            if data.items[i].isBankRuptPlayer and data.items[i].isBankRuptPlayer ~= 0 then
                local obj = GetComponentWithPath(plitem, "head/pochan", ComponentTypeName.Transform).gameObject
                obj:SetActive(true)
            end

            --设置特殊牌型
            if data.items[i].nSpecialType ~= 0 then
                local stype=data.items[i].nSpecialType
                if stype==4 then
					stype=5
				elseif stype==5 then
					stype=9
				elseif stype==6 then
					stype=10
				elseif stype==7 then
					stype=12
				elseif stype==8 then
					stype=13
				end
                local imgSpecial = GetComponentWithPath(plitem, "Special", ComponentTypeName.Image)
                imgSpecial.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/recordpart/public_recordpartsss.atlas", "type_" .. stype)
                imgSpecial.gameObject:SetActive(true)
                imgSpecial:SetNativeSize()
            else
                --设置打枪
                if data.items[i].isShot ~= 0 then
                    local objShot = GetComponentWithPath(plitem, "Shot", ComponentTypeName.Transform).gameObject
                    objShot:SetActive(true)
                    --设置打枪的名字
                    for n=1,6 do
                        local txt = GetComponentWithPath(plitem, "Shot/ListPlayer/Text" .. n, ComponentTypeName.Text)
                        if data.items[i].strshotToPlayer ~= nil and data.items[i].strshotToPlayer ~= "" then
                            txt.text = data.items[i].strshotToPlayer[n]
                            txt.gameObject:SetActive(true)
                        else
                            txt.gameObject:SetActive(false)
                        end    
                    end
                    

                    --设置全垒打
                    if data.items[i].isAllShot ~= 0 then
                        local objAllShot = GetComponentWithPath(plitem, "HomeRun", ComponentTypeName.Transform).gameObject
                        objAllShot:SetActive(true)
                    end
                end
            end
        end
        plitem:SetActive(true)
    end

    self.bInitDetailOK = true
end

--收回详细按钮事件
function recodepart_sssmp:OnClickBtnNormal( )
    self.btnDetail.gameObject:SetActive(true)
    self.btnNormal.gameObject:SetActive(false)
    self.objNormal.gameObject:SetActive(true)
    self.objDetail.gameObject:SetActive(false)

    --设置背景图尺寸 并重置列表
    self:SetSize(190)
end

--设置item尺寸
function recodepart_sssmp:SetSize(value)
    

    local rTran = GetComponentWithPath(self.root, "", ComponentTypeName.RectTransform)
    v2 = rTran.sizeDelta
    rTran.sizeDelta = UnityEngine.Vector2(v2.x, value)

    self.root.transform.parent.gameObject:SetActive(false)
    self.root.transform.parent.gameObject:SetActive(true)

end

function recodepart_sssmp:GetRuleDec(jsonOP)
    local op = ModuleCache.Json.decode(jsonOP)
    local str = ""
    str = str .. "玩法: " .. self.modelData.GetChildGameName(op.subgameid) .. "       "
    str = str .. "局数: " .. op.maxinning .. "局 "
    str = str .. "马牌选择: "
    local MapaiType = string.sub(op.playingmethod, 5, 5)
    if MapaiType=="0" then
       str = str .. "红桃5  "
    elseif MapaiType=="1" then 
        str = str .. "红桃10  "
    elseif MapaiType=="2" then
        str = str .. "红桃K  "
    end
    str = str .. "玩法选择: "
    local Duoyise = string.sub(op.playingmethod, 4, 4)
    if Duoyise=="0" then
       str = str .. "无多色  "
    elseif Duoyise=="1" then
        str = str .. "多一色  "
    end

    str = str .. "选牌时间: "
    local xuanpaishijian = string.sub(op.playingmethod, 3, 3)
    if xuanpaishijian=="0" then
       str = str .. "30秒  "
    elseif xuanpaishijian=="1" then 
        str = str .. "1分钟  "
    elseif xuanpaishijian=="2" then
        str = str .. "2分钟  "
    end

    str = str .. "高级选项: 特殊牌型自行展示 "

    return str
end

return recodepart_sssmp