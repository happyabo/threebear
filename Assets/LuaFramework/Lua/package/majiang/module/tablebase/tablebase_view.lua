local ModuleCache = ModuleCache
local GameObject = UnityEngine.GameObject
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentUtil.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local GameSDKInterface = ModuleCache.GameSDKInterface
local ComponentUtil = ModuleCache.ComponentUtil
local class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local TableBaseView = class('tableBaseView', View)
local PlayerPrefs = UnityEngine.PlayerPrefs
local coroutine = require("coroutine")
local Manager = require("package.public.module.function_manager")
local publicAtlasPath = "public/module/public/public_public.atlas"
local TableCard = require("package.majiang.module.tablebase.tablebase_card")
local DOTween = DG.Tweening.DOTween
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
local MJ_Config = require("package.majiang.module.tablebase.mjconfig")

TableBaseView.class_player_path = "package.majiang.module.tablebase.tablebase_player"

function TableBaseView:initialize(...)
	-- 初始View
	View.initialize(self, "majiang/module/table/mj_table.prefab", "MJ_Table", 1)
	local gameroot = UnityEngine.GameObject.Find("GameRoot")
	self.uiCamera = GetComponentWithPath(gameroot, "Game/UIRoot/UICamera", ComponentTypeName.Camera)

	self.nPlayerCount = 4

	--按钮
	self.btnRule = GetComponentWithPath(self.root, "Infos/rule/btn_roomInfo", ComponentTypeName.Button)	--规则按钮
	self.btnBQ = GetComponentWithPath(self.root, "Buttons/bqBtn", ComponentTypeName.Button)			--表情按钮
	self.voicebtn = GetComponentWithPath(self.root, "Buttons/btn_voice", ComponentTypeName.Button)	--语音按钮
	self.btnSetting = GetComponentWithPath(self.root, "Buttons/btn_set", ComponentTypeName.Button)	--设置按钮
	self.btnReady = GetComponentWithPath(self.root, "Buttons/btn_ready", ComponentTypeName.Button)	--准备按钮
	self.btnStart = GetComponentWithPath(self.root, "Buttons/btn_start", ComponentTypeName.Button)	--开始按钮

	self.objMaiDingDi = GetComponentWithPath(self.root, "MaiDingDi", ComponentTypeName.Transform).gameObject	--卖底顶底root
	self.objMaiDi = GetComponentWithPath(self.root, "MaiDingDi/maidi", ComponentTypeName.Transform).gameObject	--买底
	self.objDingDi = GetComponentWithPath(self.root, "MaiDingDi/dingdi", ComponentTypeName.Transform).gameObject	--买顶
	self.objCancelDi = GetComponentWithPath(self.root, "MaiDingDi/canceldi", ComponentTypeName.Transform).gameObject	--取消买顶买底
	self.txtDiTips = GetComponentWithPath(self.root, "MaiDingDi/Image/Text", ComponentTypeName.Text)	--提示
	

	--房间信息
	self.txtRoomID = GetComponentWithPath(self.root, "Infos/roomInfoBg/roomID", ComponentTypeName.Text)	--房号
	self.txtRoundNum = GetComponentWithPath(self.root, "Infos/roomInfoBg/roundNum", ComponentTypeName.Text)	--局数
	self.txtWanfa = GetComponentWithPath(self.root, "Center/txtWanFa", ComponentTypeName.Text)	--玩法
	self.txtWanfaDetail = GetComponentWithPath(self.root, "roomInfoPannel/bg/info", ComponentTypeName.Text)	--玩法

	--房间买顶底信息
	self.txtLaoZhuang = GetComponentWithPath(self.root, "Infos/rule/1", ComponentTypeName.Text)	--玩法
	self.txtDiShu = GetComponentWithPath(self.root, "Infos/rule/2", ComponentTypeName.Text)	--玩法
	self.txtMaiDi = GetComponentWithPath(self.root, "Infos/rule/3", ComponentTypeName.Text)	--玩法
	self.txtDingDi = GetComponentWithPath(self.root, "Infos/rule/4", ComponentTypeName.Text)	--玩法

	--电量 信号 时间
	self.timeText = GetComponentWithPath(self.root, "Infos/HardwareInfoBG/Time", ComponentTypeName.Text)
    self.xinhaoimg = GetComponentWithPath(self.root, "Infos/HardwareInfoBG/battery_bg/4g", ComponentTypeName.Image)
    self.wifiimg = GetComponentWithPath(self.root, "Infos/HardwareInfoBG/battery_bg/wifi", ComponentTypeName.Image)
    self.powerimg = GetComponentWithPath(self.root, "Infos/HardwareInfoBG/Battery/value", ComponentTypeName.Image)
	self.xinhaoms = GetComponentWithPath(self.root, "Infos/HardwareInfoBG/battery_bg/ms", ComponentTypeName.Text)
	
	--中间的方向盘
	self.rtranPosition = GetComponentWithPath(self.root, "Center/Point", ComponentTypeName.RectTransform)
	self.objDirect = {}	--1东, 2南, 3西, 4北
	self.objDirect[1] = GetComponentWithPath(self.rtranPosition.gameObject, "e", ComponentTypeName.Transform).gameObject
	self.objDirect[2] = GetComponentWithPath(self.rtranPosition.gameObject, "s", ComponentTypeName.Transform).gameObject
	self.objDirect[3] = GetComponentWithPath(self.rtranPosition.gameObject, "w", ComponentTypeName.Transform).gameObject
	self.objDirect[4] = GetComponentWithPath(self.rtranPosition.gameObject, "n", ComponentTypeName.Transform).gameObject
	self.txtTime = GetComponentWithPath(self.root, "Center/Text", ComponentTypeName.Text)
	--财神牌
	self.tranCenter1 = GetComponentWithPath(self.root, "Center", ComponentTypeName.Transform)
	self.tranCenter2 = GetComponentWithPath(self.root, "Center2", ComponentTypeName.Transform)
	self.objCaiShen = GetComponentWithPath(self.root, "Center2/caishen", ComponentTypeName.Transform).gameObject
	local objCaiCard = GetComponentWithPath(self.objCaiShen, "card", ComponentTypeName.Transform).gameObject	--财神牌
	self.cardCai = TableCard:new()
	self.cardCai:Init(objCaiCard, 0)
	local objCaiCard2 = GetComponentWithPath(self.objCaiShen, "card2", ComponentTypeName.Transform).gameObject	--杠头牌
	self.cardGangtou = TableCard:new()
	self.cardGangtou:Init(objCaiCard2, 0)
	local objLeftCard = GetComponentWithPath(self.objCaiShen, "Leftcard/Image", ComponentTypeName.Transform).gameObject
	self.objLeftCard = TableCard:new()
	self.objLeftCard:Init(objLeftCard, 0)
	self.txtLeftCard = GetComponentWithPath(self.objCaiShen, "Leftcard/txtLeft", ComponentTypeName.Text)
	--骰子
	self.objTouzi = GetComponentWithPath(self.root, "Center/touzi", ComponentTypeName.Transform).gameObject
	self.imgTouzi1 = GetComponentWithPath(self.objTouzi, "touzi/touzi_1", ComponentTypeName.Image)
	self.imgTouzi2 = GetComponentWithPath(self.objTouzi, "touzi/touzi_2", ComponentTypeName.Image)
	--箭头
	self.objTarArr = GetComponentWithPath(self.root, "Cards/MJ_Jt", ComponentTypeName.Transform).gameObject	--出牌的箭头
	self.objStartAni = GetComponentWithPath(self.root, "Cards/MJ_Start", ComponentTypeName.Transform).gameObject	--游戏开始的动画

	--出牌线
	self.tranOutLine = GetComponentWithPath(self.root, "Cards/OutLine", ComponentTypeName.Transform)
	self.objHandCardBlock = GetComponentWithPath(self.root, "Cards/1/block", ComponentTypeName.Transform).gameObject	--挡板
	self.outCard = {}
	for i=1, 4 do
		self.outCard[i] = {}
		self.outCard[i].root = GetComponentWithPath(self.root, "Cards/OutAniCard/" .. i, ComponentTypeName.Transform).gameObject	
		local objOutCard = GetComponentWithPath(self.root, "Cards/OutAniCard/" .. i .. "/card", ComponentTypeName.Transform).gameObject	
		self.outCard[i].card = TableCard:new()
		self.outCard[i].card:Init(objOutCard, 0)
	end

	--听牌
	self.objTing = GetComponentWithPath(self.root, "TingPai", ComponentTypeName.Transform).gameObject
	self.objArr = GetComponentWithPath(self.objTing, "arr", ComponentTypeName.Transform).gameObject
	self.objTingVertical = GetComponentWithPath(self.objTing, "arr/vertical", ComponentTypeName.Transform).gameObject
	self.objTingCardTemp = GetComponentWithPath(self.objTing, "temp", ComponentTypeName.Transform).gameObject
	self.objHuImg = GetComponentWithPath(self.objTing, "arr/vertical/Hu/Image", ComponentTypeName.Transform).gameObject
	self.objTingList = {}
	for i=1, 3 do
		self.objTingList[i] = GetComponentWithPath(self.objTing, "arr/vertical/" .. i, ComponentTypeName.Transform).gameObject
	end

	--表情
	self.bqPanel = GetComponentWithPath(self.root, "Buttons/bqBtn/bqPannel", ComponentTypeName.Transform).gameObject
    self.bqParent = GetComponentWithPath(self.root, "Buttons/bqBtn/bqPannel/bg/List1/S/Content", ComponentTypeName.Transform).gameObject
    self.yyParent = GetComponentWithPath(self.root, "Buttons/bqBtn/bqPannel/bg/List2/S/Content", ComponentTypeName.Transform).gameObject
    self.bqToggle = GetComponentWithPath(self.root, "Buttons/bqBtn/bqPannel/bg/toogleBg/Toggle_1", ComponentTypeName.Toggle)
    self.yyToggle = GetComponentWithPath(self.root, "Buttons/bqBtn/bqPannel/bg/toogleBg/Toggle_2", ComponentTypeName.Toggle)
	self:BqToggleValueChanged()
	self:InitYYContent()

	--语音
	self.voicePannel = GetComponentWithPath(self.root, "voicePannel", ComponentTypeName.Transform).gameObject

	self.objPlayerInfo = GetComponentWithPath(self.root, "PlayerRoot/playerinfo", ComponentTypeName.Transform).gameObject
	self.tabPlayerInfo = GamePlayerInfo.InitPlayerInfo(self.objPlayerInfo)
	self.objPlayerInfo:SetActive(false)

	--克隆模板
	MJ_Config.caiTemp1 = GetComponentWithPath(self.root, "CloneTemp/cai1", ComponentTypeName.Transform).gameObject
	MJ_Config.caiTemp2 = GetComponentWithPath(self.root, "CloneTemp/cai2", ComponentTypeName.Transform).gameObject

	--适配
	if ScreenAdaptat.OpenTag then
		local objTemp = GetComponentWithPath(self.root, "Infos", ComponentTypeName.Transform)
		ScreenAdaptat.SetTranXScale(objTemp)
		objTemp = GetComponentWithPath(self.root, "Center", ComponentTypeName.Transform)
		ScreenAdaptat.SetTranXScale(objTemp)
		objTemp = GetComponentWithPath(self.root, "Cards", ComponentTypeName.Transform)
		ScreenAdaptat.SetTranXScale(objTemp)
		objTemp = GetComponentWithPath(self.root, "PlayerRoot", ComponentTypeName.Transform)
		ScreenAdaptat.SetTranXScale(objTemp)
		objTemp = GetComponentWithPath(self.root, "Buttons", ComponentTypeName.Transform)
		ScreenAdaptat.SetTranXScale(objTemp)
		objTemp = GetComponentWithPath(self.root, "roomInfoPannel", ComponentTypeName.Transform)
        ScreenAdaptat.SetTranXScale(objTemp)
	end

	--背景
	self.objBigBG = {}
	self.objBigBG[1] = GetComponentWithPath(self.root, "BG/ImageBackground1", ComponentTypeName.Transform).gameObject
	self.objBigBG[2] = GetComponentWithPath(self.root, "BG/ImageBackground2", ComponentTypeName.Transform).gameObject
	self.objSmallBG = {}
	self.objSmallBG[1] = GetComponentWithPath(self.objCaiShen, "smallbg1", ComponentTypeName.Transform).gameObject
	self.objSmallBG[2] = GetComponentWithPath(self.objCaiShen, "smallbg2", ComponentTypeName.Transform).gameObject

	--提示
	self.objTips = GetComponentWithPath(self.root, "Tips", ComponentTypeName.Transform).gameObject
	self.txtTips = GetComponentWithPath(self.root, "Tips/Image/Text", ComponentTypeName.Text)

	--胡牌动画
	self.objHu = GetComponentWithPath(self.root, "MJ_hu", ComponentTypeName.Transform).gameObject
	self.imgHu1 = GetComponentWithPath(self.objHu, "Desk_hu/ico_1", ComponentTypeName.Image)
	self.imgHu2 = GetComponentWithPath(self.objHu, "Desk_hu/ico_2", ComponentTypeName.Image)

	--初始化换三张
	self:IniHuanSanZhang()
	

	self:BindEvent()  

	self:InitEx()
