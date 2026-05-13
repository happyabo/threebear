local packageHead       = "package.majiang.module."
require(packageHead .. "tablebase.mjconfig")
local ModuleCache       = ModuleCache
local class             = require("lib.middleclass")
local list              = require("list")
local ModuleBase        = require('core.mvvm.module_base')

local Manager           = require("package.public.module.function_manager")
local TableBaseModule   = class('tableBaseModule', ModuleBase)
local Time              = UnityEngine.Time
local TableManager      = TableManager
local ComponentTypeName = ModuleCache.ComponentTypeName
local CSmartTimer       = ModuleCache.SmartTimer.instance
local GameSDKInterface  = ModuleCache.GameSDKInterface
local WechatManager     = ModuleCache.WechatManager
local audioMusic        = ModuleCache.SoundManager.audioMusic
local string            = string
local json              = ModuleCache.Json
local VoiceManager      = require("manager.voice_manager")()
local GetComponentWithPath = ModuleCache.ComponentUtil.GetComponentWithPath
local MJ_Config         = require("package.majiang13.module.tablebase.mjconfig")


function TableBaseModule:initialize(...)
    ModuleBase.initialize(self, ...)
    self.view:InitOther()

    MJ_Config.mammonCardCode = "NO"

    self.bqTime=5--发送表情的时间限制
	self.bqDelta=self.bqTime
	self.voiceNum = 0
    self.UploadingVoice = false
    self.DownloadingVoice = false
    self.PlayingVoice = false
    self.getvoiceList = {}
    self.playvoiceList = {}
	self.lastUpdateTime=0
    self.lastUpdateBeatTime = 0
    
    VoiceManager.Init()
    VoiceManager.OnStartRecord=function()
        self.view.voicePannel:SetActive(true)
    end 

    VoiceManager.OnStopRecord=function(isRecording)
        self.view.voicePannel:SetActive(false)
        if isRecording then
            --结束播放释放按钮声音
            ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
        end
    end

    VoiceManager.OnStartPlayingVoice=function(data)
        self.view:Playvoice(data)
    end

    VoiceManager.OnEndPlayingVoice=function(data)
        self.view:Onvoicestop(data)
    end

    self:InitEx()
end

--初始化其他 给继承的类使用
function TableBaseModule:InitEx()
    
end

