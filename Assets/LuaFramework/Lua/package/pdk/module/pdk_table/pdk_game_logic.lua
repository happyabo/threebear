local stringutil = require('util.string_util')
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local class = require("lib.middleclass")
local PDKGameLogic = class('PDKGameLogic')
local PDK_Static_Data = require('package.pdk.model.pdk_static_data')
local CSmartTimer = ModuleCache.SmartTimer.instance
local HelpFun = HelpFun
function PDKGameLogic:initialize(module)
	self.module = module
	self:InitSelectList()
	self:InitGrayList()
	self:InitPromptIndex()
	self.MoveDistance = 30
	--self.myPlayer = self.module.roomInfo.playerList[self.module.roomInfo.selfSeatIndex]
	self.handObjParent = self.module.view.handCards
	self.isOnPress = false
	self.isOnDrag = false
	self.isTrigger=false-----滑牌过程中如果轮到自己出牌 则取消此次滑牌操作
	self.isClickBg=false
	self.selectCardList={}---已经竖起来的牌
	self.selectGrayList={}---鼠标拖拽已选择的变灰的牌
	self.tishiCount=3--------轮到自己出牌时发送ShowPlayCards请求时的最小牌数要求
end


function PDKGameLogic:on_press(obj, arg)
	if obj==self.module.view.mainBg then--------点击背景放下所有的牌时不发消息
		self.isClickBg=true
	else
		self.isClickBg=false
	end
	if obj  and obj.transform.parent and obj.transform.parent.parent and obj.transform.parent.parent.gameObject== self.handObjParent then
		local isHave=false
		local index= tonumber(obj.transform.parent.gameObject.name)
		if not stringutil.IsNullOrEmpty(self.module.forbidCards) then
			local list = string.split(self.module.forbidCards, ",")
			for k,v in pairs(list) do
				if v==self.module.view.handCardChild[index].moveRoot.name then
					isHave=true
					break
				end
			end
		end
		if  not isHave then
			self.module.view:SoundChooseCards()
			self.isTrigger=true
			self.lastSelect = obj
			self:ChangeCardColor(obj,true)
			local index= tonumber(obj.transform.parent.gameObject.name)-------点击响应时把牌添加进selectGrayList
			self.selectGrayList[index]=self.module.view.handCardChild[index]
		end
	end
end

function PDKGameLogic:on_press_up(obj, arg)
	self.isOnDrag = false
	self.lastSelect = nil
	if self.isClickBg or not self.isTrigger then
		return
	end
	local hen = 0;
	for k,v in pairs(self.selectGrayList) do
		if v ~= nil then
			hen = hen + 1
		end
	end
	if self.module.roundIndex==self.module.view.myIndex and hen>self.tishiCount then------轮到自己出牌 滑动时发送提示请求
		if not stringutil.IsNullOrEmpty(self.module.forbidCards) then
			local list = string.split(self.module.forbidCards, ",")
			local isHave=false
			for k,v in pairs(list) do
				if v~=nil then
					for kl,vl in pairs(self.selectGrayList) do
						if vl ~= nil then
							if  vl.moveRoot.name==v then
								self.selectGrayList[kl]=nil
								break
							end
						end
					end
				end
			end
		end
		local cardsStr=self:GetGrayCards()
		----HelpFun.LogMain('发送所有灰牌---提示牌请求---------')
		self.module:SendMsgForShowPlayCards(cardsStr)
	else--不是自己出牌时滑动已经选择的
		----HelpFun.LogMain('不是自己出牌或者选牌不够-------')
		self:NotMyRoundDargCards()
	end
	self.isTrigger=false
end