end

--额外扩展 给继承使用
function TableBaseView:InitEx( )
	
end

--绑定事件
function TableBaseView:BindEvent()
	self.btnRule.onClick:RemoveAllListeners()
	self.btnRule.onClick:AddListener(handler(self, self.OnClick_Rule))

	self.btnSetting.onClick:RemoveAllListeners()
	self.btnSetting.onClick:AddListener(handler(self, self.OnClick_Setting))

	self.btnReady.onClick:RemoveAllListeners()
	self.btnReady.onClick:AddListener(handler(self, self.OnClick_Ready))

	self.btnStart.onClick:RemoveAllListeners()
	self.btnStart.onClick:AddListener(handler(self, self.OnClick_Start))
end

function TableBaseView:BqToggleValueChanged()
    self.bqToggle.onValueChanged:AddListener(
        function(state)
            if state then
                ModuleCache.ComponentUtil.SafeSetActive(self.bqParent, true)
                ModuleCache.ComponentUtil.SafeSetActive(self.yyParent, false)
            else
                ModuleCache.ComponentUtil.SafeSetActive(self.bqParent, false)
                ModuleCache.ComponentUtil.SafeSetActive(self.yyParent, true)
            end
        end
    )
    self.bqToggle.isOn=true
end 

function TableBaseView:InitYYContent()
    local Str=MJ_Config.KuaiJieYu
    local contents = TableUtil.get_all_child(self.yyParent)
    for i=1,#contents do
        contents[i]:SetActive(false)
    end
    ----HelpFun.LogMain('--------------Str'..stringutil.table2string (Str))
    for i=1,#Str do
        contents[i]:SetActive(true)
        local sText=ModuleCache.ComponentManager.GetComponentInChildren(contents[i],ComponentTypeName.Text)
        sText.text=Str[i]
    end