--监听事件
function TableBaseModule:on_module_event_bind()
    CardMessageManager.LISTENREADYCallBack = function ()
		  self:ReadyRequest()
    end
    
    CardMessageManager.RoomInfoCallBack = function (data)   --房间信息
		  self:RoomInfo_Cast(data)
    end
    
    CardMessageManager.PositionCode = function (data)
		  self:PositionCode_Cast(data)
    end
    
    CardMessageManager.CardPositionStatusList = function(data)
		  self:PositionStatusList_Cast(data)
    end
    
    CardMessageManager.ShowButtons = function(data)
        self:ShowButtons_Cast(data)
    end

    CardMessageManager.CardVoice = function(data)
        --语音
        self:CardVoice_Cast(data)
    end
    
    CardMessageManager.Finish = function ( data )
		  self:Finish_Cast(data)
    end

    CardMessageManager.CardTotalSummary = function(data)
        self:SetTotalSummary(data)
	end

    
    CardMessageManager.ExpressNoiceCallBack=function(data)  --表情通知
      ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
      self.view:ShowPlayerBq(data.pcode, tonumber(data.eid))
	end

    CardMessageManager.NoiceCallBack=function(data)         --快捷语通知
      ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
      self.view:ShowPlayerSaid(data.pcode, tonumber(data.noiceid))
    end
    
    CardMessageManager.CardVoice = function(data)        --语音
        self:CardVoice_Cast(data)
    end

    ModuleCache.CardVoiceMng.UploadCallback = function(objkey)
        if objkey and objkey ~= "" then
            self.CurCardVoice.fileid = objkey
            CardMessageManager.CardVoice_Request(self.CurCardVoice)
        else
        	ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("录音上传中请稍后再试")
        end
        self.UploadingVoice = false
    end

    ModuleCache.CardVoiceMng.DownloadCallback = function(path)
        self.playvoiceList = self.playvoiceList or {}
        if path and path ~= "" then
            self.CurDownloadVoice.filepath = path
            table.insert(self.playvoiceList, self.CurDownloadVoice)
        end
        self.DownloadingVoice = false
    end

    ModuleCache.JMsgManager["OnPlayVoiceStoped"] = function(data)
        self.PlayingVoice = false
        self.view:Onvoicestop()
    end

	CardMessageManager.ExitComfirm=function(data)       ---解散房间确认
		self:ExitComfirm_Cast(data)
    end

    CardMessageManager.ExpressNoiceCallBack=function(data)
		----HelpFun.LogMain('表情通知——————————————————————')
		ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
		self.view:ShowPlayerBq(data.pcode, tonumber(data.eid))
	end

	CardMessageManager.NoiceCallBack=function(data)
		----HelpFun.LogMain('快捷语通知——————————————————————')
		ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
		self.view:ShowPlayerSaid(data.pcode, tonumber(data.noiceid))
    end
    
    EventSystem.AddEventListener(2206, handler(self, self.Price_Cast))      --
    EventSystem.AddEventListener(2107, handler(self, self.Ready_Cast))              --准备的返回
    EventSystem.AddEventListener(2104, handler(self, self.OperationStatus_Cast))    --吃碰杠选择
    EventSystem.AddEventListener(2108, handler(self, self.Operation_Cast))          --收到出牌摸牌吃碰杠胡的操作
    EventSystem.AddEventListener(2111, handler(self, self.Licensing_Cast))          --发牌
    EventSystem.AddEventListener(2112, handler(self, self.HuanSanZhang_Cast))       --换三张
    EventSystem.AddEventListener(2114, handler(self, self.Dices_Cast))              --骰子的点数
    EventSystem.AddEventListener(2134, handler(self, self.Waiting_Cast))            --轮到谁操作了
    EventSystem.AddEventListener(2132, handler(self, self.TingDetail_Cast))         --听牌详细信息
    EventSystem.AddEventListener(2135, handler(self, self.SamllSummary_Cast))       --小结算
    EventSystem.AddEventListener(2136, handler(self, self.DingDiInfo_Cast))         --买底买顶信息
    EventSystem.AddEventListener(2138, handler(self, self.StartGame))               --游戏开始
    EventSystem.AddEventListener(2139, handler(self, self.TimeCountDown))           --时间
    EventSystem.AddEventListener(2140, handler(self, self.CheckReadyButton))        --单个玩家信息 用来判断准备按钮
    EventSystem.AddEventListener(2141, handler(self, self.LicensingAni_Cast))       --发牌动画
    EventSystem.AddEventListener(2142, handler(self, self.GenFeng_Cast))            --跟风
    EventSystem.AddEventListener(2143, handler(self, self.SanBei_Cast))             --三背
    EventSystem.AddEventListener(2145, handler(self, self.HuanSanZhangPlayback_Cast))             --换三张回放
    

end

function TableBaseModule:on_show()
    --隐藏联盟
    local leagueModule = ModuleCache.ModuleManager.get_module("public", "leaguemain")
	if leagueModule ~= nil then
		leagueModule:hide()
    end
    
    ModuleCache.SoundManager.play_music('majiang', "majiang/sound/bgmmusic/bgmfight3.bytes", "bgmfight3", true)
    
end

--开始回放
function TableBaseModule:StartPlayback(data)
    --回放
    self.isPlayback = true
    self.Playback = ModuleCache.ModuleManager.show_module("majiang", "playback", data)
end

function TableBaseModule:on_update(t)
    if not self.view then
        return
    end

    self.bqDelta=self.bqDelta+Time.deltaTime
	if self.bqDelta>self.bqTime then
		self.bqDelta=self.bqTime
	end

    if self.view.update_beat then
        self.view:update_beat()
    end

    local len = #self.view.Players
	for i=1,len do
		self.view.Players[i].AnimationController:Update()
	end

	self.lastUpdateTime = self.lastUpdateTime or 0
    if Time.realtimeSinceStartup - self.lastUpdateTime > 5 then
      self.lastUpdateTime = Time.realtimeSinceStartup
      self.view:RefreshPowerandXinhao()
    end

	self.lastUpdateBeatTime = self.lastUpdateBeatTime or 0
    self.lastUpdateBeatTime = self.lastUpdateBeatTime + Time.deltaTime
      if self.lastUpdateBeatTime >= 1 then
          self.lastUpdateBeatTime = 0
          self.view:ShowBatteryAndTimeInfo()
    end

    VoiceManager.on_update()
end

--- 重置牌桌数据
function TableBaseModule:reset()

end



