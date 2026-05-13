local stringutil = require("util.string_util")
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local ViewUtil = ModuleCache.ViewUtil
local Manager = require("manager.function_manager")
local cardAtlasPaht = "douniu/module/table/douniu_tablecards.atlas"
local DOTween = DG.Tweening.DOTween
local bull_static_data = require("package.bullfight.model.bull_static_data")
local AnimationController = require("package.public.model.TheAnimationController")
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
local ComponentManager = ModuleCache.ComponentManager
local GetComponentInChildren = ModuleCache.ComponentManager.GetComponentInChildren

local class = require("lib.middleclass")
local bull_player = class("bull_player")

function bull_player:initialize(go, douniu_gamecontroller, index, infopanel)
    self.gameObject = go
    self.PositionCode = nil
    self.mPositionStatus = nil
    self.HandCards = {}
    self.HandCardSquence = {}
    self.m_pcode = 0
    self.repeatCount = 0
    self.douniu_gamecontroller = douniu_gamecontroller
    self.FadeFrame_TimeEvent = nil
    self.mShufflingHandCards = {}
    self.mStatus = 0 --0:默认状态，1:配牌中，2:比牌中
    self.mGameController = douniu_gamecontroller
    self.rootindex = index --根节点的index  
    self.IsCardPrepare = false -- false是没有点击摊牌按钮  true是点击了
    self.watchstatus = false -- false不是观战  true是观战

    self:local_init(index, infopanel)
    self:local_sprite_init()
end

