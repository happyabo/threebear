local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local sgdtable_view = class("sgdtable_view", View)
local Manager = require("manager.function_manager")

local CardMessageManager = require("manager.cardmessage_manager")

local AnimationController = require('package.public.model.TheAnimationController')
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
local atlasPath = "sgd/module/table/sgd_table.atlas"
local cardatlasPath = "sgd/module/table/sgd_tablecards.atlas"
local publicAtlasPath = "public/module/public/public_public.atlas"

local string = string
local json = require("cjson")
local DOTween = DG.Tweening.DOTween
local Sequence = DOTween.Sequence()
local Color = UnityEngine.Color
local Screen = UnityEngine.Screen
local SGD_Static_Data = require('package.sgd.sgd_static_data')
local AssetBundleManager = LuaBridge.AssetBundleManager.instance

function sgdtable_view:initialize(...)
    -- 初始View
    View.initialize(self, "sgd/module/table/sgd_table.prefab", "SGD_Table", 1)

    self.GenzhuNum = 0

    self.timeText = GetComponentWithPath(self.root, "bj/top_right/HardwareInfoBG/Time", ComponentTypeName.Text)
    self.batteryImage = GetComponentWithPath(self.root, "bj/top_right/HardwareInfoBG/Battery/value",
                            ComponentTypeName.Image)

    self.closeBtn = self.CachedComponents["closeBtn"]

    self.dizhuTxt = GetComponentWithPath(self.root, "bj/topChips/dizhu/di", ComponentTypeName.Text)
    self.genzhuTxt = GetComponentWithPath(self.root, "bj/topChips/genzhu/follow", ComponentTypeName.Text)

    self.startBtn = GetComponentWithPath(self.root, "bj/startBtn", ComponentTypeName.Transform).gameObject

    self.readyButon = GetComponentWithPath(self.root, "bj/readyBtn", ComponentTypeName.Transform).gameObject
    self.CDObj = GetComponentWithPath(self.root, "bj/CD", ComponentTypeName.Transform).gameObject
    self.CDObjTxt = GetComponentWithPath(self.root, "bj/CD/CDtx", ComponentTypeName.Text)
    -- self.BetCopy = GetComponentWithPath(self.root, "bj/bet", ComponentTypeName.Transform).gameObject
    -- self.BetRoot = GetComponentWithPath(self.root, "bj/BetRoot", ComponentTypeName.Transform).gameObject
    -- self.CardCopy = GetComponentWithPath(self.root, "bj/Card", ComponentTypeName.Transform).gameObject
    -- self.CardParent = GetComponentWithPath(self.root, "bj/cardParent", ComponentTypeName.Transform).gameObject

    self.BtnGiveup = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnGiveup", ComponentTypeName.Button)
    self.BtnCheck = GetComponentWithPath(self.root, "bj/btnCheck", ComponentTypeName.Button)
    self.BtnPK = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnPK", ComponentTypeName.Button)
    self.BtnFollow = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnFollow", ComponentTypeName.Button)
    self.BtnFollowTxt = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnFollow/Text", ComponentTypeName.Text)
    self.BtnAllChip = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnAll", ComponentTypeName.Button)
    self.BtnAddChip = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnAdd", ComponentTypeName.Button)
    self.RoomNumTxt = self.CachedComponents["RoomNumTxt"]

    self.roundText = self.CachedComponents["roundText"]

    self.wanfatxt = self.CachedComponents["wanfatxt"]
    self.zuixitxt = self.CachedComponents["zuixitxt"]

    self.showtableinfobtn =
        GetComponentWithPath(self.root, "bj/top_left/RoomInfo/btn_more", ComponentTypeName.Transform).gameObject
    self.tableinforoot = GetComponentWithPath(self.root, "bj/more", ComponentTypeName.Transform).gameObject
    self.tableinfotxt = GetComponentWithPath(self.root, "bj/more/bg1/name", ComponentTypeName.Text)
    self.closetableinfobtn = GetComponentWithPath(self.root, "bj/more/close", ComponentTypeName.Transform).gameObject

    self.settingButon =
        GetComponentWithPath(self.root, "bj/top_right/settingBtn", ComponentTypeName.Transform).gameObject

    self.lockobj = self.CachedComponents["lockobj"]
    self.xinhaoimg = self.CachedComponents["4gimg"]
    self.wifiimg = self.CachedComponents["wifiimg"]
    self.powerimg = self.CachedComponents["powerimg"]
    self.xinhaoms = self.CachedComponents["xihaoms"]
    self.wuxinhao = self.CachedComponents["wuxinhao"]

    self.difen = self.CachedComponents["difen"]

    self.WinFont = AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/win/win.fontsettings", "win")
    self.LoseFont =
        AssetBundleManager:GetFontFromAssetBundle("public/module/public/font/lose/lose.fontsettings", "lose")

    self.playerList = {}


    -- 刘海屏适配控制
    self.bj = GetComponentWithPath(self.root, "bj", ComponentTypeName.Transform)
    ScreenAdaptat.SetTranXScale(self.bj)

    local scale=(UnityEngine.Screen.width/UnityEngine.Screen.height)/(1280/720)

    for i = 1, 10 do
        local obj =
            GetComponentWithPath(self.root, "bj/PlayerRoot/" .. i .. "/player", ComponentTypeName.Transform).gameObject
        local player = {}
        self.playerList[i] = player
        if i~=1 and i~=6 then
            local rec =
            GetComponentWithPath(self.root, "bj/PlayerRoot/" .. i , ComponentTypeName.RectTransform)
            local oldp=rec.anchoredPosition3D
            rec.anchoredPosition3D=Vector3.New(oldp.x*scale,oldp.y,oldp.z)
        end
        self:InitPlayer(player, obj, i)


    end

    self.betList = {}
    self.addchipbtnList = {}
    self.compareFlag = false

    self.lastUpdateTime = 0
    self.voicebtn = GetComponentWithPath(self.root, "bj/down_right/message", ComponentTypeName.Transform).gameObject
    self.voicePannel = GetComponentWithPath(self.root, "bj/voicePannel", ComponentTypeName.Transform).gameObject

    self.bqBtn = GetComponentWithPath(self.root, "bj/down_right/bqBtn", ComponentTypeName.Transform).gameObject
    self.bqPanel = GetComponentWithPath(self.root, "bj/bqPannel", ComponentTypeName.Transform).gameObject
    self.bqParent =
        GetComponentWithPath(self.root, "bj/bqPannel/bg/List1/S/Content", ComponentTypeName.Transform).gameObject
    self.yyParent =
        GetComponentWithPath(self.root, "bj/bqPannel/bg/List2/S/Content", ComponentTypeName.Transform).gameObject
    self.bqToggle = GetComponentWithPath(self.root, "bj/bqPannel/bg/toogleBg/Toggle_1", ComponentTypeName.Toggle)
    self.yyToggle = GetComponentWithPath(self.root, "bj/bqPannel/bg/toogleBg/Toggle_2", ComponentTypeName.Toggle)

    -- self.startgameani = GetComponentWithPath(self.root, "bj/startani", ComponentTypeName.Transform).gameObject

    self.midcenter = self.CachedComponents["midcenter"]

    self.ChipSliderObj = self.CachedComponents["ChipSliderObj"]
    self.ChipSlider = self.CachedComponents["ChipSlider"]
    self.chipslidertxt = self.CachedComponents["chipslidertxt"]
    self.zuiditxt = self.CachedComponents["zuiditxt"]
    self.fengdingtxt = self.CachedComponents["fengdingtxt"]
    self.ChipSlider.onValueChanged:AddListener(function(value)
        self:OnChipSliderValueChanged(value)
    end)
    self.xiazhuBtn = self.CachedComponents["xiazhuBtn"]

    self.addchipdata = {}

    self.goldcopy = self.CachedComponents["goldcopy"]
    self.goldcenter = self.CachedComponents["goldcenter"]

    self.tanpaibtn = self.CachedComponents["tanpaibtn"]

    self.SGD_Start = self.CachedComponents["SGD_Start"]
    self.clocktxt = self.CachedComponents["clocktxt"]

    self.LookBtnRoot = self.CachedComponents["LookBtnRoot"]
    self.sitdownbtn = self.CachedComponents["sitdownbtn"]
    self.WaitToNext = self.CachedComponents["WaitToNext"]

    self.goldcopymaxnum = 10

    self:BqToggleValueChanged()
    self:InitYYContent()



