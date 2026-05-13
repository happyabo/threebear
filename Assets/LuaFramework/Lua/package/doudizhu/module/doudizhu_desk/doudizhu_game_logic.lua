




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local DouDiZhuGameLogic = class('douDiZhuGameLogic')
local DouDiZhu_Static_Data = require('package.doudizhu.model.doudizhu_static_data')
local CSmartTimer = ModuleCache.SmartTimer.instance

function DouDiZhuGameLogic:initialize(module)
	self.module = module
	self:InitSelectList()
	self:InitGrayList()
	self:InitPromptIndex()
	self.MoveDistance = 20
	self.myPlayer = self.module.roomInfo.playerList[self.module.roomInfo.selfSeatIndex]
	self.handObjParent = self.module.view.allPlayerUI[1].handCardRoot.transform
	self.isOnPress = false
	self.isOnDrag = false

	self.module.playSound:PlayBgm()
end

function DouDiZhuGameLogic:on_press_up(obj, arg)
	print("on_press_up", obj.name)

	if self.isOnPress == false and self.isOnDrag == false then
		local count = arg.hovered.Count
		for i=0,count - 1 do
			local go = arg.hovered[i]
			if go  and go.transform.parent and go.transform.parent == self.handObjParent then
				self:SelectCard(tonumber(go.name))
				return
			end
		end
	end

	self.lastSelect = nil
	self.isOnPress = false
	self.isOnDrag = false
end

function DouDiZhuGameLogic:on_drag(obj, arg)	
	--print("on_drag ")
	self.isOnDrag = true
	local count = arg.hovered.Count
	for i=0,count - 1 do
		local go = arg.hovered[i]
		if go  and go.transform.parent and go.transform.parent == self.handObjParent then
			if self.lastSelect and self.lastSelect == go then
				return
			end

			if self.lastSelect == nil then
				local lastNum = tonumber(obj.name)
				local currentNum = tonumber(go.name)
				for i = lastNum, currentNum, lastNum > currentNum and -1 or 1 do
					self:SelectCard(i)
				end
			else  --一帧划到几张牌
				local lastNum = tonumber(self.lastSelect.name)
				local currentNum = tonumber(go.name)

				for i = lastNum, currentNum, lastNum > currentNum and -1 or 1 do
					if i ~= lastNum then --上一张牌已经处理过
						self:SelectCard(i)
					end
					
				end
			end
			
			self.lastSelect = go
			return
		end
	end
	
end

function DouDiZhuGameLogic:on_press(obj, arg)
	print("on_press ")
	self.isOnPress = true
	local count = arg.hovered.Count
	for i=0,count - 1 do
		local go = arg.hovered[i]
		if go  and go.transform.parent and go.transform.parent == self.handObjParent then
			self.lastSelect = go
			self:SelectCard(tonumber(go.name))
			return
		end
	end
end

function DouDiZhuGameLogic:on_click(obj, arg)
	--选择牌	
	if obj.transform.parent == self.module.view.allPlayerUI[1].handCardRoot.transform then
		--self:SelectCard(tonumber(obj.name))
	--出牌
	elseif obj.name == "ButtonChuPai" then
		self:OutBt_Event()
	--不要
	elseif obj.name == "ButtonBuChu" then
		self.module.model:Pass_Request()
	--提示
	elseif obj.name == "ButtonTiShi" then
		self.module.model:CardPrompt_Request(self.promptIndex)
	end
end

function DouDiZhuGameLogic:SelectCard(index)
	if index == nil then
		return
	end

	if self:SelectIsGray(index) == true then
		return
	end

	--判断之前是否已经选择过
	if self.selectList[index] == nil then
		self.selectList[index] = self.module.view.allPlayerUI[1].handCards[index]
		self:MoveCard(self.selectList[index].moveRoot, true)
	else
		self:MoveCard(self.selectList[index].moveRoot, false)
		self.selectList[index] = nil
	end
