




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local PJTableModule = class('PJTableModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
local json = require("cjson")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")
PJ_Static_Data = {}
PJ_Static_Data.Message_ID = {
	
	CMS_RECEIVE_TuiPaiJiuCardsStatusList = 1103, --清空当前牌局信息(轮次和筹码)
	CMS_RECEIVE_TuiPaiJiuStatusList = 1104, --清玩家状态
	CMS_RECEIVE_BankerPlayer = 2137, --庄家位置
	CMS_RECEIVE_ChipInfo = 2510, --筹码信息
	CMS_RECEIVE_PaiJiuOperation = 1001,	--牌九操作按钮
	CMS_RECEIVE_PaiJiuDiFen = 1003,	--牌九底分
	CMD_RECEIVE_FanWeiTuiZhu = 1108,		--推送范围的下注量
	CMD_RECEIVE_SendCard = 2111,		--发牌
	CMD_RECEIVE_ShowPaiResult = 1005,		--秀牌
	CMD_RECEIVE_WinLoseTrend = 1102,		--输赢走势
	CMD_RECEIVE_ShuangKouBriefSummary = 2120,		--结算
}

function PJTableModule:initialize(...)

	ModuleBase.initialize(self, "pj_table_view", "pj_table_model", ...)

	self.betList = {}
end

function PJTableModule:on_show()
	--HelpFun.LogMain("进入")
	ModuleCache.SoundManager.play_music("pj",  "pj/sound/table.bytes", "table", true)
	ModuleCache.ModuleManager.destroy_module('public', 'pjcreateroom')
end




function PJTableModule:on_model_event_bind()


	self:subscibe_model_event("Event_TuiPaiJiuCardsStatusList", function(eventHead, eventData)     --清桌子		
		self:TuiPaiJiuCardsStatusList_Cast(eventData)
	end)

	self:subscibe_model_event("Event_TuiPaiJiuStatusList", function(eventHead, eventData)     --清玩家状态
		self:TuiPaiJiuStatusList_Cast(eventData)
	end)


	self:subscibe_model_event("Event_BankerPlayer_Cast", function(eventHead, eventData)     --庄家位置		
		self:BankerPlayer_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_ChipInfo", function(eventHead, eventData)     --下注信息
		self.view:ShowChipInfo(eventData)
	end)
	
	self:subscibe_model_event("Event_PaiJiuOperation", function(eventHead, eventData)     --牌九操作按钮
		self:PaiJiuOperation_Cast(eventData)
	end)

	EventSystem.AddEventListener(
		2137,
		function(jsonData)
			--HelpFun.LogMain('庄家位置')
			local data = json.decode(jsonData)
			self:BankerPlayer_Cast(data)
		end
	)
	
	EventSystem.AddEventListener( PJ_Static_Data.Message_ID.CMS_RECEIVE_PaiJiuDiFen,
		function(jsonData)
			--HelpFun.LogMain('牌九底分')
			local data = json.decode(jsonData)
			self:PaiJiuDiFen_Cast(data)
		end
	)

	EventSystem.AddEventListener(PJ_Static_Data.Message_ID.CMD_RECEIVE_FanWeiTuiZhu,
		function(jsonData)
			--HelpFun.LogMain('牌九范围下注推送')
			local data = json.decode(jsonData)
			self:FangWeiTuiZhu_Cast(data)
		end
	)

	EventSystem.AddEventListener(PJ_Static_Data.Message_ID.CMD_RECEIVE_SendCard,
		function(jsonData)
			--HelpFun.LogMain('牌九发牌')
			local data = json.decode(jsonData)
			self:SendCard_Cast(data)
		end
	)

	EventSystem.AddEventListener(PJ_Static_Data.Message_ID.CMD_RECEIVE_ShowPaiResult,
		function(jsonData)
			--HelpFun.LogMain('牌九秀牌')
			local data = json.decode(jsonData)
			self:ShowPaiResult_Cast(data)
		end
	)

	EventSystem.AddEventListener(PJ_Static_Data.Message_ID.CMD_RECEIVE_WinLoseTrend,
		function(jsonData)
			--HelpFun.LogMain('输赢走势')
			local data = json.decode(jsonData)
			self:WinLoseTrend_Cast(data)
		end
	)

	EventSystem.AddEventListener(PJ_Static_Data.Message_ID.CMD_RECEIVE_ShuangKouBriefSummary,
		function(jsonData)
			--HelpFun.LogMain('展示输赢')
			local data = json.decode(jsonData)
			self:ShuangKouBriefSummary_Cast(data)
		end
	)

	EventSystem.AddEventListener(2809,
		function(jsonData)
			--HelpFun.LogMain('牌九骰子')
			local data = json.decode(jsonData)
			self:DicesStatus_Cast(data)
		end
	)

	EventSystem.AddEventListener(1109,
		function(jsonData)
			--HelpFun.LogMain('撤销下注')
			local data = json.decode(jsonData)
			self:CancleChips_Cast(data)
		end
	)
	
	
end

function PJTableModule:on_module_event_bind()

	
	
	CardMessageManager.LISTENREADYCallBack = function ()
		self:ReadyRequest()
	end

	CardMessageManager.RoomInfoCallBack = function (data)
		self:RoomInfo_Cast(data)
	end

	CardMessageManager.BeforeExit = function ( data )
		self:BeforeExit_Cast(data)
	end

	CardMessageManager.CardPositionStatusList = function(data)
		print("pj CardMessageManager.CardPositionStatusList")
		self:CardPositionStatusList_Cast(data.items)
	end

	CardMessageManager.PositionCode = function ( data )
		self:PositionCode_Cast(data)
	end

	CardMessageManager.ShowButtons = function ( data )
		self:ShowButtons_Cast(data)
	end
	
	CardMessageManager.PlayerStatus = function ( data )
		self:PlayerStatus_Cast(data)
	end

	CardMessageManager.Countdown = function(data)
		self:Countdown_Cast(data)
	end
	
	CardMessageManager.SendCard = function (data)
		self:SendCard_Cast(data)
	end

	CardMessageManager.PointsChange = function (data)
		self:PointsChange_Cast(data)
	end

	CardMessageManager.RoundFinish = function ( data)
		self:RoundFinish_Cast(data)
	end

	CardMessageManager.Finish = function( data)
		self:Finish_Cast(data)
	end

	CardMessageManager.ExitComfirm = function ( data) 
		self:ExitComfirm_Cast(data)
	end

	CardMessageManager.ExitResult = function( data)
		self:ExitResult_Cast(data)
	end

	CardMessageManager.CardTotalSummary = function( data )
		self:CardTotalSummary_Cast(data)
	end

	CardMessageManager.CloseClientSocket = function(  )
		self:CloseClientSocket_Cast()
	end

	CardMessageManager.PointsRemain = function( data )
		self:PointsRemain_Cast(data)
	end
	
	CardMessageManager.CardSucExit = function () --退出房间
		self:CardSucExit_Cast()
	end

	CardMessageManager.PJ2TuiZhu = function(data)	--牌九下注
		self:PJ2TuiZhu_Cast(data)
	end

	CardMessageManager.PaiJiuBankerList = function(data)	--牌九下注
		self:PaiJiuZhuangList_Cast(data)
	end

	self:subscibe_package_event("Event_PJ_ExitGame", function(eventHead, eventData)--退出
       self:BeforeExit_Cast()
	end)
	

end


------------------------------------------

------------------------------------------------------------
--消息处理
function PJTableModule:ReadyRequest( )

	local authInfo =  {}
	authInfo.teahouseid = 0
	authInfo.username = Const.Username;
	authInfo.access_token = Const.Access_Token;
	authInfo.clientip = Const.ClientIp;

	local Location = ModuleCache.GPSManager.GetLocation( self.modelData.userInfo.showLocation )
	authInfo.latitude =  Location.Latitude
	authInfo.longitude = Location.Longitude
	authInfo.address = Location.Address
	
	authInfo.clientversion = Const.Version
	
	CardMessageManager.AuthInfo_Request(authInfo)
	--self.msgList = {}

	self.lastUpdateBeatTime = 0
	UpdateBeat:Add(self.UpdateBeat, self)

end



--房间消息
function PJTableModule:RoomInfo_Cast(eventData)
	self.roomInfo = eventData
	self.view:ShowRoomInfo(eventData)

	if self.modelData.leagueManger then
        self.modelData.leagueManger:SetLeagueIDAndGame(self.roomInfo.leagueid, Const.gameType)
    end
end 


--退出房间之前
function PJTableModule:BeforeExit_Cast(eventData )
	CardMessageManager.ExitRoom()
end

--退出房间
function PJTableModule:CardSucExit_Cast()
	
	ModuleCache.ModuleManager.destroy_package("pj")
	--ModuleCache.ModuleManager.show_module_only("public", "hall")
	ModuleCache.SoundManager.play_music("public",  "public/sound/bgmmusic/main.bytes", "main", true)
end

--本人位置
function PJTableModule:PositionCode_Cast( data)
	self.myPCode = data.pcode
	self.view.myPCode = data.pcode
	local playerCount = #self.view.playerList
	local pcodeOfPlayer = data.pcode
	for i = 1, #self.view.playerList do
		self.view.playerList[i].pcode = pcodeOfPlayer % playerCount
		pcodeOfPlayer = pcodeOfPlayer + 1
	end
end

--清玩家状态
function PJTableModule:TuiPaiJiuStatusList_Cast(players)
	self.view:ClearPlayerState(players)
end

--清桌子
function PJTableModule:TuiPaiJiuCardsStatusList_Cast(players)
	self.view:ClearTable()

end

--玩家金额变化
function PJTableModule:PointsRemain_Cast(data )
	for i = 1, #data.items do
		local player = self:GetPlayerForCode(data.items[i].pcode)
		if player ~= nil then
			player.pr = data.items[i].points
			self.view:ShowPlayer(player)
		end
	end
end

--房间玩家的信息
function PJTableModule:CardPositionStatusList_Cast(players)
	self.players = players
	for i = 1, #players do
		self.view:ShowPlayer(players[i])
	end

end


--得到玩家
function PJTableModule:GetPlayerForCode(code )
	
	for i = 1, #self.players do
		if self.players[i].pcode == code then
			return self.players[i]
		end
	end
	return nil
end

--按钮状态
function PJTableModule:ShowButtons_Cast(data)
	self.view:ShowButtnState(data)
end

--玩家状态
function PJTableModule:PlayerStatus_Cast(data )
	if self.myPCode == data.pc then
		self.view:ShowReadyButton(not data.rd)
	end

	self.view:ShowPlayerCardStatus(data)
end

--时间状态
function PJTableModule:Countdown_Cast(data)
	self.view:ShowCDState(data)
end


--分数变化
function PJTableModule:PointsChange_Cast(data )
	self.view:ShowPointChange(data)
end

--选牌
function PJTableModule:CardsStatusList_Cast( data)
	
	for i = 1, #data.items do
		self.view:ShowPlayerState(data.items[i])

		--本人
		if data.items[i].pcode == self.myPCode then
			if data.items[i].icp then
				self:dispatch_package_event("Event_CardTypeChosse_Close", data)
			else
				--if data.items and type(data.items[i].scs) ~= "userdata" then 
				if string.tostring(data.items[i].scs) ~= "" then 
					ModuleCache.ModuleManager.show_module("pj", "pj_cardtypechoose", data.items[i].scs)
				end
			end
		end
	end
	
end

--选牌
function PJTableModule:ThirteenSingleRoadChoices_Cast(data)
	ModuleCache.ModuleManager.show_module("pj", "pj_cardtypechoose", data)
end

function PJTableModule:RoadPoints_Cast( data)
	self.view:SetDaoScoreColumn(data, true)
end


--庄家位置
function PJTableModule:BankerPlayer_Cast(data )
	self.view:ShowBanker(data)
end

--牌九操作按钮
function PJTableModule:PaiJiuOperation_Cast(data)
	self.view:ShowOperation(data)
end

--牌九底分
function PJTableModule:PaiJiuDiFen_Cast(data)
	local string_util = require "util.string_util"
	local strScoreList = string_util.split(data.df, ',')
	self.nCurDiFen = data.cd
	self.view:SetScoreBtns(strScoreList, data.cd)
end

--牌九庄家列表
function PJTableModule:PaiJiuZhuangList_Cast(data)
	self.view:ShowBankerList(data)
end

--牌九下注
function PJTableModule:PJ2TuiZhu_Cast(data)
	self.view.GameView:AddChip(data)
end

--发送下注
function PJTableModule:SendPJTuiZhu(fangwei)
	local data = {}
	data.pcode = self.myPCode
	data.fangwei = fangwei
	data.difen = self.nCurDiFen
	self:SendMsg(PJ_Static_Data.Message_ID.CMS_RECEIVE_PaiJiuDiFen, data)
end

--范围下注推送
function PJTableModule:FangWeiTuiZhu_Cast(data)
	self.view.GameView:SetFanWeiTuiZhu(data)
end

--发牌
function PJTableModule:SendCard_Cast(data)
	self.view.GameView:SendCard(data)
end

--秀牌
function PJTableModule:ShowPaiResult_Cast(data)
	self.view.GameView:ShowPaiResult(data)
end

--输赢走势
function PJTableModule:WinLoseTrend_Cast(data)
	self.view:ShowWinLoseTrend(data)
end

--展示输赢
function PJTableModule:ShuangKouBriefSummary_Cast(data)
	self.view:ShowBriefSummary(data)
end

--展示输赢
function PJTableModule:DicesStatus_Cast(data)
	self.view:ShowDicesStatus(data)
end

--服务器主动下发退出
function PJTableModule:Finish_Cast(data)
	if not (self.roomInfo.leagueid > 0 and self.roomInfo.rdl > 1 ) then
		self:BeforeExit_Cast()
	end 
	
	if data.msg ~= "" then
		ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(data.msg, nil, nil, nil, "确 定")
	end
end

--关闭连接
function PJTableModule:CloseClientSocket_Cast()
	self.alreadyClose = true
	LuaBridge.ClientSocket.CloseSocket(false)
end

--小局结束
function PJTableModule:RoundFinish_Cast(data )
	--HelpFun.LogMain("小局结束清理")
	self.view.GameView:HideChips()
end


------------------------------------------------------


function PJTableModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.exitButton.gameObject then
		self:ExitGameBT_Event()
	elseif obj == self.view.btnReady.gameObject then
		self:CardReadyBT_Event()
	elseif obj == self.view.btnStart.gameObject then
		self:StartGameBT_Event()
	elseif obj == self.view.btnQiangZhuang.gameObject then	--抢庄
		self:GrabBT_Event(1)
	elseif obj == self.view.btnBuQiang.gameObject then	--不抢
		self:GrabBT_Event(0)
	elseif obj == self.view.btnCancleChip.gameObject then	--撤销下注
		self:CancleChip_Event()
	elseif obj == self.view.settingButon.gameObject then
		ModuleCache.ModuleManager.show_module("public", "roomsetting")
	elseif obj.name == "btn_beishu1" then
		self.view:SetScoreBtnsIndex(1)
	elseif obj.name == "btn_beishu2" then
		self.view:SetScoreBtnsIndex(2)
	elseif obj.name == "btn_beishu3" then
		self.view:SetScoreBtnsIndex(3)
	elseif obj.name == "btn_beishu4" then
		self.view:SetScoreBtnsIndex(4)
	elseif obj.name == "Fanwei0" then	
		self:TuiZhu_Event(0)
	elseif obj.name == "Fanwei1" then	
		self:TuiZhu_Event(1)
	elseif obj.name == "Fanwei2" then	
		self:TuiZhu_Event(2)
	elseif obj.name == "Fanwei2" then	
		self:TuiZhu_Event(2)
	elseif obj.name == "Fanwei3" then	
		self:TuiZhu_Event(3)
	elseif obj.name == "Fanwei4" then	
		self:TuiZhu_Event(4)
	elseif obj.name == "Fanwei5" then	
		self:TuiZhu_Event(5)
	elseif obj == self.view.btnShangZhuang.gameObject then	--申请上庄
		self:ZhuangXiaZhuang_Event(1)
	elseif obj == self.view.btnXiaZhuang.gameObject then	--申请下庄
		self:ZhuangXiaZhuang_Event(0)
	end
	
	
end

--准备按钮
function PJTableModule:CardReadyBT_Event()
	local msg = {}
	msg.status = true
	CardMessageManager.CardReady_Request(msg)
	self.view.btnReady.gameObject:SetActive(false)
end

--开始按钮
function PJTableModule:StartGameBT_Event()
	local msg = {}
	msg.status = true
	msg.start = true
	CardMessageManager.CardReady_Request(msg)
	self.view.btnReady.gameObject:SetActive(false)
	self.view.btnStart.gameObject:SetActive(false)
end

--抢庄属性
function PJTableModule:GrabBT_Event(index)
	local msg = {}
	msg.st = index
	self:SendMsg(1002, msg)
	--根据男女播放抢庄和不强声音

end

--撤销下注
function PJTableModule:CancleChip_Event()
	local msg = {}
	msg.type = 1
	self:SendMsg(1105, msg)
end

--撤销下注
function PJTableModule:CancleChips_Cast()
	coroutine.start(function()
		self.view.GameView:CancleChips()
	end)
end

--上庄下庄
function PJTableModule:ZhuangXiaZhuang_Event(status)
	local msg = {}
	msg.st = status
	self:SendMsg(1008, msg)
end


--下注
function PJTableModule:TuiZhu_Event(index)
	if not self.view.bCanTuiZhu then
		return
	end
	local msg = {}
	msg.pcode = self.myPCode
	msg.fangwei = index
	msg.difen = self.view.curChip
	self:SendMsg(1101, msg)
end

--退出房间请求
function PJTableModule:ExitGameBT_Event( )
	local BeforeExit = {}
	BeforeExit.exittype = 0
	CardMessageManager.BeforeExit_Request(BeforeExit)
end

--回答解决房间
function PJTableModule:ExitConfigResult(b)
	local msg = {}
	msg.status = b
	CardMessageManager.ExitConfigResult_Request(msg)
end


function PJTableModule:on_hide()
    UpdateBeat:Remove(self.UpdateBeat, self)
end

function PJTableModule:on_destroy()
    UpdateBeat:Remove(self.UpdateBeat, self)
end



function PJTableModule:UpdateBeat()
    self.lastUpdateBeatTime = self.lastUpdateBeatTime + Time.deltaTime
    if self.lastUpdateBeatTime >= 1 then
        self.lastUpdateBeatTime = 0
        self.view:ShowBatteryAndTimeInfo()
    end
end

return PJTableModule 