--- 抬起状态
function TableBaseModule:on_press_up(obj, arg)
    if self.isPlayback then
        return
    end

    self.ispress = false

	if obj == self.view.voicebtn.gameObject then
        VoiceManager.StopRecord(true)
    end
end

--- 开始拖动
--- on_press_up -> on_click -> on_end_drag
function TableBaseModule:on_begin_drag(obj, arg)

end

--- 拖动状态中
function TableBaseModule:on_drag(obj, arg)
    if self.isPlayback then
        return
    end
    if obj.transform.parent.gameObject.name == "handcard" then  --点击了手牌
        self.view:OnDrag_HandCard(tonumber(obj.name), arg)
    end
end

--- 结束拖动
function TableBaseModule:on_end_drag(obj, arg)
    if self.isPlayback then
        return
    end
    if obj.transform.parent.gameObject.name == "handcard" then  --点击了手牌
        self.view:OnDrag_End_HandCard(tonumber(obj.name))
    end
end

--- 开始按下状态
function TableBaseModule:on_press(obj, arg)
    self.ispress = true

	if obj == self.view.voicebtn.gameObject then
        VoiceManager.StartRecord(self.modelData.userInfo.id, self.myPCode)
    end
end

function TableBaseModule:on_click(obj, arg)
    if obj.transform.parent.gameObject.name ~= "handcard" then  --手牌不播放声音
        ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    end
    
    if self.isPlayback then
        return
    end

    if obj.transform.parent.gameObject.name == "handcard" then  --点击了手牌
        self.view:OnClick_HandCard(tonumber(obj.name))
    elseif obj.name == "btnTest" then
        self:Test()
    elseif obj==self.view.btnBQ.gameObject then
		ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, true)
	elseif obj==self.view.bqPanel then
		ModuleCache.ComponentUtil.SafeSetActive(self.view.bqPanel, false)
    elseif  obj.transform.parent and obj.transform.parent.gameObject==self.view.bqParent then---发送表情
		if self.bqDelta<self.bqTime then
			local lTime =self.bqTime-self.bqDelta
			ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~  请'..math.ceil(lTime)..'秒后再发!')
			return
		end
		local noice={}
		noice.pcode = self.myPCode;
		noice.eid =obj.name
		CardMessageManager.CardExpressNoice_Request(noice)
		self.bqDelta=0
	elseif  obj.transform.parent and obj.transform.parent.gameObject==self.view.yyParent then---发送快捷文字
		if self.bqDelta<self.bqTime then
			local lTime =self.bqTime-self.bqDelta
			ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~  请'..math.ceil(lTime)..'秒后再发!')
			return
		end
		local noice={}
		noice.pcode = self.myPCode;
		noice.noiceid =obj.name
		CardMessageManager.CardNoice_Request(noice)
        self.bqDelta=0
    elseif obj.name == "allbg" then
        self.view:SelectCard(0)
		self.view.objTing:SetActive(false)
	elseif obj == self.view.HSZ.btnHSZSure.gameObject then
		self.view:SureHuanSanZhang()
    end
end