end

function sgdtable_view:BqToggleValueChanged()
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

function sgdtable_view:on_view_show()
end

function sgdtable_view:InitPlayer(player, obj, index)
    player.root = obj
    player.headroot = GetComponentWithPath(obj, "head", ComponentTypeName.Transform).gameObject
    player.headImage = GetComponentWithPath(obj, "head/headimg", ComponentTypeName.Image)
    player.namerootobj = GetComponentWithPath(obj, "head/Img_BG", ComponentTypeName.Transform).gameObject

    player.nameText = GetComponentWithPath(obj, "head/Img_BG/nickname", ComponentTypeName.Text)
    player.goldText = GetComponentWithPath(obj, "head/Img_BG/socre", ComponentTypeName.Text)
    player.offlineObj = GetComponentWithPath(obj, "stateimg/xiaxian", ComponentTypeName.Transform).gameObject
    player.readyObj = GetComponentWithPath(obj, "stateimg/zhuanbei", ComponentTypeName.Transform).gameObject
    player.lookObj = GetComponentWithPath(obj, "stateimg/pangguan", ComponentTypeName.Transform).gameObject
    player.sitObj = GetComponentWithPath(obj, "stateimg/zuoxia", ComponentTypeName.Transform).gameObject

    player.chipobj = GetComponentWithPath(obj, "chip", ComponentTypeName.Transform).gameObject

    player.chipobjimg = GetComponentWithPath(obj, "chip/chipimg", ComponentTypeName.Transform).gameObject

    player.CurrGoldText = GetComponentWithPath(obj, "chip/chiptxt", ComponentTypeName.Text)
    player.CurrGoldText.text = ""
    player.cardsrootObj = GetComponentWithPath(obj, "show_cards", ComponentTypeName.Transform).gameObject

    player.cards = {}
    player.cardspoint = {}
    player.cardsscale = {}

    for i = 1, 3 do
        player.cards[i] = GetComponentWithPath(obj, "show_cards/" .. i, ComponentTypeName.Image)
        player.cardspoint[i] = player.cards[i].transform.position
        player.cardsscale[i] = player.cards[i].transform.localScale
        ModuleCache.ComponentUtil.SafeSetActive(player.cards[i].gameObject, false)
    end

    local maskimg = GetComponentWithPath(obj, "head/AvatarParticle/Image", ComponentTypeName.Image)
    local particle = GetComponentWithPath(obj, "head/AvatarParticle/particleParent", ComponentTypeName.RectTransform)

    local tvText = GetComponentWithPath(obj, "head/AvatarParticle/Image/Text", ComponentTypeName.Text)
    -- player.cardtypeimg = GetComponentWithPath(obj, "show_cards/Cardtype/paixing", ComponentTypeName.Image)
    player.cardtypeobj = GetComponentWithPath(obj, "show_cards/Cardtype", ComponentTypeName.Transform).gameObject
    -- player.carddanshuangimg = GetComponentWithPath(obj, "show_cards/Cardtype/ImgState", ComponentTypeName.Image)

    ModuleCache.ComponentUtil.SafeSetActive(player.cardtypeobj, false)

    player.bqSp = GetComponentWithPath(obj, "bqSp", ComponentTypeName.Image) ----表情
    player.AnimationController = AnimationController:new(player.bqSp)
    player.yyBg = GetComponentWithPath(obj, "yyBg", ComponentTypeName.Transform).gameObject ----语音  
    
    player.objNullSit = GetComponentWithPath(obj, "NullSit", ComponentTypeName.Transform).gameObject -- 空位节点
    
    player.goldaniroot = GetComponentWithPath(obj, "mix_socre", ComponentTypeName.Transform).gameObject
    player.goldanitxt = GetComponentWithPath(obj, "mix_socre/Text", ComponentTypeName.Text)
    ModuleCache.ComponentUtil.SafeSetActive(player.goldaniroot, false)

    local piparent = GetComponentWithPath(self.root, "bj/PlayerRoot/infoPannel/" .. index .. "/pi",
                         ComponentTypeName.Transform).gameObject
    player.pi = ModuleCache.GamePlayerInfo.loadPlayerInfoPre("playerInfo", piparent)
    player.playerInfoBg = GetComponentWithPath(self.root, "bj/PlayerRoot/infoPannel/" .. index,
                              ComponentTypeName.Transform).gameObject
    player.isnullplayer = false -- 是否是空的玩家

    player.voiceani = GetComponentWithPath(obj, "Public_LiaoTian", ComponentTypeName.Transform).gameObject

    self:ShowNullSit(player)