function PDKGameLogic:on_drag(obj, arg)
	----HelpFun.LogMain('on_drag----------------------'..obj.name)
	if  not self.isTrigger then
		return
	end
	self.isOnDrag = true
	local count = arg.hovered.Count
	----HelpFun.LogMain('--------------on_drag count: '..count)
	for i=0,count - 1 do
		local go = arg.hovered[i]
		if go  and go.transform.parent and go.transform.parent.parent and go.transform.parent.parent.gameObject== self.handObjParent then
			if self.lastSelect and self.lastSelect == go then
				return
			end
			if self.lastSelect ~= nil then
				local lastIndex = tonumber(self.lastSelect.transform.parent.gameObject.name)
				local currentIndex = tonumber( go.transform.parent.gameObject.name)
				local beginIndex=0
				local sequence=1
				if currentIndex>lastIndex then
					beginIndex=lastIndex+1
					sequence=1
				else
					beginIndex=lastIndex-1
					sequence=-1
				end
				for i=beginIndex,currentIndex,sequence do
					if self.module.view.handCardChild[i].root.activeSelf then
						local chooseObj=self.module.view.handCardChild[i].moveRoot
						self:ChangeCardColor(chooseObj,true)
						-------拖拽响应时把牌添加进selectGrayList
						if self.module.roundIndex==self.module.view.myIndex and not stringutil.IsNullOrEmpty(self.module.forbidCards) then------轮到自己出牌时首先屏蔽已经被禁的牌
							local list = string.split(self.module.forbidCards, ",")
							local isHave=false
							for k,v in pairs(list) do
								if v==chooseObj.name then
									isHave=true
									break
								end
							end
							if  not isHave then
								local isplay=true
								for k,v in pairs(self.selectGrayList) do
									if v ~= nil then
										if  k==i then
											isplay=false
											break
										end
									end
								end
								if isplay then
									self.module.view:SoundChooseCards() 
								end
								self.selectGrayList[i]=self.module.view.handCardChild[i]

							end
						else--不是自己出牌时滑动已经选择的
							local isplay=true
								for k,v in pairs(self.selectGrayList) do
									if v ~= nil then
										if  k==i then
											isplay=false
											break
										end
									end
								end
							if isplay then
								self.module.view:SoundChooseCards() 
							end
							self.selectGrayList[i]=self.module.view.handCardChild[i]
						end
					end
				end
			end
			self.lastSelect = go
			return
		end
	end
end

function PDKGameLogic:MyRoundDargCards(cardsStr)
	----HelpFun.LogMain('有提示返回---提示的牌----------------------')
	for k,v in pairs(self.selectCardList) do
		if v ~= nil then
			self:MoveCardUPOrDown(v.moveRoot,false)
			self:ChangeCardColor(v.moveRoot,false)
		end
	end
	for k,v in pairs(self.selectGrayList) do
		if v ~= nil then
			self:MoveCardUPOrDown(v.moveRoot,false)
			self:ChangeCardColor(v.moveRoot,false)
		end
	end
	self.selectCardList={}
	self.selectGrayList={}
	local list = string.split(cardsStr, ",")
	for i=1,#list do
		for j=1 ,#self.module.view.handCardChild do
			if self.module.view.handCardChild[j].moveRoot.name==list[i] then
				self:MoveCardUPOrDown(self.module.view.handCardChild[j].moveRoot,true)
				self.selectCardList[j]=self.module.view.handCardChild[j]
			end
		end
	end
	self.module:SendMsgForValidPlayCards(cardsStr)
end

function PDKGameLogic:NotMyRoundDargCards()
	for k,v in pairs(self.selectGrayList) do
		if v ~= nil then
			self:ChangeCardColor(v.moveRoot,false)
			local isHaveSelect=false
			for kl,vl in pairs(self.selectCardList) do
				if vl ~= nil then
					if k==kl then
						isHaveSelect=true
						break
					end
				end
			end
			if isHaveSelect then---竖起来的牌重置下来 从selectCardList移除
				self:MoveCardUPOrDown(v.moveRoot,false)
				self.selectCardList[k]=nil
			else---竖起牌 添加进selectCardList
				self:MoveCardUPOrDown(v.moveRoot,true)
				self.selectCardList[k]=self.module.view.handCardChild[k]
			end 
		end
	end
	self.selectGrayList={}
	if self.module.roundIndex==self.module.view.myIndex then
		local str=self.module.view:GetSelectedCards()
		----HelpFun.LogMain('---------------------NotMyRoundDargCards--str:  '..str)
		self.module:SendMsgForValidPlayCards(str)
	end