function TableBaseModule:Test()
    local msg = "{\"dn\":false,\"lcd\":\"房间号:198163|玩法:10分/明牌庄/牛4倍\",\"rcd\":\"4/4局  4人房 2020-09-25 21:59\",\"items\":[{\"pcode\":0,\"uid\":\"679944\",\"userid\":\"679944\",\"nn\":\"游客679944\",\"a\":\"http://down.yjuheng.com/headimg/53.png\",\"wt\":0,\"et\":0,\"lt\":4,\"s\":-750.0,\"irc\":true,\"ibw\":false,\"idsc\":null,\"rounditems\":[{\"roundnum\":1,\"pointschange\":-200.0},{\"roundnum\":2,\"pointschange\":-250.0},{\"roundnum\":3,\"pointschange\":-100.0},{\"roundnum\":4,\"pointschange\":-200.0}],\"iee\":false,\"ibr\":false},{\"pcode\":1,\"uid\":\"338704\",\"userid\":\"338704\",\"nn\":\"游客338704\",\"a\":\"http://down.yjuheng.com/headimg/186.png\",\"wt\":3,\"et\":0,\"lt\":1,\"s\":1350.0,\"irc\":false,\"ibw\":true,\"idsc\":null,\"rounditems\":[{\"roundnum\":1,\"pointschange\":100.0},{\"roundnum\":2,\"pointschange\":750.0},{\"roundnum\":3,\"pointschange\":-100.0},{\"roundnum\":4,\"pointschange\":600.0}],\"iee\":false,\"ibr\":false},{\"pcode\":2,\"uid\":\"682126\",\"userid\":\"682126\",\"nn\":\"游客682126\",\"a\":\"http://down.yjuheng.com/headimg/35.png\",\"wt\":1,\"et\":0,\"lt\":3,\"s\":-250.0,\"irc\":false,\"ibw\":false,\"idsc\":null,\"rounditems\":[{\"roundnum\":1,\"pointschange\":300.0},{\"roundnum\":2,\"pointschange\":-250.0},{\"roundnum\":3,\"pointschange\":-100.0},{\"roundnum\":4,\"pointschange\":-200.0}],\"iee\":false,\"ibr\":false},{\"pcode\":3,\"uid\":\"714866\",\"userid\":\"714866\",\"nn\":\"游客714866\",\"a\":\"http://down.yjuheng.com/headimg/150.png\",\"wt\":1,\"et\":0,\"lt\":3,\"s\":-350.0,\"irc\":false,\"ibw\":false,\"idsc\":null,\"rounditems\":[{\"roundnum\":1,\"pointschange\":-200.0},{\"roundnum\":2,\"pointschange\":-250.0},{\"roundnum\":3,\"pointschange\":300.0},{\"roundnum\":4,\"pointschange\":-200.0}],\"iee\":false,\"ibr\":false}],\"leagueinfo\":{\"name\":\"不赌不知时运到\",\"id\":4,\"headurl\":\"http://192.168.1.134:10900/upload/defaultUnion.png\",\"sgi\":100004,\"ipr\":false,\"leaguetabledesc\":\"10分/明牌庄/牛4倍\",\"leaguetableop\":\"{\\\"basechip\\\":10,\\\"playingmethod\\\":\\\"1142220\\\",\\\"maxnum\\\":4,\\\"gametype\\\":100,\\\"voicesetting\\\":0,\\\"outchip\\\":600,\\\"ext\\\":\\\"111111111111\\\",\\\"chashui\\\":5,\\\"inchip\\\":6000,\\\"maxinning\\\":4}\"},\"id\":228,\"guid\":null,\"sm\":0,\"nci\":false}"

    -- {"pcode":"south","startIndex":48,"roundProcess":"","deskCardsStatus":"1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1","faceReversecards":"","facefSelfBarCodes":"","facehandCards":"","facehandCardCount":16,"faceDown":false,"facefailCards":"","failCards":"","mammonCardCode":"B1","nextReversecards":"","nextSelfBarCodes":"","nexthandCards":"","nexthandCardCount":17,"nextDown":false,"nextfailCards":"","preReversecards":"","preSelfBarCodes":"","prehandCards":"","prehandCardCount":16,"preDown":false,"prefailCards":"","selfReversecards":"","selfSelfBarCodes":"","selfhandCards":"W1,W3,W4,W5,W7,T1,T5,T8,T9,Z3,B3,B4,B7,B8,B8,B9","selfDown":false,"selffailCards":"","showCardCode":"B1","showCradIndex":34,"lastPlayPositionCode":"east","faceReversecardsPositionCodes":"","nextReversecardsPositionCodes":"","preReversecardsPositionCodes":"","selfReversecardsPositionCodes":"","faceCCHBarcards":"","nextCCHBarcards":"","preCCHBarcards":"","selfCCHBarcards":"","sm":0,"nci":false,"id":0,"guid":null}
    local data = json.decode(msg)
    --self:Operation_Cast(msg)
    self.view:FinishHuanSanZhang(data)
    
end


function TableBaseModule:clear()

end

--发送玩家验证信息
function TableBaseModule:ReadyRequest( ... )
	local authInfo =  {}
	authInfo.teahouseid = 0
	authInfo.username = Const.Username
	authInfo.access_token = Const.Access_Token
	authInfo.clientip = Const.ClientIp

	local Location = ModuleCache.GPSManager.GetLocation( self.modelData.userInfo.showLocation )
	authInfo.latitude =  Location.Latitude
	authInfo.longitude = Location.Longitude
	authInfo.address = Location.Address
	
	authInfo.clientversion = Const.Version
	
	CardMessageManager.AuthInfo_Request(authInfo)
end