function bull_player:local_init(index, infoPannel)
    self.CachedComponents = {}
    self.ComponentCache = ModuleCache.ComponentManager.GetComponentWithPath(self.gameObject, "", "ComponentCache")
    if self.ComponentCache ~= nil then
        self.ComponentCache:SetCacheToLua(self.CachedComponents)
    end
    self.SocreRoot = self.CachedComponents["SocreRoot"]
    self.mixsocreobj=self.CachedComponents["mixsocreobj"]
    self.UserAvatar = GetComponentWithPath(self.gameObject, "content/avatar", ComponentTypeName.Image)
    self.TxtNickname = GetComponentWithPath(self.gameObject, "content/Img_BG/nickname", ComponentTypeName.Text)
    self.TextPoints = GetComponentWithPath(self.gameObject, "content/Img_BG/socre", ComponentTypeName.Text)
    self.OfflineIcon = GetComponentWithPath(self.gameObject, "content/avatar/offline_icon", ComponentTypeName.Transform).gameObject
    self.ReadyIcon = GetComponentWithPath(self.gameObject, "content/avatar/ready_icon", ComponentTypeName.Transform).gameObject
    self.Looking_Icon = GetComponentWithPath(self.gameObject, "content/avatar/looking_icon", ComponentTypeName.Transform).gameObject
    self.SittedDown_Icon = GetComponentWithPath(self.gameObject, "content/avatar/sitteddown_icon", ComponentTypeName.Transform).gameObject
    self.HandCardParent = GetComponentWithPath(self.gameObject, "CardParent", ComponentTypeName.Transform).gameObject
    self.HandCardPerfab = GetComponentWithPath(self.gameObject, "CardParent/Card", ComponentTypeName.Transform).gameObject
    self.HandStartPosition = GetComponent(self.HandCardPerfab, ComponentTypeName.RectTransform).anchoredPosition
    self.Noice = GetComponentWithPath(self.gameObject, "content/Noice", ComponentTypeName.Transform).gameObject
    self.NoiceText = GetComponentWithPath(self.gameObject, "content/Noice/Text", ComponentTypeName.Text)
    self.Expression = GetComponentWithPath(self.gameObject, "content/Expression", ComponentTypeName.Transform).gameObject
    self.BiaoQing = GetComponentWithPath(self.gameObject, "content/biaoqing", ComponentTypeName.Transform).gameObject
    self.mix_scores = GetComponentWithPath(self.gameObject, "content/mix_socre/Text", ComponentTypeName.Text)
    self.addFont = AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/win/win.fontsettings", "win")
    self.delFont = AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/lose/lose.fontsettings", "lose")
    self.BiPaiStartPosition = Vector2.New(0, 0)
    self.BiPaiDistance = 55
    self.ClearCardIcon = GetComponentWithPath(self.gameObject, "content/avatar/clear_card_icon", ComponentTypeName.Transform).gameObject
    self.WinChipIcon = GetComponentWithPath(self.gameObject, "content/avatar/winchip_icon", ComponentTypeName.Transform).gameObject
    self.ZhuangImg = GetComponentWithPath(self.gameObject, "content/Img_Banker", ComponentTypeName.Transform).gameObject
    self.DingzhuangImg = GetComponentWithPath(self.gameObject, "content/dingzhuang", ComponentTypeName.Transform).gameObject
    self.avatarFrame = GetComponentWithPath(self.gameObject, "content/avatarFrame", ComponentTypeName.Image)
    self.coinsTxt = GetComponentWithPath(self.gameObject, "content/coinBg/Text", ComponentTypeName.Transform).gameObject
    self.coinsBg = GetComponentWithPath(self.gameObject, "content/coinBg", ComponentTypeName.Transform).gameObject
    self.mixGrabBG = GetComponentWithPath(self.gameObject, "content/mixGrabBG", ComponentTypeName.Transform).gameObject
    self.coinsParent = GetComponentWithPath(self.gameObject, "content/avatar/winchip_icon", ComponentTypeName.Transform).gameObject
    self.mixGrabTimes = GetComponentWithPath(self.gameObject, "content/mixGrabBG/mixGrab", ComponentTypeName.Text)
    self.Img_Buqiang = GetComponentWithPath(self.gameObject, "content/buqiang", ComponentTypeName.Image)
    self.objNiuPoint = GetComponentWithPath(self.gameObject, "CardParent/DN_PaiXing", ComponentTypeName.Transform).gameObject
    self.imgPointNiu1 = GetComponentWithPath(self.gameObject, "CardParent/DN_PaiXing/donghua/paixing", ComponentTypeName.Image)
    self.imgPointNiu2 = GetComponentWithPath(self.gameObject, "CardParent/DN_PaiXing/donghua/paixing_1", ComponentTypeName.Image)
    self.Font_Niu16 = AssetBundleManager:GetFontFromAssetBundle("publictable/module/douniu/font/niu16/niu16.fontsettings", "niu16")
    self.Font_Niu79 = AssetBundleManager:GetFontFromAssetBundle("publictable/module/douniu/font/niu79/niu79.fontsettings", "niu79")
    self.Font_NiuSP = AssetBundleManager:GetFontFromAssetBundle("publictable/module/douniu/font/niusp/niusp.fontsettings", "niuSP")

    self.PlayerInfoCanvasGroup =GetComponentWithPath(self.gameObject.transform.parent.parent.gameObject, "btnbg/UserInfoPanel/Panel_" .. self.gameObject.name .. "Info", ComponentTypeName.CanvasGroup)
    self.PointOffsetPerChar = 0

    self.posFaPaiStart = GetComponentWithPath(self.gameObject.transform.parent.parent.parent.gameObject, "PosFaPaiStart", ComponentTypeName.Transform) --发牌动画起始位置
    self.bqSp = GetComponentWithPath(self.gameObject, "content/bqSp", ComponentTypeName.Image)
    ----表情
    self.AnimationController = AnimationController:new(self.bqSp)
    self.yyBg = GetComponentWithPath(self.gameObject, "content/yyBg_zx", ComponentTypeName.Transform).gameObject
    ----语音
    self.voiceani = GetComponentWithPath(self.gameObject, "Public_LiaoTian", ComponentTypeName.Transform).gameObject
    ----语音动画
    ModuleCache.ComponentUtil.SafeSetActive(self.mix_scores.transform.parent.gameObject, false)

    self.dzAni = GetComponentWithPath(self.gameObject, "content/dzAni", 'UnityEngine.Animator')

    self.HandDistance = 50
    if index == 1 then
        self.HandDistance = 60
    end
    self.index = index
    self.objNullSit = GetComponentWithPath(self.gameObject, "content/NullSit",ComponentTypeName.Transform).gameObject --空位
    self.objCoins = GetComponentWithPath(self.gameObject, "content/Img_BG",ComponentTypeName.Transform).gameObject --对位关闭对应的底板

    local piparent = GetComponentWithPath(infoPannel, index.."/pi",ComponentTypeName.Transform).gameObject
    self.pi = ModuleCache.GamePlayerInfo.loadPlayerInfoPre("playerInfo", piparent)
    self.playerInfoBg = GetComponentWithPath(infoPannel, index.."",ComponentTypeName.Transform).gameObject

    self.objShot = GetComponentWithPath(self.gameObject, "DGN_SheMenDR",ComponentTypeName.Transform).gameObject

    if index == 1 then
        self.kanpaiAni = 
            GetComponentWithPath(self.gameObject, "CardParent/donghua", 'UnityEngine.Animator')
            self.kanpaiAni_front = 
            GetComponentWithPath(self.gameObject, "CardParent/donghua/front", ComponentTypeName.Image)
            self.kanpaiAni_front1 = 
            GetComponentWithPath(self.gameObject, "CardParent/donghua/front_1", ComponentTypeName.Image)
        ModuleCache.ComponentUtil.SafeSetActive(self.kanpaiAni.gameObject, false)
        self.iskanpaiing = false --是不是正在看牌
        self.kanpaitimingId = nil
        self.iskanpaied = false --是否看过牌了
    end
    self.isnullplayer = false --是不是没有人的 座位
end

function bull_player:local_sprite_init()
    local card_back_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, "back")
    local card_back_obj = GetComponentWithPath(self.gameObject, "CardParent/Card", ComponentTypeName.Image)
    card_back_obj.sprite = card_back_sp
end
   
function bull_player:ShowPlayerInfo(...)
    -- --HelpFun.LogMain("ShowPlayerInfo " .. tostring(self.PlayerInfoCanvasGroup))
    if self.PlayerInfoCanvasGroup ~= nil then
        self.PlayerInfoCanvasGroup.transform:SetAsLastSibling()
        self.PlayerInfoCanvasGroup.transform:SetAsLastSibling()
        local Img_Avatar = ModuleCache.ComponentManager.GetComponent(self.PlayerInfoCanvasGroup.transform:Find("Img_Avatar").gameObject, ComponentTypeName.Image)
        Img_Avatar.sprite = self.UserAvatar.sprite
        self.PlayerInfoCanvasGroup.gameObject:SetActive(true)
        self.PlayerInfoCanvasGroup.alpha = 1
        DoTweenBridge.DOFade(self.PlayerInfoCanvasGroup, 0, 0.5):SetDelay(4.5)
    end
end

function bull_player:SetPositionCode(pc)
    self.PositionCode = pc
end

