local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')

-- ==========================================================================

---@class douniu_table_view
local douniu_table_view = Class('douniu_table_view', View)
local stringutil = require('util.string_util')
local ModuleCache = ModuleCache
local Manager = require("manager.function_manager")
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local dn_createroomAtlasPaht = "douniu/module/createroom/dn_createroom.atlas"
local douniu_playerconf = require('package.douniu.model.douniu_playerconf')
local GetComponent = ModuleCache.ComponentManager.GetComponent
local douniu_static_data = require('package.douniu.model.douniu_static_data')
local GameSDKInterface = ModuleCache.GameSDKInterface
local publicAtlasPath = "public/module/public/public_public.atlas"
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local DOTween = DG.Tweening.DOTween

local cardIconAtlasPath = "douniu/module/table/douniu_tablecards.atlas"
local json = require("cjson")

function douniu_table_view:initwithdata(data)

end

local function local_init(douniu_table_view)
    local _textGrouparr = {}
    for i = 1, 2 do
        local path = "tablebg/HorseRaceLamp/VisibleAera/text_" .. tostring(i)
        local _go = GetComponentWithPath(douniu_table_view.root, path, ComponentTypeName.Transform).gameObject
        local _Desc = GetComponentWithPath(douniu_table_view.root, path .. "/desc", ComponentTypeName.Text)
        local _Score = GetComponentWithPath(douniu_table_view.root, path .. "/score", ComponentTypeName.Text)
        local _textGroup = require("package.public.model.tipflow.tipflowtextgroup")(_go, _Desc, _Score)
        _textGrouparr[i] = _textGroup
    end
    douniu_table_view._textGrouparr = _textGrouparr

    local scale = (UnityEngine.Screen.width / UnityEngine.Screen.height) / (1280 / 720)
    douniu_table_view._playersobj = {}
    for i = 1, douniu_static_data.MAX_PLAYERNUM do
        local playerParent =
            GetComponentWithPath(douniu_table_view.PlayerRoot, tostring(i), ComponentTypeName.Transform).gameObject
        douniu_table_view._playersobj[i] = ModuleCache.ComponentManager.GetComponentWithPath(douniu_table_view.root,
                                               "tablebg/playerroot/" .. i .. "/Player", ComponentTypeName.Transform)
                                               .gameObject
        if i ~= 1 and i ~= 6 then
            local rec = GetComponentWithPath(douniu_table_view._playersobj[i].transform.parent.gameObject,
             "", ComponentTypeName.RectTransform)
            local oldp = rec.anchoredPosition3D
            rec.anchoredPosition3D = Vector3.New(oldp.x * scale, oldp.y, oldp.z)
        end

    end
    douniu_table_view.infopanel = ModuleCache.ComponentManager.GetComponentWithPath(douniu_table_view.root,
                                      "tablebg/playerroot/infoPannel", ComponentTypeName.Transform).gameObject

    local gamestate_gameObject = GetComponentWithPath(douniu_table_view.root, "btnbg/DNGameState",
                                     ComponentTypeName.Transform).gameObject
    local DNGameState = require("package.douniu.model.douniu_gamestate")(gamestate_gameObject)
    douniu_table_view.DNGameState = DNGameState

    local SettingPanel = {}
    SettingPanel.gameObject = GetComponentWithPath(douniu_table_view.root, "btnbg/SettingPanel",
                                  ComponentTypeName.Transform).gameObject
    SettingPanel.MusicSlider = GetComponentWithPath(SettingPanel.gameObject, "bg/MusicSlider", ComponentTypeName.Slider)
    SettingPanel.VoiceSlider = GetComponentWithPath(SettingPanel.gameObject, "bg/VoiceSlider", ComponentTypeName.Slider)
    douniu_table_view.SettingPanel = SettingPanel

    douniu_table_view.RoomNum = GetComponentWithPath(douniu_table_view.root, "btnbg/RoomNum",
                                    ComponentTypeName.Transform).gameObject

end