--收到房间消息
function TableBaseModule:RoomInfo_Cast(data)
    --self:SetRoomNum()
    self.roomInfo = data
    self.roomRule = json.decode(self.roomInfo.leagueinfo.leaguetableop)
    self.nMaxPlayer = self.roomRule.maxnum
    if self.nMaxPlayer == 2 and self.bInitOutCard2 == nil then
        self.view.Players[1]:InitOutCard2()
        self.view.Players[3]:InitOutCard2()
        self.bInitOutCard2 = true
    end
    if self.modelData.leagueManger then
        self.modelData.leagueManger:SetLeagueIDAndGame(self.roomInfo.leagueid, Const.gameType)
    end
    
    self.view:SetRoomInfo(data)
end

--收到玩家位置索引信息
function TableBaseModule:PositionCode_Cast(data)
    self.myPCode = data.pcode
end

--收到玩家位置信息列表
function TableBaseModule:PositionStatusList_Cast(data)
    self.PlayerData = data.items
    self.view:SetPlayerInfo(data.items) --设置玩家信息
    for i=1, #data.items do
        if data.items[i].positionCode == self.myPCode then
            self.view:SetPosRotation(data.items[i].selfWindPosition)
            break
        end
    end

    --隐藏对应的节点
    if self.roomRule.maxnum == 3 then   --3人隐藏南方
        for i=1, #self.view.Players do
            if self.view.Players[i].seatData.positionCode == "south" then
                self.view.Players[i].root:SetActive(false)
                break
            end
        end
    elseif self.roomRule.maxnum == 2 then
        self.view.Players[2].root:SetActive(false)
        self.view.Players[4].root:SetActive(false)
    end
    
end

--获取玩家索引
function TableBaseModule:GetPlayerIndexByPcode(pcode)
    --先转换索引 east=1  souuh=2 west=3 north=4
    local maxPlayer = 4
    local myPcode = self:ChangePcode(self.myPCode)
    local tarPcode = self:ChangePcode(pcode)

    local index = (tarPcode + maxPlayer - myPcode) % maxPlayer + 1
    return self.view.Players[index]
end

--获取玩家风位
function TableBaseModule:GetWindPos(pcode)
    if self.PlayerData == nil then
        return 0
    end
    for i=1, #self.PlayerData do
        if self.PlayerData[i].positionCode == pcode then
            local pos = self.PlayerData[i].selfWindPosition
            return pos
        end
    end
    return 0
end

--转换pcode
TableBaseModule.posCode = {"east", "south", "west", "north"}
function TableBaseModule:ChangePcode(pcode)
    for i=1, 4 do
        if pcode == self.posCode[i] then
            return i
        end
    end
    return 0
end

--收到显示按钮信息
function TableBaseModule:ShowButtons_Cast(data)
    if self.gameData == nil then
        self.view.btnStart.gameObject:SetActive(data.ss)    --开始按钮
    else
        self.view.btnStart.gameObject:SetActive(false)    --开始按钮
    end
end

--收到退出
function TableBaseModule:BeforeExit_Cast(data)
    
end

--收到退出房间
function TableBaseModule:Finish_Cast(data)
    if data.msg ~= nil and data.msg ~= "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(data.msg)
    end
    if self.totalData == nil then
        ModuleCache.ModuleManager.destroy_package("majiang")
        ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
        CardMessageManager.HandleCardExit() 
    end
end

--收到语音
function TableBaseModule:CardVoice_Cast(data)
    
end

--收到什么东东
function TableBaseModule:Price_Cast(msg)
    self.PriceData = json.decode(msg)
end

--请求准备
function TableBaseModule:Request_Ready()
    local msg = {}
    msg.status = true
    CardMessageManager.SendMessage(Room_Request_Data.Message_ID.CMS_CAST_CardReady, msg)
end

--请求开始
function TableBaseModule:Request_Start()
    local msg = {}
    msg.status = true
    msg.start = true
    CardMessageManager.SendMessage(Room_Request_Data.Message_ID.CMS_CAST_CardReady, msg)
end

--收到准备
function TableBaseModule:Ready_Cast(msg)
    local data = json.decode(msg)
    if data.pcode == self.myPCode then
        self.view.btnReady.gameObject:SetActive(false)
    end
    --显示准备标记
    local player = self:GetPlayerIndexByPcode(data.pcode)
    player.objStatusReady:SetActive(not data.status)
end

--收到骰子点数
function TableBaseModule:Dices_Cast(msg)
    local data = json.decode(msg)
    --记录专家位置
    self.bankerPCode = data.bankerPostionCode
    self.view:ShowDices(data.dicPoint1, data.dicPoint2)