function bull_player:InitUser(data)
    -- --HelpFun.LogMain(stringutil.table2string(data))
    self.gameObject:SetActive(true)
    self.mPositionStatus = data
    self.TxtNickname.text = data.username
    self.TextPoints.text = string.format("%.2f", tonumber(data.pointsRemain))


    HelpFun.DownLoadAndSetImage(data.useravatar, self.UserAvatar)

    if self.PlayerInfoCanvasGroup ~= nil then
        local trans = self.PlayerInfoCanvasGroup.transform
        GetComponent(trans:Find("Img_Avatar").gameObject, ComponentTypeName.Image).sprite = self.UserAvatar.sprite
        GetComponent(trans:Find("Text_Gold").gameObject, ComponentTypeName.Text).text = tostring(data.pointsRemain)
        GetComponent(trans:Find("Img_Location/Text").gameObject, ComponentTypeName.Text).text = data.address
        GetComponent(trans:Find("Text_Nick").gameObject, ComponentTypeName.TextWithEmojiSupport).text = data.username
        GetComponent(trans:Find("Text_IP").gameObject, ComponentTypeName.Text).text = "IP：" .. data.clientip
    end

    ----详细信息面板
    self:SetNullSit(false)
    self.UserAvatar.gameObject:SetActive(true)
    self.objCoins:SetActive(true)
    if self.index == 1 then
        local seeIcon = ModuleCache.ComponentManager.GetComponentWithPath(self.gameObject, "content/SeeIco", ComponentTypeName.Transform)
        if seeIcon ~= nil then  --观战状态
            seeIcon.gameObject:SetActive(self.mGameController.isWatch())
        end
    end
    GamePlayerInfo.setPlayerInfoCsharp( self.pi, data )

end

function bull_player:RemoveUser()
    if self.gameObject.activeSelf then
        self.TxtNickname.text = ""
        self.TextPoints.text = ""
        local atlas = "public/module/public/public_publictouxiang.atlas"
        local sp = ViewUtil.GetSpriteFromeAssetBundle(atlas, "Male")
        self.UserAvatar.sprite = sp
        if self.OfflineIcon ~= nil then
            self.OfflineIcon.gameObject:SetActive(false)
        end
        if self.ReadyIcon ~= nil then
            self.ReadyIcon.gameObject:SetActive(false)
        end
        if self.Looking_Icon ~= nil then
            self.Looking_Icon.gameObject:SetActive(false)
        end
        if self.SittedDown_Icon ~= nil then
            self.SittedDown_Icon.gameObject:SetActive(false)
        end
    end

    self.gameObject:SetActive(true)
    self:SetNullSit(true)
    self.UserAvatar.gameObject:SetActive(false)
    self.objCoins:SetActive(false)
    if self.index == 1 then
        local seeIcon = ModuleCache.ComponentManager.GetComponentWithPath(self.gameObject, "content/SeeIco", ComponentTypeName.Transform)
        if self.mGameController.isWatch() and seeIcon ~= nil then  --观战状态
            seeIcon.gameObject:SetActive(self.mGameController.isWatch())
        end
    end

    local len = #self.HandCards
    for i = 1, len do
        UnityEngine.Object.Destroy(self.HandCards[i])
    end

    self.HandCards = {}
    self.objNiuPoint.gameObject:SetActive(false)

    self:ClearMyUI(true)
end

function bull_player:OnDNPlayerPlayerStatus(status)
    self.OfflineIcon:SetActive(not status.online)
    if status.roundPlaying == false then
        self.ReadyIcon:SetActive(status.readystatus == 1)
    else
        self.ReadyIcon:SetActive(false)
    end
    self.Looking_Icon.gameObject:SetActive(status.watchstatus)
    self.IsCardPrepare = status.IsCardPrepare -- false是没有点击摊牌按钮  true是点击了
    self.watchstatus = status.watchstatus -- false不是观战  true是观战
    -- --HelpFun.LogMain("OnDNPlayerPlayerStatus="..tostring(status.watchstatus)..",data.pcode="..tostring(status.pcode))
end

function bull_player:ShowGrabBankerMulti(multi)
    
    self.Img_Buqiang.gameObject:SetActive(multi == -1)
end

function bull_player:FadeFrame(invokeid)
    self.repeatCount = self.repeatCount + 1
    self.avatarFrame.gameObject:SetActive(self.repeatCount % 2 == 0)
    if self.repeatCount > 4 then
        self.avatarFrame.gameObject:SetActive(false)
        if self.PositionCode == self.m_pcode then
            self:DingZhuang(true)
        else
            local menu = self.douniu_gamecontroller.MenuObject
            if menu.mRoomInfo.bankertype == menu.BankerType.ShowCardBanker then
                self:ShowGrabBankerMulti(-2)
            end
        end
        local module = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
        module:KillTimeEvent("FadeFrame_" .. tostring(self.m_pcode))
        self.repeatCount = 0
    else
        local param = {
            0.1,
            function(t)
                self:FadeFrame()
            end
        }
        local uniquetag = "FadeFrame_" .. tostring(self.m_pcode)
        local rs = module:subscibe_time_event_on(unpack(param))
        module.time_event_list[uniquetag] = rs
    end
end

function bull_player:SwitchZhuang(pcode)
    UnityLogBlue("zhuang SwitchZhuang")
    self.ZhuangImg:SetActive(false)
    self.DingzhuangImg:SetActive(false)
    self.avatarFrame.gameObject:SetActive(true)
    self.m_pcode = pcode

    local module = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
    module:KillTimeEvent("FadeFrame_" .. tostring(self.m_pcode))

    local param = {
        0.1,
        function(t)
            self:FadeFrame()
        end
    }
    local uniquetag = "FadeFrame_" .. tostring(self.m_pcode)
    local rs = module:subscibe_time_event_on(unpack(param))
    module.time_event_list[uniquetag] = rs