end

function PDKGameLogic:GetGrayCards()----获取灰牌的Str
    local str =''
    local cardStr=''
    for k,v in pairs(self.selectGrayList) do
		if v ~= nil then
			str=str..v.moveRoot.name..','
		end
    end

    if stringutil.IsNullOrEmpty(str) then
        cardStr=''
    else
        cardStr=string.sub(str, 1, -2)
    end
    return cardStr
end

function PDKGameLogic:MoveCard(obj)
	local index= tonumber(obj.transform.parent.gameObject.name) 
	local isHaveSelect=false
	for k,v in pairs(self.selectCardList) do
		if v ~= nil then
			if k==index then
				isHaveSelect=true
				break
			end
		end
	end
	if isHaveSelect then
		self.selectCardList[index]=nil
		self:MoveCardUPOrDown(obj, false)
	else
		self.selectCardList[index]=self.module.view.handCardChild[index]
		self:MoveCardUPOrDown(obj, true)
	end
	if self.module.roundIndex==self.module.view.myIndex then
		local str=self.module.view:GetSelectedCards()
		self.module:SendMsgForValidPlayCards(str)
		----HelpFun.LogMain('--------------选择打出去的cards-Str: '..str) 
	end
	----HelpFun.LogMain('self.selectCardList:  '..stringutil.table2string (self.selectCardList))
end

--ModuleCache.CustomerUtil.SetLocalPos(self.view.handCardChild[j].moveRoot, 0, 0, 0)

function PDKGameLogic:ChangeCardColor(cardObj, isGray)
	local image = ModuleCache.ComponentManager.GetComponent(cardObj,ComponentTypeName.Image) 
	if isGray == true then
		image.color = UnityEngine.Color(150/255, 150/255, 150/255, 1)
    else
        image.color = UnityEngine.Color(1,1,1,1)
    end
end

function PDKGameLogic:MoveCardUPOrDown(obj, isUp)
	if isUp then
		obj.transform.localPosition =  Vector3.New(0, self.MoveDistance, 0)
	else
		obj.transform.localPosition =  Vector3.New(0, 0, 0)
	end
end


function PDKGameLogic:InitSelectList()
	if self.selectCardList ~= nil then
		for k,v in pairs(self.selectCardList) do
			if v ~= nil then
				self:MoveCardUPOrDown(v.moveRoot, false)
			end
		end
	end
	self.selectCardList = {}
end

function PDKGameLogic:InitGrayList( )
	
	if self.selectGrayList ~= nil then
		for k,v in pairs(self.selectGrayList) do
			if v ~= nil then
				self:ChangeCardColor(v.moveRoot, false)
			end
		end
	end
	self.selectGrayList = {}
end
-----------------------------------------------------------------------------------------------------------
--出牌按钮
function PDKGameLogic:OutBt_Event( )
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
function PDKGameLogic:SelectListIsEmpty()
	for k,v in pairs(self.selectList) do
		if v ~= nil then
			return false
		end
	end
	return true
end

--是否置灰
function PDKGameLogic:SelectIsGray(index)
	for k,v in pairs(self.grayImageList) do
		if v ~= nil then
			if k == index then
				return true
			end
		end
	end
	return false
end

function PDKGameLogic:InitPromptIndex()
	self.promptIndex = 0
end

function PDKGameLogic:SetSelectList(promptList)
	for k,v in pairs(promptList) do
		self:SelectCard(v)
	end
	return true
end

--结算
function PDKGameLogic:JieSuan_Cast(data)
	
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

return PDKGameLogic 