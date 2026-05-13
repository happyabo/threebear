local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class goldflower_table_view
local goldflower_table_view = Class('goldflower_table_view', View)
local stringutil = require('util.string_util')
local ModuleCache = ModuleCache
local Manager = require("manager.function_manager")
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local GameObject = UnityEngine.GameObject
local AnimationController = require('package.public.model.TheAnimationController')
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
local atlasPath = "goldflower/module/table/goldflower_table.atlas"
local cardatlasPath = "goldflower/module/table/goldflower_tablecards.atlas"
local flipcardsatlasPath = "goldflower/module/table/goldflower_tableflipcards.atlas"
local publicAtlasPath = "public/module/public/public_public.atlas"

local string = string
local json = require("cjson")
local DOTween = DG.Tweening.DOTween
local Sequence = DOTween.Sequence()
local Color = UnityEngine.Color
local Screen = UnityEngine.Screen
local goldflower_Static_Data = require('package.goldflower.model.goldflower_static_data')
local AvatarTimeController = require('package.goldflower.model.AvatarTimeController')
local AssetBundleManager = LuaBridge.AssetBundleManager.instance

function goldflower_table_view:initialize(...)
    -- 初始View
    View.initialize(self, "goldflower/module/table/goldflower_table.prefab", "GoldFlower_Table", 1)

    self.GenzhuNum = 0

    self.timeText = GetComponentWithPath(self.root, "bj/top_right/HardwareInfoBG/Time", ComponentTypeName.Text)
    self.batteryImage = GetComponentWithPath(self.root, "bj/top_right/HardwareInfoBG/Battery/value",
                            ComponentTypeName.Image)

    self.closeBtn = self.CachedComponents["closeBtn"]

    self.zongzhuTxt = GetComponentWithPath(self.root, "bj/topChips/zongzhu/total", ComponentTypeName.Text)
    self.zongzhuTxt.text = ""
    self.dizhuTxt = GetComponentWithPath(self.root, "bj/topChips/dizhu/di", ComponentTypeName.Text)
    self.genzhuTxt = GetComponentWithPath(self.root, "bj/topChips/genzhu/follow", ComponentTypeName.Text)

    self.startBtn = GetComponentWithPath(self.root, "bj/startBtn", ComponentTypeName.Transform).gameObject

    self.readyButon = GetComponentWithPath(self.root, "bj/readyBtn", ComponentTypeName.Transform).gameObject
    self.CDObj = GetComponentWithPath(self.root, "bj/CD", ComponentTypeName.Transform).gameObject
    self.CDObjTxt = GetComponentWithPath(self.root, "bj/CD/CDtx", ComponentTypeName.Text)
    self.BetCopy = GetComponentWithPath(self.root, "bj/bet", ComponentTypeName.Transform).gameObject
    self.BetRoot = GetComponentWithPath(self.root, "bj/BetRoot", ComponentTypeName.Transform).gameObject
    self.PkPanel = GetComponentWithPath(self.root, "bj/PkPanel", ComponentTypeName.Transform).gameObject
    self.CardCopy = GetComponentWithPath(self.root, "bj/Card", ComponentTypeName.Transform).gameObject
    self.CardParent = GetComponentWithPath(self.root, "bj/cardParent", ComponentTypeName.Transform).gameObject

    self.ShufflingCardsPanel =
        GetComponentWithPath(self.root, "bj/ShufflingView", ComponentTypeName.Transform).gameObject

    self.BtnGiveup = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnGiveup", ComponentTypeName.Button)
    self.BtnCheck = GetComponentWithPath(self.root, "bj/btnCheck", ComponentTypeName.Button)
    self.BtnPK = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnPK", ComponentTypeName.Button)
    self.BtnFollow = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnFollow", ComponentTypeName.Button)
    self.BtnFollowTxt = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnFollow/Text", ComponentTypeName.Text)
    self.BtnAllChip = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnAll", ComponentTypeName.Button)
    self.BtnAddChip = GetComponentWithPath(self.root, "bj/rightBtnGroup/btnAdd", ComponentTypeName.Button)
    self.RoomNumTxt = self.CachedComponents["RoomNumTxt"]

    self.roundText = self.CachedComponents["roundText"]

    self.GO_VS = GetComponentWithPath(self.root, "bj/VSEffect/style0", ComponentTypeName.Transform).gameObject
    self.GO_LeftWin = GetComponentWithPath(self.root, "bj/VSEffect/style2", ComponentTypeName.Transform).gameObject
    self.GO_RightWin = GetComponentWithPath(self.root, "bj/VSEffect/style1", ComponentTypeName.Transform).gameObject

    self.GO_VSLeftRoot =
        GetComponentWithPath(self.root, "bj/VSEffect/style0/left/root", ComponentTypeName.Transform).gameObject

    self.GO_VSRightRoot =
        GetComponentWithPath(self.root, "bj/VSEffect/style0/right/root", ComponentTypeName.Transform).gameObject
    self.GO_VSWinObj = GetComponentWithPath(self.root, "bj/VSEffect/style0/win", ComponentTypeName.Transform).gameObject
    self.GO_VSLoseObj =
        GetComponentWithPath(self.root, "bj/VSEffect/style0/lose", ComponentTypeName.Transform).gameObject
    self.GO_VSPingObj = GetComponentWithPath(self.root, "bj/VSEffect/style0/pin", ComponentTypeName.Transform).gameObject

    self.ClosePKWndBtn =
        GetComponentWithPath(self.root, "bj/PkPanel/bg/Btn_Close", ComponentTypeName.Transform).gameObject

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
    for i = 1, 6 do
        local obj = GetComponentWithPath(self.root, "bj/PlayerRoot/player" .. i, ComponentTypeName.Transform).gameObject
        local player = {}
        self:InitPlayer(player, obj, i)
        self.playerList[i] = player
    end
    self.pkplayerList = {}
    for i = 1, 6 do
        local obj = GetComponentWithPath(self.root, "bj/PkPanel/bg/player" .. i, ComponentTypeName.Transform).gameObject
        local player = {}
        self:InitPKPlayer(player, obj)
        self.pkplayerList[i] = player
    end
    self.betList = {}
    self.addchipbtnList = {}
    self.compareFlag = false

    self.ShufflingCard = {}

    self.ShufflingCard.obj =
        GetComponentWithPath(self.ShufflingCardsPanel, "CardParent", ComponentTypeName.Transform).gameObject
    self.ShufflingCard.rect = GetComponentWithPath(self.ShufflingCardsPanel, "CardParent",
                                  ComponentTypeName.RectTransform)
    self.ShufflingCard.parentBeginPos = Vector2.New(0, -1500)
    self.ShufflingCard.parentTargetPos = Vector2.New(0, -220)
    self.ShufflingCard.SFCards = {}
    for i = 1, 3 do
        local rect = GetComponentWithPath(self.ShufflingCardsPanel, "CardParent/card_" .. i,
                         ComponentTypeName.RectTransform)
        self.ShufflingCard.SFCards[i] = rect
    end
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

    self.startgameani = GetComponentWithPath(self.root, "bj/startani", ComponentTypeName.Transform).gameObject
    self.zhuangani = GetComponentWithPath(self.root, "bj/zhuangani", ComponentTypeName.Transform).gameObject

    self.roundend = GetComponentWithPath(self.root, "bj/RoundEnd", ComponentTypeName.Transform).gameObject

    self.roundtxt = GetComponentWithPath(self.root, "bj/topChips/Text", ComponentTypeName.Text)
    self.roundtxt.text = ""

    self.addchipobj = self.CachedComponents["addchipobj"]
    self.closeaddchipbtn = self.CachedComponents["closeaddchipbtn"]
    self.addchipslider = self.CachedComponents["addchipslider"]
    self.addchipitemroot = self.CachedComponents["addchipitemroot"]
    self.addchipitemcopy = self.CachedComponents["addchipitemcopy"]
    self.addchipbtn = self.CachedComponents["addchipbtn"]

    self.addchipquedingbtn = self.CachedComponents["addchipquedingbtn"]

    self.addchipshowtxt = self.CachedComponents["addchipshowtxt"]

    self.addchipslider.onValueChanged:AddListener(function(value)
        self:OnAddChipSliderChange(value)
    end)

    self.addchipdata = {}

    self:BqToggleValueChanged()
    self:InitYYContent()