function douniu_table_view:initialize(...)
    -- 初始View
    View.initialize(self, "douniu/module/table/dn_table.prefab", "DN_Table", 1)

    self.PlayerRoot = self.CachedComponents["PlayerRoot"]
    self.PlayerCopy = self.CachedComponents["PlayerCopy"]

    local_init(self)

    self.douniu_gamecontroller = require("package.douniu.model.douniu_gamecontroller")(self.root)
    self.players = {}
    for i = 1, douniu_static_data.MAX_PLAYERNUM do
        self.players[i] = require("package.douniu.model.douniu_player")(self._playersobj[i], self.douniu_gamecontroller,
                              i, self.infopanel)
    end

    self.douniu_roomnumber = require("package.douniu.model.douniu_roomnumber")(self.RoomNum)

    self.tipflow = require("package.public.model.tipflow.tipflow")()
    self.tipflow:Init(self._textGrouparr)

    self.douniu_menuscript = require("package.douniu.model.douniu_menuscript")(self.root)

    self.douniu_menuscript:init(self.douniu_gamecontroller)

    self.douniu_gamecontroller:init(self, self.players)
    self.bqBtn = GetComponentWithPath(self.root, "btnbg/bqBtn", ComponentTypeName.Transform).gameObject
    self.bqPanel = GetComponentWithPath(self.root, "btnbg/bqPannel", ComponentTypeName.Transform).gameObject
    self.voicePannel = GetComponentWithPath(self.root, "btnbg/voicePannel", ComponentTypeName.Transform).gameObject
    self.bqParent =
        GetComponentWithPath(self.root, "btnbg/bqPannel/bg/List1/S/Content", ComponentTypeName.Transform).gameObject
    self.yyParent =
        GetComponentWithPath(self.root, "btnbg/bqPannel/bg/List2/S/Content", ComponentTypeName.Transform).gameObject
    self.bqToggle = GetComponentWithPath(self.root, "btnbg/bqPannel/bg/toogleBg/Toggle_1", ComponentTypeName.Toggle)
    self.yyToggle = GetComponentWithPath(self.root, "btnbg/bqPannel/bg/toogleBg/Toggle_2", ComponentTypeName.Toggle)
    self.timeText = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/Time", ComponentTypeName.Text)
    self.xinhaoimg = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/battery_bg/4g", ComponentTypeName.Image)
    self.wifiimg = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/battery_bg/wifi", ComponentTypeName.Image)
    self.powerimg = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/Battery/value", ComponentTypeName.Image)
    self.xinhaoms = GetComponentWithPath(self.root, "btnbg/HardwareInfoBG/battery_bg/ms", ComponentTypeName.Text)
    self:BqToggleValueChanged()
    self:InitYYContent()

    self.voicebtn = self.CachedComponents["voicebtn"]
    self.LookBtnRoot = self.CachedComponents["LookBtnRoot"]
    self.sitdownbtn = self.CachedComponents["sitdownbtn"]

    self.wuxinhao = self.CachedComponents["wuxinhao"]

    self.WaitToNext = GetComponentWithPath(self.root, "btnbg/WaitToNext", ComponentTypeName.Transform).gameObject

    self.wangpaiani = self.CachedComponents["wangpaiani"]
    self.baibianobj = self.CachedComponents["baibianobj"]
    self.baibianimg = self.CachedComponents["baibianimg"]
    self.wp = self.CachedComponents["wp"]
    self.wp_0 = self.CachedComponents["wp_0"]
    self.wp_1 = self.CachedComponents["wp_1"]

    self.startAni = self.CachedComponents["startAni"]

    self.ChipSliderObj = self.CachedComponents["ChipSliderObj"]
    self.ChipSlider = self.CachedComponents["ChipSlider"]
    self.chipslidertxt = self.CachedComponents["chipslidertxt"]
    self.zuiditxt = self.CachedComponents["zuiditxt"]
    self.fengdingtxt = self.CachedComponents["fengdingtxt"]
    self.ChipSlider.onValueChanged:AddListener(function(value)
        self:OnChipSliderValueChanged(value)
    end)
    self.xiazhuBtn = self.CachedComponents["xiazhuBtn"]
    self.goldcopymaxnum = 10

    self.goldcopy = self.CachedComponents["goldcopy"]
    self.goldcenter = self.CachedComponents["goldcenter"]

    self.roominforec = self.CachedComponents["roominforec"]
    self.roomzuidi = self.CachedComponents["roomzuidi"]

    self.dfBg=self.CachedComponents["dfBg"]




    self.WinFont = AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/win/win.fontsettings", "win")
    self.LoseFont =
        AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/lose/lose.fontsettings", "lose")

    -- 刘海屏适配控制
    self.tranPlayerRoot = GetComponentWithPath(self.root, "tablebg/playerroot", ComponentTypeName.Transform)
    self.tranBtnBG = GetComponentWithPath(self.root, "btnbg", ComponentTypeName.Transform)
    ScreenAdaptat.SetTranXScale(self.tranPlayerRoot)
    ScreenAdaptat.SetTranXScale(self.tranBtnBG)

    if ScreenAdaptat.OpenTag then
        local voiceclose = GetComponentWithPath(self.root, "btnbg/voicePannel/close", ComponentTypeName.Transform)
        voiceclose.localScale = UnityEngine.Vector3(1.2, 1, 1)
    end

    -- 先隐藏所有节点
    for i = 1, douniu_static_data.MAX_PLAYERNUM do
        ModuleCache.ComponentUtil.SafeSetActive(self.players[i].gameObject, false)
    end