end

--收到发牌信息
function TableBaseModule:Licensing_Cast(msg)
    self.gameStarted = true
    self.view.objHandCardBlock:SetActive(false)
    self.view.bOutedCard = nil
    for i=1, #self.view.Players do
        self.view.Players[i]:HideReady()
    end
    local data = json.decode(msg)
    self.gameData = data    --保存数据
    --计算剩余牌张数
    self.nLeftCardCount = self:GetLeftCardCount(data.deskCardsStatus)
    self.view:Refresh_LeftCardCount(self.nLeftCardCount)
    local stringutil = require("util.string_util")
    self.mammonCardCode = data.mammonCardCode
    if data.mammonCardCode ~= nil and type(data.mammonCardCode) == "string" and data.mammonCardCode ~= "" then
        self.view.cardCai:SetData(data.mammonCardCode)
        self.view.cardCai:Show(true)
        self.view.objCaiShen:SetActive(true)
        MJ_Config.mammonCardCode = data.mammonCardCode
        --让财神牌的ID变为最小, 白板牌的ID替换为财神牌的ID
        MJ_Config.Card_ID["Z3"] = MJ_Config.Card_ID[MJ_Config.mammonCardCode]
        MJ_Config.Card_ID[MJ_Config.mammonCardCode] = -1
    else
        --self.view.objCaiShen:SetActive(false)
    end
    

    --转换牌的信息 (以前定协议的人就不会用数组吗!!!)
    local playersCardData = {}
    playersCardData[1] = {}
    playersCardData[1].downCards = data.selfReversecards    --摆牌(吃碰等)
    playersCardData[1].downcardPos = data.selfReversecardsPositionCodes        --谁提供的吃椪杠的牌
    playersCardData[1].gangCards = data.selfSelfBarCodes    --暗杠牌
    playersCardData[1].handCards = data.selfhandCards       --手牌
    playersCardData[1].handCardsCount = data.facehandCardCount   --手牌数量
    playersCardData[1].outCards = data.selffailCards        --出牌

    playersCardData[2] = {}
    playersCardData[2].downCards = data.nextReversecards    --摆牌(吃碰等)
    playersCardData[2].downcardPos = data.nextReversecardsPositionCodes        --谁提供的吃椪杠的牌
    playersCardData[2].gangCards = data.nextSelfBarCodes    --暗杠牌
    playersCardData[2].handCards = data.nexthandCards       --手牌
    playersCardData[2].handCardsCount = data.nexthandCardCount   --手牌数量
    playersCardData[2].outCards = data.nextfailCards        --出牌

    playersCardData[3] = {}
    playersCardData[3].downCards = data.faceReversecards    --摆牌(吃碰等)
    playersCardData[3].downcardPos = data.faceReversecardsPositionCodes        --谁提供的吃椪杠的牌
    playersCardData[3].gangCards = data.facefSelfBarCodes    --暗杠牌
    playersCardData[3].handCards = data.facehandCards       --手牌
    playersCardData[3].handCardsCount = data.facehandCardCount   --手牌数量
    playersCardData[3].outCards = data.facefailCards        --出牌

    playersCardData[4] = {}
    playersCardData[4].downCards = data.preReversecards    --摆牌(吃碰等)
    playersCardData[4].downcardPos = data.preReversecardsPositionCodes        --谁提供的吃椪杠的牌
    playersCardData[4].gangCards = data.preSelfBarCodes    --暗杠牌
    playersCardData[4].handCards = data.prehandCards       --手牌
    playersCardData[4].handCardsCount = data.prehandCardCount   --手牌数量
    playersCardData[4].outCards = data.prefailCards        --出牌

    self.bHuPai = (data.facehandCards ~= nil and data.facehandCards ~= "")   
    
    self.view:Refresh_TableCards(playersCardData)
end

--换三张消息
function TableBaseModule:HuanSanZhang_Cast(msg)
	local data = json.decode(msg)
	if data.status == 0 then	--提示换三张
		self.view:StartHuanSanZhang(data)
	elseif data.status == 1 then  --有玩家完成了换三张 展示
		self.view:PlayerHuanSanZhang(data)
	elseif data.status == 2 then  --所有玩家完成了换三张
		self.view:FinishHuanSanZhang(data)
	end
end

