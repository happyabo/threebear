
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require('package.public.module.game_base.game_base_model')
local DouDiZhuDeskModel = class('douDiZhuDeskModel', Model)
local DouDiZhu_Static_Data = require('package.doudizhu.model.doudizhu_static_data')
local pbData = require('package.public.model.net.ddzMessage_pb')

function DouDiZhuDeskModel:initialize(...)
    Model.initialize(self, ...)

    EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMD_CAST_Begin,
		function(data)
			--HelpFun.LogMain('广播开始'..#data)
			local ddzBeginCast = pbData.DdzBeginCast()
			ddzBeginCast:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_Begin_Cast", ddzBeginCast)
		end
	)

	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMD_CAST_FaiPa,
		function(data)
			--HelpFun.LogMain('开始发牌'..#data)
			local ddzFaPaiCast = pbData.DdzFaPaiCast()
			ddzFaPaiCast:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_FaPai_Cast", ddzFaPaiCast)
		end
	)
	
	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMD_CAST_WhoOperate,
		function(data)
			--HelpFun.LogMain('广播谁操作'..#data)
			local ddzWhoOperateCast = pbData.DdzWhoOperateCast()
			ddzWhoOperateCast:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_WhoOperate_Cast", ddzWhoOperateCast)
		end
	)

	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMD_CAST_WhoOperateOver,
		function(data)
			--HelpFun.LogMain('广播谁操作完成')
			local ddzOperateOverCast = pbData.DdzOperateOverCast()
			ddzOperateOverCast:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_WhoOperateOver_Cast", ddzOperateOverCast)

			--HelpFun.LogMain('广播谁操作完成')
		end
	)

	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMD_RECEIVE_QiangDiZhu,
		function(data)
			--HelpFun.LogMain('抢地主返回'..#data)
			local qiangDiZhuSm = pbData.QiangDiZhuSm()
			qiangDiZhuSm:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_QianDiZhu_Response", qiangDiZhuSm)
		end
	)

	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMD_CAST_DiZhu,
		function(data)
			--HelpFun.LogMain('确定地主返回'..#data)
			local diZhuAndDiPaiCast = pbData.DiZhuAndDiPaiCast()
			diZhuAndDiPaiCast:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_DiZhuAndDiPai_Cast", diZhuAndDiPaiCast)
		end
	)

	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMS_RECEIVE_OutCard,
		function(data)
			--HelpFun.LogMain('出牌返回'..#data)
			local ddzDiscardSm = pbData.DdzDiscardSm()
			ddzDiscardSm:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_OutCard_Response", ddzDiscardSm)
		end
	)

	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMS_RECEIVE_Pass,
		function(data)
			--HelpFun.LogMain('过牌返回'..#data)
			local ddzPassSm = pbData.DdzPassSm()
			ddzPassSm:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_Pass_Response", ddzPassSm)
		end
	)

	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMS_RECEIVE_Prompt,
		function(data)
			--HelpFun.LogMain('提示返回'..#data)
			local ddzPromptSm = pbData.DdzPromptSm()
			ddzPromptSm:ParseFromString(data)
			
			Model.dispatch_event(self, "Event_CardPrompt_Response", ddzPromptSm)
		end
	)
	
	EventSystem.AddEventListener(
		DouDiZhu_Static_Data.Message_ID.CMD_CAST_JieSuan,
		function(data)
			--HelpFun.LogMain('结算广播'..#data)
			local ddzJieSuanCast = pbData.DdzJieSuanCast()
			ddzJieSuanCast:ParseFromString(data)
			--HelpFun.LogMain('结算广播'..tostring(ddzJieSuanCast))
			Model.dispatch_event(self, "Event_JieSuan_Cast", ddzJieSuanCast)
		end
	)
end

---------------------------------------------------------------------------------
--抢地主和叫地主共用请求
function DouDiZhuDeskModel:QiangDiZhu_Request(qiangType)
	local msg = pbData.QiangDiZhuCm()
	msg.qiangType = qiangType
	ModuleCache.client:send_msg(msg, DouDiZhu_Static_Data.Message_ID.CMD_REQUEST_QiangDiZhu)
end

--出牌请求
function DouDiZhuDeskModel:OutCard_Request(pais)
	local msg = pbData.DdzDiscardCm()
	msg.pais = pais
	ModuleCache.client:send_msg(msg, DouDiZhu_Static_Data.Message_ID.CMS_REQUEST_OutCard)
end

--过牌请求
function DouDiZhuDeskModel:Pass_Request()
	local msg = pbData.DdzPassCm()
	ModuleCache.client:send_msg(msg, DouDiZhu_Static_Data.Message_ID.CMS_REQUEST_Pass)
end

--牌提示
function DouDiZhuDeskModel:CardPrompt_Request(index)
	local msg = pbData.DdzPromptCm()
	msg.index = index
	ModuleCache.client:send_msg(msg, DouDiZhu_Static_Data.Message_ID.CMS_REQUEST_Prompt)
end

return  DouDiZhuDeskModel