end

function DouDiZhuGameLogic:MoveCard(obj, isUp)
	if isUp then
		obj.localPosition =  Vector3.New(0, self.MoveDistance, 0)
	else
		obj.localPosition =  Vector3.New(0, 0, 0)
	end
end


function DouDiZhuGameLogic:ChangeCardColor(image, isGray)
	if isGray == true then
        image.color = UnityEngine.Color(0.51,0.51,0.51,1)
    else
        image.color = UnityEngine.Color(1,1,1,1)
    end
end


function DouDiZhuGameLogic:InitSelectList()
	if self.selectList ~= nil then
		for k,v in pairs(self.selectList) do
			if v ~= nil then
				self:MoveCard(v.moveRoot, false)
			end
		end
	end
	self.selectList = {}
end

function DouDiZhuGameLogic:InitGrayList( )
	
	if self.grayImageList ~= nil then
		for k,v in pairs(self.grayImageList) do
			if v ~= nil then
				self:ChangeCardColor(v.face, false)
			end
		end
	end
	self.grayImageList = {}
end

--出牌按钮
function DouDiZhuGameLogic:OutBt_Event( )
	if self:SelectListIsEmpty() then
		return
	end

	local pais = {}
	for k,v in pairs(self.selectList) do
		local pai = {
			id = self.myPlayer.handPokerList[k].id
		}
		table.insert( pais, pai)
	end

	local msg = {
		pai = pais
	}

	local str = ModuleCache.Json.encode(msg)
	
	self.module.model:OutCard_Request(str)
end

--是否选择了牌
function DouDiZhuGameLogic:SelectListIsEmpty()
	for k,v in pairs(self.selectList) do
		if v ~= nil then
			return false
		end
	end
	return true
end

--是否置灰
function DouDiZhuGameLogic:SelectIsGray(index)
	for k,v in pairs(self.grayImageList) do
		if v ~= nil then
			if k == index then
				return true
			end
		end
	end
	return false
end

function DouDiZhuGameLogic:InitPromptIndex()
	self.promptIndex = 0
end

function DouDiZhuGameLogic:SetSelectList(promptList)
	for k,v in pairs(promptList) do
		self:SelectCard(v)
	end
	return true
end

------------
--消息处理


--广播出牌操作
function DouDiZhuGameLogic:OutCardOperate_Cast(data)
	self.module.view:ShowOutTileButton(true, data.isFirst and 1 or 2)

	if data.greyPai ~= nil then
		local grayPaiList = self.myPlayer:GetPromptPoker(data.greyPai)
		for i = 1, # grayPaiList do
			local grayPai = self.module.view.allPlayerUI[1].handCards[grayPaiList[i]]
			self.grayImageList[grayPaiList[i]] = grayPai
			self:ChangeCardColor(grayPai.face, true)
			self:MoveCard(grayPai.moveRoot, false)
		end
	end
end

--要不起
function DouDiZhuGameLogic:PassOperate_Cast(data)
	self.module.view:ShowOutTileButton(true, 3)

	if data.greyPai ~= nil then
		local grayPaiList = self.myPlayer:GetPromptPoker(data.greyPai)
		for i = 1, # grayPaiList do
			local grayPai = self.module.view.allPlayerUI[1].handCards[grayPaiList[i]]
			self.grayImageList[grayPaiList[i]] = grayPai
			self:ChangeCardColor(grayPai.face, true)
			self:MoveCard(grayPai.moveRoot, false)
		end
	end
end

--出牌返回
function DouDiZhuGameLogic:OutCard_Response(data)
	if data.code == 1 then
		self.module.view:ShowOutTileButton(false)
		self.module.roomInfo:DelPlayerPoker(self.myPlayer.seatIndex, data.paiIds)

		self:InitSelectList()
		self:InitGrayList()
		self:InitPromptIndex()
		self.module:ShowPlayerHandPoker(self.myPlayer.seatIndex)
	else
		print("出牌失败： " .. data.code)
	end