end

function TableBaseView:InitOther()
	--操作控制盘
	self.OperatControl = require("package.majiang.module.tablebase.OperatControl"):new()
	local objControl = GetComponentWithPath(self.root, "OperationControl", ComponentTypeName.Transform).gameObject
	self.OperatControl:Init(objControl)
	self.OperatControl.view = self
	self.OperatControl.module = self.module

	self:InitPlayer()
	self:InitEx()
	self:ClearTable()
	--初始化 牌背 和 背景
	local nCardType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
	self:SetCardType(nCardType)
	local nBGType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_BACKGROUND, 1)
	self:SetBackground(nBGType)
end

function TableBaseView:InitPlayer()
	self.Players = {}
	local player = require(self.class_player_path)
	for i=1, 4 do
		self.Players[i] = player:new()
		self.Players[i]:SetModule(self.module)
		local objPlayer = GetComponentWithPath(self.root, "PlayerRoot/" .. i, ComponentTypeName.Transform).gameObject
		self.Players[i]:Init(objPlayer, i)
	end
end

--点击规则按钮
function TableBaseView:OnClick_Rule()
	ModuleCache.FunctionManager.PlayBtnSound()
end

--点击表情按钮
function TableBaseView:OnClick_BQ()
	if self.module.isPlayback then
        return
    end
	ModuleCache.FunctionManager.PlayBtnSound()
end

--点击设置按钮
function TableBaseView:OnClick_Setting()
	if self.module.isPlayback then
		return
	end
	ModuleCache.FunctionManager.PlayBtnSound()
	ModuleCache.ModuleManager.show_module("majiang", "mjsetting")
end

--点击准备按钮
function TableBaseView:OnClick_Ready()
	if self.module.isPlayback then
		self.btnReady.gameObject:SetActive(false)
        return
    end
	ModuleCache.FunctionManager.PlayBtnSound()
	self.module:Request_Ready()
end

--点击开始按钮
function TableBaseView:OnClick_Start()
	if self.module.isPlayback then
		self.btnStart.gameObject:SetActive(false)
        return
    end
	ModuleCache.FunctionManager.PlayBtnSound()
	self.module:Request_Start()
end

--设置房间信息
function TableBaseView:SetRoomInfo(data)
	self.txtRoomID.text = "房间:" .. data.roomnum
	self.txtRoundNum.text = "局数:" .. tostring(data.roundnum) .. "/" .. data.gamelimit
	local createRoom = require("package.public.module.leagueroom.leagueroom_wzmj")
	self.txtWanfa.text = createRoom.ChangeRuleDescInTable(self.module.roomRule)
	self.txtWanfaDetail.text = createRoom.ChangeRuleDesc(self.module.roomRule)
end

--设置位置的方向选择
function TableBaseView:SetPosRotation(pcode)
	if pcode == "" then
		local n = 3
	end
	if pcode == "east" then
		self.rtranPosition.localEulerAngles = UnityEngine.Vector3(0,0, 0)
	elseif pcode == "south" then
		self.rtranPosition.localEulerAngles = UnityEngine.Vector3(0,0, -90)
	elseif pcode == "west" then
		self.rtranPosition.localEulerAngles = UnityEngine.Vector3(0,0, 180)
	elseif pcode == "north" then
		self.rtranPosition.localEulerAngles = UnityEngine.Vector3(0,0, 90)
	end
end

--设置玩家信息
function TableBaseView:SetPlayerInfo(data)
	for i=1, #self.Players do
		local player = self.module:GetPlayerIndexByPcode(data[i].positionCode)
		player:SetSeatInfo(data[i])
	end
end

--设置玩家顶底信息
function TableBaseView:SetPlayerDingDiInfo(data)
	--先清空 再设置
	for i=1, #self.Players do
		self.Players[i].objTagMai:SetActive(false)
		self.Players[i].objTagDing:SetActive(false)
		self.Players[i].objTagZhuang:SetActive(false)
	end
	--设置顶底玩家
	if data.UpPlayers ~= nil and type(data.UpPlayers) == "string" then
		local dingArr = string.split(data.UpPlayers, ",")
		for i=1, #dingArr do
			local player = self.module:GetPlayerIndexByPcode(dingArr[i])
			player.objTagDing:SetActive(true)
		end
	end

	--设置庄家
	local zhuang = self.module:GetPlayerIndexByPcode(self.module.bankerPCode)
	zhuang.objTagZhuang:SetActive(true)
	zhuang.objTagDing:SetActive(false)
	zhuang.objTagMai:SetActive(data.BankerBuyPoints > 0)
	--设置轮数
	zhuang.txtTagZhuang.text = tostring(data.BankerTimes) .. "-4"

	self.txtLaoZhuang.text = "牢庄：" .. tostring(data.BankerTimes)
	self.txtDiShu.text = "底数：" .. tostring(data.BasePoints)
	self.txtMaiDi.text = "买底：" .. tostring(data.BankerBuyPoints)
	self.txtDingDi.text = "顶底：" .. tostring(data.UpPoints)
end

--刷新时间
function TableBaseView:ShowBatteryAndTimeInfo()
    self.timeText.text = os.date("%H:%M", os.time())
end

--刷新电量和信号
function TableBaseView:RefreshPowerandXinhao()------------电池电量wifi以及网络信号
	local powernum = ModuleCache.GameSDKInterface:GetCurBatteryLevel()
	self.powerimg.fillAmount = powernum / 100
	local xinhaotype = ModuleCache.GameSDKInterface:GetCurSignalType()
	ModuleCache.ComponentUtil.SafeSetActive(self.xinhaoimg.gameObject, xinhaotype ~= "wifi" and xinhaotype ~= "none")
	ModuleCache.ComponentUtil.SafeSetActive(self.wifiimg.gameObject, xinhaotype == "wifi")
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

--刷新剩余牌张数
function TableBaseView:Refresh_LeftCardCount(nCount)
	self.txtLeftCard.text = tostring(nCount)
end

--刷新桌上的牌
function TableBaseView:Refresh_TableCards(playersData)
	for i=1, #self.Players do
		self.Players[i]:SetCardInfo(playersData[i])
	end

	--设置财神牌的层级
	self.objCaiShen.transform:SetParent(self.tranCenter1)
	self.objCaiShen.transform:SetSiblingIndex(3)
end

--刷新行动的方位
function TableBaseView:ShowTurn(pcode)	
	local pos = self.module:GetWindPos(pcode)
	local index = self.module:ChangePcode(pos)
	for i=1, #self.objDirect do
		self.objDirect[i]:SetActive(index == i)
	end
end

