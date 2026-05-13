
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local PDKTableModel = class('PDKTableModel', Model)
local PDK_Static_Data = require('package.pdk.model.pdk_static_data')
local json = require("cjson")

function PDKTableModel:initialize(...)
    Model.initialize(self, ...)

    EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_PDKStatusList,
		function(data)
			----HelpFun.LogMain('桌面卡牌状态广播————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_PDKStatusList_Cast", eData)
		end
	)
	
	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_PDKValidPatterns,
		function(data)
			----HelpFun.LogMain('有效无效牌型广播————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_PDKValidPatterns_Cast", eData)
		end
	)

	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_PlaySpadeThree,
		function(data)
			----HelpFun.LogMain('谁先手通知————————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_PlaySpadeThree_Cast", eData)
		end
	)

	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_HandlingPlayer,
		function(data)
			----HelpFun.LogMain('玩家头像出牌倒计时通知——————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_HandlingPlayer_Cast", eData)
		end
	)

	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_CardActionFire,
		function(data)
			----HelpFun.LogMain('玩家自动出牌通知——————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_CardActionFire_Cast", eData)
		end
	)

	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_LeftCards,
		function(data)
			----HelpFun.LogMain('玩家剩余牌通知——————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_LeftCards_Cast", eData)
		end
	)
	
	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_CardOperation,
		function(data)
			----HelpFun.LogMain('玩家具体操作（提示/出牌）通知——————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_CardOperation_Cast", eData)
		end
	)
	
	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_RECEIVE_ShowPlayCards,
		function(data)
			----HelpFun.LogMain('建议出牌返回——————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_ShowPlayCards_Cast", eData)
		end
	)
	
	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_PointsChange,
		function(data)
			----HelpFun.LogMain('玩家分数变化——————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_PointsChange_Cast", eData)
		end
	)

	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_PointResult,
		function(data)
			----HelpFun.LogMain('牌局分数变化——————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_PointResult_Cast", eData)
		end
	)

	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_PointsRemain,
		function(data)
			----HelpFun.LogMain('玩家金额变化——————————————————————')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_PointsRemain_Cast", eData)
		end
	)


	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_ShowLeftCard,
		function(data)
			----HelpFun.LogMain('展示剩余手牌----------------------')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_ShowLeftCard_Cast", eData)
		end
	)
	
	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_ShuangKouBriefSummary,
		function(data)
			----HelpFun.LogMain('玩家结算----------------------')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_ShuangKouBriefSummary_Cast", eData)
		end
	)

	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_Finish,
		function(data)
			----HelpFun.LogMain('Finish----------------------')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_Finish_Cast", eData)
		end
	)

	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_PDKBaoDan,
		function(data)
			----HelpFun.LogMain('报单通知----------------------')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_PDKBaoDan_Cast", eData)
		end
	)
	
	EventSystem.AddEventListener(
		PDK_Static_Data.Message_ID.CMS_CAST_PDKBoomCalcPoints,
		function(data)
			----HelpFun.LogMain('炸弹即时结算----------------------')
			local eData = json.decode(data)
			Model.dispatch_event(self, "Event_PDKBoomCalcPoints", eData)
		end
	)
	
end


---------------------------------------------------------------------------------
--
function PDKTableModel:AuthInfo_Request(AuthInfo)
	local clientSocket = LuaBridge.ClientSocket.GetInstance()
	if clientSocket ~= nil then
		clientSocket:SendMessageForLua(BaiRenNiuNiu_Static_Data.Message_ID.CMS_REQUEST_AUTHINFO, json.encode(self:GetBaseMsg(AuthInfo)))
	end
end


function PDKTableModel:GetBaseMsg(msg)
	msg.sm = 0
	msg.nic = false
	return msg
end



return  PDKTableModel