end



function douniu_table_view:OnGetroominfo(roominfo)

    if roominfo.leagueinfo.sgi == 100006 then
        local count=#self.module.douniu_gamecontroller.Players
        for	i=1, count do
            self.module.douniu_gamecontroller.Players[i].coinsImg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(
                "douniu/module/table/douniu_table.atlas", "nndcx_gold_icon")
                self.module.douniu_gamecontroller.Players[i].coinsImg:SetNativeSize()
        end
        self.roominforec.sizeDelta=Vector2.New(203,90)
        local op = json.decode(roominfo.leagueinfo.leaguetableop)
        self.roomzuidi.text ="最低：".. op.betchip
        ModuleCache.ComponentUtil.SafeSetActive(self.roomzuidi.gameObject, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.dfBg, false)

    end



end







function douniu_table_view:GetPlayer(pcode)

    return self.module.douniu_gamecontroller:FindPlayerByPCode(pcode)

end

function douniu_table_view:InitYYContent()
    local Str = douniu_static_data.KuaiJieYu
    local contents = TableUtil.get_all_child(self.yyParent)
    for i = 1, #contents do
        contents[i]:SetActive(false)
    end
    ----HelpFun.LogMain('--------------Str'..stringutil.table2string (Str))
    for i = 1, #Str do
        contents[i]:SetActive(true)
        local sText = ModuleCache.ComponentManager.GetComponentInChildren(contents[i], ComponentTypeName.Text)
        sText.text = Str[i]
    end
end

function douniu_table_view:BqToggleValueChanged()
    self.bqToggle.onValueChanged:AddListener(function(state)
        if state then
            ModuleCache.ComponentUtil.SafeSetActive(self.bqParent, true)
            ModuleCache.ComponentUtil.SafeSetActive(self.yyParent, false)
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.bqParent, false)
            ModuleCache.ComponentUtil.SafeSetActive(self.yyParent, true)
        end
    end)
    self.bqToggle.isOn = true
end

function douniu_table_view:on_view_init()

end

function douniu_table_view:ShowPanel(data)
    self:initwithdata(data)
end

