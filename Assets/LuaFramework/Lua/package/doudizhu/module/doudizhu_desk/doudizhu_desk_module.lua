




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require('package.public.module.game_base.game_base_module')
local DouDiZhuDeskModule = class('douDiZhuDeskModule', ModuleBase)
local DouDiZhu_Static_Data = require('package.doudizhu.model.doudizhu_static_data')
local Game_Base_Data = require('package.public.model.gameBase.game_base_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local isPress = false
local isUpload = false
local isRecording = false
local timeEvent = nil
local recordPath = ""
local downloadPath = ""
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager
local PlaySound =  require('package.doudizhu.module.doudizhu_desk.doudizhu_sound')

function DouDiZhuDeskModule:initialize(...)

	ModuleBase.initialize(self, "doudizhu_desk_view", "doudizhu_desk_model", ...)
	
	self.packageName = "doudizhu"
	self.moduleName = "doudizhu_desk"
	--self.config = require('package.doudizhu.config')
	self.playSound = PlaySound
end

function DouDiZhuDeskModule:on_show(data)
	--创建房间或者加入房间进入的
	self.roomInfo = nil
	local roomBase = nil
	if data.roomInfo ~= nil then
		roomBase = data.roomInfo
	elseif data.ddzReconnectSm ~= nil then  --断线重连
		roomBase = data.ddzReconnectSm.roomInfo
	end
	self.roomInfo = (require("package/doudizhu/model/doudizhu_room")):new(self.modelData.roleData.userID, roomBase)
	self.modelData.curRoomInfo = self.roomInfo
	self.logic = require('package.doudizhu.module.doudizhu_desk.doudizhu_game_logic'):new(self)

	--设置上线的其它信息
	if data.ddzReconnectSm ~= nil then
		self:SetReconnectInfo(data.ddzReconnectSm)
	end

	ModuleBase.on_show(self, self.roomInfo)

	if data.ddzReconnectSm ~= nil then
		self:ShowRommConnect(data.ddzReconnectSm)
	end
end

--断线重连数据
function DouDiZhuDeskModule:SetReconnectInfo(ddzReconnectSm)
	self.roomInfo:SetCurrRound(tonumber(ddzReconnectSm.roundInfo))
	self.roomInfo:SetPlayerPoker(self.roomInfo.selfSeatIndex, ddzReconnectSm.shouPai)
	self.roomInfo:SetBeiShu(ddzReconnectSm.beiShu)
	--玩家信息
	self.roomInfo:RoomConnectPlayerInfo(ddzReconnectSm.userInfo)
	self.roomInfo:SetDiPai(ddzReconnectSm.diPai)
end

--断线重连刷新界面
function DouDiZhuDeskModule:ShowRommConnect(ddzReconnectSm)
	if self.roomInfo.roomState == Game_Base_Data.Room_State.Already_Start then
		--显示
		self:ShowPlayerHandPoker(self.roomInfo.selfSeatIndex)
		
		--根据玩家身上操作状态刷新界面
		 local mySelf =  ddzReconnectSm.userInfo[self.roomInfo.selfSeatIndex]
		 if mySelf == nil then
			return
		 end
		 if mySelf.operType == nil then
			return
		 end

		----------
		local isCenter = false
		--叫地主
		if mySelf.operType == DouDiZhu_Static_Data.OperType.JiaoDiZhu then
			self:ShowJiaoDiZhuButton(true)
			isCenter = true
		--抢地主
		elseif mySelf.operType == DouDiZhu_Static_Data.OperType.QiangDiZhu then
			self:ShowQiangDiZhuButton(true)
			isCenter = true
		--出牌
		elseif mySelf.operType == DouDiZhu_Static_Data.OperType.OutCard then
			self.view:ShowOutTileButton(true, mySelf.isFirst and 1 or 2)
		--要不起
		elseif mySelf.operType == DouDiZhu_Static_Data.OperType.YaoBuQi then
			self.view:ShowOutTileButton(true, 3)
		end

		self:ShowDiPaiAndDiZhu()
		local localIndex = self:GetLocalIndexFromSeatIndex(ddzReconnectSm.whoTurn)
		self.view:ShowClockObj(true, localIndex, ddzReconnectSm.turnTime, isCenter)
		if ddzReconnectSm.diPai ~= nil then
			self:ShowAllPlayerPaiCount()
			self:ShowAllPlayerOutPai()
		end
	end
end

function DouDiZhuDeskModule:on_model_event_bind()
	ModuleBase.on_model_event_bind(self)

	self:subscibe_model_event("Event_Begin_Cast", function(eventHead, eventData)     --广播开始		
		self:Start_Cast(eventData)
	end)

	self:subscibe_model_event("Event_FaPai_Cast", function ( eventHead, eventData) --发牌
		self:FaPai_Cast(eventData)
	end)
	
	self:subscibe_model_event("Event_WhoOperate_Cast", function ( eventHead, eventData) --谁操作
		self:WhoOperate_Cast(eventData)
	end)

	self:subscibe_model_event("Event_WhoOperateOver_Cast", function ( eventHead, eventData) --谁操作完成
		self:WhoOperateOver_Cast(eventData)
	end)

	self:subscibe_model_event("Event_QianDiZhu_Response", function ( eventHead, eventData) --抢地主和叫地主返回
		self:QianDiZhu_Response(eventData)
	end)

	self:subscibe_model_event("Event_DiZhuAndDiPai_Cast", function ( eventHead, eventData) --地主和底牌广播
		self:DiZhuAndDiPai_Cast(eventData)
	end)

	self:subscibe_model_event("Event_OutCard_Response", function ( eventHead, eventData) --出牌
		self.logic:OutCard_Response(eventData)
	end)

	self:subscibe_model_event("Event_Pass_Response", function ( eventHead, eventData) --过牌
		self.logic:Pass_Response(eventData)
	end)

	self:subscibe_model_event("Event_CardPrompt_Response", function ( eventHead, eventData) --提示
		self.logic:CardPrompt_Response(eventData)
	end)
	
	self:subscibe_model_event("Event_JieSuan_Cast", function ( eventHead, eventData) --结算
		self.logic:JieSuan_Cast(eventData)
	end)
end

function DouDiZhuDeskModule:on_module_event_bind()
	ModuleBase.on_module_event_bind(self)
end


------------------------------------------

------------------------------------------------------------
--消息处理

--广播开始
function DouDiZhuDeskModule:Start_Cast( eventData)
	self.roomInfo:SetCurrRound(tonumber(eventData.roundInfo))
	self.view:ShowRoundCount(self.roomInfo)
	for i = 1, #eventData.seatJiFen do
		self.roomInfo:SetPlayerScore(eventData.seatJiFen[i].seatId, eventData.seatJiFen[i].totalJiFen)
	end
	self:UpdateAllPlayerScore()

	--界面UI隐藏
	self.view:ResetLastUI()
	self.roomInfo:ResetLast()
end

--发牌
function DouDiZhuDeskModule:FaPai_Cast(eventData)
	self.roomInfo:SetPlayerPoker(self.roomInfo.selfSeatIndex, eventData.shouPai)
	self:ShowPlayerHandPoker(self.roomInfo.selfSeatIndex)
	self.view:ShowDiPai(nil, self.roomInfo.beiShu)
end

--谁操作 
function DouDiZhuDeskModule:WhoOperate_Cast(eventData)
	
	local isCenter = false
	--是否是自己操作
	if self.roomInfo.selfSeatIndex == eventData.seatId then
		--叫地主
		if eventData.operType == DouDiZhu_Static_Data.OperType.JiaoDiZhu then
			self:ShowJiaoDiZhuButton(true)
			isCenter = true
		--抢地主
		elseif eventData.operType == DouDiZhu_Static_Data.OperType.QiangDiZhu then
			self:ShowQiangDiZhuButton(true)
			isCenter = true
		--出牌
		elseif eventData.operType == DouDiZhu_Static_Data.OperType.OutCard then
			self.logic:OutCardOperate_Cast(eventData)
		--要不起
		elseif eventData.operType == DouDiZhu_Static_Data.OperType.YaoBuQi then
			self.logic:PassOperate_Cast(eventData)
		end 

	else
		--HelpFun.LogMain("轮到别人操作 ".. eventData.operType)
	end

	local localIndex = self:GetLocalIndexFromSeatIndex(eventData.seatId)
    self.view:ShowClockObj(true, localIndex, eventData.turnTime, isCenter)
	
	--把上次出的牌清除
	if eventData.operType == DouDiZhu_Static_Data.OperType.OutCard or
		eventData.operType == DouDiZhu_Static_Data.OperType.YaoBuQi then
		self.view:HideOutTile(localIndex)
	end

end

--谁操作完
function DouDiZhuDeskModule:WhoOperateOver_Cast(eventData)
	
	--叫地主
	if eventData.operType == DouDiZhu_Static_Data.OperType.JiaoDiZhu then
		
	--抢地主
	elseif eventData.operType == DouDiZhu_Static_Data.OperType.QiangDiZhu then
		
	--出牌
	elseif eventData.operType == DouDiZhu_Static_Data.OperType.OutCard then
		self.logic:OutCard_Cast(eventData)
	--过牌
	elseif eventData.operType == DouDiZhu_Static_Data.OperType.IsPassed then
		self.logic:Pass_Cast(eventData)
	end   

	--刷新倍数
	if eventData.beiShu ~= nil then
		self.roomInfo:SetBeiShu(eventData.beiShu)
		self.view:ShowBeiShu(eventData.beiShu)
	end

end

--抢地主叫地主返回
function DouDiZhuDeskModule:QianDiZhu_Response(eventData)
	if eventData.code == 1 then
		self:ShowJiaoDiZhuButton(false)
		self:ShowQiangDiZhuButton(false)
	else
		--HelpFun.LogMain("抢地主操作失败： " .. eventData.code)
	end
end

--地主和底牌广播
function DouDiZhuDeskModule:DiZhuAndDiPai_Cast(eventData)
	--自己是地主把牌加到手牌里面
	if eventData.seatId == self.roomInfo.selfSeatIndex then
		local player = self.roomInfo.playerList[eventData.seatId]
		if player ~= nil then
			player:AddPokers(eventData.diPai)
		end
		self:ShowPlayerHandPoker(eventData.seatId)
	end
	self.roomInfo:SetDiPai(eventData.diPai)
	self.roomInfo:SetPlayerDiZhu(eventData.seatId)
	self:ShowDiPaiAndDiZhu()
	self:ShowAllPlayerPaiCount()
end

------------------------------------------------------------------------------------------------------------
--显示叫地主按钮
function DouDiZhuDeskModule:ShowJiaoDiZhuButton(show)
	self.view:ShowJiaoDiZhuButton(show)
end

--显示抢地主按钮
function DouDiZhuDeskModule:ShowQiangDiZhuButton(show )
	self.view:ShowQianDiZhuButton(show)
end

function DouDiZhuDeskModule:on_press_up(obj, arg)
	-- print("on_press_up", obj.name)
	self.logic:on_press_up(obj, arg)
end

function DouDiZhuDeskModule:on_drag(obj, arg)	
	-- print("on_drag ", obj.name)
	self.logic:on_drag(obj, arg)
end

function DouDiZhuDeskModule:on_press(obj, arg)
	-- print("on press ", obj.name)
	self.logic:on_press(obj, arg)
end

function DouDiZhuDeskModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	ModuleBase.on_click(self, obj, arg)
	self.logic:on_click(obj, arg)
	
	--HelpFun.LogMain(obj.name)

	if obj.name == "ButtonJiaoDZ" then
		self:JiaoDiZhuBt_Event(DouDiZhu_Static_Data.OperType.JiaoDiZhu)
	elseif obj.name == "ButtonBuJiaoDZ" then
		self:JiaoDiZhuBt_Event(DouDiZhu_Static_Data.OperType.BuJiaoDiZhu)
	elseif obj.name == "ButtonQianDZ" then
		self:JiaoDiZhuBt_Event(DouDiZhu_Static_Data.OperType.QiangDiZhu)
	elseif obj.name == "ButtonBuQianDZ" then
		self:JiaoDiZhuBt_Event(DouDiZhu_Static_Data.OperType.BuQiangDiZhu)
	end
	
end


--叫地主和抢地主
function DouDiZhuDeskModule:JiaoDiZhuBt_Event(operType)
	self.model:QiangDiZhu_Request(operType)
end

--显示玩家手牌
function DouDiZhuDeskModule:ShowPlayerHandPoker(playerIndex)
	local player = self.roomInfo.playerList[playerIndex]
	if player ~= nil then
		local localIndex = self:GetLocalIndexFromSeatIndex(playerIndex)
		self.view:ShowPlayerHandPoker(player, localIndex)
	end
end

--显示底牌和玩家地主标志
function DouDiZhuDeskModule:ShowDiPaiAndDiZhu( )
	self.view:ShowDiPai(self.roomInfo.diPai, self.roomInfo.beiShu)
	local isShow = #self.roomInfo.diPai > 0 and true or false
	for i = 1, #self.roomInfo.playerList do
		local localIndex = self:GetLocalIndexFromSeatIndex(i)
		self.view:ShowPlayerDiZhuOrNoneMeng(localIndex, isShow, self.roomInfo.playerList[i].isDiZhu)	
	end
end

--显示所有玩家剩余牌数
function DouDiZhuDeskModule:ShowAllPlayerPaiCount( )
	for i = 1, #self.roomInfo.playerList do
		self:ShowSinglePlayerPaiCount(self.roomInfo.playerList[i])
	end
end

--显示单个玩家剩余牌数
function DouDiZhuDeskModule:ShowSinglePlayerPaiCount(player)
	local localIndex = self:GetLocalIndexFromSeatIndex(player.seatIndex)
	self.view:ShowPlayerSurplus(localIndex, player.paiCnt)
end

--显示所有玩家出的牌
function DouDiZhuDeskModule:ShowAllPlayerOutPai()
	for i = 1, #self.roomInfo.playerList do
		self:ShowPlayerOutPai(self.roomInfo.playerList[i])
	end
end

--显示玩家出的牌
function DouDiZhuDeskModule:ShowPlayerOutPai(player)
	local localIndex = self:GetLocalIndexFromSeatIndex(player.seatIndex)
	self.view:ShowPlayerOutPoker(player, localIndex)
end

return DouDiZhuDeskModule 