end

function goldflower_table_view:BqToggleValueChanged()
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

function goldflower_table_view:on_view_show()
end

function goldflower_table_view:InitPlayer(player, obj, index)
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

    player.zhuangObj = GetComponentWithPath(obj, "head/zhuang", ComponentTypeName.Transform).gameObject

    player.chipobj = GetComponentWithPath(obj, "chip", ComponentTypeName.Transform).gameObject
    player.AvatarTimeControllerObj =
        GetComponentWithPath(obj, "head/AvatarParticle", ComponentTypeName.Transform).gameObject
    player.CurrGoldText = GetComponentWithPath(obj, "chip/chiptxt", ComponentTypeName.Text)
    player.CurrGoldText.text = ""
    player.cardsrootObj = GetComponentWithPath(obj, "show_cards", ComponentTypeName.Transform).gameObject

    player.cards = {}
    for i = 1, 3 do
        player.cards[i] = GetComponentWithPath(obj, "show_cards/Card" .. i, ComponentTypeName.Image)
        ModuleCache.ComponentUtil.SafeSetActive(player.cards[i].gameObject, false)
    end

    local maskimg = GetComponentWithPath(obj, "head/AvatarParticle/Image", ComponentTypeName.Image)
    local particle = GetComponentWithPath(obj, "head/AvatarParticle/particleParent", ComponentTypeName.RectTransform)

    local tvText = GetComponentWithPath(obj, "head/AvatarParticle/Image/Text", ComponentTypeName.Text)
    player.AvatarTimeController = AvatarTimeController:new(player.AvatarTimeControllerObj, 20, maskimg, particle,
                                      tvText, false, 70, 93)
    player.cardstateimg = GetComponentWithPath(obj, "show_cards/ImgState", ComponentTypeName.Image)
    player.cardtypeimg = GetComponentWithPath(obj, "show_cards/Cardtype/bg/paixing", ComponentTypeName.Image)
    player.cardtypeobj = GetComponentWithPath(obj, "show_cards/Cardtype", ComponentTypeName.Transform).gameObject

    ModuleCache.ComponentUtil.SafeSetActive(player.cardstateimg.gameObject, false)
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
    player.back = GetComponentWithPath(obj, "head/back", ComponentTypeName.Transform).gameObject
    player.isnullplayer = false -- 是否是空的玩家

    player.winaniobj = GetComponentWithPath(obj, "head/WinBg", ComponentTypeName.Transform).gameObject

    player.xifenobj = GetComponentWithPath(obj, "show_cards/xifen", ComponentTypeName.Transform).gameObject
    player.xifentxt = GetComponentWithPath(obj, "show_cards/xifen/bg/fen", ComponentTypeName.Text)

    player.voiceani = GetComponentWithPath(obj, "Public_LiaoTian", ComponentTypeName.Transform).gameObject

    ModuleCache.ComponentUtil.SafeSetActive(player.xifenobj, false)

    self:ShowNullSit(player)
end

function goldflower_table_view:InitPKPlayer(player, obj)
    player.root = obj
    player.GO_Select = GetComponentWithPath(obj, "Playerani", ComponentTypeName.Transform).gameObject
end

function goldflower_table_view:GetPlayer(pcode)
    for i = 1, #self.playerList do
        if self.playerList[i].pcode == pcode then
            return self.playerList[i]
        end
    end
    return nil

end

function goldflower_table_view:GetPKPlayer(pcode)
    for i = 1, #self.pkplayerList do
        if self.pkplayerList[i].pcode == pcode then
            return self.pkplayerList[i]
        end
    end
    return nil

end

-- 重置玩家位置
function goldflower_table_view:ResetPlayers(data)
    if self.bResetPlayer then
        return
    end
    local limitPlayer = data.lpc -- 限制玩家数量
    
    local nCount = #self.playerList
    if #self.playerList == 6 and limitPlayer < nCount then -- 需要空位
        -- 先隐藏所有节点
        for i = 1, nCount do
            self.playerList[i].root:SetActive(false)
        end
        local temp = {} -- 缓存
        local pktemp = {}

        if limitPlayer == 2 then -- 十三水有2人3人4人特殊处理
            temp[1] = self.playerList[1]
            temp[2] = self.playerList[4]

            pktemp[1] = self.pkplayerList[1]
            pktemp[2] = self.pkplayerList[4]
        elseif limitPlayer == 4 then
            temp[1] = self.playerList[1]
            temp[2] = self.playerList[2]
            temp[3] = self.playerList[4]
            temp[4] = self.playerList[6]

            pktemp[1] = self.pkplayerList[1]
            pktemp[2] = self.pkplayerList[2]
            pktemp[3] = self.pkplayerList[4]
            pktemp[4] = self.pkplayerList[6]

        elseif limitPlayer == 6 then
            temp[1] = self.playerList[1]
            temp[2] = self.playerList[2]
            temp[3] = self.playerList[3]
            temp[4] = self.playerList[4]
            temp[5] = self.playerList[5]
            temp[6] = self.playerList[6]

            pktemp[1] = self.pkplayerList[1]
            pktemp[2] = self.pkplayerList[2]
            pktemp[3] = self.pkplayerList[3]
            pktemp[4] = self.pkplayerList[4]
            pktemp[5] = self.pkplayerList[5]
            pktemp[6] = self.pkplayerList[6]
        end
        for i = 1, #temp do
            temp[i].root:SetActive(true)
        end
        self.playerList = temp

        self.pkplayerList = pktemp
    end

    self.bResetPlayer = true
end

function goldflower_table_view:RefreshPlayer(player)

    local playerUI = self:GetPlayer(player.pcode)
    local pkplayer = self:GetPKPlayer(player.pcode)
    if playerUI ~= nil then
        playerUI.PositionStatus = player
        pkplayer.PositionStatus = player
        if player.uid == nil or player.uid == "" then

            self:ShowNullSit(playerUI)
        else
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.headroot, true)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.back, true)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.chipobj, true)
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

function goldflower_table_view:HidePlayer(player)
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
function goldflower_table_view:ShowNullSit(playerUI)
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
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.zhuangObj, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.chipobj, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.back, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardstateimg.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, false)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.headroot, false)

    for i = 1, #playerUI.cards do
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.cards[i].gameObject, false)
    end
end