end


function bull_player:DingZhuang(showAnim)
    if showAnim then
        local seq = DOTween.Sequence()
        self.avatarFrame.gameObject:SetActive(true)
        self.avatarFrame.color = Color.New(1, 1, 1, 0)
        for i = 1, 10 do
            seq:Append(DoTweenBridge.DOFade(self.avatarFrame, 1, 0.1))
            seq:Append(DoTweenBridge.DOFade(self.avatarFrame, 0, 0.1))
        end

        seq:AppendCallback(
            function(...)
                self.avatarFrame.gameObject:SetActive(false)
                self.avatarFrame.color = Color.New(1, 1, 1, 1)
            end
        )
    end
    self.IsBanker = true
end

--播放押注动画
function bull_player:ShowChipInAnim(difen)
    self.coinsBg:SetActive(true)
    GetComponent(self.coinsTxt, ComponentTypeName.Text).text = tostring(difen)
    ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/other/difen.bytes", "difen")

    self.mGameController.MenuObject:CheckShowTangPai()
end

function bull_player:GetDiFeng()
    local nowdifen = GetComponent(self.coinsTxt, ComponentTypeName.Text).text
    
    return nowdifen
end

function bull_player:ClearCoins(show)
    self.coinsBg:SetActive(show)
    if not show then
        GetComponent(self.coinsTxt, ComponentTypeName.Text).text = ""
        self.mix_scores.text = ""
    end
end

function bull_player:ClearCards()
    local len = #self.HandCards
    for i = 1, len do
        UnityEngine.Object.Destroy(self.HandCards[i])
    end
    self.HandCards = {}
end

function bull_player:ClearMyUI(isclearcoin)
    self:ClearCards()
    if isclearcoin then
        self:ClearCoins(false)
    end
    self:KillAllSquence()
    self.ClearCardIcon:SetActive(false)
    self.objNiuPoint.gameObject:SetActive(false)
    self.DingzhuangImg:SetActive(false)
    self:ShowGrabBankerMulti(-2)
end

function bull_player:HideBanker()
    self.DingzhuangImg:SetActive(false)
    self.dzAni.gameObject:SetActive(false)
end

function bull_player:KillAllSquence( ... )
    local len = #self.HandCardSquence
    for i = 1, len do
        self.HandCardSquence[i]:Kill()
    end
    self.HandCardSquence = {}
end

function bull_player:PlayerCardStatus(data, me)
    local menu = self.mGameController.MenuObject
    self:ClearMyUI(false)

    menu.go_CD:SetActive(false)
    menu:Clear()

    if data.difen > 0 then
        self:ShowChipInAnim(data.difen)
    end

    if data.niuResult == nil and data.handCards == nil and data.handCardsCount == 0 then
        return
    end

    if me then
        if data.niuResult == nil then
            self:AddHandCards(data.handCards, data.handCardsCount, 0, false)

            if menu.mRoomInfo.bankertype == menu.BankerType.ShowCardBanker then
                if data.handCardsCount > 4 then
                    local HandCards_len = #self.HandCards
                    for i = 1, HandCards_len do
                        self.HandCards[i].name = self.mHandCardsData[i]
                        local image = GetComponent(self.HandCards[i], ComponentTypeName.Image)
                        local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, self.mHandCardsData[i])
                        image.sprite = card_sp
                    end
                end
            end
        else
            self:ShowNiu(data.niuResult, false)
        end
    else
        self:AddOtherHandCards(data.handCardsCount)
        if data.niuResult ~= nil then
            if data.isCardPrepare then
                self:ShowOtherNiu(data.niuResult, false)
            end
        else
            self:ShowOtherNiu(data.niuResult, false)
        end
    end
end