--语音
function TableBaseView:ShowPlayerBq(pcode, bIndex) ---玩家表情显示
	if bIndex == nil then
		bIndex = 1
	end
    local playerUI = self.module:GetPlayerIndexByPcode(pcode) 
    local sps = {}
    local list = string.split(MJ_Config.BqConfig[bIndex], ",")
    local count = list[2]
    for i = 1, count do
        local spName = "desk_bq" .. bIndex .. "_" .. i
        sps[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(bqIconAtlasPath, spName)
    end
    playerUI.AnimationController:PlayAnimation(1, sps, true, true, 0.13, 2.3, 0.8, false)

    local sex = playerUI.posData.sex
    local path = sex == 2 and "public/sound/biaoqing/female/" or "public/sound/biaoqing/male/"
    local randindex = 1
    local soundnum = string.split(MJ_Config.REExpressionConfig[bIndex], ",")[2]
    local randindex = math.random( 1, soundnum)
    local soundName = "biaoqing"..bIndex.."_"..randindex
    path = path..soundName..".bytes"
    ModuleCache.SoundManager.play_sound('public', path, soundName)
end

--快捷消息
function TableBaseView:ShowPlayerSaid(pcode, sIndex) ---玩家快捷语显示
    local playerUI = self.module:GetPlayerIndexByPcode(pcode)
    local sex = playerUI.posData.sex
    local path = ""
    if sex == 2 then
        path = "public/sound/biaoqing/female/"
    else
        path = "public/sound/biaoqing/male/"
    end
    local soundName = tostring(sIndex)
    ModuleCache.SoundManager.play_sound("public", path .. soundName .. ".bytes", soundName)
    local sText = ModuleCache.ComponentManager.GetComponentInChildren(playerUI.yyBg, ComponentTypeName.Text)
    sText.text = MJ_Config.KuaiJieYu[sIndex]
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.yyBg, true)
    coroutine.start(
        function()
            coroutine.wait(2)
            local canvas = ModuleCache.ComponentManager.GetComponent(playerUI.yyBg, ComponentTypeName.CanvasGroup)
            DoTweenBridge.DOFade(canvas, 0, 0.8):OnComplete(
                function()
                    playerUI.yyBg:SetActive(false)
                    canvas.alpha = 1
                end
            )
        end
    )
end

--播放语音
function TableBaseView:Playvoice(data)
    local playerUI = self.module:GetPlayerIndexByPcode(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, true)
    end
end

--结束语音
function TableBaseView:Onvoicestop(data)
    local playerUI = self.module:GetPlayerIndexByPcode(data.pcode)
    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.voiceani, false)
    end
end

--展示骰子点数
function TableBaseView:ShowDices(point1, point2)
	--告诉谁是专家
	if point1 == 0 then
		return
	end

	self:PlaySound("dices")
	local ani1 = GetComponentWithPath(self.imgTouzi1.gameObject, "", "UIImageAnimation")			
	local ani2 = GetComponentWithPath(self.imgTouzi2.gameObject, "", "UIImageAnimation")	
	ani1.enabled = true
	ani2.enabled = true	
	self:start_lua_coroutine(function()
		self.objTouzi:SetActive(false) 
		self.objTouzi:SetActive(true)
		coroutine.wait(0.6)	--第一个骰子定的时间
		ani1.enabled = false
		self.imgTouzi1.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("majiang/module/table/majiang_tablemain.atlas", "desk_shaizi_" .. point1)
		coroutine.wait(0.06)--第二个骰子定的时间
		ani2.enabled = false
		self.imgTouzi2.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("majiang/module/table/majiang_tablemain.atlas", "desk_shaizi_" .. point2)
		coroutine.wait(0.7)--消失
		self.objTouzi:SetActive(false)
	end)
end

--发牌动画
function TableBaseView:PlayLicensingAni()
	self.cardCai:Show(false)
	self.txtLeftCard.text = ""
	self.objCaiShen:SetActive(true)
	self.objHandCardBlock:SetActive(true)	--手牌屏蔽

	--设置财神牌的层级
	self.objCaiShen.transform:SetParent(self.tranCenter2)

	for i=1, #self.Players do
		self.Players[i]:PlayLicensingAni(i * 0.05)
	end
end

--根据屏幕坐标获取世界坐标
function TableBaseView:get_world_pos(screenPos, z)
	return self.uiCamera:ScreenToWorldPoint(Vector3.New(screenPos.x, screenPos.y, z))
end

--设置不能出的牌变灰
function TableBaseView:SetHandCardGray(list)
	self.disableCardList = list
	local nCount = #self.Players[1].HandCards
	for i=1, nCount do
		local card = self.Players[1].HandCards[i]
		if card.root.activeSelf then
			if self:isCanOut(card.value) then
				card:SetGray(false, true)
			else
				card:SetGray(true, true)
			end
		end
	end
end

--改牌能否打出
function TableBaseView:isCanOut(value)
	local nCount = #self.disableCardList
	for i=1, nCount do
		if value == self.disableCardList[i] then
			return false
		end
	end
	return true
end

--点击手牌
function TableBaseView:OnClick_HandCard(index)
	if self.bDragHandCard or self.Players[1].HandCards[index].isGray then
		return
	end
	self:PlaySound("clickcard")

	if self.bStartHSZ then	--换三张过程中特殊处理
		self:SelectHuanSanZhang(index)
		return
	end

	if self.selectHandCard ~= nil and self.selectHandCard == index then	 --点击的牌和当前牌一致,打出当前牌
		if self.Players[1].HandCardCount % 3 == 2 then		--3*N+2张数牌才能出牌
			if not self.bOutedCard and self:CanOutCard() then
				self:OutCard(index)
			end
		else	--取消选中
			self:SelectCard(0)
		end
	else				--选中点击牌
		self:SelectCard(index)
	end
end

--点击拖动手牌
function TableBaseView:OnDrag_HandCard(index, arg)
	local bDragOut = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_DRAG_OUT_CARD, 1)
	if bDragOut ~= 1 then
		return
	end
	if self.bStartHSZ then	--换三张时不能拖动
		return
	end
	self.bDragHandCard = true

	self.bShowTingTips = self.objTing.activeSelf	--听牌显示的标记
	self.objTing:SetActive(false)	--拖牌时听牌提示隐藏
	if self.Players[1].HandCards[index] == nil  or self.Players[1].HandCards[index].isGray then
		return
	end
	if self.selectHandCard == nil or self.selectHandCard ~= index then
		self:SelectCard(index)
	end
	local card = self.Players[1].HandCards[index]
	local tran = card.root.transform
	card.root.transform:SetAsLastSibling()
	local posWorld = self:get_world_pos(arg.position)
	tran.position = posWorld
end

--拖动手牌结束
function TableBaseView:OnDrag_End_HandCard(index)
	local bDragOut = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_DRAG_OUT_CARD, 1)
	if bDragOut ~= 1 then
		return
	end
	if self.bStartHSZ then	--换三张时不能拖动
		return
	end
	--如果超过拖动出牌线了 则出牌
	self.bDragHandCard = false
	if self.Players[1].HandCards[index].isGray then
		return
	end
	local bCanOut = self.Players[1].HandCardCount % 3 == 2
	if not self.bOutedCard and bCanOut then
		local posCard = self.Players[1].HandCards[index].root.transform.position
		if posCard.y > self.tranOutLine.position.y and self:CanOutCard() then
			self:OutCard(index)
		else
			self:SelectCard(index)
			self.objTing:SetActive(self.bShowTingTips)	--听牌提示显示还原
			self.bShowTingTips = false
		end
	else
		self:SelectCard(index)
	end
end