function goldflower_table_view:RefreshRoomInfo(eventData)
    self.mRoomInfo = eventData
    self.RoomNumTxt.text = "房号:" .. eventData.rn
    self.roundText.text = eventData.rdn .. "-" .. eventData.rdl
    -- self.roomInfoDialogTxt.text = eventData.rdd

    self.dizhuTxt.text = eventData.rate

    ModuleCache.ComponentUtil.SafeSetActive(self.lockobj, eventData.leagueinfo["ipr"])
    local op = json.decode(eventData.leagueinfo["leaguetableop"])
    self.difen.text = "x" .. op.basechip

    local str = ""

    str = str .. "人数: " .. op.maxnum .. "人  "
    str = str .. "底分: " .. op.basechip .. "  "
    str = str .. "准入: " .. op.inchip .. "  "
    str = str .. "踢出: " .. op.outchip .. "\n"

    str = str .. "玩法: " .. self.modelData.GetChildGameName(eventData.leagueinfo["sgi"]) .. "  "
    str = str .. "局数: " .. op.maxinning .. "局  "

    str = str .. "跟注次数: "
    local genzhucishu = string.sub(op.playingmethod, 6, 6)
    if genzhucishu == "1" then
        str = str .. "10次\n"
        self.GenzhuNum = 10
    elseif genzhucishu == "2" then
        str = str .. "15次\n"
        self.GenzhuNum = 15
    else
        str = str .. "20次\n"
        self.GenzhuNum = 20
    end

    str = str .. "玩法选择: "
    local wanfaxuanze = string.sub(op.playingmethod, 3, 3)
    if wanfaxuanze == "1" then
        str = str .. "同花顺奖励5倍底分 "
    end

    wanfaxuanze = string.sub(op.playingmethod, 4, 4)
    if wanfaxuanze == "1" then
        str = str .. "豹子奖励10倍底分\n"
    end

    wanfaxuanze = string.sub(op.playingmethod, 5, 5)
    if wanfaxuanze == "1" then
        str = str .. "散牌235大于AAA "
    elseif wanfaxuanze == "2" then
        str = str .. "散牌235大于所有豹子 "
    end

    wanfaxuanze = string.sub(op.playingmethod, 7, 7)
    if wanfaxuanze == "1" then
        str = str .. "双倍比牌分数\n"
    elseif wanfaxuanze == "0" then
        str = str .. "正常比牌分数\n"
    end

    str = str .. "押注设定: "
    local yazhu = string.sub(op.playingmethod, 1, 1)
    if yazhu == "1" then
        str = str .. "压满=押注X剩余轮数\n"
    elseif yazhu == "2" then
        str = str .. "压满=押注X所有轮数\n"
    else
        str = str .. "压满=双方玩家剩余金币数(较低一方)\n"
    end

    str = str .. "隐私选项: "
    local yinsi = op.forbidip
    if yinsi == 1 then
        str = str .. "禁止同IP玩家同桌   "
    else
        str = str .. "允许同IP玩家同桌   "
    end

    if op.hidehead == 1 then
        str = str .. "隐藏玩家头像"
    else
        str = str .. "显示玩家头像"
    end
    str =op.voicesetting==0 and  str .. "  允许语音聊天  " or str .. "  禁止语音聊天  "

    self.tableinfotxt.text = str

end

function goldflower_table_view:RefreshShowButtons(eventData)

    self.startBtn:SetActive(eventData.ss)

end

function goldflower_table_view:RefreshPlayerCardStatus(PlayerStatus)

    local playerUI = self:GetPlayer(PlayerStatus.pc)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.offlineObj, not PlayerStatus.ol)
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, PlayerStatus.rd and not PlayerStatus.rp)
    end

end

function goldflower_table_view:ShowReadyButton(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.readyButon, isShow)
end

-- 显示庄家位置
function goldflower_table_view:ShowBankerPos(BankerPlayer)

    ModuleCache.ComponentUtil.SafeSetActive(self.startgameani, true)
    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/startgame.bytes', 'startgame')

    coroutine.start(function()
        coroutine.wait(1)
        ModuleCache.ComponentUtil.SafeSetActive(self.startgameani, false)
        local playerUI = self:GetPlayer(BankerPlayer.pcode)
        if playerUI ~= nil then
            self.zhuangani.transform.localPosition = Vector3.New(0, 0, 0)
            ModuleCache.ComponentUtil.SafeSetActive(self.zhuangani, true)
            -- playerUI.zhuangObj.transform.localScale = Vector3.New(10, 10, 1)
            -- playerUI.zhuangObj.transform:DOScale(Vector3.New(1, 1, 1), 0.5)
            self.zhuangani.transform:DOMove(playerUI.zhuangObj.transform.position, 0.5)
            coroutine.wait(0.5)
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.zhuangObj, true)
            ModuleCache.ComponentUtil.SafeSetActive(self.zhuangani, false)

        end

        for i = 1, #self.playerList do
            if self.playerList[i].goldanitxt then
                self.playerList[i].goldanitxt.text = ""
            end
        end
    end)

end

function goldflower_table_view:RefreshChipInfo(ChipInfo)
    self.zongzhuTxt.text = "" .. ChipInfo.tc
end

function goldflower_table_view:RefreshZJHCardsStatus(ZJHCardsStatus)
    local playerUI = self:GetPlayer(ZJHCardsStatus.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.zhuangObj, false)
        playerUI.AvatarTimeController:stopAnim()
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.AvatarTimeControllerObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(self.CDObj, false)
        if ZJHCardsStatus.hcc <= 0 then
            for i = 1, #playerUI.cards do
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.cards[i].gameObject, false)
                if playerUI.cards[i].color ~= Color.white then
                    playerUI.cards[i].color = Color.white
                end
            end
        else
            local cs = {}
            if string.tostring(ZJHCardsStatus.hc) ~= "" then
                cs = string.split(tostring(ZJHCardsStatus.hc), ",")
            end
            for i = 1, ZJHCardsStatus.hcc do
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.cards[i].gameObject, true)
                if cs[i] ~= nil then
                    playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, cs[i])
                else
                    playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "23_back")
                end

            end
        end
        for i = 1, #ZJHCardsStatus.ListChips do
            local bet = {}
            bet.obj = GameObject.Instantiate(self.BetCopy, self.BetRoot.transform)
            bet.img = GetComponentWithPath(bet.obj, "", ComponentTypeName.Image)
            bet.txt = GetComponentWithPath(bet.obj, "Text", ComponentTypeName.Text)
            if ZJHCardsStatus.ListChips[i] == 50 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_50")
            elseif ZJHCardsStatus.ListChips[i] == 40 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_40")
            elseif ZJHCardsStatus.ListChips[i] == 30 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_30")
            elseif ZJHCardsStatus.ListChips[i] == 20 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_20")
            elseif ZJHCardsStatus.ListChips[i] == 10 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_10")
            elseif ZJHCardsStatus.ListChips[i] == 5 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_5")
            elseif ZJHCardsStatus.ListChips[i] == 100 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_100")
            elseif ZJHCardsStatus.ListChips[i] == 200 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_200")
            elseif ZJHCardsStatus.ListChips[i] == 500 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_500")
            elseif ZJHCardsStatus.ListChips[i] == 1000 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_1000")
            elseif ZJHCardsStatus.ListChips[i] == 2000 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_2000")
            elseif ZJHCardsStatus.ListChips[i] == 5000 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_5000")
            elseif ZJHCardsStatus.ListChips[i] == 10000 then
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_10000")
            else
                bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "Lhd_img_100kuai")
                bet.txt.text = ZJHCardsStatus.ListChips[i];

            end
            self.betList[#self.betList + 1] = bet
            bet.obj.transform:Rotate(Vector3.New(0, 0, math.random(-40, 40)))
            bet.obj.transform.localPosition = Vector3.New(math.random(-250, 250), math.random(-60, 60), 0)
            ModuleCache.ComponentUtil.SafeSetActive(bet.obj, true)
        end

        if ZJHCardsStatus.rp then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, false)
        end
        if ZJHCardsStatus.kf == 1 then
            playerUI.cardstateimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "check_status")
        elseif ZJHCardsStatus.kf == -1 then
            playerUI.cardstateimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lose_status")
        elseif ZJHCardsStatus.kf == -2 then
            playerUI.cardstateimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "giveup_status")

        elseif ZJHCardsStatus.kf == 0 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardstateimg.gameObject, false)
        end

        local num = 0;
        for i = 1, #ZJHCardsStatus.ListChips do
            num = num + ZJHCardsStatus.ListChips[i]
        end
        playerUI.CurrGoldText.text = "" .. tostring(num)

        if string.tostring(ZJHCardsStatus.nr) == "" then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, false)
        else
            self:RefreshZJHResult(ZJHCardsStatus.nr)
        end

    end

    ModuleCache.ComponentUtil.SafeSetActive(self.CDObj, false)