function bull_player:ShowNiu(data, anim)
    if anim == nil then
        anim = true
    end
    local menu = self.mGameController.MenuObject
    self.mGameController.MenuObject:SetAllBtnOff()
    -- local sc = GetComponentInChildren(menu.ShufflingCardsPanel, ComponentTypeName.ShufflingCard)
    if menu.GoFlipCardMask.activeSelf then
        if menu.mRoomInfo == nil or menu.BankerType.ShowCardBanker ~= menu.mRoomInfo.bankertype then
            --   sc:EndShufflingCard()
            self.m_showNiu = true
        else
            if menu.isFlip then
                menu.GoFlipCardMask:SetActive(false)
                self.HandCardParent:SetActive(true)
            end
        end
    end

    -- --HelpFun.LogMain(stringutil.table2string(data))
    local _cards = string.split(data.Cards, ",")
    --存储牌数据用于搓牌显示.
    self.mShufflingHandCards = {}
    local _cards_len = #_cards
    for i = 1, _cards_len do
        self.mShufflingHandCards[i] = _cards[i]
    end

    local handcards_len = #self.HandCards
    if handcards_len == 0 then
        -- print("======show card self.rootindex="..tostring(self.rootindex))
        for i = 1, _cards_len do
            local go = ModuleCache.ComponentUtil.InstantiateLocal(self.HandCardPerfab, self.HandCardParent)
            go.name = _cards[i]

            local rect = GetComponent(go, ComponentTypeName.RectTransform)
            rect.anchoredPosition = Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1), self.HandStartPosition.y)
            local image = GetComponent(go, ComponentTypeName.Image)
            local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, _cards[i])
            -- print("======show card "..tostring(_cards[i]))
            image.sprite = card_sp
            go:SetActive(true)
            self.HandCards[i] = go
        end
    else
        self:ShowHandCards()
    end

    for i = 1, handcards_len do
        self.HandCards[i].name = _cards[i]
        local image = GetComponent(self.HandCards[i], ComponentTypeName.Image)
        local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, _cards[i])
        image.sprite = card_sp
        local rect = GetComponent(self.HandCards[i], ComponentTypeName.RectTransform)
        --DoTweenBridge.DOAnchorPos(rect, Vector2.New(self.BiPaiStartPosition.x + self.BiPaiDistance * (i - 1) + (data.NiuPoint < 0 and 0 or (i < 4 and -15 or 10)),
        --    self.HandStartPosition.y ), 0.1)

        rect.anchoredPosition=Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1) + (data.NiuPoint < 0 and 0 or (i < 4 and -15 or 10)), 
        self.HandStartPosition.y)            
    end
    if data.NiuPoint > 0 then
        for i=1,3 do
            self:AddCornor(self.HandCards[i].gameObject)
        end
    end


    if data.LastCard~="" then
        local count = #_cards
        local index=count 
        for i=1,count do
            index=count-i+1
            if _cards[index]==data.LastCard then
                local rect = GetComponent(self.HandCards[index], ComponentTypeName.RectTransform)
                rect.anchoredPosition=Vector3.New(rect.anchoredPosition.x,rect.anchoredPosition.y+20,rect.anchoredPosition.z)
                break
            end
        end
    end

    self:DoNiuMix(data, false, anim)
end

function bull_player:ShowTipsNiu(data)
    self:DoNiuMix(data, true)
end

function bull_player:ShowOtherNiu(data, anim)
    if anim == nil then
        anim = true
    end
    self.mStatus = 2
    self.ClearCardIcon:SetActive(false)
    local len = #self.HandCardSquence
    for i = 1, len do
        self.HandCardSquence[i]:Kill()
    end
    if data == nil then
        --说明是庄，然后完成了亮牌
        len = #self.HandCards
        for i = 1, len do
            local rect = GetComponent(self.HandCards[i], ComponentTypeName.RectTransform)
            DoTweenBridge.DOAnchorPos(rect, Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1), self.HandStartPosition.y), 0.1)
            self.HandCards[i]:SetActive(true)
        end
        --显示完成
        return
    end
    local _cards = string.split(data.Cards, ",")
    len = #self.HandCards
    if len == 0 then
        local _cards_len = #_cards
        for i = 1, _cards_len do
            local go = ModuleCache.ComponentUtil.InstantiateLocal(self.HandCardPerfab, self.HandCardParent)
            go.name = _cards[i]
            local rect = GetComponent(go, ComponentTypeName.RectTransform)
            rect.anchoredPosition = Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1), self.HandStartPosition.y)
            local image = GetComponent(go, ComponentTypeName.Image)
            local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, _cards[i])
            -- print("====show card "..tostring(_cards[i])..",self.rootindex="..tostring(self.rootindex))
            image.sprite = card_sp
            go:SetActive(true)
            local HandCards_len = #self.HandCards
            self.HandCards[HandCards_len + 1] = go
        end
    end

    local HandCards_len = #self.HandCards
    for i = 1, HandCards_len do
        self.HandCards[i].name = _cards[i]
        local image = GetComponent(self.HandCards[i], ComponentTypeName.Image)
        local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, _cards[i])
        image.sprite = card_sp
        local rect = GetComponent(self.HandCards[i], ComponentTypeName.RectTransform)
        --DoTweenBridge.DOAnchorPos(rect, Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1) + (data.NiuPoint < 0 and 0 or (i < 4 and -15 or 10)), 
        --self.HandStartPosition.y), 0.1)
        
        rect.anchoredPosition=Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1) + (data.NiuPoint < 0 and 0 or (i < 4 and -15 or 10)), 
        self.HandStartPosition.y)

        
        
        -- rect.DOAnchorPos(Vector2.New(
        --           HandStartPosition.x + HandDistance * (i-1) + (data.NiuPoint < 0 and 0 or (i < 4 and -15 or 10)),
        --           HandStartPosition.y
        --      ),
        --      0.1
        -- )
    end

    if data.NiuPoint > 0 then
        for i=1,3 do
            self:AddCornor(self.HandCards[i].gameObject)
        end
    end


    if data.LastCard~="" then
        local count = #_cards
        local index=count 
        for i=1,count do
            index=count-i+1
            if _cards[index]==data.LastCard then
                local rect = GetComponent(self.HandCards[index], ComponentTypeName.RectTransform)
                rect.anchoredPosition=Vector3.New(rect.anchoredPosition.x,rect.anchoredPosition.y+20,rect.anchoredPosition.z)
                break
            end
        end
    end


    self:DoNiuMix(data, false, anim)
end

