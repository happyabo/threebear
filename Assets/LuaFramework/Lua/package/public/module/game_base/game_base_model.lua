





local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require('core.mvvm.model_base')
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local pbData = require('package.public.model.net.roomMSG_pb')
local norMalData = require('package.public.model.net.NormalMessage_pb')
local HelpFun = HelpFun

local GameBaseModel = class('gameBaseModel', Model)


function GameBaseModel:initialize(...)

    Model.initialize(self, ...)

    EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_RECEIVE_LeaveRoom,
		function(data)
			--HelpFun.LogMain('收到服务器离开房间'..#data)
			local leaveRoomSm = pbData.LeaveRoomSm()
			leaveRoomSm:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_Leave_Room", leaveRoomSm)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_CAST_LeaveRoom,
		function(data)
			--HelpFun.LogMain('收到服务器广播离开房间'..#data)
			local leaveRoomCast = pbData.LeaveRoomCast()
			leaveRoomCast:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_CastLeave_Room", leaveRoomCast)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_CAST_Ready,
		function(data)
			--HelpFun.LogMain('收到服务器广播准备'..#data)
			local prepareRoomCast = pbData.PrepareRoomCast()
			prepareRoomCast:ParseFromString(data)
			Model.dispatch_event(self, "Event_CastReady_Room", prepareRoomCast)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_RECEIVE_Ready,
		function(data)
			--HelpFun.LogMain('收到服务器准备'..#data)
			local prepareRoomSm = pbData.PrepareRoomSm()
			prepareRoomSm:ParseFromString(data)
			Model.dispatch_event(self, "Event_Ready_Room", prepareRoomSm)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_CAST_JoinRoom,
		function(data)
			--HelpFun.LogMain('收到服务器玩家进入'..#data)
			local joinRoomCast = pbData.JoinRoomCast()
			joinRoomCast:ParseFromString(data)
			Model.dispatch_event(self, "Event_CastJoin_Room", joinRoomCast)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_CAST_GameStart,
		function(data)
			--HelpFun.LogMain('游戏开始广播'..#data)
			local gameStartCast = pbData.gameStartCast()
			gameStartCast:ParseFromString(data)
			Model.dispatch_event(self, "Event_GameStartCast_Room", gameStartCast)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_RECEIVE_DissolveRoom,
		function(data)
			--HelpFun.LogMain('申请解散房间'..#data)
			local dissolveRoomSm = pbData.DissolveRoomSm()
			dissolveRoomSm:ParseFromString(data)
			Model.dispatch_event(self, "Event_Dissolve_Room", dissolveRoomSm)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_CAST_DissolveRoom,
		function(data)
			--HelpFun.LogMain('解散房间广播'..#data)
			local dissolveRoomCast = pbData.DissolveRoomCast()
			dissolveRoomCast:ParseFromString(data)
			Model.dispatch_event(self, "Event_DissolveCast_Room", dissolveRoomCast)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_RECEIVE_DissolveChoose,
		function(data)
			--HelpFun.LogMain('解散房间选择'..#data)
			local dissolveChooseSm = pbData.DissolveChooseSm()
			dissolveChooseSm:ParseFromString(data)
			Model.dispatch_event(self, "Event_DissolveChoose_Room", dissolveChooseSm)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_RECEIVE_Chat,
		function(data)
			--HelpFun.LogMain('聊天返回'..#data)
			local chatSm = norMalData.ChatSm()
			chatSm:ParseFromString(data)
			Model.dispatch_event(self, "Event_ChatResponse_Room", chatSm)
		end
	)

	EventSystem.AddEventListener(
		Room_Request_Data.Room_CMD.CMD_CAST_Chat,
		function(data)
			--HelpFun.LogMain('聊天广播'..#data)
			local chatCast = norMalData.ChatCast()
			chatCast:ParseFromString(data)
			Model.dispatch_event(self, "Event_ChatCast_Room", chatCast)
		end
	)
    
   
end


---------------------------------------------------------------------------------

--准备
function GameBaseModel:Ready_Request( )
	local msg = pbData.PrepareRoomCm()
	ModuleCache.client:send_msg(msg, Room_Request_Data.Room_CMD.CMD_REQUEST_Ready)
end

--离开房间
function GameBaseModel:LeaveRoom_Request()
    local msg = pbData.LeaveRoomCm()
	ModuleCache.client:send_msg(msg, Room_Request_Data.Room_CMD.CMD_REQUEST_LeaveRoom)
end

--申请解散房间
function GameBaseModel:DissolveRoom_Request( )
	local msg = pbData.DissolveRoomCm()
	ModuleCache.client:send_msg(msg, Room_Request_Data.Room_CMD.CMD_REQUEST_DissolveRoom)
end

--是否解散房间
function GameBaseModel:DissolveChoose_Request(choose)
	local msg = pbData.DissolveChooseCm()
	msg.choose = choose
	ModuleCache.client:send_msg(msg, Room_Request_Data.Room_CMD.CMD_REQUEST_DissolveChoose)
end

--发送聊天请求
function GameBaseModel:SendChat_Request(id, type)
	local msg = norMalData.ChatCm()
	msg.id = id
	msg.type = type
	ModuleCache.client:send_msg(msg, Room_Request_Data.Room_CMD.CMD_REQUEST_Chat)
end
return  GameBaseModel