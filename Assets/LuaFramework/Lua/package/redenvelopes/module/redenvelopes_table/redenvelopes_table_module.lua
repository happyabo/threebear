




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesTableModule = class('redEnvelopesTableModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')

function RedEnvelopesTableModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_table_view", "redenvelopes_table_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_table"
	--self.config = require('package.RedEnvelopes.config')
	--self.playSound = PlaySound
	self.msgList = {}
end

function RedEnvelopesTableModule:on_show()
	--HelpFun.LogMain("进入")
	ModuleCache.SoundManager.play_music("redenvelopes",  "redenvelopes/sound/bg.bytes", "bg", true)
end




function RedEnvelopesTableModule:on_model_event_bind()


	self:subscibe_model_event("Event_LISTENREADY_Cast", function(eventHead, eventData)     --广播开始		
		self:Start_Cast(eventData)
	end)

	
	self:subscibe_model_event("Event_RoomInfo_Cast", function(eventHead, eventData)     --房间信息		
		self:RoomInfo_Cast(eventData)
	end)

	self:subscibe_model_event("Event_PositionCode_Cast", function(eventHead, eventData)     --玩家位置		
		self:PositionCode_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_HBPointsRemain_Cast", function(eventHead, eventData)     --货币显示		
		self:HBPointsRemain_Cast(eventData)
	end)

	self:subscibe_model_event("Event_HBShowButtons_Cast", function(eventHead, eventData)     --按钮状态		
		self:HBShowButtons_Cast(eventData)
	end)

	self:subscibe_model_event("Event_HBCountDown_Cast", function(eventHead, eventData)     --房间状态		
		self:HBCountDown_Cast(eventData)
	end)

	self:subscibe_model_event("Event_PlayerStatus_Cast", function(eventHead, eventData)     --玩家状态		
		self:PlayerStatus_Cast(eventData)
	end)
	

	self:subscibe_model_event("Event_HBSystemText_Cast", function(eventHead, eventData)     --系统消息		
		self:HBSystemText_Cast(eventData)
	end)

	self:subscibe_model_event("Event_HBTextMessage_Cast", function(eventHead, eventData)     --系统消息		
		self:HBTextMessage_Cast(eventData)
	end)
		
	self:subscibe_model_event("Event_BeforeExit_Cast", function(eventHead, eventData)     --退出房间之前		
		self:BeforeExit_Cast(eventData)
	end)

	self:subscibe_model_event("Event_HBTake_Cast", function(eventHead, eventData)     --领取红包信息		
		self:HBTake_Cast(eventData)
	end)

	self:subscibe_model_event("Event_HBHongBao_Cast", function(eventHead, eventData)     --系统红包		
		self:HBHongBao_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_CLHongBao_Cast", function(eventHead, eventData)     --玩家红包	
		self:CLHongBao_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_RoundFinish_Cast", function(eventHead, eventData)     --局结束	
		self:RoundFinish_Cast(eventData)
	end)

	
	self:subscibe_model_event("Event_HBCheck_Cast", function(eventHead, eventData)     --打开红包返回	
		self:HBCheck_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_HBAlertMessage_Cast", function(eventHead, eventData)     --飘字提示	
		self:HBAlertMessage_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_HBDetails_Cast", function(eventHead, eventData)     --红包详情	
		self:HBDetails_Cast(eventData)
	end)

	self:subscibe_model_event("Event_CLSchemas_Cast", function(eventHead, eventData)     --发送红包返回	
		self:CLSchemas_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_CLHongBaoResult_Cast", function(eventHead, eventData)     --红包结果返回	
		self:CLHongBaoResult_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_SLSchema_Cast", function(eventHead, eventData)     --扫雷红包返回	
		self:SLSchema_Cast(eventData)
	end)

	self:subscibe_model_event("Event_HBPlayerInfos_Cast", function(eventHead, eventData)     --玩家信息返回
		self:HBPlayerInfos_Cast(eventData)
	end)
	
	
	self.view.LoopVerticalScrollRect.onEventCreateFn = function( index )
		return self:CreateMesageUI(index)		
	end