function bull_player:DoNiuMix(data, up, anim)
    -- --HelpFun.LogMain("DoNiuMix data="..stringutil.table2string (data))
    if up == nil then
        up = false
    end
    if anim == nil then
        anim = true
    end

    self.m_Niuresult = data
    local _CowSoundType = -1
    self.objNiuPoint.transform:SetAsLastSibling()
    self.objNiuPoint.gameObject:SetActive(true)
    local name = ""
    if data.SpecialNiuType > 0 then
        -- self.txt_multiTimes.font = self.Font_NiuSP
        if data.SpecialNiuType == 1 then
            --五花牛
            name = "n1"
            _CowSoundType = 12
        elseif data.SpecialNiuType == 2 then
            --炸弹牛
            name = "n2"
            _CowSoundType = 11
        elseif data.SpecialNiuType == 3 then
            --五小牛
            name = "n3"
            _CowSoundType = 13
        elseif data.SpecialNiuType == 4 then
            --顺子牛
            name = "n4"
            _CowSoundType = 14
        elseif data.SpecialNiuType == 5 then
            --同花牛
            name = "n5"
            _CowSoundType = 15
        elseif data.SpecialNiuType == 6 then
            --葫芦牛
            name = "n6"
            _CowSoundType = 16
        elseif data.SpecialNiuType == 7 then
            --同花顺
            name = "n7"
            _CowSoundType = 17
        end
    else
        if data.NiuPoint < 0 then --无牛
            _CowSoundType = 0
            name = "0"
        else
            if up then
                local _cards = string.split(data.Cards, ",")
                local _cards_len = #_cards
                for i = 1, _cards_len do
                    if i < 4 then --头三张牌成牛
                        local HandCards_len = #self.HandCards
                        for j = 1, HandCards_len do
                            if _cards[i] == self.HandCards[j].name then
                                local rect = GetComponent(self.HandCards[j], ComponentTypeName.RectTransform)
                                DoTweenBridge.DOAnchorPos(rect, Vector2.New(rect.anchoredPosition.x, self.HandStartPosition.y + 40), 0.1)
                            end
                        end
                    end
                end
            end

            _CowSoundType = data.NiuPoint
            local niu = ""
            if data.NiuPoint == 10 then
                name = "10"
            else
                name = tostring(data.NiuPoint)
            end
        end
    end

    self.imgPointNiu1.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("publictable/module/douniu/font/niupoint/" .. name ..".atlas", name)
    self.imgPointNiu2.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("publictable/module/douniu/font/niupoint/" .. name ..".atlas", name)

    if anim then
        self:PlayCow(_CowSoundType)
    end
end

function bull_player:PlayCow(_type)
    local sex = (self.mPositionStatus.sex == 2) and "woman/cow_" or "man/cow_"
    local name = sex .. tostring(_type)
    -- --HelpFun.LogMain("PlayCow " .. name)
    ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/" .. name .. ".bytes", "cow_" .. tostring(_type))
end

function bull_player:AddCornor(obj)
    local img = GetComponent(obj, ComponentTypeName.Image)
    img.color = Color.New(163.0 / 255, 163.0 / 255, 163.0 / 255)
end

function bull_player:AddOtherHandCards(cardsCount, showAlone)
    if showAlone == nil then
        showAlone = false
    end
    if cardsCount > 0 then
        self:InitOtherHandCard(cardsCount, showAlone)

        local module =  ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
        module:start_lua_coroutine(function()
            self:AddOtherHandCardsAnim()
        end)
    --self.mGameController.module:start_unity_coroutine(self:AddOtherHandCardsAnim)
    end
end