end

function goldflower_table_view:RefreshZJHResult(ZJHResult)

    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/liangpai.bytes', 'liangpai')

    local playerUI = self:GetPlayer(ZJHResult.pcode)
    if playerUI ~= nil then
        local cs
        if string.tostring(ZJHResult.cs) ~= "" then
            cs = string.split(tostring(ZJHResult.cs), ",")
        end

        local sex = playerUI.PositionStatus.sex
        local path = ""
        if sex == 2 then
            path = "goldflower/sound/woman/"
        else
            path = "goldflower/sound/man/"
        end

        local isself = (ZJHResult.pcode == self.myPCode)

        for i = 1, #cs do
            playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, cs[i])
        end
        if ZJHResult.pt == 5 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, true)
            playerUI.cardtypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "dang_zhang")

            if isself then
                ModuleCache.SoundManager.play_sound('GoldFlower', path .. "gaopai.bytes", 'gaopai')
            end

        elseif ZJHResult.pt == 6 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, true)
            playerUI.cardtypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "dui_zi")

            if isself then
                ModuleCache.SoundManager.play_sound('GoldFlower', path .. "duizi.bytes", 'duizi')
            end
        elseif ZJHResult.pt == 7 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, true)
            playerUI.cardtypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "shun_zi")

            if isself then
                ModuleCache.SoundManager.play_sound('GoldFlower', path .. "shunzi.bytes", 'shunzi')
            end
        elseif ZJHResult.pt == 8 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, true)
            playerUI.cardtypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "tong_hua")
            if isself then
                ModuleCache.SoundManager.play_sound('GoldFlower', path .. "tonghua.bytes", 'tonghua')
            end
        elseif ZJHResult.pt == 9 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, true)
            playerUI.cardtypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "tong_hua_shun")
            if isself then
                ModuleCache.SoundManager.play_sound('GoldFlower', path .. "tonghuashun.bytes", 'tonghuashun')
            end

        elseif ZJHResult.pt == 10 then
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, true)
            playerUI.cardtypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "bao_zi")
            if isself then
                ModuleCache.SoundManager.play_sound('GoldFlower', path .. "baozi.bytes", 'baozi')
            end
        else
            ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardtypeobj, false)
        end
        playerUI.cardtypeimg:SetNativeSize()
    end

end

function goldflower_table_view:RefreshActionReply(ActionReply)

    local playerUI = self:GetPlayer(ActionReply.pcode)
    if playerUI ~= nil then
        if string.find(ActionReply.param, "look") ~= nil then
            if ActionReply.status == 0 then
                if playerUI.PositionStatus.sex == 2 then
                    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/watch.bytes', 'watch')
                else
                    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/watch.bytes', 'watch')
                end
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardstateimg.gameObject, true)
                playerUI.cardstateimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "check_status")
            end

        end

        if string.find(ActionReply.param, "throw") ~= nil then
            if ActionReply.status == 0 then
                if playerUI.PositionStatus.sex == 2 then
                    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/giveup.bytes', 'giveup')
                else
                    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/giveup.bytes', 'giveup')
                end
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.cardstateimg.gameObject, true)
                playerUI.cardstateimg.sprite = ModuleCache.ViewUtil
                                                   .GetSpriteFromeAssetBundle(atlasPath, "giveup_status")
                ModuleCache.ComponentUtil.SafeSetActive(self.PkPanel, false)

                for i = 1, #playerUI.cards do
                    playerUI.cards[i].color = Color.gray
                end

            end

        end

    end

end

function goldflower_table_view:RefreshCardOperation(CardOperation)

    ModuleCache.ComponentUtil.SafeSetActive(self.BtnGiveup.gameObject, CardOperation.tc)
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnCheck.gameObject, CardOperation.kc)
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnPK.gameObject, CardOperation.ca)
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnFollow.gameObject, CardOperation.fc)
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnAllChip.gameObject, CardOperation.sa)

    if CardOperation.passtime ~= nil then
        self.roundtxt.text = string.format("第%d/%d轮", CardOperation.passtime, self.GenzhuNum)
    else
        self.roundtxt.text = ""
    end

    self.BtnFollowTxt.text = "+" .. tostring(CardOperation.fp)

    self:ClearAddChipBtns()
    if CardOperation.ac then
        if CardOperation.AddChipinfo ~= nil and CardOperation.AddChipinfo.cc ~= "" then

            self.addchipdata = {}

            local cc = string.split(CardOperation.AddChipinfo.cc, ",")
            ModuleCache.ViewUtil.DestroyChilds(self.addchipitemroot)
            local addchipbtn = {}
            addchipbtn.obj = GameObject.Instantiate(self.addchipitemcopy, self.addchipitemroot.transform)
            addchipbtn.txt = GetComponentWithPath(addchipbtn.obj, "", ComponentTypeName.Text)
            addchipbtn.recttsf = GetComponentWithPath(addchipbtn.obj, "", ComponentTypeName.RectTransform)
            addchipbtn.txt.text = tostring(CardOperation.fp)
            addchipbtn.recttsf.anchoredPosition3D = Vector3.New(0, 44, 0)
            local size = (GetComponentWithPath(self.addchipitemroot, "", ComponentTypeName.RectTransform).rect.size.x) /
                             #cc
            ModuleCache.ComponentUtil.SafeSetActive(addchipbtn.obj, true)
            self.addchipslider.maxValue = #cc
            self.addchipdata[1] = addchipbtn.txt
            for i = 1, #cc do
                addchipbtn.obj = GameObject.Instantiate(self.addchipitemcopy, self.addchipitemroot.transform)
                addchipbtn.txt = GetComponentWithPath(addchipbtn.obj, "", ComponentTypeName.Text)
                addchipbtn.recttsf = GetComponentWithPath(addchipbtn.obj, "", ComponentTypeName.RectTransform)
                addchipbtn.txt.text = cc[i]
                addchipbtn.recttsf.anchoredPosition3D = Vector3.New(i * size, 44, 0)
                ModuleCache.ComponentUtil.SafeSetActive(addchipbtn.obj, true)
                self.addchipdata[i + 1] = addchipbtn.txt
            end
            self.addchipslider.value = 1
            self:OnAddChipSliderChange(1)
            ModuleCache.ComponentUtil.SafeSetActive(self.addchipbtn, true)
            self.BtnFollow.transform:SetAsLastSibling()

        end
    end
    self.genzhuTxt.text = tostring(CardOperation.fp)

end

