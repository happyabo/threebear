local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/recordpart/public_recordpartsgd.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local class = require('lib.middleclass')
local recodepart_sgd = class("recodepart_sgd")
local json = require("cjson")



--创建item 并初始化
function recodepart_sgd:initialize(list, index)
    self.info = list
    self.index = index
    self.root = ModuleCache.FunctionManager.InitGameObject("public/module/recordpart/playeritem_sgd.prefab", "playerItem_SGD", self.view.gamerecordParent)
    self.view:InitItemNormal(self.root, list, index)
    self:InitDetail()
    self.root.name = tostring(index)
    self.mapaicolor=Color.New(184/255,255/255,196/255,1)
    self.baibiancolor=Color.New(255/255,210/255,210/255,1)
    self.bInitDetailOK=false
end



--初始化具体的
function recodepart_sgd:InitDetail()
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
function recodepart_sgd:OnClickBtnDetail( )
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
            self.bInitDetailOK = true
        end
    end)
end

--详细面板
function recodepart_sgd:ShowDetailPanel(data)

    self.btnDetail.gameObject:SetActive(false)
    self.btnNormal.gameObject:SetActive(true)
    self.objNormal.gameObject:SetActive(false)
    self.objDetail.gameObject:SetActive(true)

    --设置背景图尺寸 并重置列表
    local nPlayerCount = #self.info.plist
    local bgrec= GetComponentWithPath(self.root, "detail/bg", ComponentTypeName.RectTransform)
    bgrec.sizeDelta=Vector2.New(bgrec.sizeDelta.x,205 * (math.ceil(nPlayerCount/5)))
    local size = 205 * (math.ceil(nPlayerCount/5)) + 85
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

            --设置牌
            local arrCards = string.split(data.items[i].Cards, ",")
            for n=1, #arrCards do
                local objCard = GetComponentWithPath(plitem, "cards/card" .. n, ComponentTypeName.Transform).gameObject
                local img = GetComponentWithPath(objCard, "", ComponentTypeName.Image)
                img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("publictable/module/poker/publictable_poker.atlas", "card_" .. arrCards[n])
                objCard:SetActive(true)
            end

            --设置庄与下注倍数
            local txtTimes = GetComponentWithPath(plitem, "cards/Text", ComponentTypeName.Text)
            txtTimes.text = tostring(data.items[i].nAddScore)


            --设置牌型
            local cardtype = data.items[i].Type
            local cardpoint=data.items[i].CardPoint
            local imgCardType = GetComponentWithPath(plitem, "cards/type/px", ComponentTypeName.Image)
            local imgCardDs = GetComponentWithPath(plitem, "cards/type/ds", ComponentTypeName.Image)

            --imgCardType.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "gold_flower_card_type_" .. tostring(data.items[i].nCardType)) 
            --imgCardType:SetNativeSize()


            if cardtype == 0 then
                if cardpoint > 0 then
                    imgCardType.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                                                             "sgd_paixing_" .. cardpoint .. "_1")  
                else
                    imgCardType.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                    "sgd_paixing_lingdian")                                                   
                end
    
            elseif cardtype == 1 or cardtype == 2 then
                if cardpoint == 0 then
                    imgCardType.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                    "sgd_paixing_lingdian")  
                else
    
                    if cardpoint > 0 then
    
                        imgCardType.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                        "sgd_paixing_" .. cardpoint .. "_2")  
                        imgCardDs.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                        cardtype == 1 and "sgd_paixing_dan" or
                                                                     "sgd_paixing_shuang")
                        ModuleCache.ComponentUtil.SafeSetActive(imgCardDs.gameObject, true)
                                           
                    end
    
                end
            elseif cardtype == 5 or cardtype == 4 or cardtype == 3 or cardtype == 6 then
    
                local sp
                if cardtype == 5 then
                    sp = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "sgd_paixing_dasangong")
                elseif cardtype == 4 then
                    sp = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "sgd_paixing_xiaosangong")
                elseif cardtype == 3 then
                    sp = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "sgd_paixing_hunsangong")
                elseif cardtype == 6 then
                    sp = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "sgd_paixing_zhizun")
                end
    
                imgCardType.sprite = sp
            end

            imgCardType:SetNativeSize()
            imgCardDs:SetNativeSize()





























            
            --设置解散与破产标记
            if data.items[i].isBankRuptPlayer and data.items[i].isBankRuptPlayer ~= 0 then
                local obj = GetComponentWithPath(plitem, "head/pochan", ComponentTypeName.Transform).gameObject
                obj:SetActive(true)
            end
        end
        plitem:SetActive(true)
    end

end

--收回详细按钮事件
function recodepart_sgd:OnClickBtnNormal( )
    self.btnDetail.gameObject:SetActive(true)
    self.btnNormal.gameObject:SetActive(false)
    self.objNormal.gameObject:SetActive(true)
    self.objDetail.gameObject:SetActive(false)

    --设置背景图尺寸 并重置列表
    self:SetSize(190)
end

--设置item尺寸
function recodepart_sgd:SetSize(value)
    

    local rTran = GetComponentWithPath(self.root, "", ComponentTypeName.RectTransform)
    v2 = rTran.sizeDelta
    rTran.sizeDelta = UnityEngine.Vector2(v2.x, value)

    self.root.transform.parent.gameObject:SetActive(false)
    self.root.transform.parent.gameObject:SetActive(true)

end

function recodepart_sgd:GetRuleDec(jsonOP,subgameid)
    local op = ModuleCache.Json.decode(jsonOP)
    local str = ""

    str = str .. "玩法: " .. self.modelData.GetChildGameName(subgameid) .. " "
    str = str .. "局数: " .. op.maxinning .. "局 "
    str = str .. "最低下注: " .. op.betchip .. " "
    str = str .. "下注封顶: " .. op.potchip .. " "
    local fapai = string.sub(op.playingmethod, 1, 1)

    str =str..(fapai=="1" and "发牌暗一张 " or "发牌全暗 ")

    --local xifen = string.sub(op.playingmethod, 2, 2)

    --str = str..(xifen=="1" and "豹子喜分 " or "豹子无喜分 ")

    
    str = op.voicesetting==0 and  str .. "允许语音聊天 " or str .. "禁止语音聊天 "

    return str
end









return recodepart_sgd