end

function sgdtable_view:GetPlayer(pcode)
    for i = 1, #self.playerList do
        if self.playerList[i].pcode == pcode then
            return self.playerList[i]
        end
    end
    return nil

end

function sgdtable_view:GetPKPlayer(pcode)
    for i = 1, #self.pkplayerList do
        if self.pkplayerList[i].pcode == pcode then
            return self.pkplayerList[i]
        end
    end
    return nil

end

-- 重置玩家位置
function sgdtable_view:ResetPlayers(data)
    if self.bResetPlayer then
        return
    end
    local limitPlayer = data.lpc -- 限制玩家数量
    
    local nCount = #self.playerList
    if #self.playerList == 10 and limitPlayer < nCount then -- 需要空位
        -- 先隐藏所有节点
        for i = 1, nCount do
            self.playerList[i].root:SetActive(false)
        end
        local temp = {} -- 缓存

        if limitPlayer == 4 then
            temp[1] = self.playerList[1]
            temp[2] = self.playerList[3]
            temp[3] = self.playerList[6]
            temp[4] = self.playerList[9]

        elseif limitPlayer == 8 then
            temp[1] = self.playerList[1]
            temp[2] = self.playerList[3]
            temp[3] = self.playerList[4]
            temp[4] = self.playerList[5]
            temp[5] = self.playerList[6]
            temp[6] = self.playerList[7]
            temp[7] = self.playerList[8]
            temp[8] = self.playerList[9]
        else
            temp= self.playerList
        end
        for i = 1, #temp do
            temp[i].root:SetActive(true)
        end
        self.playerList = temp

    end

    self.bResetPlayer = true
end

function sgdtable_view:RefreshPlayer(player)

    local playerUI = self:GetPlayer(player.pcode)
    if playerUI ~= nil then
        playerUI.PositionStatus = player
        if player.uid == nil or player.uid == "" then

            self:ShowNullSit(playerUI)
        else
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.headroot, true)
            -- ModuleCache.ComponentUtil.SafeSetActive(playerUI.back, true)
           -- ModuleCache.ComponentUtil.SafeSetActive(playerUI.chipobj, true)
            playerUI.objNullSit:SetActive(false)
            playerUI.namerootobj:SetActive(true)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.root, true)
            playerUI.nameText.text = player.un
            playerUI.goldText.text = player.pr
            HelpFun.DownLoadAndSetImage(player.ua, playerUI.headImage)

            GamePlayerInfo.setPlayerInfo(playerUI.pi, player)

        end

    end

end

function sgdtable_view:HidePlayer(player)
    if player ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(player.root, false)
        player.nameText.text = ""
        player.goldText.text = ""
        player.headImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "8_male")
        ModuleCache.ComponentUtil.SafeSetActive(player.offlineObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(player.readyObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(player.lookObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(player.sitObj, false)
    end

end

-- 显示空位置
function sgdtable_view:ShowNullSit(playerUI)
    playerUI.namerootobj:SetActive(false)
    playerUI.yyBg:SetActive(false)
    playerUI.nameText.text = ""
    if not playerUI.isnullplayer then
        playerUI.objNullSit:SetActive(true)
    end

    if playerUI.seeIcon ~= nil then
        playerUI.seeIcon:SetActive(true)
    end
    playerUI.nameText.text = ""
    playerUI.goldText.text = ""
    playerUI.headImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "8_male")
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.lookObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.sitObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.bqSp.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.chipobj, false)
    -- ModuleCache.ComponentUtil.SafeSetActive(playerUI.back, false)
    -- ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardstateimg.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.headroot, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldaniroot, false)


    for i = 1, #playerUI.cards do
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cards[i].gameObject, false)
    end