--换三张回放
function TableBaseModule:HuanSanZhangPlayback_Cast(msg)
    local data = json.decode(msg)
    if data.items[1].status == 1 then
        self.view:HuanSanZhangPlayback_1()
    elseif data.items[1] == 2 then
        self.view:HuanSanZhangPlayback_2()
    end
end

--计算剩余牌张数
function TableBaseModule:GetLeftCardCount(szCards)
    local arr = string.split(szCards, ",")
    local nCount = #arr
    local ret = 0
    for i=1, nCount do
        if arr[i] == "1" then
            ret = ret + 1
        end
    end
    return ret
end

--请求出牌
function TableBaseModule:Request_OutCard(card)
    local msg = {}
    msg.opt = "Play"
    msg.status = true
    msg.prams = card
    CardMessageManager.SendMessage(2152, msg)
end

--收到吃碰杠操作的提示
function TableBaseModule:OperationStatus_Cast(msg)
    --先设置不能出的牌置灰
    local data = json.decode(msg)
    if data.playDisabled ~= nil and type(data.playDisabled) == "string" then
        local arr = string.split(data.playDisabled, ",")
        self.view:SetHandCardGray(arr)
    else
        self.view:SetHandCardGray({})
    end
    
    self.view.OperatControl:ShowInfo(data)
    self.view:SetTingCard(data.tingTiles)
end

--收到出牌及吃碰杠的操作
function TableBaseModule:Operation_Cast(msg)
    local data = json.decode(msg)
    self.view:ShowTurn(data.actionPostionCode)
    self.view.objHandCardBlock:SetActive(false)
    self.view.bOutedCard = nil
    if data.actionName == "Play" then   --出牌
        self.view:ShowOutCard(data)
    elseif data.actionName == "Get" or data.actionName == "B-Get" then    --摸牌
        self.view:GetCard(data)
    elseif data.actionName == "Eat" then    --吃牌
        self.view:OperatCard(data)
    elseif data.actionName == "Touch" then    --碰牌
        self.view:OperatCard(data)
    elseif data.actionName == "Bar" then    --杠牌
        self.view:OperatCard(data)
    elseif data.actionName == "CCH-Bar" then    --补花
        self.view:OperatCard(data)
    elseif data.actionName == "H-Bar" then    --杠头杠(白板杠)
        self.view:OperatCard(data)
    elseif data.actionName == "Hu" then    --杠牌
        self.view:Hupai(data)
    end

    
end

--收到听牌详细信息
function TableBaseModule:TingDetail_Cast(msg)
    local data = json.decode(msg)
    self.view:ShowTingInfo(data)
end

--收到小结算消息
function TableBaseModule:SamllSummary_Cast(msg)
    local data = json.decode(msg)
    self.samllSummary = ModuleCache.ModuleManager.show_module("majiang", "smallsummary", data)
    self.view.OperatControl:Show(false)
end

--轮到谁行动
function TableBaseModule:Waiting_Cast(msg)
    local data = json.decode(msg)
    self.view:ShowTurn(data.pcode)
end

--游戏开始
function TableBaseModule:StartGame(msg)
    self.totalData = nil
    self.view:ClearTable()
    self.view:PlaySound("start")
    local data = json.decode(msg)
    self:start_lua_coroutine(function()
        self.view.objStartAni:SetActive(true)
        coroutine.wait(1)
        self.view.objStartAni:SetActive(false)
    end)
    ModuleCache.ModuleManager.hide_module("majiang", "smallsummary")
end

--发牌动画
function TableBaseModule:LicensingAni_Cast(msg)
    self.view:PlayLicensingAni()
end

--跟风
function TableBaseModule:GenFeng_Cast(msg)
    local data = json.decode(msg)
    local player = self:GetPlayerIndexByPcode(data.positioncode)
    player.txtGenFeng.text = "g" .. tostring(data.nGenFengTimes)
end

--三背
function TableBaseModule:SanBei_Cast(msg)
    local data = json.decode(msg)
    local player = self:GetPlayerIndexByPcode(data.positioncode)
    if data.nSanBeiTimes > 0 then
        local altlas = "majiang/module/table/majiang_tableplayer.atlas"
        local spriteName = "desk_ico_bei_" .. tostring(data.nSanBeiTimes)
        player.imgSanBei.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(altlas, spriteName)
        player.imgSanBei.gameObject:SetActive(true)
    else
        player.imgSanBei.gameObject:SetActive(false)
    end
    
end

