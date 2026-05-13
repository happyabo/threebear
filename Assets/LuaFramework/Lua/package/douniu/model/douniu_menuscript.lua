local stringutil = require('util.string_util')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local ViewUtil = ModuleCache.ViewUtil
local dn_chipAtlas = "douniu/module/table/douniu_tablechip.atlas"
local dn_coinsAtlas = "douniu/module/table/douniu_tablecoins.atlas"
local CardMessageManager = require("manager.cardmessage_manager")
local DOTween = DG.Tweening.DOTween
local ComponentManager = ModuleCache.ComponentManager
local GetComponent = ModuleCache.ComponentManager.GetComponent
local douniu_static_data = require('package.douniu.model.douniu_static_data')
local chuocardAtlasPaht = "publictable/module/poker2/publictable_poker2chuocards.atlas"
local cuocard = require("package.public.model.poker.cuocard")
local json = require("cjson")
local function local_init(douniu_menuscript)
    douniu_menuscript.BgParent =
        GetComponentWithPath(douniu_menuscript.gameObject, "btnbg", ComponentTypeName.Transform).gameObject
    douniu_menuscript.RoomInfoPanel = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/RoomInfo",
                                          ComponentTypeName.Transform).gameObject
    douniu_menuscript.roomInfo = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/RoomInfo/roominfo",
                                     ComponentTypeName.Text)
    douniu_menuscript.wanfa = GetComponentWithPath(douniu_menuscript.gameObject,
                                  "btnbg/roomInfoDialog/bg/wanfabg/wanfa", ComponentTypeName.Text)
    douniu_menuscript.difen = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/roomInfoDialog/bg/difen/difen",
                                  ComponentTypeName.Text)
    douniu_menuscript.fpgz = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/roomInfoDialog/bg/fpgz/fpgz",
                                 ComponentTypeName.Text)
    douniu_menuscript.fjgz = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/roomInfoDialog/bg/fjgz/fjgz",
                                 ComponentTypeName.Text)
    douniu_menuscript.tswf = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/roomInfoDialog/bg/tswf/tswf",
                                 ComponentTypeName.Text)
    douniu_menuscript.ToggleNotice = GetComponentWithPath(douniu_menuscript.gameObject,
                                         "btnbg/btn_msg/InteractionWidget/InteractionPanel/BtnChoose/ToggleNoice",
                                         ComponentTypeName.Toggle)
    douniu_menuscript.ToggleExpression = GetComponentWithPath(douniu_menuscript.gameObject,
                                             "btnbg/btn_msg/InteractionWidget/InteractionPanel/BtnChoose/ToggleExpression",
                                             ComponentTypeName.Toggle)

    douniu_menuscript.MaleNoiceScroll = GetComponentWithPath(douniu_menuscript.gameObject,
                                            "btnbg/btn_msg/InteractionWidget/InteractionPanel/MaleNoiceScroll",
                                            ComponentTypeName.Transform).gameObject
    douniu_menuscript.FemaleNoiceScroll = GetComponentWithPath(douniu_menuscript.gameObject,
                                              "btnbg/btn_msg/InteractionWidget/InteractionPanel/FemaleNoiceScroll",
                                              ComponentTypeName.Transform).gameObject
    douniu_menuscript.ExpressionScroll = GetComponentWithPath(douniu_menuscript.gameObject,
                                             "btnbg/btn_msg/InteractionWidget/InteractionPanel/ExpressionScroll",
                                             ComponentTypeName.Transform).gameObject
    douniu_menuscript.InteractionPanel = GetComponentWithPath(douniu_menuscript.gameObject,
                                             "btnbg/btn_msg/InteractionWidget", ComponentTypeName.Transform).gameObject
    douniu_menuscript.BtnReady = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/btn_ready",
                                     ComponentTypeName.Transform).gameObject
    douniu_menuscript.BtnStart = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/btn_start",
                                     ComponentTypeName.Transform).gameObject
    douniu_menuscript.BtnShare = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/btn_share",
                                     ComponentTypeName.Transform).gameObject
    douniu_menuscript.BtnCopyRoom = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/btn_copy",
                                        ComponentTypeName.Transform).gameObject
    douniu_menuscript.mSettingPanel = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/SettingPanel",
                                          ComponentTypeName.Transform).gameObject

    douniu_menuscript.HideCardOptParent = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/HideCardParent",
                                              ComponentTypeName.Transform).gameObject
    douniu_menuscript.ShowCardOptParent = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/ShowCardParent",
                                              ComponentTypeName.Transform).gameObject
    douniu_menuscript.BeiShuParent = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/MultiParent",
                                         ComponentTypeName.Transform).gameObject

    douniu_menuscript.Font_Rate = AssetBundleManager:GetFontFromAssetBundle(
                                      "publictable/module/douniu/font/rate/rate.fontsettings", "rate")

    douniu_menuscript.btn_DifenMultis = {}
    for i = 1, 6 do
        douniu_menuscript.btn_DifenMultis[i] = GetComponentWithPath(douniu_menuscript.gameObject,
                                                   "btnbg/MultiParent/layout/btn_beishu" .. tostring(i),
                                                   ComponentTypeName.Transform).gameObject
        GetComponentWithPath(douniu_menuscript.gameObject,
            "btnbg/MultiParent/layout/btn_beishu" .. tostring(i) .. "/Text", ComponentTypeName.Text).font =
            douniu_menuscript.Font_Rate
    end

    douniu_menuscript.go_CD =
        GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/CD", ComponentTypeName.Transform).gameObject
    douniu_menuscript.GrabBankerParent = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/bankergrabParent",
                                             ComponentTypeName.Transform).gameObject
    douniu_menuscript.btn_GrabBankerMultis = {}
    for i = 1, 4 do
        douniu_menuscript.btn_GrabBankerMultis[i] = GetComponentWithPath(douniu_menuscript.gameObject,
                                                        "btnbg/bankergrabParent/layout/btn_xuanxiang" .. tostring(i),
                                                        ComponentTypeName.Transform).gameObject
    end

    douniu_menuscript.btn_GrabBanker = GetComponentWithPath(douniu_menuscript.gameObject,
                                           "btnbg/bankergrabParent/layout/btn_qiangzhuang", ComponentTypeName.Transform).gameObject
    douniu_menuscript.btn_DropGrabBanker = GetComponentWithPath(douniu_menuscript.gameObject,
                                               "btnbg/bankergrabParent/layout/btn_buqiang", ComponentTypeName.Transform).gameObject
    douniu_menuscript.btn_CancelBanker = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/btn_cancelBanker",
                                             ComponentTypeName.Transform).gameObject
    douniu_menuscript.btn_ShufflingCard = GetComponentWithPath(douniu_menuscript.gameObject,
                                              "btnbg/HideCardParent/btn_cuo_card", ComponentTypeName.Transform).gameObject
    douniu_menuscript.btn_FanCard = GetComponentWithPath(douniu_menuscript.gameObject,
                                        "btnbg/HideCardParent/btn_fan_card", ComponentTypeName.Transform).gameObject
    douniu_menuscript.btn_TipCard = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/ShowCardParent/btn_tips",
                                        ComponentTypeName.Transform).gameObject
    douniu_menuscript.btn_showCard = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/ShowCardParent/btn_show",
                                         ComponentTypeName.Transform).gameObject
    douniu_menuscript.CoinsParent = GetComponentWithPath(douniu_menuscript.gameObject, "coinsParent",
                                        ComponentTypeName.Transform)
    douniu_menuscript.isFlip = true
    douniu_menuscript.chipSlider = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/ChipsList/Slider",
                                       ComponentTypeName.Slider)
    douniu_menuscript.chipSliderParent = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/ChipsList",
                                             ComponentTypeName.Transform).gameObject
    douniu_menuscript.StartPos = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/ChipsList/startPos",
                                     ComponentTypeName.RectTransform)
    douniu_menuscript.EndPos = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/ChipsList/endPos",
                                   ComponentTypeName.RectTransform)
    douniu_menuscript.txt_SliderValue = GetComponentWithPath(douniu_menuscript.gameObject,
                                            "btnbg/ChipsList/Slider/tvValue", ComponentTypeName.Text)
    douniu_menuscript.btn_SitDown = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/btn_sitDown",
                                        ComponentTypeName.Transform).gameObject
    douniu_menuscript.CenterChipsParent = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/chipCenter",
                                              ComponentTypeName.Transform).gameObject
    douniu_menuscript.ChipPerfab = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/chipitem",
                                       ComponentTypeName.Transform).gameObject
    douniu_menuscript.chipSprites = {}
    for i = 1, 10 do
        douniu_menuscript.chipSprites[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(dn_chipAtlas,
                                               "chip_" .. tostring(i))
    end
    douniu_menuscript.GoFlipCardMask = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/NewFlipCardMask",
                                           ComponentTypeName.Transform).gameObject
    douniu_menuscript.coinPrefab = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/CoinsEffect/Coin",
                                       ComponentTypeName.Transform).gameObject
    douniu_menuscript.coinsEffects = {}
    for i = 1, douniu_static_data.MAX_PLAYERNUM do
        douniu_menuscript.coinsEffects[i] = GetComponentWithPath(douniu_menuscript.gameObject,
                                                "btnbg/CoinsEffect/" .. i, ComponentTypeName.Transform).gameObject
    end
    douniu_menuscript.coinSprites = {}
    for i = 1, 6 do
        douniu_menuscript.coinSprites[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(dn_coinsAtlas,
                                               "coin_0" .. tostring(i))
    end
    douniu_menuscript.infoText = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/roomInfoPannel/bg/info",
                                     ComponentTypeName.Text)
    douniu_menuscript.roomIDText = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/roomInfoBg/roomID",
                                       ComponentTypeName.Text)
    douniu_menuscript.roundText = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/roomInfoBg/roundNum",
                                      ComponentTypeName.Text)
    douniu_menuscript.dfText = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/dfBg/df",
                                   ComponentTypeName.Text)
    douniu_menuscript.LookBtnRoot = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/LookBtnRoot",
                                        ComponentTypeName.Transform).gameObject
    douniu_menuscript.LookBtnRoot = GetComponentWithPath(douniu_menuscript.gameObject, "btnbg/LookBtnRoot",
                                        ComponentTypeName.Transform).gameObject
    douniu_menuscript.startAni = GetComponentWithPath(douniu_menuscript.gameObject,
                                     "btnbg/DNGameState/startContent/startAni", 'UnityEngine.Animator')
    douniu_menuscript.startAniUI = {}
    for i = 1, douniu_static_data.MAX_PLAYERNUM do
        douniu_menuscript.startAniUI[i] = GetComponentWithPath(douniu_menuscript.gameObject,
                                              "btnbg/DNGameState/startContent/" .. i, ComponentTypeName.Transform)
    end
    douniu_menuscript.btn_KanCard = GetComponentWithPath(douniu_menuscript.gameObject,
                                        "btnbg/HideCardParent/btn_kan_card", ComponentTypeName.Transform).gameObject