function goldflower_table_view:RefreshChips(Chips)
    self.zongzhuTxt.text = "" .. Chips.tc
    local playerUI = self:GetPlayer(Chips.pcode)
    if playerUI ~= nil then
        playerUI.CurrGoldText.text = tostring(Chips.pc)
        if string.tostring(Chips.cs) == "" then
            self:ThrowOneChip(playerUI, Chips.cp)
        else
            local cs = string.split(tostring(Chips.cs), ",")
            for i = 1, #cs do
                self:ThrowOneChip(playerUI, tonumber(cs[i]));
            end
        end
        ModuleCache.SoundManager.play_sound('goldflower', 'goldflower/sound/addchip.bytes', 'addchip')
        if Chips.od ~= 0 then
            local sex

            if string.find(Chips.pm, "follow") ~= nil then
                if Chips.od == 1 then
                    if playerUI.PositionStatus.sex == 2 then
                        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/follow1.bytes',
                            'follow1')
                    else
                        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/follow1.bytes',
                            'follow1')
                    end
                else
                    if playerUI.PositionStatus.sex == 2 then
                        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/follow2.bytes',
                            'follow2')
                    else
                        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/follow2.bytes',
                            'follow2')
                    end
                end

            elseif string.find(Chips.pm, "add") ~= nil then
                if playerUI.PositionStatus.sex == 2 then
                    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/add.bytes', 'add')
                else
                    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/add.bytes', 'add')
                end
            elseif string.find(Chips.pm, "all") ~= nil then
                if playerUI.PositionStatus.sex == 2 then

                    if math.random(1, 2) == 1 then
                        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/yaman.bytes', 'yaman')
                    else
                        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/yaman2.bytes',
                            'yaman2')
                    end
                else
                    if math.random(1, 2) == 1 then
                        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/yaman.bytes', 'yaman')
                    else
                        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/yaman2.bytes', 'yaman2')
                    end
                end

            end
        end

    end
end

function goldflower_table_view:ThrowOneChip(player, Chipsnum)
    local bet = {}
    bet.obj = GameObject.Instantiate(self.BetCopy, self.BetRoot.transform)
    bet.img = GetComponentWithPath(bet.obj, "", ComponentTypeName.Image)
    bet.txt = GetComponentWithPath(bet.obj, "Text", ComponentTypeName.Text)

    if Chipsnum == 50 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_50")
    elseif Chipsnum == 40 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_40")
    elseif Chipsnum == 30 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_30")
    elseif Chipsnum == 20 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_20")
    elseif Chipsnum == 10 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_10")
    elseif Chipsnum == 5 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_5")
    elseif Chipsnum == 100 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_100")
    elseif Chipsnum == 200 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_200")
    elseif Chipsnum == 500 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_500")
    elseif Chipsnum == 1000 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_1000")
    elseif Chipsnum == 2000 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_2000")
    elseif Chipsnum == 5000 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_5000")
    elseif Chipsnum == 10000 then
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "zjg_chouma_10000")
    else
        bet.img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "Lhd_img_100kuai")
        bet.txt.text = tostring(Chipsnum);

    end

    self.betList[#self.betList + 1] = bet
    bet.obj.transform:Rotate(Vector3.New(0, 0, math.random(-40, 40)))
    bet.obj.transform.position = player.root.transform.position
    DoTweenBridge.DOAnchorPos(bet.img.rectTransform, Vector2.New(math.random(-250, 250), math.random(-60, 60)), 0.2)
    ModuleCache.ComponentUtil.SafeSetActive(bet.obj, true)

end

function goldflower_table_view:RefreshComparePlayers(ComparePlayers)
    self.compareFlag = true
    local cs = string.split(ComparePlayers.pp, ",")
    local playerUI
    local pkplayer
    if #cs == 1 then
        playerUI = self:GetPlayer(tonumber(cs[1]))
        local ComparePlayers = {}
        ComparePlayers.pp = tostring(self.playerList[1].PositionStatus.pcode) .. "," ..
                                tostring(playerUI.PositionStatus.pcode)
        local clientSocket = LuaBridge.ClientSocket.GetInstance()
        if clientSocket ~= nil then
            clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID.CMD_CAST_ComparePlayers,
                json.encode(self:GetBaseMsg(ComparePlayers)))
        end
        self.compareFlag = false
    else
        for i = 1, #self.pkplayerList do
            ModuleCache.ComponentUtil.SafeSetActive(self.pkplayerList[i].GO_Select, false)
        end
        for i = 1, #cs do
            pkplayer = self:GetPKPlayer(tonumber(cs[i]))
            ModuleCache.ComponentUtil.SafeSetActive(pkplayer.GO_Select, true)
        end
        ModuleCache.ComponentUtil.SafeSetActive(self.PkPanel, true)
    end

end

function goldflower_table_view:ChoosePKPlayers(obj)
    for i = 1, #self.pkplayerList do
        if obj == self.pkplayerList[i].GO_Select then

            local ComparePlayers = {}
            ComparePlayers.pp = tostring(self.myPCode) .. "," .. tostring(self.pkplayerList[i].PositionStatus.pcode)
            local clientSocket = LuaBridge.ClientSocket.GetInstance()
            if clientSocket ~= nil then
                clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID.CMD_CAST_ComparePlayers,
                    json.encode(self:GetBaseMsg(ComparePlayers)))
            end
            self:ClosePKWnd();
            return
        end

    end

end

function goldflower_table_view:ClosePKWnd()
    ModuleCache.ComponentUtil.SafeSetActive(self.PkPanel, false)
end

function goldflower_table_view:DisableOptButton()
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnGiveup.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnCheck.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnPK.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnFollow.gameObject, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.BtnAllChip.gameObject, false)

    self:ClearAddChipBtns()
end

function goldflower_table_view:ClearAddChipBtns()

    ModuleCache.ComponentUtil.SafeSetActive(self.addchipbtn, false)

    self:Showaddchipwnd(false)
    -- for i = 1, #self.addchipbtnList do
    --    GameObject.Destroy(self.addchipbtnList[i].obj)
    -- end
    -- self.addchipbtnList = {}

end

function goldflower_table_view:RefreshSendCard(SendCard)
    self.SendCard = SendCard
    local playerUI = self:GetPlayer(SendCard.pcode)
    if playerUI ~= nil then
        if string.tostring(SendCard.cards) == "" then
            playerUI.cards[SendCard.cardsCount].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath,
                                                             "23_back")
            -- local cardobj = GameObject.Instantiate(self.CardCopy,
            --                                       self.CardParent.transform)
            local original = playerUI.cards[SendCard.cardsCount].gameObject
            local oldp = original.transform.position
            original.transform.position = self.CardParent.transform.position
            original.transform.localScale = Vector3.New(0, 0, 0)
            ModuleCache.ComponentUtil.SafeSetActive(original, true)

            local scale = original.transform:DOScale(Vector3.New(1, 1, 1), 0.2);
            local move = original.transform:DOMove(oldp, 0.2);
            local rotate_1 = original.transform:DORotate(Vector3.New(0, -90, 0), 0.1);
            local rotate_2 = original.transform:DORotate(Vector3.New(0, 0, 0), 0.1);

            Sequence:Append(scale)
            Sequence:Insert(0, move)
            ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/deal_card1.bytes', 'deal_card1')
        else
            local cs = string.split(tostring(SendCard.cards), ",")
            if playerUI == self.playerList[1] then
                if SendCard.sm ~= 0 and self.CanShuff == 1 then
                    self.ShufflingCard.IsSingle = false
                    ModuleCache.ComponentUtil.SafeSetActive(self.ShufflingCardsPanel, true)
                    self.ShufflingCard.IsFinish = false
                    local movep = DoTweenBridge.DOAnchorPos(self.ShufflingCard.rect, self.ShufflingCard.parentTargetPos,
                                      1)
                    movep:SetEase(DG.Tweening.Ease.Linear)
                    Sequence:Append(movep)
                    local beginZ = 3
                    for i = 1, #self.ShufflingCard.SFCards do
                        local dorot = self.ShufflingCard.SFCards[i]:DORotate(Vector3.New(0, 0, beginZ - 1.5 * i), 0.05)
                        dorot:SetEase(DG.Tweening.Ease.Linear)
                        Sequence:Append(dorot)
                        local rawimage = GetComponentWithPath(self.ShufflingCard.SFCards[i].gameObject, "",
                                             ComponentTypeName.Image)
                        rawimage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(flipcardsatlasPath, cs[i])
                        rawimage:DOColor(Color.white, 0.2)
                        ModuleCache.ComponentUtil.SafeSetActive(self.ShufflingCard.SFCards[i].gameObject, true)
                    end

                else
                    for i = 1, #playerUI.cards do
                        playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, cs[i])
                    end
                end
            end

        end

    end

