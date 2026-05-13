local stringutil = require("util.string_util")
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local ViewUtil = ModuleCache.ViewUtil
local Manager = require("manager.function_manager")
local douniu_playerconf = require("package.douniu.model.douniu_playerconf")
local cardAtlasPaht = "douniu/module/table/douniu_tablecards.atlas"
local DOTween = DG.Tweening.DOTween
local douniu_static_data = require("package.douniu.model.douniu_static_data")
local AnimationController = require("package.public.model.TheAnimationController")
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
local ComponentManager = ModuleCache.ComponentManager
local GetComponentInChildren = ModuleCache.ComponentManager.GetComponentInChildren
local json = require("cjson")


local function local_init(douniu_player, index, infoPannel)
    douniu_player.CachedComponents = {}
    douniu_player.ComponentCache = ModuleCache.ComponentManager.GetComponentWithPath(douniu_player.gameObject, "", "ComponentCache")
    if douniu_player.ComponentCache ~= nil then
        douniu_player.ComponentCache:SetCacheToLua(douniu_player.CachedComponents)
    end
    douniu_player.SocreRoot = douniu_player.CachedComponents["SocreRoot"]
    douniu_player.mixsocreobj=douniu_player.CachedComponents["mixsocreobj"]

    --local playerprefab_conf = douniu_playerconf.playerprefab[douniu_player.gameObject.name]
    douniu_player.UserAvatar = GetComponentWithPath(douniu_player.gameObject, "content/avatar", ComponentTypeName.Image)
    douniu_player.TxtNickname = GetComponentWithPath(douniu_player.gameObject, "content/Img_BG/nickname", ComponentTypeName.Text)
    douniu_player.TextPoints = GetComponentWithPath(douniu_player.gameObject, "content/Img_BG/socre", ComponentTypeName.Text)
    douniu_player.OfflineIcon = GetComponentWithPath(douniu_player.gameObject, "content/avatar/offline_icon", ComponentTypeName.Transform).gameObject
    douniu_player.ReadyIcon = GetComponentWithPath(douniu_player.gameObject, "content/avatar/ready_icon", ComponentTypeName.Transform).gameObject
    douniu_player.Looking_Icon = GetComponentWithPath(douniu_player.gameObject, "content/avatar/looking_icon", ComponentTypeName.Transform).gameObject
    douniu_player.SittedDown_Icon = GetComponentWithPath(douniu_player.gameObject, "content/avatar/sitteddown_icon", ComponentTypeName.Transform).gameObject
    douniu_player.HandCardParent = GetComponentWithPath(douniu_player.gameObject, "CardParent", ComponentTypeName.Transform).gameObject
    douniu_player.HandCardPerfab = GetComponentWithPath(douniu_player.gameObject, "CardParent/Card", ComponentTypeName.Transform).gameObject
    douniu_player.HandStartPosition = GetComponent(douniu_player.HandCardPerfab, ComponentTypeName.RectTransform).anchoredPosition
    
    --douniu_player.Speaking = GetComponentWithPath(douniu_player.gameObject, "content/Speaking", ComponentTypeName.Transform).gameObject
    douniu_player.Noice = GetComponentWithPath(douniu_player.gameObject, "content/Noice", ComponentTypeName.Transform).gameObject
    douniu_player.NoiceText = GetComponentWithPath(douniu_player.gameObject, "content/Noice/Text", ComponentTypeName.Text)
    douniu_player.Expression = GetComponentWithPath(douniu_player.gameObject, "content/Expression", ComponentTypeName.Transform).gameObject
    douniu_player.BiaoQing = GetComponentWithPath(douniu_player.gameObject, "content/biaoqing", ComponentTypeName.Transform).gameObject
    douniu_player.mix_scores = GetComponentWithPath(douniu_player.gameObject, "content/mix_socre/Text", ComponentTypeName.Text)

    douniu_player.addFont = AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/win/win.fontsettings", "win")
    douniu_player.delFont = AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/lose/lose.fontsettings", "lose")

    douniu_player.BiPaiStartPosition = Vector2.New(0, 0)
    douniu_player.BiPaiDistance = 55
    douniu_player.ClearCardIcon = GetComponentWithPath(douniu_player.gameObject, "content/avatar/clear_card_icon", ComponentTypeName.Transform).gameObject
    douniu_player.WinChipIcon = GetComponentWithPath(douniu_player.gameObject, "content/avatar/winchip_icon", ComponentTypeName.Transform).gameObject
    -- douniu_player.HandStartPosition = Vector2.New(0, 0)

    douniu_player.ZhuangImg = GetComponentWithPath(douniu_player.gameObject, "content/Img_Banker", ComponentTypeName.Transform).gameObject
    douniu_player.DingzhuangImg = GetComponentWithPath(douniu_player.gameObject, "content/dingzhuang", ComponentTypeName.Transform).gameObject
    douniu_player.avatarFrame = GetComponentWithPath(douniu_player.gameObject, "content/avatarFrame", ComponentTypeName.Image)
    douniu_player.coinsTxt = GetComponentWithPath(douniu_player.gameObject, "content/coinBg/Text", ComponentTypeName.Text)
    douniu_player.coinsImg = GetComponentWithPath(douniu_player.gameObject, "content/coinBg/coin", ComponentTypeName.Image)



    --GetComponentWithPath(douniu_player.gameObject, "content/coinBg/Text", ComponentTypeName.Text).font = douniu_player.Font_Rate2
    douniu_player.coinsBg = GetComponentWithPath(douniu_player.gameObject, "content/coinBg", ComponentTypeName.Transform).gameObject
    douniu_player.mixGrabBG = GetComponentWithPath(douniu_player.gameObject, "content/mixGrabBG", ComponentTypeName.Transform).gameObject
    douniu_player.coinsParent = GetComponentWithPath(douniu_player.gameObject, "content/avatar/winchip_icon", ComponentTypeName.Transform).gameObject
    douniu_player.mixGrabTimes = GetComponentWithPath(douniu_player.gameObject, "content/mixGrabBG/mixGrab", ComponentTypeName.Text)
    douniu_player.Img_Buqiang = GetComponentWithPath(douniu_player.gameObject, "content/buqiang", ComponentTypeName.Image)
    douniu_player.objNiuPoint = GetComponentWithPath(douniu_player.gameObject, "CardParent/DN_PaiXing", ComponentTypeName.Transform).gameObject
    douniu_player.imgPointNiu1 = GetComponentWithPath(douniu_player.gameObject, "CardParent/DN_PaiXing/donghua/paixing", ComponentTypeName.Image)
    douniu_player.imgPointNiu2 = GetComponentWithPath(douniu_player.gameObject, "CardParent/DN_PaiXing/donghua/paixing_1", ComponentTypeName.Image)
    douniu_player.Font_Niu16 = AssetBundleManager:GetFontFromAssetBundle("publictable/module/douniu/font/niu16/niu16.fontsettings", "niu16")
    douniu_player.Font_Niu79 = AssetBundleManager:GetFontFromAssetBundle("publictable/module/douniu/font/niu79/niu79.fontsettings", "niu79")
    douniu_player.Font_NiuSP = AssetBundleManager:GetFontFromAssetBundle("publictable/module/douniu/font/niusp/niusp.fontsettings", "niuSP")

    douniu_player.PlayerInfoCanvasGroup =
        GetComponentWithPath(douniu_player.gameObject.transform.parent.parent.gameObject, "btnbg/UserInfoPanel/Panel_" .. douniu_player.gameObject.name .. "Info", ComponentTypeName.CanvasGroup)
    douniu_player.PointOffsetPerChar = 0

    douniu_player.posFaPaiStart = GetComponentWithPath(douniu_player.gameObject.transform.parent.parent.parent.gameObject, "PosFaPaiStart", ComponentTypeName.Transform) --发牌动画起始位置
    douniu_player.bqSp = GetComponentWithPath(douniu_player.gameObject, "content/bqSp", ComponentTypeName.Image)
    ----表情
    douniu_player.AnimationController = AnimationController:new(douniu_player.bqSp)
    douniu_player.yyBg = GetComponentWithPath(douniu_player.gameObject, "content/yyBg_zx", ComponentTypeName.Transform).gameObject
    ----语音
    douniu_player.voiceani = GetComponentWithPath(douniu_player.gameObject, "Public_LiaoTian", ComponentTypeName.Transform).gameObject
    ----语音动画
    ModuleCache.ComponentUtil.SafeSetActive(douniu_player.mix_scores.transform.parent.gameObject, false)

    douniu_player.qzAni = GetComponentWithPath(douniu_player.gameObject, "content/qzAni",'UnityEngine.Animator')
    douniu_player.dzAni = GetComponentWithPath(douniu_player.gameObject, "content/dzAni", 'UnityEngine.Animator')

    douniu_player.HandDistance = 40
    if index == 1 then
        douniu_player.HandDistance = 60
    end
    douniu_player.index = index
    douniu_player.objNullSit = GetComponentWithPath(douniu_player.gameObject, "content/NullSit",ComponentTypeName.Transform).gameObject --空位
    douniu_player.objCoins = GetComponentWithPath(douniu_player.gameObject, "content/Img_BG",ComponentTypeName.Transform).gameObject --对位关闭对应的底板

    local piparent = GetComponentWithPath(infoPannel, index.."/pi",ComponentTypeName.Transform).gameObject
    douniu_player.pi = ModuleCache.GamePlayerInfo.loadPlayerInfoPre("playerInfo", piparent)
    douniu_player.playerInfoBg = GetComponentWithPath(infoPannel, index.."",ComponentTypeName.Transform).gameObject
    -- douniu_player.txt_multiTimes = 
    if index == 1 then
        douniu_player.kanpaiAni = 
            GetComponentWithPath(douniu_player.gameObject, "CardParent/donghua", 'UnityEngine.Animator')
        douniu_player.kanpaiAni_front = 
            GetComponentWithPath(douniu_player.gameObject, "CardParent/donghua/front", ComponentTypeName.Image)
        douniu_player.kanpaiAni_front1 = 
            GetComponentWithPath(douniu_player.gameObject, "CardParent/donghua/front_1", ComponentTypeName.Image)
        ModuleCache.ComponentUtil.SafeSetActive(douniu_player.kanpaiAni.gameObject, false)
        douniu_player.iskanpaiing = false --是不是正在看牌
        douniu_player.kanpaitimingId = nil
        douniu_player.iskanpaied = false --是否看过牌了
    end
    douniu_player.isnullplayer = false --是不是没有人的 座位