end

function sgdtable_view:RefreshRoomInfo(eventData)
    self.mRoomInfo = eventData
    self.RoomNumTxt.text = eventData.rn
    self.roundText.text = eventData.rdn .. "/" .. eventData.rdl

    self.wanfatxt.text = self.modelData.GetChildGameName(eventData.leagueinfo["sgi"])

    -- self.roomInfoDialogTxt.text = eventData.rdd

    -- self.dizhuTxt.text = eventData.rate

    ModuleCache.ComponentUtil.SafeSetActive(self.lockobj, eventData.leagueinfo["ipr"])
    local op = json.decode(eventData.leagueinfo["leaguetableop"])

    self.zuixitxt.text = op.betchip

    local str = ""

    str = str .. "玩法: " .. self.modelData.GetChildGameName(eventData.leagueinfo["sgi"]) .. "  "
    str = str .. "局数: " .. op.maxinning .. "局   \n"
    str = str .. "最低下注: " .. op.betchip .. "\n"
    str = str .. "下注封顶: " .. op.potchip .. "\n"

    local fapai = string.sub(op.playingmethod, 1, 1)

    str = str .. (fapai == "1" and "发牌暗一张  " or "发牌全暗  ")

   -- local xifen = string.sub(op.playingmethod, 2, 2)

   -- str = str .. (xifen == "1" and "豹子喜分  " or "豹子无喜分  ")

    str = op.voicesetting == 0 and str .. "允许语音聊天  " or str .. "禁止语音聊天  "

    self.tableinfotxt.text = str

end

function sgdtable_view:RefreshShowButtons(eventData)

    self.startBtn:SetActive(eventData.ss)

end

function sgdtable_view:RefreshPlayerCardStatus(PlayerStatus)

    local playerUI = self:GetPlayer(PlayerStatus.pc)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj, not PlayerStatus.ol)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, PlayerStatus.rd and not PlayerStatus.rp)
    end

end

function sgdtable_view:ShowReadyButton(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.readyButon, isShow)
end

function sgdtable_view:ShowLookObjRoot(isShow, isNeedSitDown)
    ModuleCache.ComponentUtil.SafeSetActive(self.LookBtnRoot, isShow)
    if not isShow then -- 已经坐下 等待下一局
        self.WaitToNext:SetActive(isNeedSitDown)
    end
end

function sgdtable_view:OnGetSGDRoundStart()
    ModuleCache.SoundManager.play_sound("sgd", "sgd/sound/start.bytes", "start")

    coroutine.start(function()
        ModuleCache.ComponentUtil.SafeSetActive(self.SGD_Start, true)
        coroutine.wait(1)
        ModuleCache.ComponentUtil.SafeSetActive(self.SGD_Start, false)
    end)

end

function sgdtable_view:RefreshSendCard(SendCard)

    self.SendCard = SendCard
    local playerUI = self:GetPlayer(SendCard.pcode)
    if playerUI ~= nil then
        if string.tostring(SendCard.cards) == "" then
            for i = 1, #playerUI.cards do
                playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, "back")
            end
        else
            local cs = string.split(tostring(SendCard.cards), ",")
            for i = 1, #playerUI.cards do
                playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, cs[i])
            end
        end
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, false)
        playerUI.CurrGoldText.text = ""
    end

end

function sgdtable_view:OnGetSendCard(SendCard)

    local midp = self.midcenter.transform.position
    ModuleCache.SoundManager.play_sound("sgd", "sgd/sound/card.bytes", "card")
    for i = 1, #SendCard.items do
        local playerUI = self:GetPlayer(SendCard.items[i].pcode)

        if playerUI then
            local cardcount = #playerUI.cards
            coroutine.start(function()
                for j = 1, cardcount do
                    playerUI.cards[j].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, "back")
                end
                for j = 1, cardcount do
                    playerUI.cards[j].transform.position = midp
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.cards[j].gameObject, true)
                    local move = playerUI.cards[j].transform:DOMove(playerUI.cardspoint[1], 0.3)
                    local endmove = playerUI.cards[j].transform:DOMove(playerUI.cardspoint[j], 0.1)
                    local Seq = DOTween.Sequence()
                    Seq:Append(move)
                    Seq:Append(endmove)
                    coroutine.wait(0)
                end
            end)

        end

    end

end

function sgdtable_view:OnGetSGDXiaZhu(XiaZhu)

    if XiaZhu.status == 0 then
        if XiaZhu.pcode == self.myPCode then
            self.xiazhudata = XiaZhu
            self.zuiditxt.text = XiaZhu.difen[1]
            self.fengdingtxt.text = XiaZhu.difen[2]
            self.ChipSlider.value = 0
            self:OnChipSliderValueChanged(self.ChipSlider.value)
            ModuleCache.ComponentUtil.SafeSetActive(self.ChipSliderObj, true)
        end
    elseif XiaZhu.status == 1 then
        if XiaZhu.pcode == self.myPCode then
            ModuleCache.ComponentUtil.SafeSetActive(self.ChipSliderObj, false)
        end

        local playerUI = self:GetPlayer(XiaZhu.pcode)
        if playerUI then
            playerUI.CurrGoldText.text = XiaZhu.difen[1]
                self:PlayXiazhuGold(playerUI)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.chipobj, true)
        end
    end