end

function RedEnvelopesTableModule:on_module_event_bind()
	self:subscibe_package_event("Event_ReloadUserInfo", function(eventHead, eventData)--刷新玩家信息
        self:BoxUpdate()
    end)
end


------------------------------------------

------------------------------------------------------------
--消息处理
function RedEnvelopesTableModule:Start_Cast( )

	local authInfo =  {}
	authInfo.teahouseid = 0
	authInfo.username = Const.Username;
	authInfo.access_token = Const.Access_Token;
	authInfo.clientip = Const.ClientIp;

	local Location = ModuleCache.GPSManager.GetLocation( self.modelData.userInfo.showLocation )
	authInfo.latitude =  Location.Latitude
	authInfo.longitude = Location.Longitude
	authInfo.address = Location.Address
	
	authInfo.clientversion = Const.Version
	self.model:AuthInfo_Request(authInfo)

	--self.msgList = {}
end

--房间信息
function RedEnvelopesTableModule:RoomInfo_Cast(eventData)
	self.roomInfo = eventData
	self.view:ShowTitle(eventData.t)
end

--玩家位置
function RedEnvelopesTableModule:PositionCode_Cast(eventData)
	self.positionCode = eventData
end


--货币显示
function RedEnvelopesTableModule:HBPointsRemain_Cast(eventData)
	self.HBPointsRemain = eventData
	self.view:ShowRechar(eventData.p)
end

--按钮状态
function RedEnvelopesTableModule:HBShowButtons_Cast(eventData)
	self.HBShowButtons = eventData
	self.view:ShowButoonStates(eventData)
end

--房间状态
function RedEnvelopesTableModule:HBCountDown_Cast( eventData)
	self.HBCountDown = eventData
	self.view:ShowTip(eventData.t)
end

--玩家状态
function RedEnvelopesTableModule:PlayerStatus_Cast( eventData)

end


--系统消息
function RedEnvelopesTableModule:HBSystemText_Cast(eventData)
	self:AddMsg(RedEnvelopes_Static_Data.ShowMessage_Type.SystemText, eventData)
	self:ShowMessageOrMesageBtn()
end 

--正常消息
function RedEnvelopesTableModule:HBTextMessage_Cast(eventData)
	self:AddMsg(RedEnvelopes_Static_Data.ShowMessage_Type.HBTextMessage, eventData)
	self:ShowMessageOrMesageBtn()
end 

--领取红包信息
function RedEnvelopesTableModule:HBTake_Cast(eventData)
	self:AddMsg(RedEnvelopes_Static_Data.ShowMessage_Type.HBTake, eventData)
	self:ShowMessageOrMesageBtn()
end 

--红包信息
function RedEnvelopesTableModule:HBHongBao_Cast(eventData)
	self:AddMsg(RedEnvelopes_Static_Data.ShowMessage_Type.HBHongBao, eventData)
	self:ShowMessageOrMesageBtn()
end 

--玩家红包
function RedEnvelopesTableModule:CLHongBao_Cast(eventData)
	self:AddMsg(RedEnvelopes_Static_Data.ShowMessage_Type.CLHongBao, eventData)
	self:ShowMessageOrMesageBtn()
end 


--打开红包返回
function RedEnvelopesTableModule:HBCheck_Cast( eventData)
	self.HBCheck = eventData
	local pos = self:GetMsgForHBID(eventData.ri)
	if pos ~= nil then
		self.msgList[pos].msg.alreadyClick = true	
		self.view:ShowRedState(pos)	
	end

	ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_red", self)

end

--红包详情
function RedEnvelopesTableModule:HBDetails_Cast( eventData)
	if self.detailType == 1 then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_red")
		ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_reddetail", eventData)
	else
		ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_moredetail", eventData)
	end
end

--发送红包返回
function RedEnvelopesTableModule:CLSchemas_Cast( eventData)
	self.CLSchemas = eventData
	ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_sendclred", self)
end