end

--广播收到出牌
function DouDiZhuGameLogic:OutCard_Cast(data)

	if data.paiList == nil or data.paiList.pai == nil then
		return
	end

	--保存牌和牌型，减去剩余张数
	self.module.roomInfo:SetPlayerOutPoker(data.seatId, data.paiList.pai, data.paiList.paiXing)
	self.module.roomInfo:ReducePlayerPaiCount(data.seatId, #data.paiList.pai)

	--刷新界面
	local player = self.module.roomInfo.playerList[data.seatId]
	if player ~= nil then
		self.module:ShowPlayerOutPai(player)
		self.module:ShowSinglePlayerPaiCount(player)

		--播放声音
		if data.paiCnt <= 2 and data.paiCnt > 0 then
			self.module.playSound:PlayWarningSound(player.sex == 1, data.paiCnt == 1)
		else
			if data.paiList.paiXing == DouDiZhu_Static_Data.PaiXing.ZhaDan or
			data.paiList.paiXing == DouDiZhu_Static_Data.PaiXing.ChongZha or
			data.paiList.paiXing == DouDiZhu_Static_Data.PaiXing.LianZha or	
		 	(data.isFirst ~= nil and data.isFirst == true)then
				self.module.playSound:PlayPokerTypeSound(player.sex == 1, data.paiList.paiXing, player.outPaiList)
			else 
				self.module.playSound:PlayDaNiSound(player.sex == 1)
			end
		end
	
	end
end

--过牌返回
function DouDiZhuGameLogic:Pass_Response(data)
	if data.code == 1 then
	--	self.module.view:ShowOutTileButton(false)
	--	self:InitGrayList()
	else
		print("过牌失败： " .. data.code)
	end
end

--广播过牌
function DouDiZhuGameLogic:Pass_Cast(data)
	print("玩家过牌" .. data.seatId)
	if self.myPlayer.seatIndex == data.seatId then
		self.module.view:ShowOutTileButton(false)
		self:InitGrayList()
	end

	--播放声音
	local player = self.module.roomInfo.playerList[data.seatId]
	if player ~= nil then
		self.module.playSound:PlayPassSound(player.sex == 1)
	end
end

--提示
function DouDiZhuGameLogic:CardPrompt_Response(data)
	if data.code == 1 then
		self:InitSelectList()

		self.promptIndex = data.index
		local promptList = self.myPlayer:GetPromptPoker(data.pais)
		self:SetSelectList(promptList)
	else
		print("提示失败： " .. data.code)
	end
end

--结算
function DouDiZhuGameLogic:JieSuan_Cast(data)
	
	local player = nil

	--设置玩家的手牌和显示
	for i = 1, #data.userInfo do
		self.module.roomInfo:SetPlayerPoker(data.userInfo[i].seatId, data.userInfo[i].shouPai)
		self.module:ShowPlayerHandPoker(data.userInfo[i].seatId)

		--找到本人
		if self.myPlayer.seatIndex == data.userInfo[i].seatId then
			player = data.userInfo[i]
		end
	end

	--解散过来的不用播放声音
	if data.isDissolve == nil or data.isDissolve == false then
		--播放输赢的声音
		if player ~= nil then
			if player.jiFen > 0 then
				self.module.playSound:PlayGameWinSound()
			else
				self.module.playSound:PlayGameLoseSound()
			end
		end
	end

	--显示结算
	if data.isDissolve ~= nil and data.isDissolve == true then
		ModuleCache.ModuleManager.show_module("doudizhu", "ddztableresult", data)
	else
		--隔1.5秒显示结算界面
		local timeEvent = CSmartTimer:Subscribe(1.5, false, 0):OnComplete(function(t)			
			ModuleCache.ModuleManager.show_module("doudizhu", "ddzonegameresult", data)
		end)
	end	
	
end

return DouDiZhuGameLogic 