end

function sgdtable_view:PlayXiazhuGold(playerUI)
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
    local targetp = playerUI.chipobjimg.transform.position
    ModuleCache.SoundManager.play_sound("sgd", "sgd/sound/coin_1.bytes", "coin_1")
    coroutine.start(function()
        for i = 1, count do
            playerUI.goldlist[i].transform.position = playerUI.root.transform.position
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

function sgdtable_view:OnChipSliderValueChanged(value)

    self.chipslidertxt.text = math.floor(self.xiazhudata.difen[1] +
                                             (self.xiazhudata.difen[2] - self.xiazhudata.difen[1]) * value)

    ModuleCache.ComponentUtil.SafeSetActive(self.fengdingtxt.gameObject, value < 0.8)

end

function sgdtable_view:OnClickXiazhu()

    local msg = {}
    msg.difen = {}
    msg.difen[1] = tonumber(self.chipslidertxt.text)
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(SGD_Static_Data.Message_ID.CMD_CAST_SGDXiaZhu,
            json.encode(CardMessageManager.GetBaseMsg(msg)))
    end

end

function sgdtable_view:OnGetSGDShowCard(SGDShowCard)
    if SGDShowCard.pcode == self.myPCode then
        ModuleCache.ComponentUtil.SafeSetActive(self.tanpaibtn, false)
    end
    ModuleCache.SoundManager.play_sound("sgd", "sgd/sound/seecard.bytes", "seecard")
    local playerUI = self:GetPlayer(SGDShowCard.pcode)
    if playerUI then

        local sex = playerUI.PositionStatus.sex
        local path = ""
        if sex == 2 then
            path = "sgd/sound/woman/"
        else
            path = "sgd/sound/man/"
        end
        -- local isself = (SGDShowCard.pcode == self.myPCode)

        local cs = string.split(tostring(SGDShowCard.showResult.Cards), ",")
        for i = 1, #playerUI.cards do
            playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, cs[i])
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cards[i].gameObject, true)
        end

        ModuleCache.ViewUtil.DestroyChilds(playerUI.cardtypeobj)

        local item

        if SGDShowCard.showResult.Type == 0 then
            item = ModuleCache.ViewUtil.InitGameObject("sgd/module/table/sgd_liangpai_ds.prefab", "SGD_Liangpai_ds",
                       playerUI.cardtypeobj)
            if playerUI.root.transform.parent.gameObject.name ~= "1" then
                item.transform.localScale = Vector3.New(0.5, 0.5, 1)
            end
            ModuleCache.ComponentUtil.SafeSetActive(item, true)
            if SGDShowCard.showResult.Point > 0 then
                local CachedComponents = {}
                local ComponentCache = ModuleCache.ComponentManager.GetComponentWithPath(item, "", "ComponentCache")
                if ComponentCache ~= nil then
                    ComponentCache:SetCacheToLua(CachedComponents)
                end

                CachedComponents["paixing"].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                                                         "sgd_paixing_" .. SGDShowCard.showResult.Point .. "_1")
                CachedComponents["paixing2"].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                                                          "sgd_paixing_" .. SGDShowCard.showResult.Point .. "_1")
            end
            -- if isself then
            ModuleCache.SoundManager.play_sound('sgd', path .. SGDShowCard.showResult.Point .. ".bytes",
                SGDShowCard.showResult.Point)
            -- end

        elseif SGDShowCard.showResult.Type == 1 or SGDShowCard.showResult.Type == 2 then
            if SGDShowCard.showResult.Point == 0 then
                item = ModuleCache.ViewUtil.InitGameObject("sgd/module/table/sgd_liangpai_ds.prefab", "SGD_Liangpai_ds",
                           playerUI.cardtypeobj)
                if playerUI.root.transform.parent.gameObject.name ~= "1" then
                    item.transform.localScale = Vector3.New(0.5, 0.5, 1)
                end
                ModuleCache.ComponentUtil.SafeSetActive(item, true)
            else

                item = ModuleCache.ViewUtil.InitGameObject("sgd/module/table/sgd_liangpai_gp.prefab", "SGD_Liangpai_gp",
                           playerUI.cardtypeobj)
                if playerUI.root.transform.parent.gameObject.name ~= "1" then
                    item.transform.localScale = Vector3.New(0.5, 0.5, 1)
                end
                ModuleCache.ComponentUtil.SafeSetActive(item, true)
                if SGDShowCard.showResult.Point > 0 then
                    local CachedComponents = {}
                    local ComponentCache = ModuleCache.ComponentManager.GetComponentWithPath(item, "", "ComponentCache")
                    if ComponentCache ~= nil then
                        ComponentCache:SetCacheToLua(CachedComponents)
                    end

                    CachedComponents["paixing"].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                                                             "sgd_paixing_" .. SGDShowCard.showResult.Point .. "_2")
                    CachedComponents["paixing2"].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                                                              "sgd_paixing_" .. SGDShowCard.showResult.Point .. "_2")
                    CachedComponents["dianshu"].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                                                             SGDShowCard.showResult.Type == 1 and "sgd_paixing_dan" or
                                                                 "sgd_paixing_shuang")
                end

            end

            -- if isself then
            ModuleCache.SoundManager.play_sound('sgd', path .. SGDShowCard.showResult.Point .. ".bytes",
                SGDShowCard.showResult.Point)
            -- end
        elseif SGDShowCard.showResult.Type == 5 or SGDShowCard.showResult.Type == 4 or SGDShowCard.showResult.Type == 3 then

            local sp
            if SGDShowCard.showResult.Type == 5 then
                sp = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "sgd_paixing_dasangong")
                -- if isself then
                ModuleCache.SoundManager.play_sound('sgd', path .. "dxsangong.bytes", "dxsangong")
                -- end
            elseif SGDShowCard.showResult.Type == 4 then
                sp = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "sgd_paixing_xiaosangong")
                -- if isself then
                ModuleCache.SoundManager.play_sound('sgd', path .. "dxsangong.bytes", "dxsangong")
                -- end
            elseif SGDShowCard.showResult.Type == 3 then
                sp = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "sgd_paixing_hunsangong")
                -- if isself then
                ModuleCache.SoundManager.play_sound('sgd', path .. "hsangong.bytes", "hsangong")
                -- end
            end

            item = ModuleCache.ViewUtil.InitGameObject("sgd/module/table/sgd_liangpai.prefab", "SGD_Liangpai",
                       playerUI.cardtypeobj)
            if playerUI.root.transform.parent.gameObject.name ~= "1" then
                item.transform.localScale = Vector3.New(0.5, 0.5, 1)
            end
            ModuleCache.ComponentUtil.SafeSetActive(item, true)

            local CachedComponents = {}
            local ComponentCache = ModuleCache.ComponentManager.GetComponentWithPath(item, "", "ComponentCache")
            if ComponentCache ~= nil then
                ComponentCache:SetCacheToLua(CachedComponents)
            end

            CachedComponents["paixing"].sprite = sp

        elseif SGDShowCard.showResult.Type == 6 then
            item = ModuleCache.ViewUtil.InitGameObject("sgd/module/table/sgd_liangpai_zz.prefab", "SGD_Liangpai_zz",
                       playerUI.cardtypeobj)
            if playerUI.root.transform.parent.gameObject.name ~= "1" then
                item.transform.localScale = Vector3.New(0.5, 0.5, 1)
            end
            -- if isself then
            ModuleCache.SoundManager.play_sound('sgd', path .. "zhizun.bytes", "zhizun")
            -- end
            ModuleCache.ComponentUtil.SafeSetActive(item, true)
        end

        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, true)

    end