--红包结果返回
function RedEnvelopesTableModule:CLHongBaoResult_Cast( eventData)
	ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_receiveclred", eventData)
end

--扫雷红包返回
function RedEnvelopesTableModule:SLSchema_Cast( eventData)
	self.SLSchema = eventData
	ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_sendslred", self)
end
--飘字提示
function RedEnvelopesTableModule:HBAlertMessage_Cast( eventData)

	ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(eventData.t)
end

 --玩家信息返回 
 function RedEnvelopesTableModule:HBPlayerInfos_Cast( eventData)
	ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_playernumber", eventData)
end

--局结束
function RedEnvelopesTableModule:RoundFinish_Cast(eventData)
	
end 


--退出房间之前
function RedEnvelopesTableModule:BeforeExit_Cast(eventData )
	
	if eventData.exittype == 0 then
		local CardExit = {}
		CardExit.status = false
		self.model:CardExit_Request(CardExit)

		--关闭网络连接
		LuaBridge.ClientSocket.CloseSocket(false);


		--还要给http发退出房间请求
		local urlParams = string.format("roomid=%s&roomnumber=%s" , 0, Const.roomnumber);
		Util.GetRestResult("client.quitroom/", nil, urlParams, "", function(ret)
			--HelpFun.LogMain(ret)
		end)

		
		--
		ModuleCache.ModuleManager.destroy_package("redenvelopes")
		ModuleCache.ModuleManager.show_module_only("public", "hall")
		ModuleCache.SoundManager.play_music("public",  "public/sound/bgmmusic/main.bytes", "main", true)
	end

end


--通知创建UI
function RedEnvelopesTableModule:CreateMesageUI(index)
	if index + 1 == #self.msgList then
		self.view:ShowMsgButton(false)
	end
	return self.view:ShowMessage(self.msgList[index + 1 ], index + 1)
end

------------------------------------------------------
--增加消息
function RedEnvelopesTableModule:AddMsg(msgType, msg)
	local leng = #self.msgList
	local temp = {}
	temp.msgType = msgType
	temp.msg = msg

	self.msgList[leng + 1] = temp

	self.view.LoopVerticalScrollRect.totalCount = #self.msgList

end

--当前消息是否自动显示
function RedEnvelopesTableModule:IsShowMessage()

	--[[ if #self.msgList == 1 then
		return true
	end
	for k, v in pairs(self.view.messageList) do
		if HelpFun.GameObjectIsNull(v) == false then
			if k == #self.msgList - 1 then
				return true
			end
		end
	end ]]

	return self.view.LoopVerticalScrollRect:IsCanUpataItem()
end

function RedEnvelopesTableModule:ShowMessageOrMesageBtn( )
	local isShow = self:IsShowMessage()
	if isShow == true then
		self.view:RefillCellsFromEnd()
	end

	self.view:ShowMsgButton(not isShow)
end

--通过红包ID，找到消息并返回位置
function RedEnvelopesTableModule:GetMsgForHBID(id)
	for k, v in pairs(self.msgList) do
        if v.msg.ri and v.msg.ri == id then
            return k
        end
	end
	return nil
end



function RedEnvelopesTableModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.backButton then
		local BeforeExit = {}
		BeforeExit.exittype = 0
		self.model:BeforeExit_Request(BeforeExit)

	elseif obj == self.view.touButton.gameObject then 
		self:TouButton_Event()
	elseif obj.name == "btn_red" and obj.transform.parent.parent.gameObject == self.view.REMessageContentParent then
		local pos = tonumber(obj.transform.parent.name)
		if pos ~= nil then
			self:OpenRed_Event(pos)
		end
	elseif obj.name == "moreBtn" and obj.transform.parent.parent.parent.parent.gameObject == self.view.REMessageContentParent then
		local pos = tonumber(obj.transform.parent.parent.parent.name)
		if pos ~= nil then
			self:More_Event(pos)
		end
	elseif obj == self.view.jingButton.gameObject then
		self:JingButton_Event()
	elseif obj == self.view.xiaButton.gameObject then
		self:XiaButton_Event()
	elseif obj == self.view.redButton.gameObject then
		self:RedButton_Event()
	elseif obj == self.view.newMsgTipButton then
		self.view:RefillCellsFromEnd()
		self.view:ShowMsgButton(false)
	elseif obj.transform.parent.gameObject == self.view.expressionParent then
		local number = tonumber(obj.name)
		if number ~= nil then
			self.view:ShowExpressionText(obj.name)
		else
			self.view:DeleteExpression()
		end
		self.view:ShowEditPos()
	elseif obj == self.view.expressionSendButton then
		self:SendExpression_Event()
	elseif obj == self.view.moreButton then
		self.view:ShowMorePart(true)
	elseif obj == self.view.morePanelCloseButton then
		self.view:ShowMorePart(false)
	elseif obj == self.view.playerNumberButton then
		local HBPlayerInfo = {}
		self.model:HBPlayerInfo_Request(HBPlayerInfo)
		self.view:ShowMorePart(false)
	elseif obj == self.view.recodeButton then
		ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_record")
	elseif obj == self.view.boxButton then
		ModuleCache.ModuleManager.show_module("public", "box", 2)
	elseif obj == self.view.ruleButton then
		ModuleCache.ModuleManager.show_module("public", "rule", Const.gameType)
		self.view:ShowMorePart(false)
	end
	
end


--投注
function RedEnvelopesTableModule:TouButton_Event()

	if Const.gameType == 1400 or Const.gameType == 1402 then
		local HBBet = {}
		HBBet.bp = 0
		HBBet.bt = 0
		self.model:HBBet_Request(HBBet)
	elseif Const.gameType == 1403 or Const.gameType == 1404 then
		ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_tou", self)
		self.view:ShowMainPos(true)
	end
end

--竞庄
function RedEnvelopesTableModule:JingButton_Event()
	ModuleCache.ModuleManager.show_module("redenvelopes", "redenvelopes_jing", self)
	self.view:ShowMainPos(true)
end

--下庄
function RedEnvelopesTableModule:XiaButton_Event( )
	local HBLeaveBanker = {}
	HBLeaveBanker.bl = true
	self.model:HBLeaveBanker_Request(HBLeaveBanker)
end

--发关红包
function RedEnvelopesTableModule:RedButton_Event( )
	if Const.gameType == 1407 then
		local SLGetSchema = {}
		self.model:SLGetSchema_Request(SLGetSchema)
	else
		local CLGetSchema = {}
		self.model:CLGetSchema_Request(CLGetSchema)
	end
end

--点击红包
function RedEnvelopesTableModule:OpenRed_Event(pos)
	local msg = self.msgList[pos]
	if msg ~= nil then
		if Const.gameType == 1401 then
			msg.msg.alreadyClick = true
			local pos = self:GetMsgForHBID(msg.msg.ri)
			if pos ~= nil then
				self.view:ShowRedState(pos)	
			end

			local CLShowResult = {}
			CLShowResult.ri = msg.msg.ri
			self.model:CLShowResult_Request(CLShowResult)
		else
			local HBCheck = {}
			HBCheck.cs = 0
			HBCheck.ri = msg.msg.ri
			self.model:HBCheck_Request(HBCheck)
		end
			
	end
end

function RedEnvelopesTableModule:More_Event( pos)
	local msg = self.msgList[pos]
	if msg ~= nil then
		self.detailType = 2
		local HBRequestDetail = {}
		HBRequestDetail.ri = msg.msg.hid
		self.model:HBRequestDetail_Request(HBRequestDetail)
	end
end

--发送表情
function RedEnvelopesTableModule:SendExpression_Event( )
	local HBTextMessage = {}
	HBTextMessage.t = self.view.messageEditStr
	self.model:HBTextMessage_Request(HBTextMessage)
	self.view:ClearExpression()
end

--保险箱变动通知
function RedEnvelopesTableModule:BoxUpdate( )
	local ReloadUserInfo = {}
	self.model:ReloadUserInfo_Request(ReloadUserInfo)
end

return RedEnvelopesTableModule 