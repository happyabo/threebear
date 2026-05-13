
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class goldflower_table_model
local goldflower_table_model = Class("goldflower_table_model", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance
local goldflower_Static_Data = require('package.goldflower.model.goldflower_static_data')
local HelpFun = HelpFun
local json = require("cjson")


function goldflower_table_model:initialize(...)
    Model.initialize(self, ...)

	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMS_CAST_BankerPlayer,
		function(data)
			--HelpFun.LogMain('庄家位置'..data)
			local BankerPlayer = json.decode(data)
			Model.dispatch_event(self, "Event_BankerPlayer_Cast", BankerPlayer)
		end
    )
    

	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMS_CAST_ChipInfo,
		function(data)
			--HelpFun.LogMain('CMS_CAST_ChipInfo')
			local ChipInfo = json.decode(data)
			Model.dispatch_event(self, "Event_ChipInfo_Cast", ChipInfo)
		end
    )    

    EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMS_CAST_ZJHCardsStatusList,
		function(data)
			--HelpFun.LogMain('CMS_CAST_ZJHCardsStatusList'..data)
			local ZJHCardsStatusList = json.decode(data)
			Model.dispatch_event(self, "Event_ZJHCardsStatusList_Cast", ZJHCardsStatusList)
		end
    )

	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_ActionReply,
		function(data)
			--HelpFun.LogMain('Event_ActionReply_Cast'..#data)
			local ActionReply = json.decode(data)			
			Model.dispatch_event(self, "Event_ActionReply_Cast", ActionReply)
		end
	)


	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_CardOperation,
		function(data)
			--HelpFun.LogMain('Event_CardOperation_Cast'..#data)
			local CardOperation = json.decode(data)			
			Model.dispatch_event(self, "Event_CardOperation_Cast", CardOperation)
		end
	)

	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_CardPlayAnimation,
		function(data)
			--HelpFun.LogMain('Event_CardPlayAnimation_Cast'..#data)
			local CardPlayAnimation = json.decode(data)			
			Model.dispatch_event(self, "Event_CardPlayAnimation_Cast", CardPlayAnimation)
		end
	)






	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_Chips,
		function(data)
			--HelpFun.LogMain('Event_Chips_Cast'..#data)
			local Chips = json.decode(data)			
			Model.dispatch_event(self, "Event_Chips_Cast", Chips)
		end
	)


	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_ComparePlayers,
		function(data)
			--HelpFun.LogMain('Event_ComparePlayers_Cast'..#data)
			local ComparePlayers = json.decode(data)			
			Model.dispatch_event(self, "Event_ComparePlayers_Cast", ComparePlayers)
		end
	)

	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_Countdown,
		function(data)
			--HelpFun.LogMain('Event_Countdown_Cast'..#data)
			local Countdown = json.decode(data)			
			Model.dispatch_event(self, "Event_Countdown_Cast", Countdown)
		end
	)


	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_HandlingPlayer,
		function(data)
			--HelpFun.LogMain('Event_HandlingPlayer_Cast'..#data)
			local HandlingPlayer = json.decode(data)			
			Model.dispatch_event(self, "Event_HandlingPlayer_Cast", HandlingPlayer)
		end
	)


	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_CompareResult,
		function(data)
			--HelpFun.LogMain('Event_CompareResult_Cast'..#data)
			local CompareResult = json.decode(data)			
			Model.dispatch_event(self, "Event_CompareResult_Cast", CompareResult)
		end
	)
	
	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_ZJHResult,
		function(data)
			--HelpFun.LogMain('Event_ZJHResult_Cast'..#data)
			local ZJHResult = json.decode(data)			
			Model.dispatch_event(self, "Event_ZJHResult_Cast", ZJHResult)
		end
	)


	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_SenCardAnimstatus,
		function(data)
			--HelpFun.LogMain('Event_SenCardAnimstatus_Cast'..#data)
			local SenCardAnimstatus = json.decode(data)			
			Model.dispatch_event(self, "Event_SenCardAnimstatus_Cast", SenCardAnimstatus)
		end
	)
	
	
	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_ShuangKouBriefSummary,
		function(data)
			--HelpFun.LogMain('Event_ShuangKouBriefSummary_Cast'..#data)
			local ShuangKouBriefSummary = json.decode(data)			
			Model.dispatch_event(self, "Event_ShuangKouBriefSummary_Cast", ShuangKouBriefSummary)
		end
	)


	EventSystem.AddEventListener(
		goldflower_Static_Data.Message_ID.CMD_CAST_ZJHRoundEnd,
		function(data)
			local CMD_CAST_ZJHRoundEnd = json.decode(data)			
			Model.dispatch_event(self, "CMD_CAST_ZJHRoundEnd", CMD_CAST_ZJHRoundEnd)
		end
	)



end





return goldflower_table_model