end

function sgdtable_view:RefreshCountdown(Countdown)

    local num = tonumber(Countdown.cd)
    if num then
        self.CDObjTxt.text = "开始倒计时:" .. Countdown.cd
        self.clocktxt.text = Countdown.cd
    else

        ModuleCache.ComponentUtil.SafeSetActive(self.CDObj, Countdown.cd ~= "")
        self.CDObjTxt.text = Countdown.cd
        local cs = string.split(Countdown.cd, ":")
        if #cs > 1 then
            self.clocktxt.text = cs[2]
        end

    end

end

function sgdtable_view:RefreshPointsRemain(PointsRemain)
    for i = 1, #PointsRemain.items do
        local playerUI = self:GetPlayer(PointsRemain.items[i].pcode)
        if playerUI ~= nil then
            playerUI.goldText.text = tostring(PointsRemain.items[i].points)
        end
    end

end

function sgdtable_view:SGDJiesuan(SGDJiesuan)

    self.betList = {}

    local items = SGDJiesuan.items
    self.jiesuancoroutine = coroutine.start(function(items)
        coroutine.wait(1)
        local winpcode = {}
        local mywin = false
        for i = 1, #items do
            local playerUI = self:GetPlayer(items[i].pcode)
            if playerUI ~= nil then
                if items[i].points >= 0 then
                    playerUI.goldanitxt.font = self.WinFont
                    playerUI.goldanitxt.text = "+" .. tostring(items[i].points) .. "元"
                else
                    playerUI.goldanitxt.font = self.LoseFont
                    playerUI.goldanitxt.text = "" .. tostring(items[i].points) .. "元"
                end

                if playerUI.goldlist == nil then
                    playerUI.goldlist = {}
                    for i = 1, self.goldcopymaxnum do
                        local item = ModuleCache.ComponentUtil.InstantiateLocal(self.goldcopy, self.goldcopy.transform
                                         .parent.gameObject)
                        item.transform:Rotate(Vector3.New(0, 0, math.random(-180, 180)))
                        table.insert(playerUI.goldlist, item)
                    end
                end

                local count = #playerUI.goldlist
                local Seq = DOTween.Sequence()
                local t = 0
                for i = 1, count do
                    playerUI.goldlist[i].transform.position = playerUI.root.transform.position
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldlist[i], true)

                    ModuleCache.ComponentUtil.SafeSetActive(GetComponentWithPath(playerUI.goldlist[i], "ani",
                                                                ComponentTypeName.Transform).gameObject, false)
                    ModuleCache.ComponentUtil.SafeSetActive(GetComponentWithPath(playerUI.goldlist[i], "icon",
                                                                ComponentTypeName.Transform).gameObject, true)

                    self.goldcenter.transform.localPosition =
                        Vector3.New(math.random(-150, 150), math.random(-140, 20), 0)
                    local targetp = self.goldcenter.transform.position
                    Seq:Insert(t, playerUI.goldlist[i].transform:DOMove(targetp, 0.5))
                    t = t + 0.01
                    table.insert(self.betList, playerUI.goldlist[i])
                end
                ModuleCache.SoundManager.play_sound("sgd", "sgd/sound/coin_2.bytes", "coin_2")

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

                if index ~= nowindex or j==1 then
                    needplaycoin = true
                    t=(nowindex-1)*0.05
                end

                index = nowindex
                if index > winplayercount then
                    index = winplayercount
                end
                Seq:Insert(t, self.betList[j].transform:DOMove(winplayerui[index].headImage.transform.position, 0.5)
                    :SetEase(DG.Tweening.Ease.Linear))
                Seq:InsertCallback(t, function()
                    ModuleCache.ComponentUtil.SafeSetActive(GetComponentWithPath(self.betList[j], "ani",
                                                                ComponentTypeName.Transform).gameObject, true)
                    ModuleCache.ComponentUtil.SafeSetActive(GetComponentWithPath(self.betList[j], "icon",
                                                                ComponentTypeName.Transform).gameObject, false)
                    if needplaycoin then
                        ModuleCache.SoundManager.play_sound("sgd", "sgd/sound/wincoin.bytes", "wincoin")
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
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldaniroot, true)
                    playerUI.goldText.text = tostring(items[i].pointsRemain)
                    if items[i].xifen > 0 then
                        playerUI.xifentxt.text = "" .. items[i].xifen
                    end

                end
            end

            self.betList = {}

            -- self.hidegoldanirootcoroutine = coroutine.start(function()
            --    coroutine.wait(2)
            --    for i = 1, #items do
            --        local playerUI = self:GetPlayer(items[i].pcode)
            --        if playerUI ~= nil then
            --            if playerUI.goldaniroot then
            --                ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldaniroot, false)
            --            end
            --            --  ModuleCache.ComponentUtil.SafeSetActive(playerUI.xifenobj, false)
            --        end
            --    end
            -- end)

        end)

    end, items)