function bull_player:AddOtherHandCardsAnim(...)
    self.mStatus = 1
    local HandCards_len = #self.HandCards
    for i = 1, HandCards_len do
        if self.mStatus == 1 then
            self.HandCards[i]:SetActive(true)
            WaitForSeconds(0.01)
        end
    end

    HandCards_len = #self.HandCards
    for i = 1, HandCards_len do
        if self.mStatus == 1 then
            local rect = GetComponent(self.HandCards[i], ComponentTypeName.RectTransform)
            local seq = DOTween.Sequence()
            local jump_up = DoTweenBridge.DOAnchorPos(rect, Vector2.New(rect.anchoredPosition.x, rect.anchoredPosition.y + 5), 0.1)
            local jump_down = DoTweenBridge.DOAnchorPos(rect, Vector2.New(rect.anchoredPosition.x, rect.anchoredPosition.y), 0.1)

            -- local jump_up = rect:DOAnchorPos(Vector2.New(rect.anchoredPosition.x, rect.anchoredPosition.y + 5), 0.1)
            -- local jump_down = rect:DOAnchorPos(Vector2.New(rect.anchoredPosition.x, rect.anchoredPosition.y), 0.1)
            seq:Append(jump_up)
            seq:Append(jump_down)
            seq:AppendInterval(0.9):SetLoops(-1)
            self.HandCardSquence[#self.HandCardSquence + 1] = seq
            WaitForSeconds(0.06)
        end
    end
end

function bull_player:InitOtherHandCard(cardsCount, showAlone)
    -- print("====InitOtherHandCard self.rootindex="..tostring(self.rootindex))
    for i = 1, cardsCount do
        local go = ModuleCache.ComponentUtil.InstantiateLocal(self.HandCardPerfab, self.HandCardParent)
        local rect = GetComponent(go, ComponentTypeName.RectTransform)
        rect.anchoredPosition = Vector2.New(self.HandStartPosition.x + self.HandDistance * (showAlone and 4 or (i - 1)), self.HandStartPosition.y)
        go:SetActive(true)
        local HandCards_len = #self.HandCards
        self.HandCards[HandCards_len + 1] = go

        --播放动画
        local posEnd = rect.transform.position
        local posStart = self.posFaPaiStart.position
        rect.transform.position = posStart
        rect.transform.localScale = UnityEngine.Vector3(1,1,1)
        local fTime = 0.08 + (i * 0.04)
        rect.transform:DOMove(posEnd, fTime):SetEase(DG.Tweening.Ease.Linear):OnComplete(function()
            
        end)

        rect.transform:DOScale(UnityEngine.Vector3.one, fTime):SetEase(DG.Tweening.Ease.Linear):OnComplete(function()
            
        end)
    end
end

function bull_player:AddHandCards(cards, cardsCount, bankerType, showAlone)
    --因为没有结算消息  发5张牌和4张牌的时候 就是新的牌了 可以重新看牌了
    if cardsCount == 5 then
        self.iskanpaied = false
    elseif cardsCount == 4 then
        self.iskanpaied = false
    end
    if showAlone == nil then
        showAlone = false
    end
    if showAlone then
        local len = #self.mHandCardsData
        self.mHandCardsData[len + 1] = cards
    else
        self.mHandCardsData = string.split(cards, ",")
    end

    if cardsCount > 0 then
        self:InitHandCard(cardsCount, cards, bankerType, showAlone)

        if cardsCount == 4 then
            self:ShowHandCards()
        elseif cardsCount == 5 then
            --如果是明牌下注
            if self.mGameController.MenuObject:GetYazhuXuanze() == "1" then
                --显示前面4张牌
                self:ShowHandCards(4)
            end
        end
    end
    --存储牌数据用于搓牌显示.
    self.mShufflingHandCards = {}
    local len = #self.mHandCardsData
    for i = 1, len do
        self.mShufflingHandCards[i] = self.mHandCardsData[i]
    end
end

function bull_player:InitHandCard(cardsCount, cards, bankerType, showAlone)
    if showAlone == nil then
        showAlone = false
    end
    -- print("InitHandCard  InitHandCardInitHandCardInitHandCard")
    -- print("InitHandCard  cardsCount="..tostring(cardsCount)..",showAlone="..tostring(showAlone)..",self.rootindex="..tostring(self.rootindex))
    local menu = self.mGameController.MenuObject
    for i = 1, cardsCount do
        local go = ModuleCache.ComponentUtil.InstantiateLocal(self.HandCardPerfab, self.HandCardParent)
        local rect = GetComponent(go, ComponentTypeName.RectTransform)
        rect.anchoredPosition = Vector2.New(self.HandStartPosition.x + self.HandDistance * (showAlone and 4 or (i - 1)), self.HandStartPosition.y)
        go:SetActive(true)
        local HandCards_len = #self.HandCards
        self.HandCards[HandCards_len + 1] = go
        ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/other/sendcard.bytes", "sendcard")

        --播放动画
        local posEnd = rect.transform.position
        local posStart = self.posFaPaiStart.position
        rect.transform.position = posStart
        rect.transform.localScale = UnityEngine.Vector3(1,1,1)
        local fTime = 0.08 + (i * 0.04)
        rect.transform:DOMove(posEnd, fTime):SetEase(DG.Tweening.Ease.Linear):OnComplete(function()
            
        end)

        rect.transform:DOScale(UnityEngine.Vector3.one, fTime):SetEase(DG.Tweening.Ease.Linear):OnComplete(function()
            
        end)

        -- print("InitHandCard  cards="..tostring(cards))
        --明牌强壮最后一张牌发出来直接亮
        if bankerType == menu.BankerType.ShowCardBanker and not stringutil.IsNullOrEmpty(cards) then
            if showAlone then
                cards = "back"
            end
            local image = GetComponent(go, ComponentTypeName.Image)
            local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, cards)
            image.sprite = card_sp
        end
    end

    -- menu:OnOptParent(true)
end

function bull_player:CheckHasAllCard( ... )
    --检查自己的牌有没有 没有就当作没操作
    if #self.mHandCardsData ~= 5 then
        --还没有5张牌
        return false
    end
    for i = 1, #self.mHandCardsData do
        local cards = self.mHandCardsData[i]
        if cards == "back" then
            --只要有一个是 牌背就不让翻
            return false
        end
    end
    return true
end

function bull_player:GetLastCard( ... )
    return self.mHandCardsData[5]
end

function bull_player:BtnKanCard( ... )
    --检查自己的牌有没有 没有就当作没操作
    if #self.mHandCardsData ~= 5 then
        --还没有5张牌
        return
    end
    for i = 1, #self.mHandCardsData do
        local cards = self.mHandCardsData[i]
        if cards == "back" then
            --只要有一个是 牌背就不让翻
            return
        end
    end

    self.iskanpaied = true
    if self.douniu_gamecontroller.MenuObject.mRoomInfo.bankertype 
            == self.douniu_gamecontroller.MenuObject.BankerType.ShowCardBanker then
        self:ShowLastCard()
    else
        --全亮
        self:ShowAllCard()
    end

    self.douniu_gamecontroller.MenuObject:CheckShowTangPai(nil, true)

end

--全亮
function bull_player:ShowAllCard()
    if self.mHandCardsData == nil then
        return
    end
    for i = 1, #self.mHandCardsData do
        local cards = self.mHandCardsData[i]
        local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, cards)

        local image = GetComponent(self.HandCards[i], ComponentTypeName.Image)
        image.sprite = card_sp
    end
end