end

function goldflower_table_view:RefreshCountdown(Countdown)
    local playerUI = self:GetPlayer(Countdown.pcode)
    if playerUI ~= nil then
        if Countdown.cp == 1 then
            local cs = string.split(string.tostring(Countdown.cd), "|")
            local totalTime = tonumber(cs[1])
            local currTime = totalTime - tonumber(cs[2])
            if playerUI.pcode == self.myPCode then
                ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/daojishi.bytes', 'daojishi')
            end
            playerUI.AvatarTimeController.timeInterval = totalTime;
            playerUI.AvatarTimeController.currTime = currTime;

            ModuleCache.ComponentUtil.SafeSetActive(playerUI.AvatarTimeController.objroot, true)
            playerUI.AvatarTimeController.maskImage.fillClockwise = false
            playerUI.AvatarTimeController.autoExit = true
            playerUI.AvatarTimeController:startAnim()

            if string.tostring(Countdown.cd) ~= "" then
                if Countdown.pcode ~= self.myPCode then
                    ModuleCache.ComponentUtil.SafeSetActive(self.CDObj, true)
                    self.CDObjTxt.text = "等待其他玩家下注"
                else
                    ModuleCache.ComponentUtil.SafeSetActive(self.CDObj, false)
                end
            else
                ModuleCache.ComponentUtil.SafeSetActive(self.CDObj, false)

            end

        else
            ModuleCache.ComponentUtil.SafeSetActive(self.CDObj, string.tostring(Countdown.cd) ~= "")
            if tonumber(Countdown.cd) then
                self.CDObjTxt.text = "游戏开始倒计时:" .. tostring(Countdown.cd)

            else
                self.CDObjTxt.text = tostring(Countdown.cd)
            end

        end
    end
end

function goldflower_table_view:RefreshHandlingPlayer(HandlingPlayer)
    for i = 1, #self.playerList do
        if (self.playerList[i].pcode == HandlingPlayer.pcode) then
            ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].AvatarTimeController.objroot, true)
            self.playerList[i].AvatarTimeController:startAnim()
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].AvatarTimeController.objroot, false)
            self.playerList[i].AvatarTimeController:stopAnim()

        end
    end

end

function goldflower_table_view:RefreshPointsRemain(PointsRemain)
    for i = 1, #PointsRemain.items do
        local playerUI = self:GetPlayer(PointsRemain.items[i].pcode)
        if playerUI ~= nil then
            playerUI.goldText.text = tostring(PointsRemain.items[i].points)
        end
    end

end

function goldflower_table_view:RefreshCompareResult(CompareResult)
    local playerUI = self:GetPlayer(CompareResult.pcode)
    if playerUI ~= nil then

        if playerUI.PositionStatus.sex == 2 then
            ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/cmp.bytes', 'cmp')
        else
            ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/cmp.bytes', 'cmp')
        end
        local cs = string.split(tostring(CompareResult.pp), ",")
        local leftp = self:GetPlayer(tonumber(cs[1]))
        local rightp = self:GetPlayer(tonumber(cs[2]))
        local iswin = CompareResult.iswin

        ModuleCache.ComponentUtil.SafeSetActive(leftp.AvatarTimeControllerObj, false)
        ModuleCache.ComponentUtil.SafeSetActive(rightp.AvatarTimeControllerObj, false)
        local leftcopy = ModuleCache.ComponentUtil.InstantiateLocal(leftp.headroot, self.GO_VSLeftRoot)
        leftcopy.transform.position = leftp.headroot.transform.position
        ModuleCache.ComponentUtil.SafeSetActive(leftp.headroot, false)
        ModuleCache.ComponentUtil.SafeSetActive(leftcopy, true)
        local rightcopy = ModuleCache.ComponentUtil.InstantiateLocal(rightp.headroot, self.GO_VSRightRoot)
        rightcopy.transform.position = rightp.headroot.transform.position
        ModuleCache.ComponentUtil.SafeSetActive(rightp.headroot, false)
        ModuleCache.ComponentUtil.SafeSetActive(rightcopy, true)

        coroutine.start(function(leftp, rightp, iswin)

            ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/showpk.bytes', 'showpk')

            ModuleCache.ComponentUtil.SafeSetActive(self.GO_VS, true)

            leftcopy.transform:DOMove(self.GO_VSLeftRoot.transform.position, 0.8)
            rightcopy.transform:DOMove(self.GO_VSRightRoot.transform.position, 0.8)

            local needplay = false

            local sex = 0

            coroutine.wait(1.5)
            if iswin == 1 then
                ModuleCache.ComponentUtil.SafeSetActive(self.GO_LeftWin, true)
                self.GO_VSWinObj.transform:SetParent(leftcopy.transform)
                self.GO_VSWinObj.transform.localPosition = Vector3.New(0, -63, 0)

                self.GO_VSLoseObj.transform:SetParent(rightcopy.transform)
                self.GO_VSLoseObj.transform.localPosition = Vector3.New(0, -63, 0)

                ModuleCache.ComponentUtil.SafeSetActive(self.GO_VSWinObj, true)
                ModuleCache.ComponentUtil.SafeSetActive(self.GO_VSLoseObj, true)

                if leftp.pcode == self.myPCode then
                    needplay = true
                    sex = leftp.PositionStatus.sex
                end
            elseif iswin == 0 then
                ModuleCache.ComponentUtil.SafeSetActive(self.GO_RightWin, true)
                self.GO_VSWinObj.transform:SetParent(rightcopy.transform)
                self.GO_VSWinObj.transform.localPosition = Vector3.New(0, -63, 0)

                self.GO_VSLoseObj.transform:SetParent(leftcopy.transform)
                self.GO_VSLoseObj.transform.localPosition = Vector3.New(0, -63, 0)

                ModuleCache.ComponentUtil.SafeSetActive(self.GO_VSWinObj, true)
                ModuleCache.ComponentUtil.SafeSetActive(self.GO_VSLoseObj, true)

                if rightp.pcode == self.myPCode then
                    needplay = true
                    sex = rightp.PositionStatus.sex
                end
            else

                local pingobj=ModuleCache.ComponentUtil.InstantiateLocal(self.GO_VSPingObj, rightcopy)
                pingobj.transform.localPosition = Vector3.New(0, -63, 0)
                ModuleCache.ComponentUtil.SafeSetActive(pingobj, true)
                pingobj=ModuleCache.ComponentUtil.InstantiateLocal(self.GO_VSPingObj, leftcopy)
                pingobj.transform.localPosition = Vector3.New(0, -63, 0)
                ModuleCache.ComponentUtil.SafeSetActive(pingobj, true)

            end
            ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/pk.bytes', 'pk')

            coroutine.wait(1)

            if needplay then
                if sex == 2 then
                    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/woman/win.bytes', 'win')
                else
                    ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/man/win.bytes', 'win')

                end

                ModuleCache.SoundManager.play_sound('GoldFlower',
                    'goldflower/sound/' .. sex == 2 and "woman/win.bytes" or "man/win.bytes", 'win')
            end

            coroutine.wait(0.5)
            leftcopy.transform:DOMove(leftp.headroot.transform.position, 0.6)
            rightcopy.transform:DOMove(rightp.headroot.transform.position, 0.6)

            coroutine.wait(0.6)
            ModuleCache.ComponentUtil.SafeSetActive(leftp.headroot, true)
            ModuleCache.ComponentUtil.SafeSetActive(rightp.headroot, true)

            ModuleCache.ComponentUtil.SafeSetActive(self.GO_VS, false)
            ModuleCache.ComponentUtil.SafeSetActive(self.GO_LeftWin, false)
            ModuleCache.ComponentUtil.SafeSetActive(self.GO_RightWin, false)
            if iswin == 1 then
                ModuleCache.ComponentUtil.SafeSetActive(rightp.cardstateimg.gameObject, true)
                rightp.cardstateimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lose_status")
                rightp.isLose = true
                for i = 1, #rightp.cards do
                    rightp.cards[i].color = Color.gray
                end
            elseif iswin == 0 then
                ModuleCache.ComponentUtil.SafeSetActive(leftp.cardstateimg.gameObject, true)
                leftp.cardstateimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lose_status")
                leftp.isLose = true
                for i = 1, #leftp.cards do
                    leftp.cards[i].color = Color.gray
                end
            end

            self.GO_VSWinObj.transform:SetParent(self.GO_VSLeftRoot.transform)
            self.GO_VSLoseObj.transform:SetParent(self.GO_VSLeftRoot.transform)
            Manager.DestroyObject(leftcopy)
            Manager.DestroyObject(rightcopy)

            ModuleCache.ComponentUtil.SafeSetActive(self.GO_VSWinObj, false)
            ModuleCache.ComponentUtil.SafeSetActive(self.GO_VSLoseObj, false)

        end, leftp, rightp, iswin)
    end