end

function sgdtable_view:OnGetSGDCardsStatusList(SGDCardsStatusList)

    local n = #SGDCardsStatusList.items

    for k = 1, n do

        if SGDCardsStatusList.items[k].nr and SGDCardsStatusList.items[k].nr ~= "" and SGDCardsStatusList.items[k].nr ~=
            json.null then

            local SGDShowCard = {}
            SGDShowCard.pcode = SGDCardsStatusList.items[k].pcode
            SGDShowCard.showResult = SGDCardsStatusList.items[k].nr
            self:OnGetSGDShowCard(SGDShowCard)

        else

            local playerUI = self:GetPlayer(SGDCardsStatusList.items[k].pcode)
            if playerUI ~= nil then
                if string.tostring(SGDCardsStatusList.items[k].hc) == "" then
                    for i = 1, #playerUI.cards do
                        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cards[i].gameObject, false)
                    end
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.chipobj, false)
                else
                    local cs = string.split(tostring(SGDCardsStatusList.items[k].hc), ",")
                    for i = 1, #playerUI.cards do
                        playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, cs[i])
                        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cards[i].gameObject, true)
                    end
                end
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, false)
                self.chipslidertxt.text = ""
                if playerUI.goldaniroot then
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldaniroot, false)
                end

                ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, SGDCardsStatusList.items[k].rd and not SGDCardsStatusList.items[k].rp)

            end
        end

    end

end

function sgdtable_view:OnClickTanpai()

    local msg = {}
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(SGD_Static_Data.Message_ID.CMD_CAST_SGDTanpai,
            json.encode(CardMessageManager.GetBaseMsg(msg)))
    end

end

function sgdtable_view:OnGetSGDShowTanpai()
    if not self.mystatusdata.watchstatus and not self.mystatusdata.isNeedSitDown then
        ModuleCache.ComponentUtil.SafeSetActive(self.tanpaibtn, true)
    end
end

function sgdtable_view:CMD_CAST_ZJHRoundEnd_Cast(data)

end

function sgdtable_view:RefreshRoundFinish(RoundFinish)
    -- self.zongzhuTxt.text = "0"
end

function sgdtable_view:RefreshPlayerStatus(PlayerStatus)
    local playerUI = self:GetPlayer(PlayerStatus.pc)
    if playerUI ~= nil then
        if not PlayerStatus.ol and not playerUI.offlineObj.activeSelf then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(
                playerUI.PositionStatus.un .. " 离线了...")
        elseif PlayerStatus.ol and playerUI.offlineObj.activeSelf then

            local pname = playerUI.PositionStatus.un
            if playerUI.PositionStatus.uid == Const.Username then
                pname = "您"
            end
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(pname .. " 回到了房间...")
        end

        ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj, not PlayerStatus.ol)
        if not PlayerStatus.rp then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, PlayerStatus.readystatus == 1)
        else
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, false)
        end

        if PlayerStatus.pc == self.myPCode and not PlayerStatus.rp then
        end

        if PlayerStatus.pc == self.myPCode then
            ModuleCache.ComponentUtil.SafeSetActive(self.readyButon, not PlayerStatus.rd)
        end

    end

end