end

local function local_sprite_init(douniu_player)
    local card_back_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, "back")
    local card_back_obj = GetComponentWithPath(douniu_player.gameObject, "CardParent/Card", ComponentTypeName.Image)
    card_back_obj.sprite = card_back_sp
end

return function(go, douniu_gamecontroller, index, infopanel)
    local douniu_player = {}
    douniu_player.gameObject = go
    douniu_player.PositionCode = nil
    douniu_player.mPositionStatus = nil
    douniu_player.HandCards = {}
    douniu_player.HandCardSquence = {}
    douniu_player.m_pcode = 0
    douniu_player.repeatCount = 0
    douniu_player.douniu_gamecontroller = douniu_gamecontroller
    douniu_player.FadeFrame_TimeEvent = nil
    douniu_player.mShufflingHandCards = {}
    douniu_player.mStatus = 0 --0:默认状态，1:配牌中，2:比牌中
    douniu_player.mGameController = douniu_gamecontroller
    douniu_player.rootindex = index --根节点的index   1-douniu_static_data.MAX_PLAYERNUM
    --local playerprefab_conf = douniu_playerconf.playerprefab[douniu_player.gameObject.name]
    douniu_player.IsCardPrepare = false -- false是没有点击摊牌按钮  true是点击了
    douniu_player.watchstatus = false -- false不是观战  true是观战

    local_init(douniu_player, index, infopanel)

    local_sprite_init(douniu_player)

    function douniu_player:ShowPlayerInfo(...)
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

    function douniu_player:SetPositionCode(pc)
        self.PositionCode = pc
    end

    function douniu_player:InitUser(data)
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

    function douniu_player:RemoveUser()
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

    function douniu_player:OnDNPlayerPlayerStatus(status)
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

    function douniu_player:ShowGrabBankerMulti(multi)
        self.mixGrabTimes.transform.parent.gameObject:SetActive(multi > 0 and true or false)
        self.mixGrabTimes.text = (multi > 0) and ("x" .. tostring(multi)) or ""
        self.Img_Buqiang.gameObject:SetActive(multi == -1)
    end

    function douniu_player:FadeFrame(invokeid)
        self.repeatCount = self.repeatCount + 1
        self.avatarFrame.gameObject:SetActive(self.repeatCount % 2 == 0)
        if self.repeatCount > 4 then
            self.avatarFrame.gameObject:SetActive(false)
            if self.PositionCode == m_pcode then
                self:DingZhuang(true)
            else
                local menu = self.douniu_gamecontroller.MenuObject
                if menu.mRoomInfo.bankertype == menu.BankerType.ShowCardBanker then
                    self:ShowGrabBankerMulti(-2)
                end
            end
            DouNiuFuncEveSystem.FireNormalEventListener(
                {
                    name = "KillTimeEvent",
                    uniquetag = "FadeFrame_" .. tostring(m_pcode),
                    param = {"FadeFrame"}
                }
            )
            -- KillTimeEvent("FadeFrame")
            self.repeatCount = 0
        else
            DouNiuFuncEveSystem.FireNormalEventListener(
                {
                    name = "subscibe_time_event_on",
                    uniquetag = "FadeFrame_" .. tostring(m_pcode),
                    param = {
                        0.15,
                        function(t)
                            self:FadeFrame()
                        end
                    }
                }
            )
        end

        -- self.FadeFrame_TimeEvent = self.douniu_gamecontroller.module:subscibe_time_event_on(
        --      0.15,
        --      function(t)
        --           self.FadeFrame()
        --      end
        -- )
    end

    function douniu_player:SwitchZhuang(pcode)
        self.ZhuangImg:SetActive(false)
        self.DingzhuangImg:SetActive(false)
        self.avatarFrame.gameObject:SetActive(true)
        self.m_pcode = pcode

        DouNiuFuncEveSystem.FireNormalEventListener(
            {
                name = "KillTimeEvent",
                uniquetag = "FadeFrame_" .. tostring(m_pcode),
                param = {"FadeFrame"}
            }
        )

        DouNiuFuncEveSystem.FireNormalEventListener(
            {
                name = "subscibe_time_event_on",
                uniquetag = "FadeFrame_" .. tostring(m_pcode),
                param = {
                    0.1,
                    function(t)
                        self:FadeFrame()
                    end
                }
            }
        )
        -- self.FadeFrame_TimeEvent = self.douniu_gamecontroller.module:subscibe_time_event_on(
        --      0.1,
        --      function(t)
        --           self.FadeFrame()
        --      end
        -- )
    end


    function douniu_player:DingZhuang(showAnim)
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
        --self.ZhuangImg:SetActive(true)
        self.IsBanker = true
    end

    --播放押注动画
    function douniu_player:ShowChipInAnim(difen)
        self.coinsBg:SetActive(true)
        self.coinsTxt.text = tostring(difen)
        ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/other/difen.bytes", "difen")

        self.mGameController.MenuObject:CheckShowTangPai()
    end

    function douniu_player:GetDiFeng()
        local nowdifen = self.coinsTxt.text
        
        return nowdifen
    end

    function douniu_player:ClearCoins(show)
        self.coinsBg:SetActive(show)
        if not show then
            self.coinsTxt.text = ""
            self.mix_scores.text = ""
        end
    end

    function douniu_player:ClearCards()
        local len = #self.HandCards
        for i = 1, len do
            UnityEngine.Object.Destroy(self.HandCards[i])
        end
        self.HandCards = {}
    end

    function douniu_player:ClearMyUI(isclearcoin)
        self:ClearCards()
        if isclearcoin then
            self:ClearCoins(false)
        end
        self:KillAllSquence()
        self.ClearCardIcon:SetActive(false)
        self.objNiuPoint.gameObject:SetActive(false)
        self.ZhuangImg:SetActive(false)
        self.DingzhuangImg:SetActive(false)
        self.dzAni.gameObject:SetActive(false)
        self.IsBanker = false
        self:ShowGrabBankerMulti(-2)
    end

    function douniu_player:KillAllSquence( ... )
        local len = #self.HandCardSquence
        for i = 1, len do
            self.HandCardSquence[i]:Kill()
        end
        self.HandCardSquence = {}
    end

    function douniu_player:PlayerCardStatus(data, me)
        local menu = self.mGameController.MenuObject
        self:ClearMyUI(false)

        menu.go_CD:SetActive(false)
        menu:Clear()

        if data.difen > 0 and menu.BankerType.NoBanker ~= menu.mRoomInfo.bankertype then
            self:ShowChipInAnim(data.difen)
        end

        if data.niuResult == nil and data.handCards == nil and data.handCardsCount == 0 then
            return
        end

        if me then
            if data.niuResult == nil then
                self:AddHandCards(data.handCards, data.handCardsCount, menu.mRoomInfo.bankertype, false)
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

    function douniu_player:ShowNiu(data, anim)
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
                    menu.CenterChipsParent:SetActive(true)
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
            for i = 1, _cards_len do
                local go = ModuleCache.ComponentUtil.InstantiateLocal(self.HandCardPerfab, self.HandCardParent)
                go.name = _cards[i]

                local rect = GetComponent(go, ComponentTypeName.RectTransform)
                rect.anchoredPosition = Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1), self.HandStartPosition.y)
                local image = GetComponent(go, ComponentTypeName.Image)
                local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, _cards[i])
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
            -- self.HandStartPosition.y ), 0.1)

            rect.anchoredPosition=Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1) + (data.NiuPoint < 0 and 0 or (i < 4 and -15 or 10)), 
            self.HandStartPosition.y)

             local jiao=GetComponentWithPath(image.gameObject,"jiao", ComponentTypeName.Transform).gameObject
             jiao:SetActive(false)
             if self.douniu_gamecontroller.module.view.baibian~=nil and self.douniu_gamecontroller.module.view.baibian~=json.null then
                local baibianstr = string.sub(self.douniu_gamecontroller.module.view.baibian, 2, 3)
                if string.find(_cards[i],baibianstr,1) ~=nil then
                    jiao:SetActive(true)
                end
            end
        end
        if data.NiuPoint > 0 then
            for i=1,3 do
                self:AddCornor(self.HandCards[i].gameObject)
            end
        end

        if data.LastCard~="" and menu.BankerType.ShowCardBanker == menu.mRoomInfo.bankertype  then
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

    function douniu_player:ShowTipsNiu(data)
        self:DoNiuMix(data, true)
    end

    function douniu_player:ShowOtherNiu(data, anim)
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
                --DoTweenBridge.DOAnchorPos(rect, Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1), self.HandStartPosition.y), 0.1)
                rect.anchoredPosition=Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1), self.HandStartPosition.y)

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
           -- DoTweenBridge.DOAnchorPos(rect, Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1) + (data.NiuPoint < 0 and 0 or (i < 4 and -15 or 10)), 
           -- self.HandStartPosition.y), 0.1)

            rect.anchoredPosition=Vector2.New(self.HandStartPosition.x + self.HandDistance * (i - 1) + (data.NiuPoint < 0 and 0 or (i < 4 and -15 or 10)), 
            self.HandStartPosition.y)

            local jiao=GetComponentWithPath(image.gameObject,"jiao", ComponentTypeName.Transform).gameObject
            jiao:SetActive(false)
            if self.douniu_gamecontroller.module.view.baibian~=nil and self.douniu_gamecontroller.module.view.baibian~=json.null then
                local baibianstr = string.sub(self.douniu_gamecontroller.module.view.baibian, 2, 3)
                if string.find(_cards[i],baibianstr,1) ~=nil then
                    jiao:SetActive(true)
                end
            end
        end

        local menu = self.mGameController.MenuObject

        if data.LastCard~="" and menu.BankerType.ShowCardBanker == menu.mRoomInfo.bankertype then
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


        if data.NiuPoint > 0 then
            for i=1,3 do
                self:AddCornor(self.HandCards[i].gameObject)
            end
        end

        self:DoNiuMix(data, false, anim)
    end

    function douniu_player:DoNiuMix(data, up, anim)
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
            elseif data.SpecialNiuType == 8 then
                --小王牛
                name = "n8"
                _CowSoundType = 18
            elseif data.SpecialNiuType == 9 then
                --大王牛
                name = "n9"
                _CowSoundType = 19
            elseif data.SpecialNiuType == 10 then
                --五炸牛
                name = "n10"
                _CowSoundType = 20
            elseif data.SpecialNiuType == 11 then
                --对王牛
                name = "n11"
                _CowSoundType = 21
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

    function douniu_player:PlayCow(_type)
        local sex = (self.mPositionStatus.sex == 2) and "woman/cow_" or "man/cow_"
        local name = sex .. tostring(_type)
        -- --HelpFun.LogMain("PlayCow " .. name)
        ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/" .. name .. ".bytes", "cow_" .. tostring(_type))
    end

    function douniu_player:AddCornor(obj)
        local imgs =  ModuleCache.ComponentUtil.GetComponentsInChildren(obj, ComponentTypeName.Image)
        
        local len=imgs.Length
        for i=1,len do
            imgs[i-1].color = Color.New(163.0 / 255, 163.0 / 255, 163.0 / 255)
        end
    end

    function douniu_player:AddOtherHandCards(cardsCount, showAlone)
        if showAlone == nil then
            showAlone = false
        end
        if cardsCount > 0 then
            self:InitOtherHandCard(cardsCount, showAlone)

            DouNiuFuncEveSystem.FireCoroutineEventListener(
                function(...)
                    self:AddOtherHandCardsAnim()
                end
            )
        --self.mGameController.module:start_unity_coroutine(self:AddOtherHandCardsAnim)
        end
    end

    function douniu_player:AddOtherHandCardsAnim(...)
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

    function douniu_player:InitOtherHandCard(cardsCount, showAlone)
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

    function douniu_player:RefreshHandCardsData(cards)
        self.mHandCardsData = string.split(cards, ",")
    end 

    function douniu_player:AddHandCards(cards, cardsCount, bankerType, showAlone)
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
        local menu = self.mGameController.MenuObject
        if cardsCount > 0 then
            --如果是明牌抢庄 并且要加5张牌 只把前面4张亮出来
            if cardsCount == 5 and bankerType == menu.BankerType.ShowCardBanker then
                local cardtable = string.split(cards, ",")
                self:InitHandCard(4, cards, bankerType, showAlone)
                self:InitHandCard(1, cardtable[5], bankerType, true)
            else
                self:InitHandCard(cardsCount, cards, bankerType, showAlone)
                if cardsCount == 4 then
                    self:ShowHandCards()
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

    function douniu_player:InitHandCard(cardsCount, cards, bankerType, showAlone)
        print("InitHandCard cardsCount="..tostring(cardsCount)..",cards="..tostring(cards))
        if showAlone == nil then
            showAlone = false
        end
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

            --明牌强壮最后一张牌发出来直接亮
            if bankerType == menu.BankerType.ShowCardBanker and not stringutil.IsNullOrEmpty(cards) then
                local nowcard = "back"
                local cardtable = string.split(cards, ",")
                nowcard = cardtable[i]
                if showAlone then
                    nowcard = "back"
                end
                print("nowcard="..tostring(nowcard)..",cards="..tostring(cards)..",showAlone="..tostring(showAlone))
                local image = GetComponent(go, ComponentTypeName.Image)
                local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, nowcard)
                image.sprite = card_sp
                local jiao=GetComponentWithPath(image.gameObject,"jiao", ComponentTypeName.Transform).gameObject
                jiao:SetActive(false)
                if self.douniu_gamecontroller.module.view.baibian~=nil and self.douniu_gamecontroller.module.view.baibian~=json.null then
                    local baibianstr = string.sub(self.douniu_gamecontroller.module.view.baibian, 2, 3)
                    if string.find(nowcard,baibianstr,1) ~=nil then
                        jiao:SetActive(true)
                    end
                end
            end

            if self.douniu_gamecontroller.module.myroomInfo.leagueinfo.sgi == 100006 then
                local nowcard = "back"
                local cardtable = string.split(cards, ",")
                nowcard = cardtable[i]
                local image = GetComponent(go, ComponentTypeName.Image)
                local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, nowcard)
                image.sprite = card_sp
                
                local jiao=GetComponentWithPath(image.gameObject,"jiao", ComponentTypeName.Transform).gameObject
                jiao:SetActive(false)
                if self.douniu_gamecontroller.module.view.baibian~=nil and self.douniu_gamecontroller.module.view.baibian~=json.null then
                    local baibianstr = string.sub(self.douniu_gamecontroller.module.view.baibian, 2, 3)
                    if string.find(nowcard,baibianstr,1) ~=nil then
                        jiao:SetActive(true)
                    end
                end
            end
            
        end

        -- menu:OnOptParent(true)
    end

    function douniu_player:CheckHasAllCard( ... )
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

    function douniu_player:GetLastCard( ... )
        return self.mHandCardsData[5]
    end

    function douniu_player:BtnKanCard( ... )
        --检查自己的牌有没有 没有就当作没操作
        local hasallcard = self:CheckHasAllCard()
        if not hasallcard then
            --还没有5张牌
            return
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
    function douniu_player:ShowAllCard()
        print('ShowAllCard')
        print(debug.traceback)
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

    function douniu_player:ShowLastCard()
        print('ShowLastCard')
        print(debug.traceback)
        if #self.mHandCardsData == 5 then
            local cards = self.mHandCardsData[5]
            local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, cards)
            local douniu_table_module =  ModuleCache.ModuleManager.get_module("douniu", "douniu_table")

            --播放动画  上一个动画没播放完 或者动画不存在 直接显示结果
            if self.iskanpaiing or self.kanpaiAni ~= nil or douniu_table_module == nil then
                --修改动画位置和图片
                local pos = Vector2.New(self.HandCards[5].transform.localPosition.x,self.HandCards[5].transform.localPosition.y)
                self.kanpaiAni.gameObject.transform.localPosition = pos
                self.kanpaiAni_front.sprite = card_sp
                self.kanpaiAni_front1.sprite = card_sp
                ModuleCache.ComponentUtil.SafeSetActive(douniu_player.kanpaiAni.gameObject, true)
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
                    ModuleCache.ComponentUtil.SafeSetActive(douniu_player.kanpaiAni.gameObject, false)
                    self.kanpaitimingId = nil
                end).id
            else
                print("ShowLastCard self.iskanpaiing="..tostring(self.iskanpaiing))
                local image = GetComponent(self.HandCards[5], ComponentTypeName.Image)
                image.sprite = card_sp
            end
            
        end
    end

    function douniu_player:ShowHandCards(...)
        print('ShowHandCards')
        print(debug.traceback)
        if self.mHandCardsData ~= nil then
            local len = #self.HandCards
            local datalen = #self.mHandCardsData
            if len == datalen then
                for i = 1, len do
                    self.HandCards[i].name = self.mHandCardsData[i]
                    local image = GetComponent(self.HandCards[i], ComponentTypeName.Image)
                    local card_sp = ViewUtil.GetSpriteFromeAssetBundle(cardAtlasPaht, self.mHandCardsData[i])
                    image.sprite = card_sp
                end
            end
        end
    end

    function douniu_player:OnPointsChange(points, anim)
        self.mix_scores.font = (points < 0 and self.delFont or self.addFont)
        self.mix_scores.text = (points < 0 and "" or "+") .. tostring(points) .. "元"
        local ishow = true
        if points == 0 then
            ishow = false
        end
        ModuleCache.ComponentUtil.SafeSetActive(self.mix_scores.transform.parent.gameObject, ishow)
        local ani = ModuleCache.ComponentManager.GetComponent(self.mix_scores.gameObject, "UnityEngine.Animator")
        ani:Play("TableWin", 0, 0)

        ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/other/scores.bytes", "scores")
    end

    --[[
    显示抢庄
    ]]
    function douniu_player:ShowQZ( starttime, endtime )
        --显示
        coroutine.start(function ()
            coroutine.wait(starttime)
            self:ShowQZAni()
        end)
        --关闭
        coroutine.start(function ()
            coroutine.wait(endtime)
            self:CloseQZAni()
        end)
    end

    --[[
    关闭抢庄动画
    ]]
    function douniu_player:ShowQZAni( timesep )
        --循环播放 声音
        self:PlayQZSound()
        self.qzAni.gameObject:SetActive(true)
    end

    --[[
    播放抢庄声音
    ]]
    function douniu_player:PlayQZSound( )
        ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/qiangzhuang.bytes', 'qiangzhuang')
                
    end

    --[[
    关闭抢庄动画
    ]]
    function douniu_player:CloseQZAni(  )
       self.qzAni.gameObject:SetActive(false)
    end

    --[[
        隐藏庄家按钮
    ]]
    function douniu_player:HideZhuang()
        self.ZhuangImg:SetActive(false)
        self.dzAni.gameObject:SetActive(false)
    end

    --[[
        设置这里是无人座位
    ]]
    function douniu_player:SetNullPlayer(  )
        -- self.isnullplayer = true
        -- self:SetNullSit(false)
    end

    --[[
        显示空位
    ]]
    function douniu_player:SetNullSit( isshow )
        if self.objNullSit == nil then
            return
        end

        if self.isnullplayer then
            self.objNullSit:SetActive(false)
            return
        end
        self.objNullSit:SetActive(isshow)
    end

    return douniu_player
end