function bull_player:ShowLastCard(fanpaicallback)
    if #self.mHandCardsData == 5 then
        local cards = self.mHandCardsData[5]
        local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, cards)
        local douniu_table_module =  ModuleCache.ModuleManager.get_module("bullfight", "bull_table")

        --播放动画  上一个动画没播放完 或者动画不存在 直接显示结果
        if self.iskanpaiing or self.kanpaiAni ~= nil or douniu_table_module == nil then
            --修改动画位置和图片
            local pos = Vector2.New(self.HandCards[5].transform.localPosition.x,self.HandCards[5].transform.localPosition.y)
            self.kanpaiAni.gameObject.transform.localPosition = pos
            self.kanpaiAni_front.sprite = card_sp
            self.kanpaiAni_front1.sprite = card_sp
            ModuleCache.ComponentUtil.SafeSetActive(self.kanpaiAni.gameObject, true)
            --移动到最前面
            self.kanpaiAni.gameObject.transform:SetAsLastSibling()

            --隐藏最后那张牌
            ModuleCache.ComponentUtil.SafeSetActive(self.HandCards[5], false)
            local image = GetComponent(self.HandCards[5], ComponentTypeName.Image)
            image.sprite = card_sp
            
            --播放动画
            self.kanpaiAni:Play('card_fanpai',0,0)

            self.iskanpaiing = true
            
            self.kanpaitimingId = douniu_table_module:subscibe_time_event(0.1, false, 1):OnComplete(function(t)
                self.iskanpaiing = false

                ModuleCache.ComponentUtil.SafeSetActive(self.HandCards[5], true)
                ModuleCache.ComponentUtil.SafeSetActive(self.kanpaiAni.gameObject, false)
                self.kanpaitimingId = nil

                if fanpaicallback ~= nil then
                    fanpaicallback()
                end
            end).id
        else
            -- print("ShowLastCard self.iskanpaiing="..tostring(self.iskanpaiing))
            local image = GetComponent(self.HandCards[5], ComponentTypeName.Image)
            image.sprite = card_sp

            if fanpaicallback ~= nil then
                fanpaicallback()
            end
        end
        
    end
end

function bull_player:ShowHandCards(shownum)
    if self.mHandCardsData ~= nil then
        local len = #self.HandCards
        local datalen = #self.mHandCardsData
        print("ShowHandCards len="..tostring(len)..",datalen="..tostring(datalen))
        if len == datalen then
            if shownum == nil then
                shownum = len
            end
             print("ShowHandCards shownum="..tostring(shownum))
            for i = 1, shownum do
                print("ShowHandCards i="..tostring(i))
                self.HandCards[i].name = self.mHandCardsData[i]
                local image = GetComponent(self.HandCards[i], ComponentTypeName.Image)
                local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, self.mHandCardsData[i])
                image.sprite = card_sp
            end
        end
    end
end

function bull_player:OnPointsChange(points, xiazhuang)
    local ishow = true
    if points == 0 then
        ishow = false
    end
    
    --庄家不是下庄不要显示自己的
    if self.IsBanker and xiazhuang ~= true then
        local module = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
        module:start_lua_coroutine(function(  )
            coroutine.wait(0.4)
            local txt = module.view.txtMixScore
            txt.font = (points < 0 and self.delFont or self.addFont)
            txt.text = (points < 0 and "" or "+") .. tostring(points) .. "元"
            ModuleCache.ComponentUtil.SafeSetActive(txt.transform.parent.gameObject, ishow)
            local ani = ModuleCache.ComponentManager.GetComponent(txt.gameObject, "UnityEngine.Animator")
            ani:Play("TableWin_bull", 0, 0)
        end)
    else
        self.mix_scores.font = (points < 0 and self.delFont or self.addFont)
        self.mix_scores.text = (points < 0 and "" or "+") .. tostring(points) .. "元"
        ModuleCache.ComponentUtil.SafeSetActive(self.mix_scores.transform.parent.gameObject, ishow)
        local ani = ModuleCache.ComponentManager.GetComponent(self.mix_scores.gameObject, "UnityEngine.Animator")
        ani:Play("TableWin_bull", 0, 0)
    end

    ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/other/scores.bytes", "scores")
end

--[[
播放抢庄声音
]]
function bull_player:PlayQZSound( )
    ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/qiangzhuang.bytes', 'qiangzhuang')
            
end

--[[
    隐藏庄家按钮
]]
function bull_player:HideZhuang()
    UnityLogBlue("zhuang HideZhuang")
    self.ZhuangImg:SetActive(false)
    self.dzAni.gameObject:SetActive(false)
end

--[[
    设置这里是无人座位
]]
function bull_player:SetNullPlayer(  )
    -- self.isnullplayer = true
    -- self:SetNullSit(false)
end

--[[
    显示空位
]]
function bull_player:SetNullSit( isshow )
    if self.objNullSit == nil then
        return
    end

    if isshow then
        self.ZhuangImg:SetActive(false)
        self.dzAni.gameObject:SetActive(false)
        self.mixGrabBG.gameObject:SetActive(false)
    end

    if self.isnullplayer then
        self.objNullSit:SetActive(false)
        return
    end
    self.objNullSit:SetActive(isshow)
end

--显示射门
function bull_player:ShowShot()
    self.objShot:SetActive(false)
    self.objShot.transform.position = self.UserAvatar.transform.position   --初始化位置
    self.objShot:SetActive(true)

    local module = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
    local posEnd = module.view.txtPotBooms.transform.position
    ModuleCache.SoundManager.play_sound('bullfight', 'bullfight/sound/shotvoice.bytes', "ShotVoice")
    local seq = DOTween.Sequence()
    seq:Append(
        self.objShot.transform:DOMove(
                posEnd, 
                0.4
        ):SetEase(DG.Tweening.Ease.Linear)
    )
    
    module:start_lua_coroutine(function()
        coroutine.wait(0.4)
        self.objShot:SetActive(false)
    end)
end

return bull_player