function douniu_table_view:OnGetStartround(Startround)

    if self.module.myroomInfo.leagueinfo.sgi == 100006 or self.module.myroomInfo.leagueinfo.sgi==100004 then

        if Startround.baibianCard ~= json.null then
            self.baibian = Startround.baibianCard
        else
            self.baibian = nil
        end

        if Startround.isHavebaibian and Startround.baibianCard ~= json.null then
            self.wp.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, self.baibian)
            self.wp_0.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, self.baibian)
            self.wp_1.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, self.baibian)
            self.baibianimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath,
            self.baibian)
            ModuleCache.ComponentUtil.SafeSetActive(self.wp.gameObject, false)
            ModuleCache.ComponentUtil.SafeSetActive(self.wp_0.gameObject, false)
            ModuleCache.ComponentUtil.SafeSetActive(self.wp_1.gameObject, false)
            ModuleCache.ComponentUtil.SafeSetActive(self.baibianimg.gameObject, false)
            self.baibianimg.transform.localScale = Vector3.one
            self.baibianimg.transform.localPosition = Vector3.zero
            local oldp = self.baibianimg.transform.position

            ModuleCache.ComponentUtil.SafeSetActive(self.baibianobj, true)
            coroutine.start(function()
                --ModuleCache.ComponentUtil.SafeSetActive(self.startAni, true)
                self.module.douniu_gamecontroller:OnStartround()
                coroutine.wait(1.5)
                --ModuleCache.ComponentUtil.SafeSetActive(self.startAni, false)
                ModuleCache.ComponentUtil.SafeSetActive(self.wangpaiani, true)
                self.baibianimg.transform.position = self.wp_1.transform.position
                self.baibianimg.transform.localScale = Vector3.New(2.45, 2.45, 1)
                ModuleCache.SoundManager.play_sound("douniu", 'douniu/sound/baibianmusic.bytes', 'baibianmusic')
                coroutine.wait(1.5)
                ModuleCache.ComponentUtil.SafeSetActive(self.wangpaiani, false)
                ModuleCache.ComponentUtil.SafeSetActive(self.baibianimg.gameObject, true)
                self.baibianimg.transform:DOMove(oldp, 0.5)
                self.baibianimg.transform:DOScale(Vector3.one, 0.5)
            end)
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.baibianobj, false)
            self.module.douniu_gamecontroller:OnStartround()

        end

    else

        self.module.douniu_gamecontroller:OnStartround()

    end

end


function douniu_table_view:Setbaibian(baibiancard)
    if baibiancard and baibiancard ~= json.null and baibiancard~="" then

        self.baibian = baibiancard

        self.baibianimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath,
        self.baibian)
        ModuleCache.ComponentUtil.SafeSetActive(self.baibianobj, true)

    end

end




function douniu_table_view:OnGetDouNiuDifen(DouNiuDifen)

    if self.module.myroomInfo.leagueinfo.sgi == 100006 then

        if DouNiuDifen.st == 0 then
            if DouNiuDifen.pcode == self.myPCode then
                self.xiazhudata = DouNiuDifen
                self.zuiditxt.text = DouNiuDifen.df[1]
                self.fengdingtxt.text = DouNiuDifen.df[2]
                self.ChipSlider.value = 0
                self:OnChipSliderValueChanged(self.ChipSlider.value)
                ModuleCache.ComponentUtil.SafeSetActive(self.ChipSliderObj, true)
            end
        elseif DouNiuDifen.st == 1 then
            if DouNiuDifen.pcode == self.myPCode then
                ModuleCache.ComponentUtil.SafeSetActive(self.ChipSliderObj, false)
            end

            local playerUI = self:GetPlayer(DouNiuDifen.pcode)
            if playerUI then
                playerUI.coinsTxt.text = DouNiuDifen.df[1]
                self:PlayXiazhuGold(playerUI)
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.coinsBg, true)
            end
            self.module.douniu_gamecontroller.MenuObject:CheckShowTangPai()

        end

    else

        self.module.douniu_gamecontroller:DiFen_Receive(DouNiuDifen)

    end

end

function douniu_table_view:OnClickXiazhu()
    local msg = {}
    msg.df = {}
    msg.df[1] = tonumber(self.chipslidertxt.text)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(douniu_static_data.Message_ID.DouNiuDifen,
            json.encode(CardMessageManager.GetBaseMsg(msg)))
    end

end

function douniu_table_view:OnChipSliderValueChanged(value)

    self.chipslidertxt.text =
        math.floor(self.xiazhudata.df[1] + (self.xiazhudata.df[2] - self.xiazhudata.df[1]) * value)

    ModuleCache.ComponentUtil.SafeSetActive(self.fengdingtxt.gameObject, value < 0.8)

end

