
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local RedEnvelopesTableModel = class('redEnvelopesTableModel', Model)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local json = require("cjson")

function RedEnvelopesTableModel:initialize(...)
    Model.initialize(self, ...)

    EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_LISTENREADY,
		function(data)
			--HelpFun.LogMain('广播开始准备')
			local listenReady = json.decode(data)
			Model.dispatch_event(self, "Event_LISTENREADY_Cast", listenReady)
		end
	)

	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_ROOMINFO,
		function(data)
			--HelpFun.LogMain('房间信息')
			local roomInfo = json.decode(data)
			Model.dispatch_event(self, "Event_RoomInfo_Cast", roomInfo)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_PositionCode,
		function(data)
			--HelpFun.LogMain('玩家位置')
			local positionCode = json.decode(data)
			Model.dispatch_event(self, "Event_PositionCode_Cast", positionCode)
		end
	)

	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBPointsRemain,
		function(data)
			--HelpFun.LogMain('玩家货币')
			local HBPointsRemain = json.decode(data)
			Model.dispatch_event(self, "Event_HBPointsRemain_Cast", HBPointsRemain)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBShowButtons,
		function(data)
			--HelpFun.LogMain('按钮状态')
			local HBShowButtons = json.decode(data)
			Model.dispatch_event(self, "Event_HBShowButtons_Cast", HBShowButtons)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBCountDown,
		function(data)
			--HelpFun.LogMain('房间状态')
			local HBCountDown = json.decode(data)
			Model.dispatch_event(self, "Event_HBCountDown_Cast", HBCountDown)
		end
	)
	
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_PlayerStatus,
		function(data)
			--HelpFun.LogMain('玩家状态')
			local PlayerStatus = json.decode(data)
			Model.dispatch_event(self, "Event_PlayerStatus_Cast", PlayerStatus)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBSystemText,
		function(data)
			--HelpFun.LogMain('系统消息')
			local HBSystemText = json.decode(data)
			Model.dispatch_event(self, "Event_HBSystemText_Cast", HBSystemText)
		end
	)

	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_COMMON_BeforeExit,
		function(data)
			--HelpFun.LogMain('退出房间之前')
			local BeforeExit = json.decode(data)
			Model.dispatch_event(self, "Event_BeforeExit_Cast", BeforeExit)
		end
	)

	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBTextMessage,
		function(data)
			--HelpFun.LogMain('正常消息')
			local BeforeExit = json.decode(data)
			Model.dispatch_event(self, "Event_HBTextMessage_Cast", BeforeExit)
		end
	)

	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBTake,
		function(data)
			--HelpFun.LogMain('领取红包信息')
			local HBTake = json.decode(data)
			Model.dispatch_event(self, "Event_HBTake_Cast", HBTake)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBHongBao,
		function(data)
			--HelpFun.LogMain('系统红包')
			local HBHongBao = json.decode(data)
			Model.dispatch_event(self, "Event_HBHongBao_Cast", HBHongBao)
		end
	)
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_CLHongBao,
		function(data)
			--HelpFun.LogMain('玩家红包')
			local CLHongBao = json.decode(data)
			Model.dispatch_event(self, "Event_CLHongBao_Cast", CLHongBao)
		end
	)

	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_COMMOM_HBCheck,
		function(data)
			--HelpFun.LogMain('打开红包返回')
			local HBCheck = json.decode(data)
			Model.dispatch_event(self, "Event_HBCheck_Cast", HBCheck)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_RoundFinish,
		function(data)
			--HelpFun.LogMain('局结束')
			local RoundFinish = json.decode(data)
			Model.dispatch_event(self, "Event_RoundFinish_Cast", RoundFinish)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBAlertMessage,
		function(data)
			--HelpFun.LogMain('飘字提示')
			local HBAlertMessage = json.decode(data)
			Model.dispatch_event(self, "Event_HBAlertMessage_Cast", HBAlertMessage)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBDetails,
		function(data)
			--HelpFun.LogMain('红包详情')
			local HBDetails = json.decode(data)
			Model.dispatch_event(self, "Event_HBDetails_Cast", HBDetails)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_RECEIVE_CLSchemas,
		function(data)
			--HelpFun.LogMain('发送红包返回')
			local CLSchemas = json.decode(data)
			Model.dispatch_event(self, "Event_CLSchemas_Cast", CLSchemas)
		end
	)

	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_RECEIVE_CLHongBaoResult,
		function(data)
			--HelpFun.LogMain('红包结果返回')
			local CLHongBaoResult = json.decode(data)
			Model.dispatch_event(self, "Event_CLHongBaoResult_Cast", CLHongBaoResult)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_RECEIVE_SLSchema,
		function(data)
			--HelpFun.LogMain('扫雷红包返回')
			local SLSchema = json.decode(data)
			Model.dispatch_event(self, "Event_SLSchema_Cast", SLSchema)
		end
	)
	
	EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_RECEIVE_HBPlayerInfos,
		function(data)
			--HelpFun.LogMain('玩家信息返回')
			local HBPlayerInfos = json.decode(data)
			Model.dispatch_event(self, "Event_HBPlayerInfos_Cast", HBPlayerInfos)
		end
	)
	
	