--出牌
function TableBaseView:OutCard(index, bSend)
	local value = self.Players[1].HandCards[index].value
	if bSend ~= false then
		self.module:Request_OutCard(value)
		self.objHandCardBlock:SetActive(true)
	end
	self.posOutCard = self.Players[1].HandCards[index].root.transform.position
	self:TableLightCard("NO")

	local nCount = #self.Players[1].HandCards
	for i=1, nCount do
		local card = self.Players[1].HandCards[i]
		card:SetGray(false, true)
	end
	self.objTing:SetActive(false)

	--直接出牌
	local player = self.Players[1]
	local actionParams = player.HandCards[index].value
	--播放出牌声音
	local sex = (player.posData.sex ~= 2) and "man" or "woman"
	local path = string.format("majiang/sound/putong/%s/%s.bytes", sex, string.lower(actionParams))
	local voiceName = actionParams
	ModuleCache.SoundManager.play_sound('majiang', path, actionParams)
	local card = self.outCard[player.PlayerIndex]	--屏幕中间的显示牌
	card.root.transform.position = self.posOutCard
	card.root.transform.localScale = UnityEngine.Vector3(0.6, 0.6, 1)
	card.card:SetData(actionParams)
	card.card:Show(true)
	card.root:SetActive(true)
	player.HandCards[index]:Show(false)
	self.bOutedCard = true		--收到操作牌时清空状态 打出了牌 不能再打出
	self.Players[1].HandCardCount = self.Players[1].HandCardCount - 1

	--动画
	self:start_lua_coroutine(function()
		--出牌动画
		local seq = DOTween.Sequence()
		local pos = player.OutCards[player.nOutCardCount + 1].root.transform.position
		local scale = UnityEngine.Vector3(0.35, 0.35, 1)
		seq:Append(card.root.transform:DOMove(pos, 0))
		seq:Insert(0, card.root.transform:DOScale(scale, 0))
		seq:InsertCallback(0.001,
			function( )
				if self.lastPlayCard then
					self.lastPlayCard:SetYellow(false, true)
				end
				self.lastPlayCard = player:AddOutCard(actionParams)	--记录打的上一张牌
				card.root:SetActive(false)
			end
		)
		--整理手牌动画
		player.HandCards[self.selectHandCard].remove = true
		self.selectHandCard = nil
		player:SortHandCard()
	end)
end

--能否出牌
function TableBaseView:CanOutCard()
	local player = self.Players[1]
	local strGangValue = "H1-H2-H3-H4-H5-H6-H7-H8-" .. tostring(MJ_Config.showCardCode)
	if MJ_Config.mammonCardCode == "Z3" then
		strGangValue = strGangValue .. "-Z1-Z2"
	else
		strGangValue = strGangValue .. "-Z3"
	end
    local cards = player.HandCards
    for i=1, self.Players[1].HAND_CARD_COUNT do
        if cards[i].root.activeSelf then
			if string.find(strGangValue, cards[i].value) then
				return false
			end
		end
	end
	return true
end

--展示出牌动画
function TableBaseView:ShowOutCard(data)
	self.bDragHandCard = false		--清空拖动的状态
	self.objTing:SetActive(false)	--出牌就关闭听牌
	local player = self.module:GetPlayerIndexByPcode(data.actionPostionCode)

	--如果出的牌 不是选中的牌
	if data.actionPostionCode == self.module.myPCode and not self.module.isPlayback then
		if not self.bOutedCard then
			for i=1, player.HAND_CARD_COUNT do	--重新找到被选中的牌(因为是自动出牌)
				if player.HandCards[i].root.activeSelf and player.HandCards[i].value == data.actionParams then
					self.selectHandCard = i
					self:OutCard(self.selectHandCard, false)
					return
				end
			end
		end
	end

	
	local card = self.outCard[player.PlayerIndex]	--屏幕中间的显示牌
	if data.actionPostionCode == self.module.myPCode and not self.module.isPlayback then	--自己出牌当场出了
	else				--别人出牌 展示就行
		--播放出牌声音
		local sex = (player.posData.sex ~= 2) and "man" or "woman"
		local path = string.format("majiang/sound/putong/%s/%s.bytes", sex, string.lower(data.actionParams))
		local voiceName = data.actionParams
		ModuleCache.SoundManager.play_sound('majiang', path, data.actionParams)
		card.card:SetData(data.actionParams)
		card.card:Show(true)
		card.root:SetActive(true)
		if self.lastPlayCard then
			self.lastPlayCard:SetYellow(false, true)
		end
		self.lastPlayCard = player:AddOutCard(data.actionParams)	--记录打的上一张牌
		self:start_lua_coroutine(function()
			coroutine.wait(1)
			card.root:SetActive(false)
		end)
		if not self.module.isPlayback then
			player.HandCards[player.HAND_CARD_COUNT].root:SetActive(false)	--最后一张牌隐藏
		else	--回放中需要减少对应的一张牌
			player:RemoveOneShowHand(data.actionParams)
		end
	end 
end

--摸牌
function TableBaseView:GetCard(data)
	local player = self.module:GetPlayerIndexByPcode(data.actionPostionCode)
	self:PlaySound("getcard")
	if not self.module.isPlayback then	--非回放 增加手牌
		player:AddHandCard(data.actionParams)
	else	--回放则增加展示牌
		player:AddOneShowHand(data.actionParams)
	end
	self.module.nLeftCardCount = self.module.nLeftCardCount - 1
	self:Refresh_LeftCardCount(self.module.nLeftCardCount)
end

--操作牌
function TableBaseView:OperatCard(data)
	--先把提供牌的那张牌给隐藏
	if data.supportPositionCode ~= data.actionPostionCode then
		local supportPlayer = self.module:GetPlayerIndexByPcode(data.supportPositionCode)
		supportPlayer:RemoveOneOutCard()
	end

	local player = self.module:GetPlayerIndexByPcode(data.actionPostionCode)

	--播放出牌声音
	local sex = (player.posData.sex ~= 2) and "man" or "woman"
	local path = string.format("majiang/sound/putong/%s/%s.bytes", sex, string.lower(data.actionName))
	local voiceName = data.actionParams
	ModuleCache.SoundManager.play_sound('majiang', path, data.actionName)
	--self:PlaySound("operat")

	--移除手牌
	local arr = string.split(data.actionWith, ",")
	if data.actionPostionCode == self.module.myPCode and not self.module.isPlayback then	--自己移除牌
		local nCount = #self.Players[1].HandCards
		for i=1, #arr do
			for n=1, nCount do
				local card = self.Players[1].HandCards[n]
				if card.root.activeSelf and card.value == arr[i] and card.remove ~= true then
					card.remove = true
					card:Show(false)
					break
				end
			end
		end
		--处理手牌
		self.Players[1]:SortHandCard()
		if data.actionName == "CCH-Bar" or data.actionName == "H-Bar" or data.actionName == "B-Bar" then	--补花的则补花规则
			self.Players[1]:AddFlowerCard(data.actionParams)	
		else
			self.Players[1]:AddDownCard(data.actionParams, data.supportPositionCode)	--处理摆牌
		end
		
	else 	--其他人移除牌 直接移牌即可
		if not self.module.isPlayback then
			local length = player:GetHandCount() - ModuleCache.FunctionManager.GetTableLen(arr)
			player:SetHandCardsByCount(length)	--移除牌
		else	--回放是减少手牌
			player:RemoveShowHands(arr)
		end

		if data.actionName == "CCH-Bar" or data.actionName == "H-Bar" or data.actionName == "B-Bar" then	--补花的则补花规则
			player:AddFlowerCard(data.actionParams)
		else
			player:AddDownCard(data.actionParams, data.supportPositionCode)
		end
		
	end

	player:ShowOperatAni(data.actionName)
