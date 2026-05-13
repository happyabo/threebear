
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local BaiRenNiuNiuTableModel = class('BaiRenNiuNiuTableModel', Model)
local BaiRenNiuNiu_Static_Data = require('package.bairenniuniu.model.bairenniuniu_static_data')
local json = require("cjson")

function BaiRenNiuNiuTableModel:initialize(...)
    Model.initialize(self, ...)

    EventSystem.AddEventListener(
		BaiRenNiuNiu_Static_Data.Message_ID.CMS_RECEIVE_BRDouNiuCardsStatusList,
		function(data)
			--HelpFun.LogMain('广播桌面上的牌')
			local BRDouNiuCardsStatusList = json.decode(data)
			Model.dispatch_event(self, "Event_BRDouNiuCardsStatusList_Cast", BRDouNiuCardsStatusList)
		end
	)
	
	EventSystem.AddEventListener(
		BaiRenNiuNiu_Static_Data.Message_ID.CMS_CAST_BRDouNiuStatusList,
		function(data)
			--HelpFun.LogMain('押注情况')
			local BRDouNiuStatusList = json.decode(data)
			Model.dispatch_event(self, "Event_BRDouNiuStatusList_Cast", BRDouNiuStatusList)
		end
	)
	
	EventSystem.AddEventListener(
		BaiRenNiuNiu_Static_Data.Message_ID.CMS_CAST_ShowBRDouNiuResult,
		function(data)
			--HelpFun.LogMain('牌型结果')
			local ShowBRDouNiuResult = json.decode(data)
			Model.dispatch_event(self, "Event_ShowBRDouNiuResult_Cast", ShowBRDouNiuResult)
		end
	)
	

end

---------------------------------------------------------------------------------
--
function BaiRenNiuNiuTableModel:AuthInfo_Request(AuthInfo)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(BaiRenNiuNiu_Static_Data.Message_ID.CMS_REQUEST_AUTHINFO, json.encode(self:GetBaseMsg(AuthInfo)))
	end
end


function BaiRenNiuNiuTableModel:GetBaseMsg(msg)
	msg.sm = 0
	msg.nic = false
	return msg
end



return  BaiRenNiuNiuTableModel