function douniu_table_view:PlayXiazhuGold(playerUI)
    if playerUI.goldlist == nil then
        playerUI.goldlist = {}
        for i = 1, self.goldcopymaxnum do
            local item = ModuleCache.ComponentUtil.InstantiateLocal(self.goldcopy,
                             self.goldcopy.transform.parent.gameObject)
            item.transform:Rotate(Vector3.New(0, 0, math.random(-180, 180)))
            table.insert(playerUI.goldlist, item)
        end
    end
    local count = #playerUI.goldlist
    local targetp = playerUI.coinsImg.transform.position
     ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/coin_1.bytes", "coin_1")
    coroutine.start(function()
        for i = 1, count do
            playerUI.goldlist[i].transform.position = playerUI.UserAvatar.gameObject.transform.position
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldlist[i], true)

            ModuleCache.ComponentUtil.SafeSetActive(GetComponentWithPath(playerUI.goldlist[i], "ani",
                                                        ComponentTypeName.Transform).gameObject, true)
            ModuleCache.ComponentUtil.SafeSetActive(GetComponentWithPath(playerUI.goldlist[i], "icon",
                                                        ComponentTypeName.Transform).gameObject, false)

            playerUI.goldlist[i].transform:DOMove(targetp, 0.15)
            coroutine.wait(0)
        end
        coroutine.wait(0.3)
        for i = 1, count do
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldlist[i], false)
        end
    end)
end