end

--胡牌
function TableBaseView:Hupai(data)
	local player = self.module:GetPlayerIndexByPcode(data.actionPostionCode)
	math.randomseed(tostring(os.time()):reverse():sub(1, 7))  --时间种子
	--3个声音 随机播放一个
	local sex = (player.posData.sex ~= 2) and "man" or "woman"
	local voice = data.actionName .. "_" .. math.random(1,3)
	local path = string.format("majiang/sound/putong/%s/%s.bytes", sex, string.lower(voice))
	ModuleCache.SoundManager.play_sound('majiang', path, voice)
	self:PlaySound("hupai")
	self:PlaySound("showhand")
	self:ShowTurn(0)
end


--设置听牌
function TableBaseView:SetTingCard(tingData)
	--只有玩家1有听牌标记
	if tingData == nil or tingData == "" or type(tingData) ~= "string" then
		self.tingData = {}
	else
		self.tingData = string.split(tingData, ",")
	end

	for i=1, self.Players[1].HAND_CARD_COUNT do
		local card = self.Players[1].HandCards[i]
		local bTing = ModuleCache.FunctionManager.is_include(card.value, self.tingData)
		local objTing = card.root.transform:Find("TingTag").gameObject
		objTing:SetActive(bTing)
	end
end

--显示听牌信息
function TableBaseView:ShowTingInfo(data)
	if data == nil or data.Results == nil then
		return
	end
	
	self:start_lua_coroutine(function()
		self.objTing:SetActive(false)
		for i=1, 3 do
			if data.Results[i] then	--有显示的
				--先清空
				local objText = self.objTingList[i].transform:Find("Text").gameObject
				ModuleCache.FunctionManager.DestroyChildren(self.objTingList[i], objText)
				--设置文字描述
				local txtFan = GetComponentWithPath(objText, "fan", ComponentTypeName.Text)
				local txtCount = GetComponentWithPath(objText, "count", ComponentTypeName.Text)
				txtFan.text = tostring(data.Results[i].StageValue) .. "番"
				txtCount.text = tostring(data.Results[i].TileLeftCount) .. "张"
				--生成牌
				local arr = string.split(data.Results[i].TingTiles, ",")
				for n=1, #arr do
					local objCard = ModuleCache.FunctionManager.CloneObject(self.objTingCardTemp, self.objTingList[i])
					local card = TableCard:new()
					card:Init(objCard, 0)
					card:SetData(arr[n])
					card:Show(true)
				end
				self.objTingList[i]:SetActive(true)
				--重置节点位置
				local horLayout = GetComponentWithPath(self.objTingList[i], "", ComponentTypeName.HorizontalLayoutGroup)
				horLayout:CalculateLayoutInputHorizontal()
				
				UnityEngine.UI.LayoutRebuilder.ForceRebuildLayoutImmediate(self.objTingList[i]:GetComponent("RectTransform"))
			else
				self.objTingList[i]:SetActive(false)
			end
		end
	
		self.objTing:SetActive(data.Results ~= nil)
	
		local verLayout = GetComponentWithPath(self.objTingVertical, "", ComponentTypeName.VerticalLayoutGroup)
		verLayout:CalculateLayoutInputVertical()
		UnityEngine.UI.LayoutRebuilder.ForceRebuildLayoutImmediate(self.objTingVertical:GetComponent("RectTransform"))
	
		--设置总体的位置
		local posCard = self.Players[1].HandCards[self.selectHandCard].root.transform.position
		local posCurArr = self.objArr.transform.position
		self.objArr.transform.position = UnityEngine.Vector3(posCard.x, posCurArr.y, posCurArr.z)

		--移动vertical的位置 防止溢出屏幕
		local arrAnchor = self.objArr:GetComponent("RectTransform").anchoredPosition
		local rTran = self.objTingVertical:GetComponent("RectTransform")

		local xRight = rTran.sizeDelta.x / 2 + arrAnchor.x
		if xRight > 640 then		--右边溢出 640 = 1280 / 2
			local pos = rTran.anchoredPosition
			rTran.anchoredPosition = UnityEngine.Vector2(640-xRight, pos.y)
		end

		self.objHuImg.gameObject:SetActive(false)
		coroutine.wait(0.05)

		--设置胡字的位置
		local posArr = self.objTingVertical.transform.position
		local v3 = self.objHuImg.transform.position
		self.objHuImg.transform.position = UnityEngine.Vector3(posArr.x, v3.y, v3.z)
		self.objHuImg.gameObject:SetActive(true)
		
	end)
	
end

--选择牌
function TableBaseView:SelectCard(index)
	self.selectHandCard = index
	self.Players[1]:UnCheckAllCard()
	local value = self.Players[1]:SelectCard(index)
	self:TableLightCard(value)
	
	--听牌请求
	local card = self.Players[1].HandCards[index]
	if card == nil then
		return
	end
	--在听牌列表中 则发送听牌请求
	if ModuleCache.FunctionManager.is_include(card.value, self.tingData) then
		local msg = {}
		msg.tilecode = card.value
		CardMessageManager.SendMessage(1208, msg)
	else	--否则 关闭听牌列表
		self.objTing:SetActive(false)
	end

end

--桌子上高亮牌
function TableBaseView:TableLightCard(value)
	for i=1, #self.Players do
		local player = self.Players[i]	--遍历player的出牌 和 摆牌即可
		player:LigthCard(value)
	end
end

--清空桌子
function TableBaseView:ClearTable()
	for i=1, #self.Players do
		self.Players[i]:Reset()
	end
	MJ_Config.InitCardID()	--初始化牌值
	self.objCaiShen:SetActive(false)
	self.cardCai:Show(false)
	self.objTarArr:SetActive(false)
	MJ_Config.mammonCardCode = "NO"
	self:ShowTurn(0)
	self:ResetHuanSanZhang()
end

--设置牌背类型 
--@nType: 类型  1黄色 2绿色
function TableBaseView:SetCardType(nType)
	--玩家牌
	for i=1, #self.Players do
		self.Players[i]:ResetCardBack()
	end
	--中间的财神牌
	self.cardCai:SetBack()
	self.cardGangtou:SetBack()
	self.objLeftCard:SetBack()
	
	--出牌的显示
	for i=1, 4 do
		self.outCard[i].card:SetBack()
	end

	--中间玩法字的颜色
	if nType == 1 then
		self.txtWanfa.color = Color(85/255, 159/255, 130/255, 1)
		self.txtWanfa.color = Color(54/255, 129/255, 216/255, 1)
	end
end

--设置Tips
function TableBaseView:SetTips(str)
	if str == nil then
		self.objTips:SetActive(false)
		return
	end
	self.objTips:SetActive(true)
	self.txtTips.text = str
end

--设置背景类型 
--@nType: 类型  1绿色 2蓝色
function TableBaseView:SetBackground(nType)
	for i=1, #self.objBigBG do
		self.objBigBG[i]:SetActive(i == nType)
		self.objSmallBG[i]:SetActive(i == nType)
	end
end

--------------------------------------------------------------------------------------------------------------
------------------------------------------换三张Start---------------------------------------------------------
--------------------------------------------------------------------------------------------------------------

