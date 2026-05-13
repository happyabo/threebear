
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local SSSMPCardTypeChooseModel = class('SSSMPCardTypeChooseModel', Model)
local SSS_MP_Static_Data = require('package.sss.module.sss_mp_static_data')
local json = require("cjson")

function SSSMPCardTypeChooseModel:initialize(...)
    Model.initialize(self, ...)

  
	EventSystem.AddEventListener(
		SSS_MP_Static_Data.Message_ID.CMS_COMMON_ThirteenSingleChoice,
		function(data)
			--HelpFun.LogMain('选牌')
			local ThirteenSingleRoadChoices = json.decode(data)
			Model.dispatch_event(self, "Event_ThirteenSingleChoice_Cast", ThirteenSingleRoadChoices)
		end
	)
	
end

---------------------------------------------------------------------------------
--
function SSSMPCardTypeChooseModel:ThirteenSingleChoice_Request(ThirteenSingleChoice)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(SSS_MP_Static_Data.Message_ID.CMS_COMMON_ThirteenSingleChoice, json.encode(self:GetBaseMsg(ThirteenSingleChoice)))
	end
end


function SSSMPCardTypeChooseModel:GetBaseMsg(msg)
	msg.sm = 0
	msg.nic = false
	return msg
end

return  SSSMPCardTypeChooseModel