end

function goldflower_table_view:RefreshSenCardAnimstatus(CompareResult)
end

function goldflower_table_view:RefreshShuangKouBriefSummary(ShuangKouBriefSummary)
    local items = ShuangKouBriefSummary.items
    self.jiesuancoroutine = coroutine.start(function(items)
        coroutine.wait(1)
        local winpcode ={}
        local mywin=false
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
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldaniroot, true)
                playerUI.goldText.text = tostring(items[i].pointsRemain)
                if items[i].xifen > 0 then
                    playerUI.xifentxt.text = "" .. items[i].xifen
                    ModuleCache.ComponentUtil.SafeSetActive(playerUI.xifenobj, true)
                end

                -- ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/scores.bytes', 'scores')
                if items[i].points > 0 then
                     table.insert(winpcode, items[i].pcode)
                     if  items[i].pcode == self.myPCode then
                        mywin=true
                    end
                end
            end
        end
        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/coin.bytes', 'coin')

        local winplayerui={}

        for i=1,#winpcode do
        table.insert(winplayerui,self:GetPlayer(winpcode[i]))
        end

        local index
        local winplayercount=#winplayerui
        local count=math.floor((#self.betList/winplayercount))
        if winplayercount>0 then
            for j = 1, #self.betList do
                index= math.ceil((j/count))
                if index> winplayercount then
                    index=winplayercount
                end
                self.betList[j].obj.transform:DOMove(winplayerui[index].headImage.transform.position, 1):SetEase(
                    DG.Tweening.Ease.Linear)
            end
        end

        coroutine.wait(0.5)
        for i=1, winplayercount do
            ModuleCache.ComponentUtil.SafeSetActive(winplayerui[i].winaniobj, true)
        end
        

        coroutine.wait(0.5)
        for j = 1, #self.betList do
            Manager.DestroyObject(self.betList[j].obj)
        end
        self.betList = {}

        if mywin then

            ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/pkwin.bytes', 'pkwin')

        else
            ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/shibai.bytes', 'shibai')

        end

        coroutine.wait(1.5)
        for i=1, winplayercount do
            ModuleCache.ComponentUtil.SafeSetActive(winplayerui[i].winaniobj, false)
        end
        coroutine.wait(1.5)

        for i = 1, #items do
            local playerUI = self:GetPlayer(items[i].pcode)
            if playerUI ~= nil then
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.goldaniroot, false)
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.xifenobj, false)
            end
        end

    end, items)

end

function goldflower_table_view:CMD_CAST_ZJHRoundEnd_Cast(data)

    coroutine.start(function()
        ModuleCache.ComponentUtil.SafeSetActive(self.roundend, true)
        ModuleCache.SoundManager.play_sound('GoldFlower', 'goldflower/sound/stopxiazhu.bytes', 'stopxiazhu')
        coroutine.wait(2.7)
        ModuleCache.ComponentUtil.SafeSetActive(self.roundend, false)
    end)
end

function goldflower_table_view:RefreshRoundFinish(RoundFinish)
    self.zongzhuTxt.text = "0"
    for i = 1, #self.playerList do
        ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].AvatarTimeController.objroot, false)
        self.playerList[i].AvatarTimeController:stopAnim()
    end
end

function goldflower_table_view:RefreshPlayerStatus(PlayerStatus)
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

function goldflower_table_view:ShowPlayerInfo(obj)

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

function goldflower_table_view:onBeginDragCard(card)
    cardoldpos = card.localPosition
    curdragcard = card
end

function goldflower_table_view:onEndDrag(obj, arg)
    curdragcard = nil
    if #dragedcards > 1 then
        dragedcards = {}
        coroutine.start(function()
            coroutine.step()
            for i = 1, #self.ShufflingCard.SFCards do
                Sequence:Append(DoTweenBridge.DOAnchorPos(self.ShufflingCard.SFCards[i], Vector2.New(0, -310), 0.05))

            end
            coroutine.wait(0.1)
            for i = 1, #self.ShufflingCard.SFCards do
                coroutine.wait(0.01)
                Sequence:Append(self.ShufflingCard.SFCards[i]:DORotate(Vector3.New(0, 0, 375 - 15 * i), 0.05):SetEase(
                                    DG.Tweening.Ease.InOutCubic))
            end
            coroutine.wait(0.5)
            for i = 1, #self.ShufflingCard.SFCards do
                coroutine.wait(0.01)
                Sequence:Append(self.ShufflingCard.SFCards[i]:DORotate(Vector3.New(0, 0, 375 - 15 * i), 0.05):SetEase(
                                    DG.Tweening.Ease.InOutCubic))
            end
            for i = 1, #self.ShufflingCard.SFCards do
                coroutine.wait(0.01)
                Sequence:Append(self.ShufflingCard.SFCards[i]:DORotate(Vector3.New(0, 0, 0), 0.05):SetEase(
                                    DG.Tweening.Ease.InOutCubic))
            end
            coroutine.wait(0.3)
            Sequence:Append(self.ShufflingCard.rect:DORotate(self.ShufflingCard.parentBeginPos, 0.5))
            coroutine.wait(0.5)
            self:ClosePanel();
        end)
    end
    curdragcard = nil
end