--初始化换三张
function TableBaseView:IniHuanSanZhang()
	--换三张
	self.HSZ = {}	--换三张东西太多 单独处理出来
	self.HSZ.objHSZRoot = GetComponentWithPath(self.root, "HuanSanZhang", ComponentTypeName.Transform).gameObject	--主节点
	self.HSZ.btnHSZSure = GetComponentWithPath(self.HSZ.objHSZRoot, "btnSure", ComponentTypeName.Button)			--确定换三张按钮
	self.HSZ.objHSZArr = GetComponentWithPath(self.HSZ.objHSZRoot, "arr", ComponentTypeName.Transform).gameObject	--换三张箭头
	self.HSZ.objHSZMyCard = GetComponentWithPath(self.HSZ.objHSZRoot, "MyChange", ComponentTypeName.Transform).gameObject	--我换的牌主节点
	self.HSZ.MyCards = {}	--我的三张牌
	for i=1,3 do
		local objCard = GetComponentWithPath(self.HSZ.objHSZMyCard, tostring(i), ComponentTypeName.Transform).gameObject	
		self.HSZ.MyCards[i] = TableCard:new()
		self.HSZ.MyCards[i]:Init(objCard, 0)
	end

	self.HSZ.objAniRoot = GetComponentWithPath(self.HSZ.objHSZRoot, "ChangeBack", ComponentTypeName.Transform).gameObject	--动画主节点
	self.HSZ.aniRotate = GetComponentWithPath(self.HSZ.objHSZRoot, "ChangeBack/aniroot", "UnityEngine.Animator")	--动画主节点
	self.HSZ.BackCard = {}	--动画牌的初始位置
	for i=1, 4 do
		self.HSZ.BackCard[i] = {}
		self.HSZ.BackCard[i].root = GetComponentWithPath(self.HSZ.objAniRoot, string.format("aniroot/%d", i), ComponentTypeName.Transform).gameObject
		for n=1,3 do
			self.HSZ.BackCard[i][n] = {}
			self.HSZ.BackCard[i][n].tran = GetComponentWithPath(self.HSZ.objAniRoot, string.format("aniroot/%d/%d", i, n), ComponentTypeName.Transform)
			self.HSZ.BackCard[i][n].posStart = self.HSZ.BackCard[i][n].tran.position
		end
	end

	self:InitPlaybackHSZ()
	
end


--重置换三张
function TableBaseView:ResetHuanSanZhang()
	self.bStartHSZ = false
	self.HSZ.objHSZRoot:SetActive(false)
	self.HSZ.btnHSZSure.gameObject:SetActive(false)
	self.HSZ.objHSZArr:SetActive(false)
	self.HSZ.objHSZMyCard:SetActive(false)
	self.HSZ.objAniRoot:SetActive(false)
	for i=1,4 do
		self.HSZ.BackCard[i].root:SetActive(false)
		for n=1,3 do
			self.HSZ.BackCard[i][n].tran.position = self.HSZ.BackCard[i][n].posStart	--重置位置
		end
	end
end

--开始换三张
function TableBaseView:StartHuanSanZhang(data)
	self.bStartHSZ = true
	self.HSZ.select = {}
	self.HSZ.dissableCard = string.split(data.playDisabled, ",")
	self.HSZ.objHSZRoot:SetActive(true)
	self.HSZ.objHSZArr:SetActive(true)
	self:SetTips("亲~请选择三张牌进行更换")
end