function douniu_table_view:OnGetDouNiuJiesuan(DouNiuJiesuan)

    if self.module.myroomInfo.leagueinfo.sgi == 100006 then

        self.betList = {}

        local items = DouNiuJiesuan.items
        self.jiesuancoroutine = coroutine.start(function(items)
            coroutine.wait(1)
            local winpcode = {}
            local mywin = false
            for i = 1, #items do
                local playerUI = self:GetPlayer(items[i].pcode)
                if playerUI ~= nil then
                    if items[i].points >= 0 then
                        -- playerUI.mix_scores.font = self.WinFont
                        -- playerUI.mix_scores.text = "+" .. tostring(items[i].points) .. "元"
                    else
                        -- playerUI.mix_scores.font = self.LoseFont
                        -- playerUI.mix_scores.text = "" .. tostring(items[i].points) .. "元"
                    end

                    if playerUI.goldlist == nil then
                        playerUI.goldlist = {}
                        for i = 1, self.goldcopymaxnum do
                            local item = ModuleCache.ComponentUtil.InstantiateLocal(self.goldcopy, self.goldcopy
                                             .transform.parent.gameObject)
                            item.transform:Rotate(Vector3.New(0, 0, math.random(-180, 180)))
                            table.insert(playerUI.goldlist, item)
                        end
                    end

                    local count = #playerUI.goldlist
                    local Seq = DOTween.Sequence()
                    local t = 0
                    for i = 1, count do
                        playerUI.goldlist[i].transform.position = playerUI.UserAvatar.gameObject.transform.position
                        ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldlist[i], true)

                        ModuleCache.ComponentUtil.SafeSetActive(
                            GetComponentWithPath(playerUI.goldlist[i], "ani", ComponentTypeName.Transform).gameObject,
                            false)
                        ModuleCache.ComponentUtil.SafeSetActive(
                            GetComponentWithPath(playerUI.goldlist[i], "icon", ComponentTypeName.Transform).gameObject,
                            true)

                        self.goldcenter.transform.localPosition =
                            Vector3.New(math.random(-150, 150), math.random(-140, 20), 0)
                        local targetp = self.goldcenter.transform.position
                        Seq:Insert(t, playerUI.goldlist[i].transform:DOMove(targetp, 0.5))
                        t = t + 0.01
                        table.insert(self.betList, playerUI.goldlist[i])
                    end
                     ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/coin_2.bytes", "coin_2")

                    -- ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/scores.bytes', 'scores')
                    if items[i].points > 0 then
                        table.insert(winpcode, items[i].pcode)
                        if items[i].pcode == self.myPCode then
                            mywin = true
                        end
                    end
                end
            end
            -- ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/coin.bytes', 'coin')
            coroutine.wait(1)

            local winplayerui = {}

            for i = 1, #winpcode do
                table.insert(winplayerui, self:GetPlayer(winpcode[i]))
            end

            local index
            local winplayercount = #winplayerui
            local count = math.floor((#self.betList / winplayercount))
            local Seq = DOTween.Sequence()
            local t = 0;

            if winplayercount > 0 then
                for j = 1, #self.betList do
                    local needplaycoin = false
                    local nowindex = math.ceil((j / count))

                    if index ~= nowindex or j == 1 then
                        needplaycoin = true
                        t = (nowindex - 1) * 0.05
                    end

                    index = nowindex
                    if index > winplayercount then
                        index = winplayercount
                    end
                    Seq:Insert(t,
                        self.betList[j].transform:DOMove(winplayerui[index].UserAvatar.gameObject.transform.position,
                            0.5):SetEase(DG.Tweening.Ease.Linear))
                    Seq:InsertCallback(t, function()
                        ModuleCache.ComponentUtil.SafeSetActive(
                            GetComponentWithPath(self.betList[j], "ani", ComponentTypeName.Transform).gameObject, true)
                        ModuleCache.ComponentUtil.SafeSetActive(
                            GetComponentWithPath(self.betList[j], "icon", ComponentTypeName.Transform).gameObject, false)
                        if needplaycoin then
                             ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/wincoin.bytes", "wincoin")
                        end
                    end)
                    t = t + 0.01
                end
            end
            Seq:OnComplete(function()
                for j = 1, #self.betList do
                    ModuleCache.ComponentUtil.SafeSetActive(self.betList[j], false)
                end
                for i = 1, #items do
                    local playerUI = self:GetPlayer(items[i].pcode)
                    if playerUI ~= nil then
                        playerUI:OnPointsChange(items[i].points, true)
                    end
                    -- if self.myPCode==items[i].pcode then
                    --    self.module.douniu_gamecontroller:ShowAnime_Cast(mywin and 1 or 2)    
                    -- end
                end
                self.betList = {}
            end)

        end, items)

    else

        self.module.douniu_gamecontroller:PointsChange_FlyCoint_Cast(DouNiuJiesuan)
    end

end

-- 播放语音
function douniu_table_view:Playvoice(data)
    local playerUI = self.douniu_gamecontroller:FindPlayerByPCode(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, true)
    end
end

function douniu_table_view:Onvoicestop(data)
    local playerUI = self.douniu_gamecontroller:FindPlayerByPCode(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, false)
    end
end

function douniu_table_view:RefreshPowerandXinhao() ------------电池电量wifi以及网络信号
    if not ModuleCache.GameManager.isEditor then
        local powernum = ModuleCache.GameSDKInterface:GetCurBatteryLevel()
        self.powerimg.fillAmount = powernum / 100
        local xinhaotype = ModuleCache.GameSDKInterface:GetCurSignalType()
        ModuleCache.ComponentUtil
            .SafeSetActive(self.xinhaoimg.gameObject, xinhaotype ~= "wifi" and xinhaotype ~= "none")
        ModuleCache.ComponentUtil.SafeSetActive(self.wifiimg.gameObject, xinhaotype == "wifi")

        ModuleCache.ComponentUtil.SafeSetActive(self.wuxinhao.gameObject, xinhaotype == "none")
        if xinhaotype == "none" then
            self.xinhaoms.text = "无信号"
            self.xinhaoms.color = Color.red
            return
        end

        local xinhaoqingdu = ModuleCache.GameSDKInterface:GetCurSignalStrenth()
        if xinhaotype ~= "wifi" and xinhaotype ~= "none" then
            self.xinhaoimg.fillAmount = 1
        end
        if xinhaotype == "wifi" then
            if xinhaoqingdu > 3 then
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_1")
            elseif xinhaoqingdu > 1 then
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_2")
            else
                self.wifiimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_wifi_3")
            end
        end

        if xinhaoqingdu > 3 then
            self.xinhaoms.text = tostring(math.random(30, 100)) .. "ms"
            self.xinhaoms.color = Color.green
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_1")
        elseif xinhaoqingdu > 1 then
            self.xinhaoms.text = tostring(math.random(150, 300)) .. "ms"
            self.xinhaoms.color = Color.yellow
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_2")
        else
            self.xinhaoms.text = tostring(math.random(300, 500)) .. "ms"
            self.xinhaoms.color = Color.red
            self.xinhaoimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(publicAtlasPath, "xinhao_4g_3")
        end
    end
end

function douniu_table_view:ShowBatteryAndTimeInfo()
    self.timeText.text = os.date("%H:%M", os.time())
end

return douniu_table_view