function goldflower_table_view:PlayEndShuffAnima()

    coroutine.step()
    for i = 1, #self.ShufflingCard.SFCards do
        Sequence:Append(DoTweenBridge.DOAnchorPos(self.ShufflingCard.SFCards[i], Vector2.New(0, -310), 0.05))

    end
    coroutine.wait(0.1)
    for i = 1, #self.ShufflingCard.SFCards do
        coroutine.wait(0.01)
        Sequence:Append(self.ShufflingCard.SFCards[i]:DORotate(Vector3.New(0, 0, 375 - 15 * i), 0.05):SetEase(
                            DG.Tweening.Ease.InOutCubic))
    end
    coroutine.wait(0.5)
    for i = 1, #self.ShufflingCard.SFCards do
        coroutine.wait(0.01)
        Sequence:Append(self.ShufflingCard.SFCards[i]:DORotate(Vector3.New(0, 0, 375 - 15 * i), 0.05):SetEase(
                            DG.Tweening.Ease.InOutCubic))
    end
    for i = 1, #self.ShufflingCard.SFCards do
        coroutine.wait(0.01)
        Sequence:Append(self.ShufflingCard.SFCards[i]:DORotate(Vector3.New(0, 0, 0), 0.05):SetEase(
                            DG.Tweening.Ease.InOutCubic))
    end
    coroutine.wait(0.3)
    Sequence:Append(self.ShufflingCard.rect:DORotate(self.ShufflingCard.parentBeginPos, 0.5))
    coroutine.wait(0.5)
    ClosePanel();
end

function goldflower_table_view:ClosePanel()
    local playerUI = self:GetPlayer(self.SendCard.pcode)
    if playerUI ~= nil then
        local cs = string.split(tostring(self.SendCard.cards), ",")
        for i = 1, #playerUI.cards do
            playerUI.cards[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardatlasPath, cs[i])
        end
    end

    self.ShufflingCard.rect.anchoredPosition = self.ShufflingCard.parentBeginPos
    for i = 1, #self.ShufflingCard.SFCards do
        self.ShufflingCard.SFCards[i].anchoredPosition = Vector2.New(0, -310)
    end

    ModuleCache.ComponentUtil.SafeSetActive(self.ShufflingCard.rect.parent.gameObject, false)

end

function goldflower_table_view:onDragCard(pos)
    local addp = (pos * (Screen.width / 1280))
    if curdragcard ~= nil then
        curdragcard.localPosition = cardoldpos + addp
        local isadded = false;
        for i = 1, #dragedcards do
            if dragedcards[i] == curdragcard then
                isadded = true
            end
        end
        if not isadded then
            if math.sqrt(pos.sqrMagnitude) > 40 then
                dragedcards[#dragedcards + 1] = curdragcard
            end
        end

    end
end

function goldflower_table_view:on_update(obj, arg)
    for i = 1, #self.playerList do
        self.playerList[i].AvatarTimeController:Update()
        self.playerList[i].AnimationController:Update()
    end

    if Time.realtimeSinceStartup - self.lastUpdateTime > 5 then
        self.lastUpdateTime = Time.realtimeSinceStartup
        self:RefreshPowerandXinhao()
        self:ShowBatteryAndTimeInfo()
    end
end

function goldflower_table_view:RefreshPowerandXinhao()
    if not ModuleCache.GameManager.isEditor then
        local powernum = ModuleCache.GameSDKInterface:GetCurBatteryLevel()
        self.powerimg.fillAmount = powernum / 100
        local xinhaotype = ModuleCache.GameSDKInterface:GetCurSignalType()
        ModuleCache.ComponentUtil
            .SafeSetActive(self.xinhaoimg.gameObject, xinhaotype ~= "wifi" and xinhaotype ~= "none")
        ModuleCache.ComponentUtil.SafeSetActive(self.wifiimg.gameObject, xinhaotype == "wifi")
        ModuleCache.ComponentUtil.SafeSetActive(self.wuxinhao.gameObject, xinhaotype == "none")
        if xinhaotype == "none" then
            self.xinhaoms.text =  "无信号"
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

function goldflower_table_view:ShowTableInfo()
    ModuleCache.ComponentUtil.SafeSetActive(self.tableinforoot, true)
end

function goldflower_table_view:CloseTableInfo()
    ModuleCache.ComponentUtil.SafeSetActive(self.tableinforoot, false)
end

function goldflower_table_view:GetBaseMsg(msg)
    msg.sm = 0
    msg.nic = false
    return msg
end

function goldflower_table_view:get_split_inter(num)
    local tb = {}
    repeat
        table.insert(tb, num % 10)
        num = math.floor(num / 10)
    until (num == 0)
    return tb
end

function goldflower_table_view:ShowPlayerBq(index, bIndex) ---玩家表情显示
    local playerUI = self:GetPlayer(index) -- self.playerList[1]
    local sps = {}
    local list = string.split(goldflower_Static_Data.BqConfig[bIndex], ",")
    local count = list[2]
    for i = 1, count do
        local spName = 'desk_bq' .. bIndex .. '_' .. i
        sps[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(bqIconAtlasPath, spName)
    end
    playerUI.AnimationController:PlayAnimation(1, sps, true, true, 0.13, 2.3, 0.8, false)

    local sex = playerUI.PositionStatus.sex
    local path = sex == 2 and "public/sound/biaoqing/female/" or "public/sound/biaoqing/male/"
    local randindex = 1
    local soundnum = string.split(goldflower_Static_Data.REExpressionConfig[bIndex], ",")[2]
    local randindex = math.random(1, soundnum)
    local soundName = "biaoqing" .. bIndex .. "_" .. randindex
    path = path .. soundName .. ".bytes"
    ModuleCache.SoundManager.play_sound('public', path, soundName)
end

function goldflower_table_view:InitYYContent()
    local Str = goldflower_Static_Data.KuaiJieYu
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

function goldflower_table_view:ShowPlayerSaid(index, sIndex) ---玩家快捷语显示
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
    sText.text = goldflower_Static_Data.KuaiJieYu[sIndex]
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

function goldflower_table_view:Showaddchipwnd(show)
    ModuleCache.ComponentUtil.SafeSetActive(self.addchipobj, show)

end

function goldflower_table_view:OnAddChipSliderChange(index)

    for i = 1, #self.addchipdata do
        if i == index + 1 then
            self.addchipshowtxt.text = self.addchipdata[i].text
            ModuleCache.ComponentUtil.SafeSetActive(self.addchipdata[i].gameObject, false)
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.addchipdata[i].gameObject, true)

        end

    end

end

function goldflower_table_view:OnClickAddChipBtns()
    local AddChips = {}
    AddChips.cc = self.addchipdata[self.addchipslider.value + 1].text
    AddChips.pcode = self.myPCode
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(goldflower_Static_Data.Message_ID_REQUEST.CMS_REQUEST_AddChips,
            json.encode(self:GetBaseMsg(AddChips)))
    end
end

function goldflower_table_view:ShowBatteryAndTimeInfo()
    self.timeText.text = os.date("%H:%M", os.time())

    local batteryValue = ModuleCache.GameSDKInterface:GetCurBatteryLevel()
    batteryValue = batteryValue / 100
    self.batteryImage.fillAmount = batteryValue
end

-- 播放语音
function goldflower_table_view:Playvoice(data)
    local playerUI = self:GetPlayer(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, true)
    end
end

function goldflower_table_view:Onvoicestop(data)
    local playerUI = self:GetPlayer(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, false)
    end
end

function goldflower_table_view:on_destroy()
    if self.jiesuancoroutine then
        coroutine.stop(self.jiesuancoroutine)
    end
end

return goldflower_table_view
