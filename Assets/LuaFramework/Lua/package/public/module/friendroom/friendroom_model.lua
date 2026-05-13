




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require('core.mvvm.model_base')
local login_Request_Data = require('package.public.model.Login_Request_Data')
-- local pbData = require('package.public.model.net.roomMSG_pb')
local backData = require('package.public.model.net.backMessage_pb')
local HelpFun = HelpFun

local FriendRoomModel = class('friendRoomModel', Model)


function FriendRoomModel:initialize(...)

    Model.initialize(self, ...)

    EventSystem.AddEventListener(
        login_Request_Data.CMD_RECEIVE_BATTLE,
        function(data)
            --HelpFun.LogMain('收到服务器查看战绩返回' .. #data)
            local battleSm = backData.BattleSm()
            battleSm:ParseFromString(data)
            Model.dispatch_event(self, "Event_BattleResponse_InfoCast", battleSm)
        end
)
end


function FriendRoomModel:Battle_Request()
    local msg = backData.BattleCm()
    msg.page = 1
	ModuleCache.client:send_msg(msg, login_Request_Data.CMD_REQUEST_BATTLE)
	--HelpFun.LogMain('向服务器发送查看战绩请求 ~')
end

return FriendRoomModel