--换三张过程中点击手牌
function TableBaseView:SelectHuanSanZhang(index)
	local bSelected = ModuleCache.FunctionManager.is_include(index, self.HSZ.select)
	if #self.HSZ.select >= 3 then	--不能超过三张
		if not bSelected then
			ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~只能选取三张牌进行更换~")
			return
		end
	end
	--禁止牌不能点
	local value = self.Players[1].HandCards[index].value
	if ModuleCache.FunctionManager.is_include(value, self.HSZ.dissableCard) then
		ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~该牌不可更换~")
		return
	end

	--已经选中的 取消选中
	if ModuleCache.FunctionManager.is_include(index, self.HSZ.select) then
		for i=1, #self.HSZ.select do
			if self.HSZ.select[i] == index then
				table.remove(self.HSZ.select, i)
				break
			end
		end
		self.Players[1]:UnSelectCard(index)
	else	--没选中 增加选中
		table.insert(self.HSZ.select, index)
		self.HSZ.btnHSZSure.gameObject:SetActive(#self.HSZ.select == 3)
		self.Players[1]:SelectCard(index)
	end
end

--点击确定换三张
function TableBaseView:SureHuanSanZhang()
	if #self.HSZ.select ~= 3 then
		ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请选择3张牌更换")
		return
	end
	local msg = {}
	msg.ChangeTiles = ""
	for i=1, 3 do
		if i > 1 then
			msg.ChangeTiles = msg.ChangeTiles .. ","
		end
		local index = self.HSZ.select[i]
		msg.ChangeTiles = msg.ChangeTiles .. self.Players[1].HandCards[index].value
	end
	CardMessageManager.SendMessage(2112, msg)
end

--有人换了三张
function TableBaseView:PlayerHuanSanZhang(data)
	if data.pcode == self.module.myPCode then	--自己换了三张 等待别人
		--自己换了三张要显示
		self.bStartHSZ = false
		local arr = string.split(data.ChangeTiles, ",")
		for i=1,#arr do
			if self.HSZ.MyCards[i] then
				self.HSZ.MyCards[i]:SetData(arr[i])
				self.HSZ.MyCards[i]:Show(true)
			end
		end
		self.HSZ.objHSZMyCard:SetActive(true)
		self.HSZ.btnHSZSure.gameObject:SetActive(false)
		self:SetTips("亲~请等待其他玩家选择换牌")

		--自己的牌去掉三张
		self.Players[1]:ClearRemoveTag()	--先清空 防止误判
		if self.HSZ.select then
			for i=1, 3 do
				if self.HSZ.select == nil then
					local n = 3
				end
				local index = self.HSZ.select[i]
				self.Players[1].HandCards[index].remove = true
			end
		else

		end
		
		local cards = {}
		for i=1, self.Players[1].HAND_CARD_COUNT - 1 do
			if not self.Players[1].HandCards[i].remove then
				table.insert(cards, self.Players[1].HandCards[i].value)
			end
		end
		self.Players[1]:ClearRemoveTag()	--还原
		table.insert(cards, "")--插入3张空牌	--最后3张牌为空
		table.insert(cards, "")--插入3张空牌
		table.insert(cards, "")--插入3张空牌
		self.Players[1]:SetHandCards(cards)
	else	--别人换了三张
		local player = self.module:GetPlayerIndexByPcode(data.pcode)
		local playerIndex = player.PlayerIndex
		self.HSZ.objHSZRoot:SetActive(true)
		self.HSZ.objAniRoot:SetActive(true)
		self.HSZ.aniRotate.speed = 0
		self.HSZ.BackCard[playerIndex].root:SetActive(true)

		--空3张牌
		if not self.module.isPlayback then
			player:SetHandCardsByCount(16)
			player.HandCards[14]:Show(false)
			player.HandCards[15]:Show(false)
			player.HandCards[16]:Show(false)
		else

		end
	end
end

--换三张完成
function TableBaseView:FinishHuanSanZhang(data)
	self.bStartHSZ = false  
	self:SetTips(nil)
	self.HSZ.btnHSZSure.gameObject:SetActive(false)
	self.HSZ.objHSZArr.gameObject:SetActive(false)
	self.HSZ.BackCard[1].root:SetActive(true)	--自己的关掉
	self.HSZ.objHSZMyCard:SetActive(false)
	self.HSZ.aniRotate.speed = 1
	self.HSZ.aniRotate:Play("MJ_HuanSanZhang_Ani", 0, 0)
	self:start_lua_coroutine(function()
		coroutine.wait(0.3)
		local arr = string.split(data.HandTiles, ",")
		self.HSZ.BackCard[1].root:SetActive(false)	--自己的关掉

		--开始移动牌到对应位置
		--自己的
		self.Players[1].HandCards[14]:SetData(arr[1])
		self.Players[1].HandCards[14]:Show(true)
		self.Players[1].HandCards[14].root.transform.position = self.HSZ.MyCards[1].root.transform.position
		self.Players[1].HandCards[15]:SetData(arr[2])
		self.Players[1].HandCards[15]:Show(true)
		self.Players[1].HandCards[15].root.transform.position = self.HSZ.MyCards[2].root.transform.position
		self.Players[1].HandCards[16]:SetData(arr[3])
		self.Players[1].HandCards[16]:Show(true)
		self.Players[1].HandCards[16].root.transform.position = self.HSZ.MyCards[3].root.transform.position
		
		coroutine.wait(0.5)
		self.Players[1].HandCards[14].root.transform:DOLocalMove(self.Players[1].posHandCard[14], 0.2)
		self.Players[1].HandCards[15].root.transform:DOLocalMove(self.Players[1].posHandCard[15], 0.2)
		self.Players[1].HandCards[16].root.transform:DOLocalMove(self.Players[1].posHandCard[16], 0.2)

		--移动别人的
		for i=2,4 do
			local player = self.Players[i]
			self.HSZ.BackCard[i].root:SetActive(false)
			if player.seatData ~= nil and player.seatData.uid ~= nil and player.seatData.uid ~= "" then
				for n=1, 3 do
					player.HandCards[13+n].root.transform.position = self.HSZ.BackCard[i][n].posStart
					player.HandCards[13+n]:Show(true)
					player.HandCards[13+n].root.transform:DOLocalMove(self.Players[i].posHandCard[13 + n], 0.2)
				end
			end
		end

		coroutine.wait(0.3)	--牌飞到手中 重新排序	
		
		self.Players[1]:ResortHandCard()
		self.HSZ.objHSZRoot:SetActive(false)

	end)
end

--初始化回放的三张牌
function TableBaseView:InitPlaybackHSZ()
	self.HSZ.objPlaybackRoot = GetComponentWithPath(self.HSZ.objHSZRoot, "Playback", ComponentTypeName.Transform).gameObject	--换三张回放主节点
	self.HSZ.aniPlayback = GetComponentWithPath(self.HSZ.objPlaybackRoot, "aniroot", "UnityEngine.Animator")	--回放动画
	self.HSZ.playbackCard = {}
	for i=1,4 do
		self.HSZ.playbackCard[i] = {}
		self.HSZ.playbackCard[i].root = GetComponentWithPath(self.HSZ.aniPlayback.gameObject, tostring(i), ComponentTypeName.Transform).gameObject
		self.HSZ.playbackCard[i].root:SetActive(false)
		for n=1,3 do
			local obj = GetComponentWithPath(self.HSZ.playbackCard[i].root, tostring(n), ComponentTypeName.Transform).gameObject	--换三张回放主节点
			self.HSZ.playbackCard[i][n] = TableCard:new()
			self.HSZ.playbackCard[i][n]:Init(obj)
		end
	end
end

--换三张回放 交出三张牌
function TableBaseView:HuanSanZhangPlayback_1(data)
	self.HSZ.objHSZArr:SetActive(true)
	self.HSZ.aniPlayback.speed = 0
	for i=1, #data.items do
		local item = data.items[i]
		local index = self.module.GetPlayerIndexByPcode(item.pcode).PlayerIndex
		local cards = string.split(item.ChangeTiles)
		for n=1, 3 do
			self.HSZ.playbackCard[index][n]:SetData(cards[n])
			self.HSZ.playbackCard[index][n]:Show(true)
		end
		self.HSZ.playbackCard[index].root:SetActive(true)
		
		--减少玩家的三张手牌
		local handcardData = self.Players[index]:GetHandCardValue(true)
		local nCount = #handcardData
		for i=1,3 do
			for n=1, nCount do
				if handcardData[n] == cards[i] then
					table.remove(handcardData, n)
					table.insert(handcardData, "")	--插入空牌
				end
			end
		end
		self.Players[index]:SetShowHand()
	end
	self.HSZ.objPlaybackRoot:SetActive(true)
	self.HSZ.objHSZRoot:SetActive(true)
end

--换三张回放 收到三张牌
function TableBaseView:HuanSanZhangPlayback_1(data)
	self:start_lua_coroutine(function()
		self.HSZ.aniPlayback.speed = 1
		self.HSZ.aniPlayback:Play("MJ_HuanSanZhang_Ani", 0, 0) --播放动画
		coroutine.wait(0.3) 
		self.HSZ.objHSZArr:SetActive(false)
		--开始换牌
		for i=1, #data.items do
			local item = data.items[i]
			local index = self.module.GetPlayerIndexByPcode(item.pcode).PlayerIndex
			local cards = string.split(item.ChangeTiles)
			for n=1, 3 do
				self.HSZ.playbackCard[index][n]:SetData(cards[n])
				self.HSZ.playbackCard[index][n]:Show(true)
			end
			self.HSZ.playbackCard[index].root:SetActive(true)
		end

		coroutine.wait(0.5)

		--开始飞牌到手中
		for i=1, #data.items do
			local player = self.module.GetPlayerIndexByPcode(data.items[i].pcode)
			local cards = string.split(item.ChangeTiles)
			for n=1,3 do
				player.HandCards[13+n]:SetData(cards[n])
				local pos = player.HandCards[13+n].root.transform.position
				player.HandCards[13+n].root.transform.position = self.HSZ.playbackCard[player.PlayerIndex][n].root.transform.position
				player.HandCards[13+n]:Show(true)
				player.HandCards[13+n].root.transform:DOMove(pos, 0.2)
			end
			self.HSZ.playbackCard[player.PlayerIndex].root:SetActive(false)
		end
		self.HSZ.objPlaybackRoot:SetActive(false)
		self.HSZ.objHSZRoot:SetActive(false)

		coroutine.wait(0.5)
		--重置展示牌
		for i=1,#data.items do
			local player = self.module.GetPlayerIndexByPcode(data.items[i].pcode)
			local cards = string.split(item.ChangeTiles)
			local showCards = player:GetHandCardValue(true)
			table.insert(showCards, cards[1])
			table.insert(showCards, cards[2])
			table.insert(showCards, cards[3])
			player:ResortShowCard()
		end
		
	end)
end

--------------------------------------------------------------------------------------------------------------
------------------------------------------换三张End-----------------------------------------------------------
--------------------------------------------------------------------------------------------------------------

function TableBaseView:PlaySound(soundName)
	local path = "majiang/sound/common/" .. soundName .. ".bytes"
	ModuleCache.SoundManager.play_sound('majiang', path, soundName)
end

return TableBaseView 