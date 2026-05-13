
local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local json = require("cjson")
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')


local ModuleCache = ModuleCache

--- @class GameRoomModel : Model
local GameRoomModel = class("gameRoomModel", Model)
local Util = Util

function GameRoomModel:initialize(...)
    Model.initialize(self, ...)

    EventSystem.AddEventListener(
		RedEnvelopes_Static_Data.Message_ID.CMS_RECEIVE_ROOMCONNECTED,
		function(data)
			--HelpFun.LogMain('房间连接'..#data)
			local roomConnected = json.decode(data)
			
			Model.dispatch_event(self, "Event_RoomConnected_Receive", roomConnected)
		end
	)

end


return GameRoomModel