end

---------------------------------------------------------------------------------
--
function RedEnvelopesTableModel:AuthInfo_Request(AuthInfo)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_AUTHINFO, json.encode(self:GetBaseMsg(AuthInfo)))
	end
end

--请求退出游戏
function RedEnvelopesTableModel:BeforeExit_Request(BeforeExit)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_COMMON_BeforeExit, json.encode(self:GetBaseMsg(BeforeExit)))
	end
end

--真正退出房间
function RedEnvelopesTableModel:CardExit_Request(CardExit)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_CardExit, json.encode(self:GetBaseMsg(CardExit)))
	end
end


--抽注请求
function RedEnvelopesTableModel:HBBet_Request(HBBet)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_HBBet, json.encode(self:GetBaseMsg(HBBet)))
	end
end

--打开红包请求
function RedEnvelopesTableModel:HBCheck_Request(HBCheck)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_COMMOM_HBCheck, json.encode(self:GetBaseMsg(HBCheck)))
	end
end

--打开红包
function RedEnvelopesTableModel:HBOpen_Request(HBOpen)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_COMMOM_HBOpen, json.encode(self:GetBaseMsg(HBOpen)))
	end
end

--打开红包
function RedEnvelopesTableModel:HBRequestDetail_Request(HBRequestDetail)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_COMMOM_HBRequestDetail, json.encode(self:GetBaseMsg(HBRequestDetail)))
	end
end

--竞庄请求
function RedEnvelopesTableModel:Auction_Request(Auction)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_Auction, json.encode(self:GetBaseMsg(Auction)))
	end
end

--下庄请求 
function RedEnvelopesTableModel:HBLeaveBanker_Request(HBLeaveBanker)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_HBLeaveBanker, json.encode(self:GetBaseMsg(HBLeaveBanker)))
	end
end

--发送红包请求 
function RedEnvelopesTableModel:CLGetSchema_Request(CLGetSchema )
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_CLGetSchema, json.encode(self:GetBaseMsg(CLGetSchema)))
	end
end

--发送红包请求 
function RedEnvelopesTableModel:SLGetSchema_Request(SLGetSchema )
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_SLGetSchema, json.encode(self:GetBaseMsg(SLGetSchema)))
	end
end

--真正发送红包
function RedEnvelopesTableModel:CLSendHongBao_Request(CLSendHongBao )
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_CLSendHongBao, json.encode(self:GetBaseMsg(CLSendHongBao)))
	end
end

--请求红包结果
function RedEnvelopesTableModel:CLShowResult_Request(CLShowResult )
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_CLShowResult, json.encode(self:GetBaseMsg(CLShowResult)))
	end
end

--发送红包（扫雷) 
function RedEnvelopesTableModel:SLSendHongBao_Request(SLSendHongBao )
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_REQUEST_SLSendHongBao, json.encode(self:GetBaseMsg(SLSendHongBao)))
	end
end


--发送聊天信息 
function RedEnvelopesTableModel:HBTextMessage_Request(HBTextMessage )
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_CAST_HBTextMessage, json.encode(self:GetBaseMsg(HBTextMessage)))
	end
end

--请求房间玩家信息 
function RedEnvelopesTableModel:HBPlayerInfo_Request(HBPlayerInfo )
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_RUQUEST_HBPlayerInfo, json.encode(self:GetBaseMsg(HBPlayerInfo)))
	end
end

--保险箱变动请求 
function RedEnvelopesTableModel:ReloadUserInfo_Request(ReloadUserInfo)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(RedEnvelopes_Static_Data.Message_ID.CMS_Request_ReloadUserInfo, json.encode(self:GetBaseMsg(ReloadUserInfo)))
	end
end

function RedEnvelopesTableModel:GetBaseMsg(msg)
	msg.sm = 0
	msg.nic = false
	return msg
end



return  RedEnvelopesTableModel