function sgdtable_view:ShowPlayerInfo(obj)

    for i = 1, #self.playerList do

        if self.playerList[i].headImage.gameObject == obj then
            ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].playerInfoBg, true)
            break
        end
    end

end

local cardoldpos
local curdragcard
local dragedcards = {}

function sgdtable_view:on_update(obj, arg)

    for i = 1, #self.playerList do
        self.playerList[i].AnimationController:Update()
    end

    if Time.realtimeSinceStartup - self.lastUpdateTime > 5 then
        self.lastUpdateTime = Time.realtimeSinceStartup
        self:RefreshPowerandXinhao()
        self:ShowBatteryAndTimeInfo()
    end
end

function sgdtable_view:RefreshPowerandXinhao()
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
            -- self.xinhaoimg.fillAmount = xinhaoqingdu / 4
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

function sgdtable_view:ShowTableInfo()
    ModuleCache.ComponentUtil.SafeSetActive(self.tableinforoot, true)
end

function sgdtable_view:CloseTableInfo()
    ModuleCache.ComponentUtil.SafeSetActive(self.tableinforoot, false)
end

function sgdtable_view:GetBaseMsg(msg)
    msg.sm = 0
    msg.nic = false
    return msg
end

function sgdtable_view:get_split_inter(num)
    local tb = {}
    repeat
        table.insert(tb, num % 10)
        num = math.floor(num / 10)
    until (num == 0)
    return tb
end

function sgdtable_view:ShowPlayerBq(index, bIndex) ---玩家表情显示
    local playerUI = self:GetPlayer(index) -- self.playerList[1]
    local sps = {}
    local list = string.split(SGD_Static_Data.BqConfig[bIndex], ",")
    local count = list[2]
    for i = 1, count do
        local spName = 'desk_bq' .. bIndex .. '_' .. i
        sps[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(bqIconAtlasPath, spName)
    end
    playerUI.AnimationController:PlayAnimation(1, sps, true, true, 0.13, 2.3, 0.8, false)

    local sex = playerUI.PositionStatus.sex
    local path = sex == 2 and "public/sound/biaoqing/female/" or "public/sound/biaoqing/male/"
    local randindex = 1
    local soundnum = string.split(SGD_Static_Data.REExpressionConfig[bIndex], ",")[2]
    local randindex = math.random(1, soundnum)
    local soundName = "biaoqing" .. bIndex .. "_" .. randindex
    path = path .. soundName .. ".bytes"
    ModuleCache.SoundManager.play_sound('public', path, soundName)
end

function sgdtable_view:InitYYContent()
    local Str = SGD_Static_Data.KuaiJieYu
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

function sgdtable_view:ShowPlayerSaid(index, sIndex) ---玩家快捷语显示
    local playerUI = self:GetPlayer(index)

    local sex = playerUI.PositionStatus.sex
    local path = ""
    if sex == 2 then
        path = "public/sound/biaoqing/female/"
    else
        path = "public/sound/biaoqing/male/"
    end
    local soundName = tostring(sIndex)
    ModuleCache.SoundManager.play_sound('public', path .. soundName .. ".bytes", soundName)

    local sText = ModuleCache.ComponentManager.GetComponentInChildren(playerUI.yyBg, ComponentTypeName.Text)
    sText.text = SGD_Static_Data.KuaiJieYu[sIndex]
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.yyBg, true)
    coroutine.start(function()
        coroutine.wait(2)
        local canvas = ModuleCache.ComponentManager.GetComponent(playerUI.yyBg, ComponentTypeName.CanvasGroup)
        DoTweenBridge.DOFade(canvas, 0, 0.8):OnComplete(function()
            playerUI.yyBg:SetActive(false)
            canvas.alpha = 1
        end)
    end)
end

function sgdtable_view:Showaddchipwnd(show)
    ModuleCache.ComponentUtil.SafeSetActive(self.addchipobj, show)

end

function sgdtable_view:OnAddChipSliderChange(index)

    for i = 1, #self.addchipdata do
        if i == index + 1 then
            self.addchipshowtxt.text = self.addchipdata[i].text
            ModuleCache.ComponentUtil.SafeSetActive(self.addchipdata[i].gameObject, false)
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.addchipdata[i].gameObject, true)

        end

    end

end

function sgdtable_view:OnClickAddChipBtns()
    local AddChips = {}
    AddChips.cc = self.addchipdata[self.addchipslider.value + 1].text
    AddChips.pcode = self.myPCode
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(SGD_Static_Data.Message_ID_REQUEST.CMS_REQUEST_AddChips,
            json.encode(self:GetBaseMsg(AddChips)))
    end
end

function sgdtable_view:ShowBatteryAndTimeInfo()
    self.timeText.text = os.date("%H:%M", os.time())

    local batteryValue = ModuleCache.GameSDKInterface:GetCurBatteryLevel()
    batteryValue = batteryValue / 100
    self.batteryImage.fillAmount = batteryValue
end

-- 播放语音
function sgdtable_view:Playvoice(data)
    local playerUI = self:GetPlayer(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, true)
    end
end

function sgdtable_view:Onvoicestop(data)
    local playerUI = self:GetPlayer(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, false)
    end
end

function sgdtable_view:on_destroy()
    if self.jiesuancoroutine then
        coroutine.stop(self.jiesuancoroutine)
    end
    if self.hidegoldanirootcoroutine then
        coroutine.stop(self.hidegoldanirootcoroutine)
    end
end

return sgdtable_view