end

return function(_obj, _IsReviewMode)
    if _IsReviewMode == nil then
        _IsReviewMode = false
    end

    local douniu_menuscript = {}
    douniu_menuscript.gameObject = _obj -- 这个obj是DN_TABLE的gameobject
    
    douniu_menuscript.IsReviewMode = _IsReviewMode
    douniu_menuscript.mRoomInfo = nil
    douniu_menuscript.isForbbidenShuffCard = false
    douniu_menuscript.mDifengList = {}
    douniu_menuscript.mTotalChips = {}
    douniu_menuscript.BankerType = {
        NNBanker = 1,
        ConstBanker = 2,
        FreeBanker = 3,
        ShowCardBanker = 4,
        NoBanker = 5
    }
    douniu_menuscript.flycoin_randomnum = 30
    local_init(douniu_menuscript)

    function douniu_menuscript:init(_douniu_gamecontroller)
        self.mGameController = _douniu_gamecontroller
        local module = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")
        self.module = module
    end

    function douniu_menuscript:ForbiddenShufflingCardBtn(...)
        self.isForbbidenShuffCard = true
    end
    function douniu_menuscript:GetDouNiuDes(subgameid, op)

        local DN_module = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")

        local str = ""
        str = str .. "玩法: " .. DN_module.modelData.GetChildGameName(subgameid) .. "       "
        str = str .. "局数: " .. op.maxinning .. "局   \n"
        str = str .. "牌副数量: "
        local Paifushuliang = string.sub(op.playingmethod, 4, 4)
        if Paifushuliang == "1" then
            str = str .. "1副牌　"
        elseif Paifushuliang == "2" then
            str = str .. "2副牌　"
        end

        if subgameid == 100004 then
            str = str .. "最大抢庄:　"
            local Qiangzhuangbeishu = string.sub(op.playingmethod, 3, 3)
            if Qiangzhuangbeishu == "1" then
                str = str .. "1倍\n"
            elseif Qiangzhuangbeishu == "2" then
                str = str .. "2倍\n"
            elseif Qiangzhuangbeishu == "3" then
                str = str .. "3倍\n"
            elseif Qiangzhuangbeishu == "4" then
                str = str .. "4倍\n"
            end

            str = str .. "癞子设定: "
            local Laizi = string.sub(op.playingmethod, 5, 5)
            if Laizi == "1" then
                str = str .. "无王 "
            elseif Laizi == "2" then
                str = str .. "有王 "
            end
            Laizi = string.sub(op.playingmethod, 6, 6)
            if Laizi == "1" then
                str = str .. "无癞子 "
            elseif Laizi == "2" then
                str = str .. "有癞子 "
            end

        end

        if subgameid == 100006 then

            str = str .. "最低下注: " .. op.betchip .. "  "
            str = str .. "下注封顶: " .. op.potchip .. "\n"

            str = str .. "癞子设定: "
            local Laizi = string.sub(op.playingmethod, 5, 5)
            if Laizi == "1" then
                str = str .. "无王 "
            elseif Laizi == "2" then
                str = str .. "有王 "
            end
            Laizi = string.sub(op.playingmethod, 6, 6)
            if Laizi == "1" then
                str = str .. "无癞子 "
            elseif Laizi == "2" then
                str = str .. "有癞子 "
            end

            str = str .. "发牌设定: "
            local Anpai = string.sub(op.playingmethod, 7, 7)
            if Anpai == "1" then
                str = str .. "暗一张 "
            elseif Anpai == "2" then
                str = str .. "全暗 "
            end

        end

        str = str .. "翻倍规则: "
        local Fanbeiguize = string.sub(op.playingmethod, 2, 2)
        if Fanbeiguize == "1" then
            str = str .. "牛七牛八x2/牛九x3/牛牛x4\n"
        elseif Fanbeiguize == "2" then
            str = str .. "牛八,牛九x2/牛牛x3\n"
        elseif Fanbeiguize == "3" then
            str = str .. "点子牛（是牛几就翻几倍）\n"
        elseif Fanbeiguize == "4" then
            str = str .. "无翻倍\n"
        end

        if Fanbeiguize ~= "4" then
            str = str .. "特殊牌型: "
            for i = 2, 12 do
                local paixing = string.sub(op.ext, i, i)
                if paixing == "1" then
                    if Fanbeiguize == "3" then
                        str = str .. DouNiu_Define.NiuFanbeiDes[2][i-1] .. "  "
                    else
                        str = str .. DouNiu_Define.NiuFanbeiDes[1][i-1] .. "  "
                    end
                end
            end
        end

        str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "

        return str
    end

    function douniu_menuscript:setRoomInfo(data)
        ----HelpFun.LogMain('--------------setRoomInfo'..stringutil.table2string (data))
        self.mRoomInfo = data
        if self.mRoomInfo ~= nil then
            self.roomIDText.text = '房号:' .. data.roomnum
            self.roundText.text = '局数:' .. data.roundnum .. '/' .. data.roundlimit
            local leaguetableop = json.decode(data.leagueinfo.leaguetableop)
            self.dfText.text = 'x' .. leaguetableop.basechip
            local playingmethod = leaguetableop.playingmethod
            local ext = leaguetableop.ext
            local sgi = data.leagueinfo.sgi
            self.infoText.text = self:GetDouNiuDes(sgi, leaguetableop)
            if data.canShuff == 0 then
                self:ForbiddenShufflingCardBtn()
            end
            if data.roomtype == 1 then
                -- self.RoomInfoPanel:SetActive(false)
            else
                local isempty = (data.roomdesc == nil or data.roomdesc == "")
                -- self.RoomInfoPanel:SetActive(not isempty)
            end

            -- 设置玩家数量
            local maxplayercount = data.maxplayercount
            for i = maxplayercount + 1, douniu_static_data.MAX_PLAYERNUM do
                local player = self.mGameController.Players[i]
                if player ~= nil then
                    player:SetNullPlayer()
                end
            end
        end
    end

    function douniu_menuscript:Start()
        self.ToggleNotice.onValueChanged:AddListener(function(isOn)
            self:InteractionPanelValueChange(isOn, self.ToggleNotice.gameObject)
        end)

        self.ToggleExpression.onValueChanged:AddListener(function(isOn)
            self:InteractionPanelValueChange(isOn, self.ToggleExpression.gameObject)
        end)

        self.lastRealTime = Time.realtimeSinceStartup

        if self.IsReviewMode then
            -- local str = "{\"pcode\":0,\"id\":0,\"guid\":null,\"sm\":0,\"nci\":false}"
            -- local positionCode = JsonReader.Deserialize(str, typeof(PositionCode)) as PositionCode;
            -- ClientSocket.Enqueue(positionCode);

            -- string[] strMessages = IsRevewModeStr.Split(new string[] { "|@_@|" }, StringSplitOptions.RemoveEmptyEntries);
            -- CardPositionStatusList positionStatusList = JsonReader.Deserialize(strMessages[0], typeof(CardPositionStatusList)) as CardPositionStatusList;
            -- ClientSocket.Enqueue(positionStatusList);

            -- DouNiuCardsStatusList cardsStatusList = JsonReader.Deserialize(strMessages[1], typeof(DouNiuCardsStatusList)) as DouNiuCardsStatusList;
            -- ClientSocket.Enqueue(cardsStatusList);

            -- if (strMessages.Length > 2)
            -- {
            --      int zhuang_pcode = int.Parse(strMessages[2]);
            --      str = "{\"pcode\":" + zhuang_pcode + ",\"pl\":[0,2],\"as\":0,\"id\":10,\"guid\":null,\"sm\":0,\"nci\":false}";
            --      BankerPlayer bankerPlayer = JsonReader.Deserialize(str, typeof(BankerPlayer)) as BankerPlayer;
            --      ClientSocket.Enqueue(bankerPlayer);
            -- }
        end

        self:GetTimeCD("")
    end

    function douniu_menuscript:GetTimeCD(cdString)
        if self.cdtxt == nil then
            self.cdtxt = ModuleCache.ComponentManager.GetComponentInChildren(self.go_CD, ComponentTypeName.Text)
        end
        local num = tonumber(cdString)
        if num then
            cdString = "开始倒计时:" .. cdString
        end
        self.cdtxt.text = cdString
        local isempty = (cdString == nil or cdString == "")
        self.go_CD:SetActive(not isempty)
    end

    function douniu_menuscript:OpenSettingPanel(isShow)
        self.mSettingPanel:ShowSettingPanel(isShow)
        --    self.mSettingPanel:SetActive(isShow)

    end

    function douniu_menuscript:InteractionPanelValueChange(ison, go)
        if go.name == "ToggleNoice" then
            local isman = (self.mGameController.Players[1].mPositionStatus.sex == 2 and false or true)
            self.MaleNoiceScroll:SetActive((isman) and ison)
            self.FemaleNoiceScroll:SetActive((not isfeman) and ison)
        elseif go.name == "ToggleExpression" then
            self.ExpressionScroll:SetActive(ison)
        end
    end

    function douniu_menuscript:OpenHelpPanel(...)
        local data = {
            link = Const.WanfaUrl + "qiangzhuangniuniu.html",
            showType = 1,
            hide = true
        }
        if ModuleCache.GameManager.isEditor then
            data.hide = false
        end
        ModuleCache.ModuleManager.destroy_module("public", "webview")
        ApplicationEvent.subscibe_app_focus_event(PayManager.onAppFocusCallback)
        ModuleCache.ModuleManager.show_module("public", "webview", data)
    end

    function douniu_menuscript:ExitGame(...)
        if self.IsReviewMode then
            ModuleCache.ModuleManager.show_public_module("alertdialog"):show_common_mini(
                string.format("是否确定退出回放？"), function()
                    ModuleCache.ModuleManager.destroy_package("douniu")
                    -- ModuleCache.ModuleManager.show_module_only("public", "hall")
                    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
                end, nil)
        else

            if self.mRoomInfo ~= nil and self.mRoomInfo.roundnum > 0 and self.mRoomInfo.roomtype == 1 then
                if not self.LookBtnRoot.activeSelf then
                    -- ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('牌局进行中,不能退出~')
                    -- 解散房间
                    self:RequestDissRoom()
                    return
                end
            end
            local BeforeExit = {}
            BeforeExit.exittype = 0
            CardMessageManager.BeforeExit_Request(BeforeExit)
        end
    end

    function douniu_menuscript:RequestDissRoom()
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(
            "是否确定申请解散房间？", function()
                local CardExitApply = {}
                CardExitApply.status = false
                CardMessageManager.CardExitApply_Request(CardExitApply)
            end, nil)
    end

    function douniu_menuscript:OnClickReadyEvent(...)
        local ready = {}
        ready.status = true
        CardMessageManager.CardReady_Request(ready)

        self.BtnReady:SetActive(false)
    end

    function douniu_menuscript:ClickSitDown(...)
        local sd = {}
        sd.status = 1
        CardMessageManager.CardSitDown_Request(sd)
    end

    function douniu_menuscript:OnClickStart(...)
        local ready = {}
        ready.status = true
        ready.start = true
        CardMessageManager.CardReady_Request(ready)
        self.BtnShare:SetActive(false)
    end

    function douniu_menuscript:OnClickCancelBanker(...)
        ModuleCache.ModuleManager.show_public_module("alertdialog"):show_common_mini(
            string.format("下庄之后，将以当前战绩进行结算并解散房间，是否确定下庄？"),
            function()
                local xz = {}
                xz.status = 1
                CardMessageManager.CardXiaZhuang_Request(xz)
            end, nil)
    end

    function douniu_menuscript:PlayerClickCuoCardEvent(...)
        -- body
    end

    function douniu_menuscript:PlayerClickShowCardEvent(...)
        self.mGameController:CardShowNiu_Request()
    end

    function douniu_menuscript:PlayerClickTipsEvent(...)
        self.mGameController:CardValidNiu_Request()
    end

    function douniu_menuscript:HideGrabBtn(...)
        self.btn_GrabBanker:SetActive(false)
        self.btn_DropGrabBanker:SetActive(false)
        for i = 1, #self.btn_GrabBankerMultis do
            self.btn_GrabBankerMultis[i]:SetActive(false)
        end
    end

    function douniu_menuscript:OnClickGrabBtn(_cmd)
        local str = string.gsub(_cmd, "btn_xuanxiang", "")
        local xuanxiang = tonumber(str)
        self.mGameController:CardQiangZhuang_Request(xuanxiang)
        self:HideGrabBtn()
    end

    function douniu_menuscript:MiltiBtns(_cmd)
        -- --HelpFun.LogMain("douniu_menuscript MiltiBtns SetActive false _cmd=".._cmd)
        local beishustr = string.gsub(_cmd, "btn_beishu", "")
        local beishu = tonumber(beishustr)
        if beishu > 4 then
            -- beishu = 4
        end

        self.mGameController:CardMilti_Request(beishu)
        self.BeiShuParent:SetActive(false)
        local len = #self.btn_DifenMultis
        for i = 1, len do
            self.btn_DifenMultis[i]:SetActive(false)
        end

        -- --HelpFun.LogMain("douniu_menuscript:MiltiBtn OnOptParent=".._cmd)
        -- self:OnOptParent(false)
    end

    function douniu_menuscript:ShowInteraction(show)
        if self.mGameController.Players[1].PositionCode == nil then
            return
        end

        if show then
            self.MaleNoiceScroll.SetActive(self.mGameController.Players[1].mPositionStatus.sex == 2 and false or true)
            self.FemaleNoiceScroll.SetActive(self.mGameController.Players[1].mPositionStatus.sex == 2 and true or false)
            self.ExpressionScroll.SetActive(false)

            self.ToggleNotice.isOn = true
            self.ToggleExpression.isOn = false
        end

        self.InteractionPanel:SetActive(show)
    end

    function douniu_menuscript:NoiceButtonClickEvent(_cmd)
        local index = string.gsub(_cmd, "NoiceScroll", "")
        self.InteractionPanel:SetActive(false)

        local noice = {}
        noice.noiceid = index
        -- noice.pcode = self.mGameController.Players[1].PositionCode
        noice.pcode = self.mGameController:getMyPosition()
        CardMessageManager.CardNoice_Request(noice)
    end

    function douniu_menuscript:ExpressionButtonClickEvent(_cmd)
        local index = string.gsub(_cmd, "expression_", "")
        self.InteractionPanel:SetActive(false)
        local expression = {}
        expression.expressionID = index
        -- expression.pcode = self.mGameController.Players[1].PositionCode
        expression.pcode = self.mGameController:getMyPosition()
        CardMessageManager.CardExpressNoice_Request(expression)
    end

    function douniu_menuscript:OnChipSliderValueChanged(...)
        self.txt_SliderValue.text = tostring(self.chipSlider.value)
    end

    function douniu_menuscript:OnSubmitChipSliderAdd(...)
        local fenshu = math.modf(tonumber(self.chipSlider.value))
        self.mGameController:CardDiFen_Request(fenshu)
        local rect = ModuleCache.ComponentManager.GetComponent(self.chipSlider, ComponentTypeName.RectTransform)
        DoTweenBridge.DOAnchorPos(rect, self.EndPos.anchoredPosition, 0.5)
        -- rect:DOAnchorPos(self.EndPos.anchoredPosition, 0.5)
        self.chipSliderParent:SetActive(false)
    end

    function douniu_menuscript:ShowMultiBtns(isShow)
        -- HelpFun.LogMain("douniu_menuscript MiltiBtns SetActive "..tostring(isShow))
        self.BeiShuParent:SetActive(isShow)
        local len = #self.btn_DifenMultis
        for i = 1, len do
            self.btn_DifenMultis[i]:SetActive(false)
        end
    end

    function douniu_menuscript:Countdown_Cast(data)
        if stringutil.IsNullOrEmpty(data.CdDesc) and data.cdtype == 4 then
            self:ShowMultiBtns(false)
            self.chipSliderParent:SetActive(false)
        end
        self:GetTimeCD(data.CdDesc)
    end

    function douniu_menuscript:SetMultuBtns(difengList)
        local len = #difengList
        if len <= 0 then
            return
        end

        self.mDifengList = {}
        for i = 1, len do
            self.mDifengList[i] = difengList[i]
        end

        -- HelpFun.LogMain("douniu_menuscript SetMultuBtns difengList "..stringutil.table2string(difengList)..",len="..tostring(len))
        if len > 1 then
            -- HelpFun.LogMain("douniu_menuscript MiltiBtns SetActive true")
            self.BeiShuParent:SetActive(true)
            for i = 1, len do
                self.btn_DifenMultis[i]:SetActive(true)
                local text = ComponentManager.GetComponentInChildren(self.btn_DifenMultis[i], ComponentTypeName.Text)
                text.text = difengList[i] .. "b"
            end
        else
            self.chipSliderParent:SetActive(true)
            local chipSlider_rect = GetComponent(self.chipSlider.gameObject, ComponentTypeName.RectTransform)
            DoTweenBridge.DOAnchorPos(chipSlider_rect, self.StartPos.anchoredPosition, 0.5)
            -- chipSlider_rect:DOAnchorPos(self.StartPos.anchoredPosition, 0.5)
            self.chipSlider.maxValue = difengList[1]
            self.chipSlider.minValue = 1
            self.chipSlider.value = 1
        end
    end

    function douniu_menuscript:ShowMultiBtns(isShow)
        -- HelpFun.LogMain("douniu_menuscript MiltiBtns SetActive "..tostring(isShow))
        self.BeiShuParent:SetActive(isShow)
        local len = #self.btn_DifenMultis
        for i = 1, len do
            self.btn_DifenMultis[i]:SetActive(false)
        end
    end

    function douniu_menuscript:ShowButtons_Cast(data)
        self.BtnStart:SetActive(data.showStart)
        -- self.BtnShare:SetActive(WeChatUtils.IsWechatInstalled() && data.showShareFriend);
        self.BtnShare:SetActive(false)
        self.BtnCopyRoom:SetActive(data.showShareFriend)
    end

    function douniu_menuscript:Clear(...)
        ViewUtil.DestroyChilds(self.CenterChipsParent)
        self.mTotalChips = {}
        self:ShowMultiBtns(false)
        self:HideGrabBtn()
    end

    -- 抢庄
    function douniu_menuscript:SetGrabBankerBtns(multiCountList, canQiang)
        self.btn_DropGrabBanker:SetActive(true)
        local len = #multiCountList
        if multiCountList ~= nil and len > 0 then
            for i = 1, len do
                self.btn_GrabBankerMultis[i]:SetActive(true)
                local text = ComponentManager.GetComponentInChildren(self.btn_GrabBankerMultis[i],
                                 ComponentTypeName.Text)
                text.text = tostring(multiCountList[i])
                local btn = GetComponentWithPath(self.btn_GrabBankerMultis[i], "", ComponentTypeName.Button)
                if canQiang[i] == 0 then -- 变灰
                    btn.interactable = false
                    text.color = UnityEngine.Color(156 / 255, 150 / 255, 145 / 255, 1)
                else -- 能抢 变亮
                    text.color = UnityEngine.Color(1, 1, 1, 1)
                    btn.interactable = true
                end
            end
        else
            self.btn_GrabBanker:SetActive(true)
        end
    end

    function douniu_menuscript:OpenTotalSummaryPanel(data)

    end

    function douniu_menuscript:OpenExitConfigPanel(msg)

    end

    function douniu_menuscript:ShowCuopai(isshow)
        local player = self.mGameController.Players[1]
        local showcuopai = isshow
        local lastcards = ''
        if showcuopai then
            -- 如果要显示 先检查是不是牌都到手了
            local hasallcard = player:CheckHasAllCard()
            if not hasallcard then
                showcuopai = false
            else
                lastcards = player:GetLastCard()
            end
        end

        local showcuopaicard = showcuopai
        if self.mRoomInfo.bankertype ~= self.BankerType.ShowCardBanker then
            -- 只有明牌抢庄才显示
            showcuopaicard = false
        end

        if showcuopaicard then
            local card_sp = ViewUtil.GetTexture2DFromeAssetBundle(chuocardAtlasPaht, lastcards)
            local card_back = ViewUtil.GetTexture2DFromeAssetBundle(chuocardAtlasPaht, "back")
            cuocard:show(card_back, card_sp, function(...)
                -- 翻牌结束
                player:BtnKanCard()
            end, false)
        else
            cuocard:hide()
        end
        self.btn_KanCard:SetActive(showcuopai)
    end

    function douniu_menuscript:SetAllBtnOff(...)
        self.btn_TipCard:SetActive(false)
        self.btn_showCard:SetActive(false)
        self.btn_FanCard:SetActive(false)
        self:ShowCuopai(false)
    end

    function douniu_menuscript:DoExitGame(...)
        if self.mRoomInfo ~= nil and self.mRoomInfo.roundnum > 0 and self.mRoomInfo.roomtype == 1 then
            ModuleCache.ModuleManager.show_public_module("alertdialog"):show_common_mini(
                string.format("是否确定申请解散房间？"), function()
                    local CardExitApply = {}
                    CardExitApply.status = false
                    CardMessageManager.CardExitApply_Request(CardExitApply)
                end, nil)
        else

        end
    end

    function douniu_menuscript:ChipsToBanker(data)
        -- 一个庄家
        if #data.pcodelist <= 1 then
            local banker = self.mGameController:FindPlayerByPCode(data.pcodelist[1])
            local seq = DOTween.Sequence()
            local totalchiplen = #self.mTotalChips
            for i = 1, totalchiplen do
                local a = i
                local go = self.mTotalChips[a]
                seq:Insert(0.002 * (i - 1),
                    go.transform:DOMove(banker.transform.position, 0.25):SetEase(DG.Tweening.Ease.Linear))

            end

            seq:AppendCallback(function(...)
                self:Clear()
            end)
        else
            self:Clear()
        end
    end

    function douniu_menuscript:FlyChips(data)
        if data.points == 0 then
            return
        end
        local banker = self.mGameController:FindPlayerByPCode(data.pcodelist[1])
        local player = self.mGameController:FindPlayerByPCode(data.pcode)
        -- 如果是输了钱,移动方向反一下
        if data.points < 0 then
            local temp = nil
            temp = banker
            banker = player
            player = temp
        end

        local bankerIndex = self.mGameController:FindPlayerIndex(banker)
        local playerIndex = self.mGameController:FindPlayerIndex(player)

        local chips = {}
        local seq = DOTween.Sequence()
        for i = 1, 30 do
            local go = ModuleCache.ComponentUtil.InstantiateLocal(self.coinPrefab,
                           douniu_menuscript.coinsEffects[bankerIndex]) -- banker.gameObject
            local rand = math.random(0, 6) + 1
            if rand > 7 then -- 不确定random的范围
                rand = 7
            end
            go.transform:SetAsLastSibling()
            local go_image = GetComponent(go, ComponentTypeName.Image)
            local offsetX = math.random(0, 100) - 50
            local offsetY = math.random(0, 100) - 50
            go.transform.localPosition = Vector3.New(offsetX, offsetY)

            local fly_target_obj =
                GetComponentWithPath(player.gameObject, "content/avatar", ComponentTypeName.Transform).gameObject
            local v2 = Vector2.New(fly_target_obj.transform.position.x, fly_target_obj.transform.position.y)

            seq:Insert(0.3 + 0.005 * (i - 1),
                go.transform:DOMove(v2, 1.1):SetEase(DG.Tweening.Ease.InOutSine):OnComplete(
                    function(...)
                    end):OnStart(function(...)
                    go:SetActive(true)
                end))
            chips[i] = go
        end

        self.module:start_lua_coroutine(function()
            coroutine.wait(2)
            for i = 1, #chips do
                ModuleCache.ComponentUtil.SafeSetActive(chips[i], false)
                UnityEngine.Object.Destroy(chips[i])
            end
        end)
    end

    -- 单个玩家飞金币
    function douniu_menuscript:FlyChipsOnePlayer(bankerPcode, playerPcode, points)
        if points == 0 then
            return
        end
        local banker = self.mGameController:FindPlayerByPCode(bankerPcode)
        local player = self.mGameController:FindPlayerByPCode(playerPcode)
        -- 如果是输了钱,移动方向反一下
        if points < 0 then
            local temp = nil
            temp = banker
            banker = player
            player = temp
        end

        local from_obj =
            GetComponentWithPath(banker.gameObject, "content/avatar", ComponentTypeName.Transform).gameObject

        local bankerIndex = self.mGameController:FindPlayerIndex(banker)
        local playerIndex = self.mGameController:FindPlayerIndex(player)

        local chips = {}
        local seq = DOTween.Sequence()
        for i = 1, 30 do
            local go = ModuleCache.ComponentUtil.InstantiateLocal(self.coinPrefab,
                           douniu_menuscript.coinsEffects[bankerIndex]) -- banker.gameObject
            local rand = math.random(0, 6) + 1
            if rand > 7 then -- 不确定random的范围
                rand = 7
            end
            go.transform:SetAsLastSibling()
            local go_image = GetComponent(go, ComponentTypeName.Image)

            -- go_image.sprite 
            --      = self.coinSprites[rand]
            local offsetX = math.random(0, 100) - 50
            local offsetY = math.random(0, 100) - 50
            go.transform.position = from_obj.transform.position
            go.transform.localPosition = Vector3.New(go.transform.localPosition.x + offsetX,
                                             go.transform.localPosition.y + offsetY)

            local fly_target_obj =
                GetComponentWithPath(player.gameObject, "content/avatar", ComponentTypeName.Transform).gameObject
            -- local v2 = Vector2.New(
            --     fly_target_obj.transform.position.x + math.random(-self.flycoin_randomnum,self.flycoin_randomnum),
            --     fly_target_obj.transform.position.y + math.random(-self.flycoin_randomnum,self.flycoin_randomnum)
            --     )
            local v2 = Vector2.New(fly_target_obj.transform.position.x, fly_target_obj.transform.position.y)
            -- local v2 = Vector2.New(
            --      player.gameObject.transform.position.x,
            --      player.gameObject.transform.position.y
            --      )

            -- go.transform:DOLocalMove(
            --      Vector3.New(v2.x + math.random(-self.flycoin_randomnum, self.flycoin_randomnum), v2.y + math.random(-self.flycoin_randomnum, self.flycoin_randomnum), 0),
            --      math.random(5, 15) / 10.0
            --  )
            --  --HelpFun.LogMain("fly_target_obj.transform.position.x="..fly_target_obj.transform.position.x)
            -- --HelpFun.LogMain("fly_target_obj.transform.position.y="..fly_target_obj.transform.position.y)
            seq:Insert(0.3 + 0.005 * (i - 1),
                go.transform:DOMove(v2, math.random(5, 15) / 10.0):SetEase(DG.Tweening.Ease.InOutSine):OnComplete(
                    function(...)
                        -- go:SetActive(false)
                        -- UnityEngine.Object.Destroy(go)
                    end):OnStart(function(...)
                    go:SetActive(true)
                end))
            chips[i] = go
        end

        local module = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")

        module:start_lua_coroutine(function()
            coroutine.wait(2)
            for i = 1, #chips do
                ModuleCache.ComponentUtil.SafeSetActive(chips[i], false)
                UnityEngine.Object.Destroy(chips[i])
            end
        end)
    end

    function douniu_menuscript:Finish_Cast(data)
        -- local summary = self.mTotalSummaryData
        -- if summary == nil then
        --     if not stringutil.IsNullOrEmpty(data.msg) then
        --         self.mGameController:BackToMainsceneFromTable()
        --         ModuleCache.ModuleManager.show_public_module("alertdialog"):show_center_button( msg, nil, nil, nil, "确 定")
        --   else
        --       self.mGameController:BackToMainsceneFromTable()
        -- end
        -- end
    end

    function douniu_menuscript:SrartMoveZhuang(pos)
        ----HelpFun.LogMain('----------indexindexindexindex:----'..index)
        local seq = DOTween.Sequence()
        seq:Append(self.startAni.transform:DOScale(0, 0.5))
        seq:Join(self.startAni.transform:DOMove(pos, 0.5, false))
        seq:OnComplete(function()
            ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/qiangzhuangchenggong.bytes',
                'qiangzhuangchenggong')
            self.startAni.transform.localScale = Vector3.New(1, 1, 1)
            self.startAni.gameObject:SetActive(false)

            -- --HelpFun.LogMain('index:'..index..",isbank:"..tostring(self.mGameController.Players[1].IsBanker))

            self:CheckShowTangPai()
        end)
    end

    --[[
      检查是否需要显示摊牌/看牌按钮 通比
      ]]
    function douniu_menuscript:CheckShowTangPai_NoBanker(player, isshowfanpai)
        self:ShowCuopai(false)
        self.btn_FanCard:SetActive(true)
    end

    --[[
          检查是否需要显示摊牌/看牌按钮 明牌抢庄
          ]]
    function douniu_menuscript:CheckShowTangPai_ShowCardBanker(player, isshowfanpai)
        if player.iskanpaied then
            isshowfanpai = true
        end
        if player.IsBanker then
            -- 如果是庄家 并且已经有5张牌了 就可以显示摊牌按钮 
            if #player.HandCards > 4 then
                -- 都选择了倍数
                self:ShowCuopai(not isshowfanpai)
                self.btn_FanCard:SetActive(isshowfanpai)
            else
                self.btn_FanCard:SetActive(false)
                self:ShowCuopai(false)
            end
        else
            -- 不是庄家 选了倍数才显示摊牌
            local difen = player:GetDiFeng()
            -- --HelpFun.LogMain("player.difen="..tostring(difen))
            -- --HelpFun.LogMain("====================difen="..tostring(difen))
            if difen == "" or difen == "0" then
                -- 没选底分
                self.btn_FanCard:SetActive(false)
                self:ShowCuopai(false)
            else
                self:ShowCuopai(not isshowfanpai)
                self.btn_FanCard:SetActive(isshowfanpai)
            end
        end
    end

    --[[
          检查是否需要显示摊牌/看牌按钮 其他带庄的
          ]]
    function douniu_menuscript:CheckShowTangPai_OtherBanker(player, isshowfanpai)
        if player.iskanpaied then
            isshowfanpai = true
        end
        if player.IsBanker then
            -- 如果是庄家 并且已经有5张牌了 就可以显示摊牌按钮 
            if #player.HandCards > 4 then
                -- 都选择了倍数
                self:ShowCuopai(not isshowfanpai)
                self.btn_FanCard:SetActive(isshowfanpai)
            else
                self.btn_FanCard:SetActive(false)
                self:ShowCuopai(false)
            end
        else
            -- 不是庄家 不显示看牌  选了倍数才显示摊牌
            self:ShowCuopai(false)

            local difen = player:GetDiFeng()
            if difen == "" or difen == "0" then
                -- 没选底分
                self.btn_FanCard:SetActive(false)
            else
                self.btn_FanCard:SetActive(true)
            end
        end
    end

    --[[
      检查是否需要显示摊牌/看牌按钮
     ]]
    function douniu_menuscript:CheckShowTangPai(player, isshowfanpai)
        local dnmodule = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")
        -- --HelpFun.LogMain("dnmodule.watchstatus="..tostring(dnmodule.watchstatus))
        if dnmodule.watchstatus then
            -- 是观战的人
            self.btn_FanCard:SetActive(false)
            self:ShowCuopai(false)
            return
        end

        -- --HelpFun.LogMain("self.mRoomInfo.bankertype="..self.mRoomInfo.bankertype)
        if player == nil then
            player = self.mGameController.Players[1]
        end
        if player.IsCardPrepare then
            -- 已经点过摊牌了
            self.btn_FanCard:SetActive(false)
            self:ShowCuopai(false)
            return
        end
        if #player.HandCards <= 4 then
            -- 有5张牌才显示
            self.btn_FanCard:SetActive(false)
            self:ShowCuopai(false)
            return
        end

        if self.mRoomInfo.bankertype == self.BankerType.NoBanker then
            -- 没有庄家的没有看牌按钮
            self:CheckShowTangPai_NoBanker(player, isshowfanpai)
        elseif self.mRoomInfo.bankertype == self.BankerType.ShowCardBanker then
            self:CheckShowTangPai_ShowCardBanker(player, isshowfanpai)
        else
            self:CheckShowTangPai_OtherBanker(player, isshowfanpai)
        end
    end

    return douniu_menuscript
end
