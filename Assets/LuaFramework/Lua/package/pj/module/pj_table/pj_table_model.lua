
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local PJSTableModel = class('PJTableModel', Model)
local json = require("cjson")

function PJSTableModel:initialize(...)
    Model.initialize(self, ...)

    EventSystem.AddEventListener(
		PJ_Static_Data.Message_ID.CMS_RECEIVE_TuiPaiJiuCardsStatusList,
		function(data)
			--HelpFun.LogMain('牌九清场')
			local CardsStatusList = json.decode(data)
			Model.dispatch_event(self, "Event_TuiPaiJiuCardsStatusList", CardsStatusList)
		end
	)

	EventSystem.AddEventListener(
		PJ_Static_Data.Message_ID.CMS_RECEIVE_TuiPaiJiuStatusList,
		function(data)
			--HelpFun.LogMain('牌九清玩家状态')
			local CardsStatusList = json.decode(data)
			Model.dispatch_event(self, "Event_TuiPaiJiuStatusList", CardsStatusList)
		end
	)

	EventSystem.AddEventListener(
		PJ_Static_Data.Message_ID.CMS_RECEIVE_BankerPlayer,
		function(data)
			--HelpFun.LogMain('牌九清玩家状态')
			local bankerPlayer = json.decode(data)
			Model.dispatch_event(self, "Event_BankerPlayer", bankerPlayer)
		end
	)

	EventSystem.AddEventListener(
		PJ_Static_Data.Message_ID.CMS_RECEIVE_ChipInfo,
		function(data)
			--HelpFun.LogMain('牌九下注信息')
			local chipInfo = json.decode(data)
			Model.dispatch_event(self, "Event_ChipInfo", chipInfo)
		end
	)

	EventSystem.AddEventListener(
		PJ_Static_Data.Message_ID.CMS_RECEIVE_PaiJiuOperation,
		function(data)
			--HelpFun.LogMain('牌九操作')
			local chipInfo = json.decode(data)
			Model.dispatch_event(self, "Event_PaiJiuOperation", chipInfo)
		end
	)

	
	
	
end


---------------------------------------------------------------------------------
--
function PJSTableModel:AuthInfo_Request(AuthInfo)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(BaiRenNiuNiu_Static_Data.Message_ID.CMS_REQUEST_AUTHINFO, json.encode(self:GetBaseMsg(AuthInfo)))
	end
end


function PJSTableModel:GetBaseMsg(msg)
	msg.sm = 0
	msg.nic = false
	return msg
end



return  PJSTableModel