--时间
function TableBaseModule:TimeCountDown(msg)
    local data = json.decode(msg)
    if self.view ~= nil then
        if data.cp == 3 then    --清除定时器
            self.view.txtTime.text = "00"
        elseif data.cp == 2 then    --小结算倒计时
            local summary_module = ModuleCache.ModuleManager.get_module("majiang", "smallsummary")
            if summary_module then
                summary_module.view.txtTimeNext.text = tostring(data.cd)
            end
        else
            if data.cd == nil or data.cd == "" then
                data.cd = 0
            end
            local zero = (tonumber(data.cd) < 10 and "0" or "") 
            self.view.txtTime.text = zero .. tostring(data.cd)
            if data.cp < 5 then --出牌最后5秒需要播放声音
                local bCanOut = (self.view.Players[1].HandCardCount % 3 == 2)
                if bCanOut then
                    self.view:PlaySound("timedown")
                end
            end
        end
    end
end

--检查准备按钮
function TableBaseModule:CheckReadyButton(msg)
    local data = json.decode(msg)
    local player = self:GetPlayerIndexByPcode(data.positionCode)
    if data.positionCode == self.myPCode then   --自己
        if not self.gameStarted then
            self.view.btnReady.gameObject:SetActive(not data.ready)
        else
            self.view.btnReady.gameObject:SetActive(false)
        end
    end

    if not self.gameStarted then
        player.objStatusReady:SetActive(data.ready)
    end
    
end


--解散结果
function TableBaseModule:DissoveResult_Cast(msg)
    local data = json.decode(msg)
    if data.result then
        ModuleCache.ModuleManager.hide_module("public", "alertdialog")
    end
end

--销毁时触发
function TableBaseModule:on_destroy()
    VoiceManager.ReSet()
    ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
    self.isDestroy = true
    if self.isPlayback then
        UnityEngine.Time.timeScale = 1
    end
end

--解散房间确认
function TableBaseModule:ExitComfirm_Cast(data)
    CardMessageManager.needCancelDissoveRoom = true
	ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel(data.msg, function( )
		CardMessageManager.needCancelDissoveRoom = false
		self:ExitConfigResult(true)
	end, function( )
		CardMessageManager.needCancelDissoveRoom = false
		self:ExitConfigResult(false)
	end)
end

--回答解决房间
function TableBaseModule:ExitConfigResult(b)
	local msg = {}
	msg.status = b
	CardMessageManager.ExitConfigResult_Request(msg)
end

--语音消息
function TableBaseModule:CardVoice_Cast(VoiceData)
    table.insert(self.getvoiceList, VoiceData)
end

--下载语音
function TableBaseModule:Downloadvoice()
    if not self.DownloadingVoice then
        if #self.getvoiceList > 0 then
            local item = self.getvoiceList[1]
            self.CurDownloadVoice = item
            table.remove(self.getvoiceList, 1)
			self.DownloadingVoice = true
            ModuleCache.CardVoiceMng:DownloadVoice(item.fileid)
        end
    end
end

--播放语音
function TableBaseModule:Playvoice()
    if not self.PlayingVoice then
        if #self.playvoiceList > 0 then
            local item = self.playvoiceList[1]
			table.remove(self.playvoiceList, 1)
            self.view:Playvoice(item)
            self.PlayingVoice = true
        end
    end
end

function TableBaseModule:on_app_focus( state )
    print("TableBaseModule:on_app_focus state="..tostring(state))
    if not state then
        --如果在录音就退出
        VoiceManager.StopRecord(true)
    end
end

function TableBaseModule:SetTotalSummary(data)
    self.totalData = data
    self.samllSummary.view:RefreshButton()
end

--大结算消息
function TableBaseModule:ShowTotalSummary()
    local msg = {}
    msg.roomInfo = self.roomInfo
    msg.TotalSummary = self.totalData
    msg.OnExit=function (  )
		CardMessageManager.ExitRoom()
		ModuleCache.ModuleManager.destroy_package("majiang")
		ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
    end
    ModuleCache.ModuleManager.show_module("public", "totalsummary", msg)
end


--请求解散房间
function TableBaseModule:Request_DissoveRoom( )
    ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel("是否确定申请解散房间？", 
		function()
			local CardExitApply = {}
			CardExitApply.status = false
			CardMessageManager.CardExitApply_Request(CardExitApply)
		end , nil)
end

--请求退出
function TableBaseModule:Request_Exit( )
    CardMessageManager.ExitRoom()
end

return TableBaseModule