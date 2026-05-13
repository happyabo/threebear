local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/recordpart/public_recordpart.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local class = require('lib.middleclass')
local recodepart_goldflower = class("recodepart_goldflower")

--创建item 并初始化
function recodepart_goldflower:initialize(list, index)
    self.info = list
    self.index = index
    self.root = ModuleCache.FunctionManager.InitGameObject("public/module/recordpart/playeritem_goldflower.prefab", "playerItem_GoldFlower", self.view.gamerecordParent)
    self.view:InitItemNormal(self.root, list, index)
    self:InitDetail()
    self.root.name = tostring(index)
end



--初始化具体的
function recodepart_goldflower:InitDetail()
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
function recodepart_goldflower:OnClickBtnDetail( )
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
function recodepart_goldflower:ShowDetailPanel(data)
    self.btnDetail.gameObject:SetActive(false)
    self.btnNormal.gameObject:SetActive(true)
    self.objNormal.gameObject:SetActive(false)
    self.objDetail.gameObject:SetActive(true)

    --设置背景图尺寸 并重置列表
    self:SetSize(300)       --2人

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
            local objBanker = GetComponentWithPath(plitem, "head/banker", ComponentTypeName.Transform).gameObject
            local txtTimes = GetComponentWithPath(plitem, "cards/Text", ComponentTypeName.Text)
            local bBanker = (data.items[i].nBanker == 1)
            objBanker:SetActive(bBanker)
            txtTimes.text = tostring(data.items[i].nAddScore)

            --胜负弃
            local imgFlag = GetComponentWithPath(plitem, "cards/result", ComponentTypeName.Image)
            imgFlag.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "gold_flower_result_" .. tostring(data.items[i].nWinLostFlag))

            --设置牌型
            local picName = "" .. data.items[i].nCardType
            local imgCardType = GetComponentWithPath(plitem, "cards/cardtype", ComponentTypeName.Image)
            imgCardType.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "gold_flower_card_type_" .. tostring(data.items[i].nCardType)) 
            imgCardType:SetNativeSize()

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
function recodepart_goldflower:OnClickBtnNormal( )
    self.btnDetail.gameObject:SetActive(true)
    self.btnNormal.gameObject:SetActive(false)
    self.objNormal.gameObject:SetActive(true)
    self.objDetail.gameObject:SetActive(false)

    --设置背景图尺寸 并重置列表
    self:SetSize(190)
end

--设置item尺寸
function recodepart_goldflower:SetSize(value)
    

    local rTran = GetComponentWithPath(self.root, "", ComponentTypeName.RectTransform)
    v2 = rTran.sizeDelta
    rTran.sizeDelta = UnityEngine.Vector2(v2.x, value)

    self.root.transform.parent.gameObject:SetActive(false)
    self.root.transform.parent.gameObject:SetActive(true)

end


function recodepart_goldflower:GetRuleDec(jsonOp,subgameid)
    local op = ModuleCache.Json.decode(jsonOp)
    local str = ""
    str = str .. "玩法: "..self.modelData.GetChildGameName(subgameid) .. "  "
    str = str .. "局数: " .. op.maxinning .. "局  "

    str = str .. "跟注次数: "
    local genzhucishu = string.sub(op.playingmethod, 6, 6)
    if genzhucishu == "1" then
        str = str .. "10次 "
    elseif genzhucishu == "2" then
        str = str .. "15次 "
    else
        str = str .. "20次 "
    end



    str = str .. "玩法选择:"
    local wanfaxuanze = string.sub(op.playingmethod, 3, 3)
    if wanfaxuanze == "1" then
        str = str .. "同花顺奖励5倍底分 "
    end

    wanfaxuanze = string.sub(op.playingmethod, 4, 4)
    if wanfaxuanze == "1" then
        str = str .. "豹子奖励10倍底分 "
    end

    wanfaxuanze = string.sub(op.playingmethod, 5, 5)
    if wanfaxuanze == "1" then
        str = str .. "散牌235大于AAA "
        elseif wanfaxuanze == "2" then
        str = str .. "散牌235大于所有豹子 "
    end


    wanfaxuanze = string.sub(op.playingmethod, 7, 7)
    if wanfaxuanze == "1" then
        str = str .. "双倍比牌分数"
    elseif wanfaxuanze == "0" then
        str = str .. "正常比牌分数"
    end

    str = str .. "   押注设定: "
    local yazhu = string.sub(op.playingmethod, 1, 1)
    if yazhu == "1" then
        str = str .. "压满=押注X剩余轮数 "
    elseif yazhu == "2" then
        str = str .. "压满=押注X所有轮数 "
    else
        str = str .. "压满=双方玩家剩余金币数(较低一方) "
    end

    str = str .. "隐私选项: "
    local yinsi=op.forbidip
    if yinsi==1 then
        str = str .. "禁止同IP玩家同桌   "
        else
        str = str .. "允许同IP玩家同桌   "
    end

    if op.hidehead==1 then
        str = str .. "隐藏玩家头像"
    else
        str = str .. "显示玩家头像"
    end


    str = str .. "   高级选项: "
    str = str .. "20秒自动弃牌 "
    str = str .. "随机加入同底分牌桌 "
    str = str .. "禁止中途加入 "
    str = str .. "禁止玩家旁观 "

    str =op.voicesetting==0 and  str .. "  允许语音聊天  " or str .. "  禁止语音聊天  "

    return str
end

return recodepart_goldflower