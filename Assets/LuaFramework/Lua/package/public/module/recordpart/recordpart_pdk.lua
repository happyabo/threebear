local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/recordpart/public_recordpart.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local class = require('lib.middleclass')
local recodepart_pdk = class("recodepart_pdk")

--创建item 并初始化
function recodepart_pdk:initialize(list, index)
    self.info = list
    self.index = index
    self.root = ModuleCache.FunctionManager.InitGameObject("public/module/recordpart/playeritem_pdk.prefab", "playerItem_PDK", self.view.gamerecordParent)
    self.view:InitItemNormal(self.root, list, index)
    self:InitDetail()
    self.root.name = tostring(index)
end



--初始化具体的
function recodepart_pdk:InitDetail()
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
function recodepart_pdk:OnClickBtnDetail( )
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
function recodepart_pdk:ShowDetailPanel(data)
    self.btnDetail.gameObject:SetActive(false)
    self.btnNormal.gameObject:SetActive(true)
    self.objNormal.gameObject:SetActive(false)
    self.objDetail.gameObject:SetActive(true)

    --设置背景图尺寸 并重置列表
    if #self.info.plist == 2 then
        self:SetSize(300)       --2人
    else
        self:SetSize(410)      --3人
    end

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
            if data.items[i].nFirstOperationCard == 1 then
                local objFirst = GetComponentWithPath(plitem, "head/first", ComponentTypeName.Transform).gameObject
                objFirst:SetActive(true)
            end

            --设置牌
            local arrCards = string.split(data.items[i].Cards, "|")
            local tempCard = GetComponentWithPath(plitem, "cards/cardTemp", ComponentTypeName.Transform).gameObject
            local cardParent = GetComponentWithPath(plitem, "cards", ComponentTypeName.Transform).gameObject
            local posX = -14
            for n=1, #arrCards do
                local oneCards = string.split(arrCards[n], ",")
                for m=1, #oneCards do
                    local objCard = ModuleCache.ComponentUtil.InstantiateLocal(tempCard, cardParent)
                    local rTran = GetComponentWithPath(objCard, "", ComponentTypeName.RectTransform)
                    rTran.anchoredPosition = UnityEngine.Vector2(posX, 0)
                    local img = GetComponentWithPath(objCard, "", ComponentTypeName.Image)
                    if data.items[i].nHaveHontTaoTen ~= 0 and oneCards[m] == "B10" then
                        oneCards[m] = "B10A"
                    end
                    img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("publictable/module/poker/publictable_poker.atlas", "card_" .. oneCards[m])
                    posX = posX + 25
                    objCard:SetActive(true)
                    --设置置灰
                    if data.items[i].nWinLoseFlag ~= 1 then --输了
                        if n == #arrCards then  --最后一首牌
                            img.color = UnityEngine.Color(0.6,0.6,0.6,1)
                        end
                    end
                end
                posX = posX + 48
            end

            --设置红桃10
            if data.items[i].nHaveHontTaoTen ~= 0 then
                local objHeartTen = GetComponentWithPath(plitem, "cards/HeartTen", ComponentTypeName.Transform).gameObject
                local pos = posX - 45
                local rTran = GetComponentWithPath(objHeartTen, "", ComponentTypeName.RectTransform)
                rTran.anchoredPosition = UnityEngine.Vector2(pos, 1)
                rTran.transform:SetAsLastSibling()
                objHeartTen:SetActive(true)
            end
            --设置炸弹
            if data.items[i].nBoomCount > 0 then
                local objBooms = GetComponentWithPath(plitem, "cards/booms", ComponentTypeName.Transform).gameObject
                local txtBooms = GetComponentWithPath(objBooms, "Text", ComponentTypeName.Text)
                txtBooms.text = tostring(data.items[i].nBoomCount)
                posX = posX + 60
                local rTran = GetComponentWithPath(objBooms, "", ComponentTypeName.RectTransform)
                rTran.anchoredPosition = UnityEngine.Vector2(posX, 1)
                objBooms:SetActive(true)
                posX = posX + 30
            end
            --设置输赢
            if data.items[i].nWinLoseFlag ~= nil then  --0失败 1胜利 2被关 3全关
                local imgResult = GetComponentWithPath(plitem, "cards/ic", ComponentTypeName.Image)
                imgResult.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "pdk_jiesuan_flag_" .. tostring(data.items[i].nWinLoseFlag))
                local rTran = GetComponentWithPath(imgResult.gameObject, "", ComponentTypeName.RectTransform)
                posX = posX + 100
                rTran.anchoredPosition = UnityEngine.Vector2(posX, 1)
                imgResult.gameObject:SetActive(true)
            end

            --设置解散与破产标记
            if data.items[i].isBankRuptPlayer and data.items[i].isBankRuptPlayer ~= 0 then
                local obj = GetComponentWithPath(plitem, "head/pochan", ComponentTypeName.Transform).gameObject
                obj:SetActive(true)
            end
        end
        plitem:SetActive(true)
    end

    self.bInitDetailOK = true
end

--收回详细按钮事件
function recodepart_pdk:OnClickBtnNormal( )
    self.btnDetail.gameObject:SetActive(true)
    self.btnNormal.gameObject:SetActive(false)
    self.objNormal.gameObject:SetActive(true)
    self.objDetail.gameObject:SetActive(false)

    --设置背景图尺寸 并重置列表
    self:SetSize(190)
end

--设置item尺寸
function recodepart_pdk:SetSize(value)
    

    local rTran = GetComponentWithPath(self.root, "", ComponentTypeName.RectTransform)
    v2 = rTran.sizeDelta
    rTran.sizeDelta = UnityEngine.Vector2(v2.x, value)

    self.root.transform.parent.gameObject:SetActive(false)
    self.root.transform.parent.gameObject:SetActive(true)

end

function recodepart_pdk:GetRuleDec(jsonOp)
    local op = ModuleCache.Json.decode(jsonOp)
    local str = ""
    local tp = string.sub(op.playingmethod, 1, 1)
    if tp=='1' then
        str = str .. "玩法: " ..'16张玩法 '
    else
        str = str .. "玩法: " ..'15张玩法 '
    end
    str = str .. "局数: " .. op.maxinning .. "局 "
    local ct = string.sub(op.playingmethod, 2, 2)
    if ct=='1' then
        str = str .. "出头设定: " ..'黑桃三必出 '
    else
        str = str .. "出头设定: " ..'可出任意牌 '
    end
    local zd = string.sub(op.playingmethod, 3, 3)
    if zd=='1' then
        str = str .. "炸弹可拆     "
    else
        str = str .. "炸弹不可拆     "
    end
    local dp = string.sub(op.playingmethod, 4, 4)
    if dp=='1' then
        str = str .. "四个不能带 "
    else
        str = str .. "四个能带牌 "
    end
    local tswf = string.sub(op.playingmethod, 5, 5) 
    if tonumber(tswf) == 1 then
        str=str..'红桃十扎鸟'
    elseif tonumber(tswf) == 2 then
        str=str..'显示剩余手牌'
    elseif tonumber(tswf) == 3 then
        str=str..'显示剩余手牌     红桃十扎鸟'
    end
    str =op.voicesetting==0 and  str .. "  允许语音聊天  " or str .. "  禁止语音聊天  "
    return str
end

return recodepart_pdk