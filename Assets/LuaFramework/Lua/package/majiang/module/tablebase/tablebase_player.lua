local class       = require("lib.middleclass")
local TablePlayer = class("TablePlayer")

local ModuleCache = ModuleCache
local GameObject = UnityEngine.GameObject
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentUtil.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local GameSDKInterface = ModuleCache.GameSDKInterface
local ComponentUtil = ModuleCache.ComponentUtil
local SmartTime = LuaBridge.SmartTimer.instance
local Manager = require("package.public.module.function_manager")
local TableBase_Card = require("package.majiang.module.tablebase.tablebase_card")
local Sequence = DG.Tweening.DOTween.Sequence
local Tween = DG.Tweening
local coroutine = require("coroutine")
local TableUtil = require("package.public.table_util")
local card_altlas = "majiang/module/table/majiang_tablemahjong1.atlas"
local card_altlas2 = "majiang/module/table/majiang_tablemahjong2.atlas"
local MJ_Config = require("package.majiang.module.tablebase.mjconfig")

--覆盖相同操作的声音和特效显示
TablePlayer.actionOverride = {}

TablePlayer.HAND_CARD_COUNT = 17    --手牌数量
TablePlayer.DOWN_CARD_COUNT = 5    --摆牌数量

function TablePlayer:SetModule(module)
	self.module = module
	self.view = module.view
	self.objViewRoot = self.view.root
end

--初始化
function TablePlayer:Init(objRoot, index)
	self.PlayerIndex = index
	self.curTableData = TableManager.phzTableData
	self.root = objRoot     --根节点
	
	self:InitSeat()
	self:InitCards()

	self:InitEx()

	self:Reset()
end 

--扩展的初始化
function TablePlayer:InitEx()
	
end

---------------------------------------------------------
-------------整体控制-Start-------------------------------
---------------------------------------------------------

function TablePlayer:SetSeatInfo(data)
	--如果玩家没有信息 则设置空座位
	self.seatData = data
	if data.uid == nil or data.uid == "" then
		self.objNullSit:SetActive(true)
		self.seatRoot:SetActive(false)
		return
	end

	self.objNullSit:SetActive(false)
	self.seatRoot:SetActive(true)

	self.posData = data
	self.txtNickName.text = data.username
	self.txtScore.text = data.pointsRemain
	self.pcode = data.pcode
	self.objStatusReady:SetActive(data.ready)
	if self.module.gameStarted == true then
		self.objStatusReady:SetActive(false)
	end
	
	self.objStatusOffine:SetActive(not data.online)
	HelpFun.DownLoadAndSetImage(data.useravatar, self.imgHead)

	local btnHead = self.imgHead.transform:GetComponent("Button")
	btnHead.onClick:RemoveAllListeners()
	btnHead.onClick:AddListener(function()
		self.view.objPlayerInfo.transform:SetParent(self.objInfoPos.transform)
		self.view.objPlayerInfo.transform.localPosition = UnityEngine.Vector3.zero
		GamePlayerInfo.setPlayerInfoCsharp(self.view.tabPlayerInfo, self.seatData)
		self.view.objPlayerInfo:SetActive(true)
	end)
end

function TablePlayer:Reset()
	self:HideAllCard()
	self.txtMixScore.text = ""
	self.objTagMai:SetActive(false)
	self.objTagDing:SetActive(false)
	self.objTagZhuang:SetActive(false)
	self.imgSanBei.gameObject:SetActive(false)
	self.txtGenFeng.text = ""
	self.HandCardCount = 0
	self.DownCardCount = 0
	self.nOutCardCount = 0
	self.nFlowerCardCount = 0
end



---------------------------------------------------------
-------------整体控制-Start-------------------------------
---------------------------------------------------------

-------------风骚的分割线---------------------------------

---------------------------------------------------------
-------------座位控制-Start-------------------------------
---------------------------------------------------------

--初始化头像座位信息
function TablePlayer:InitSeat()
	self.seatRoot = GetComponentWithPath(self.root, "content", ComponentTypeName.Transform).gameObject  --位置信息主节点
	self.objNullSit = GetComponentWithPath(self.root, "NullSit", ComponentTypeName.Transform).gameObject  --空座位

	self.txtNickName = GetComponentWithPath(self.seatRoot, "Img_BG/nickname", ComponentTypeName.Text)   --昵称
	self.txtScore = GetComponentWithPath(self.seatRoot, "Img_BG/socre", ComponentTypeName.Text)        --分数
	self.imgHead = GetComponentWithPath(self.seatRoot, "head/avatar", ComponentTypeName.Image)          --头像

	--买顶庄
	self.objTagMai = GetComponentWithPath(self.seatRoot, "Tags/mai", ComponentTypeName.Transform).gameObject          --买
	self.objTagDing = GetComponentWithPath(self.seatRoot, "Tags/ding", ComponentTypeName.Transform).gameObject          --顶
	self.objTagZhuang = GetComponentWithPath(self.seatRoot, "Tags/zhuang", ComponentTypeName.Transform).gameObject          --庄
	self.txtTagZhuang = GetComponentWithPath(self.objTagZhuang, "Text", ComponentTypeName.Text)          --庄轮数
	self.imgSanBei = GetComponentWithPath(self.seatRoot, "Tags/sanbei", ComponentTypeName.Image)          --三背
	self.txtGenFeng = GetComponentWithPath(self.seatRoot, "Tags/genfeng", ComponentTypeName.Text)          --跟风

	--状态
	self.objStatusReady = GetComponentWithPath(self.seatRoot, "Status/ready_icon", ComponentTypeName.Transform).gameObject    --准备
	self.objStatusLooking = GetComponentWithPath(self.seatRoot, "Status/looking_icon", ComponentTypeName.Transform).gameObject    --观战
	self.objStatusOffine = GetComponentWithPath(self.seatRoot, "Status/offline_icon", ComponentTypeName.Transform).gameObject    --离线

	--表情
	self.imgStatusOffine = GetComponentWithPath(self.seatRoot, "bqSp", ComponentTypeName.Image)    --表情

	--飘分
	self.objMixScore = GetComponentWithPath(self.seatRoot, "mix_socre", ComponentTypeName.Transform).gameObject    --飘分主节点
	self.txtMixScore = GetComponentWithPath(self.objMixScore, "Text", ComponentTypeName.Text)    --飘分分数

	--聊天
	self.yyBg = GetComponentWithPath(self.seatRoot, "yyBg_zx", ComponentTypeName.Transform).gameObject    --聊天主节点
	self.txtChat = GetComponentWithPath(self.seatRoot, "yyBg_zx/yanyanBg", ComponentTypeName.Text)    --聊天主节点
	self.voiceani = GetComponentWithPath(self.seatRoot, "Public_LiaoTian", ComponentTypeName.Transform).gameObject    --聊天主节点
	----表情
	local AnimationController = require("package.public.model.TheAnimationController")
	self.AnimationController = AnimationController:new(self.imgStatusOffine)

	self.objInfoPos = GetComponentWithPath(self.root, "InfoPos", ComponentTypeName.Transform).gameObject    --详细信息位置
end

function TablePlayer:HideReady()
	self.objStatusReady:SetActive(false)
end

--展示操作动画
function TablePlayer:ShowOperatAni(aniName)
	for i=1, #self.imgOperats do
		local picName = "desk_cz_" .. aniName .. "_" .. i
		self.imgOperats[i].sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("majiang/module/table/majiang_tablecaozuo.atlas", picName)
	end
	self.view:start_lua_coroutine(function( )
		self.objOperatRoot:SetActive(true)
		coroutine.wait(0.78)
		self.objOperatRoot:SetActive(false)
	end)
end

---------------------------------------------------------
-------------座位控制-End---------------------------------
---------------------------------------------------------

-------------风骚的分割线---------------------------------

---------------------------------------------------------
-------------牌控制-Start--------------------------------
---------------------------------------------------------

--初始化牌信息
function TablePlayer:InitCards( )
   self:InitHandCard() 
   self:InitShowHands()
   self:InitDownCard()
   self:InitOutCard()
   self:InitFlowerCard()

   self:HideAllCard()

   self.HandCardCount = 0
   self.DownCardCount = 0
   self.nOutCardCount = 0
   self.nFlowerCardCount = 0

   --吃碰杠动画
   self.objOperatRoot = GetComponentWithPath(self.objViewRoot, "Cards/OperatAni/" .. self.PlayerIndex, ComponentTypeName.Transform).gameObject    --吃碰杠主节点
   self.imgOperats = {}
   self.imgOperats[1] = GetComponentWithPath(self.objOperatRoot, "Desk_caozuo/ico_1", ComponentTypeName.Image)   
   self.imgOperats[2] = GetComponentWithPath(self.objOperatRoot, "Desk_caozuo/ico_2", ComponentTypeName.Image)   
   self.imgOperats[3] = GetComponentWithPath(self.objOperatRoot, "Desk_caozuo/ico_3", ComponentTypeName.Image)   
end

--初始化手牌
function TablePlayer:InitHandCard()
	self.objHandCard = GetComponentWithPath(self.objViewRoot, "Cards/" .. self.PlayerIndex .. "/handcard", ComponentTypeName.Transform).gameObject    --手牌主节点
	self.HandCards = {}
	self.posHandCard = {}
	for i=1, self.HAND_CARD_COUNT do
		local objCard = GetComponentWithPath(self.objHandCard, tostring(i), ComponentTypeName.Transform).gameObject
		self.HandCards[i] = TableBase_Card:new()
		self.HandCards[i]:Init(objCard, (self.PlayerIndex + 1) % 2, self.PlayerIndex)
		self.posHandCard[i] = self.HandCards[i].root.transform.localPosition
		self.HandCards[i]:Show(false)
		if self.PlayerIndex == 1 then
			self.HandCards[i].isPlayerHandCard = true
		end
	end
	self.objHandCard:SetActive(true)
end

--初始化展示用的手牌
function TablePlayer:InitShowHands()
	self.objShowHand = GetComponentWithPath(self.objViewRoot, "Cards/" .. self.PlayerIndex .. "/showhand", ComponentTypeName.Transform).gameObject    --手牌主节点
	self.ShowHands = {}
	for i=1, self.HAND_CARD_COUNT do
		local objCard = GetComponentWithPath(self.objShowHand, tostring(i), ComponentTypeName.Transform).gameObject
		self.ShowHands[i] = TableBase_Card:new()
		self.ShowHands[i]:Init(objCard, (self.PlayerIndex + 1) % 2, self.PlayerIndex)
		self.ShowHands[i]:Show(false)
	end
	self.objShowHand:SetActive(true)
end

--初始化摆牌
function TablePlayer:InitDownCard( )
	self.objDownCard = GetComponentWithPath(self.objViewRoot, "Cards/" .. self.PlayerIndex .. "/downcard", ComponentTypeName.Transform).gameObject    --手牌主节点

	--普通吃碰杠
	self.DownCards = {}
	for i=1, self.DOWN_CARD_COUNT do
		self.DownCards[i] = {}
		local objCardsRoot = GetComponentWithPath(self.objDownCard, tostring(i), ComponentTypeName.Transform).gameObject    --主节点
		self.DownCards[i].root = objCardsRoot
		local objArr = GetComponentWithPath(objCardsRoot, "arrRotate/Image", ComponentTypeName.Transform).gameObject    --箭头
		self.DownCards[i].arr = objArr
		self.DownCards[i].cards = {}
		for n=1,4 do    --一个摆牌4张牌
			self.DownCards[i].cards[n] = TableBase_Card:new()
			local objCard = GetComponentWithPath(objCardsRoot, tostring(n), ComponentTypeName.Transform).gameObject
			self.DownCards[i].cards[n]:Init(objCard, (self.PlayerIndex + 1) % 2, self.PlayerIndex)
		end
		self.DownCards[i].root:SetActive(false) --初始隐藏
	end
	self.objDownCard:SetActive(true)
end

--初始化出牌
function TablePlayer:InitOutCard( )
	self.objOutCard = GetComponentWithPath(self.objViewRoot, "Cards/" .. self.PlayerIndex .. "/outcard", ComponentTypeName.Transform).gameObject    --手牌主节点
	self.nMaxOutCard = MJ_Config.MAX_OUTCARD_COUNT 
	self.OutCards = {}
	for i=1, self.nMaxOutCard do
		local objCard = GetComponentWithPath(self.objOutCard, tostring(i), ComponentTypeName.Transform).gameObject
		self.OutCards[i] = TableBase_Card:new()
		self.OutCards[i]:Init(objCard, (self.PlayerIndex + 1) % 2, self.PlayerIndex)
		self.OutCards[i]:Show(false)
	end
	self.objOutCard:SetActive(true)
end

--初始化出牌2
function TablePlayer:InitOutCard2( )
	self.objOutCard = GetComponentWithPath(self.objViewRoot, "Cards/" .. self.PlayerIndex .. "/outcard2", ComponentTypeName.Transform).gameObject    --手牌主节点
	self.nMaxOutCard = 60
	self.OutCards = {}
	for i=1, self.nMaxOutCard do
		local objCard = GetComponentWithPath(self.objOutCard, tostring(i), ComponentTypeName.Transform).gameObject
		self.OutCards[i] = TableBase_Card:new()
		self.OutCards[i]:Init(objCard, (self.PlayerIndex + 1) % 2, self.PlayerIndex)
		self.OutCards[i]:Show(false)
	end
	self.objOutCard:SetActive(true)
end

--初始化花牌
function TablePlayer:InitFlowerCard()
	self.objFlowerCard = GetComponentWithPath(self.objViewRoot, "Cards/" .. self.PlayerIndex .. "/huacard", ComponentTypeName.Transform).gameObject    --花牌主节点
	self.FlowerCards = {}
	for i=1, MJ_Config.MAX_FLOWER_COUNT do
		local objCard = GetComponentWithPath(self.objFlowerCard, tostring(i), ComponentTypeName.Transform).gameObject
		self.FlowerCards[i] = TableBase_Card:new()
		self.FlowerCards[i]:Init(objCard, (self.PlayerIndex + 1) % 2, self.PlayerIndex)
		self.FlowerCards[i]:Show(false)
	end
	self.objFlowerCard:SetActive(true)
end

--隐藏牌显示
function TablePlayer:HideAllCard()
	for i=1, #self.HandCards do
		self.HandCards[i]:Show(false)
	end

	for i=1, #self.ShowHands do
		self.ShowHands[i]:Show(false)
	end

	for i=1, #self.DownCards do
		self.DownCards[i].root:SetActive(false) --初始隐藏
	end
	
	for i=1, #self.OutCards do
		self.OutCards[i]:Show(false)
	end

	for i=1, MJ_Config.MAX_FLOWER_COUNT do
		self.FlowerCards[i]:Show(false)
	end
end

--设置牌
function TablePlayer:SetCardInfo(data)
	self.cardData = data
	--手牌
	if self.PlayerIndex == 1 then   --自己
		local arr = string.split(data.handCards, ",")
		if self.module.bHuPai then
			self:SetShowHand(arr)
		else
			self:SetHandCards(arr)
		end
		
	else
		if data.handCards ~= nil and data.handCards ~= "" then
			local arr = string.split(data.handCards, ",")
			self:SetHandCardsByCount(0)
			self:SetShowHand(arr)
		else
			self:SetHandCardsByCount(data.handCardsCount)
		end    
	end
	
	--杠牌
	if data.gangCards ~= nil and data.gangCards ~= "" then
	   self:SetGangCards(data.gangCards) 
	end

	--花牌需要先清空
	self.nFlowerCardCount = 0
	for i=1, MJ_Config.MAX_FLOWER_COUNT do
		self.FlowerCards[i]:Show(false)
	end
	--先增加花牌
	if data.buhuaCards ~= nil and type(data.buhuaCards) == "string" and data.buhuaCards ~= "" then
		local arrFlower = string.split(data.buhuaCards, ",")
		self:SetFlowerCard(arrFlower)
	end

	--摆牌
	if data.downCards ~= nil and data.downCards ~= "" then
		self:SetDownCards(data.downCards, data.downcardPos)
	end


	--出牌
	if data.outCards ~= nil and data.outCards ~= "" then
		local arr = string.split(data.outCards, ",")
		self:SetOutCards(arr)
	else 
		self.nOutCardCount = 0
	end
end

--设置手牌
function TablePlayer:SetHandCards(data)

	self.objHandCard:SetActive(true)
	self.objShowHand:SetActive(false)

	--停止动画 防止乱序
	if self.corouLicensAni then
		self.view:stop_lua_coroutine(self.corouLicensAni)
		self.corouLicensAni = nil
	end

	if self.corouSetHandCards then
		self.view:stop_lua_coroutine(self.corouSetHandCards)
	end
	self.corouSetHandCards = self.view:start_lua_coroutine(function()
		if self.bNeedShowHandAni and self.PlayerIndex == 1 then   --需要播放手牌动画
			self.bNeedShowHandAni = false
			self:SetHandCardBack("AniBack1")
			coroutine.wait(0)
			-- self:SetHandCardBack("AniBack2")
			-- coroutine.wait(0)
			self:SetHandCardBack("AniBack3")
			coroutine.wait(0)
		end
	
		if self.PlayerIndex == 1 then
			self:ResetHandCard()    --设置手牌之前重置手牌显示
		end
		
		self:SetHandCardValue(data)
	end)
end

function TablePlayer:SetHandCardValue(data)
	--手牌数据 从最后摆
	local cardIndex = #data
	self.HandCardCount = cardIndex  --记录手牌数量
	--如果是满牌情况 排序为第n张--第17张  否则排序为第n张--16张
	if cardIndex % 3 == 1 then --插入最后一张空牌
		data[cardIndex + 1] = ""
		cardIndex = cardIndex + 1
	end
	for i = self.HAND_CARD_COUNT, 1, -1 do
		if data[cardIndex] ~= nil and data[cardIndex] ~= "" then
			self.HandCards[i]:SetData(data[cardIndex])
			self.HandCards[i].root.transform.localPosition = self.posHandCard[i]    --复原位置
			self.HandCards[i]:Show(true)
		else
			self.HandCards[i]:Show(false)
		end
		cardIndex = cardIndex - 1
	end
	self.handcardData = data
	self.view.objHandCardBlock:SetActive(false)     --取消手牌屏蔽
end

--设置手牌牌背
function TablePlayer:SetHandCardBack(backName)
	local nCardType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
	local altlas = (nCardType == 1 and card_altlas or card_altlas2)
	for i=1, self.HAND_CARD_COUNT do
		self.HandCards[i].imgRoot.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(altlas, backName)
	end
end

--设置手牌by张数
function TablePlayer:SetHandCardsByCount(num)
	--插入牌背数据
	local data = {}
	for i=1,num do
		data[i] = "0"
	end

	self:SetHandCards(data)
end

--获取手牌张数
function TablePlayer:GetHandCount()
	local nCount = 0
	for i=1, self.HAND_CARD_COUNT do
		if self.HandCards[i].root.activeSelf then
			nCount = nCount + 1
		end
	end
	return nCount
end

--设置展示牌
function TablePlayer:SetShowHand(data)
	self.objHandCard:SetActive(false)
	self.objShowHand:SetActive(true)
	self.showhandData = data
	--手牌数据 从最后摆
	local cardIndex = #data
	--如果是满牌情况 排序为第n张--第17张  否则排序为第n张--16张
	if cardIndex % 3 == 1 then --插入最后一张空牌
		--此处需要排序 然后增加一张空牌占位置
		local nCount = #data
		for i=1, nCount do
			for j=1, nCount do
				if MJ_Config.Card_ID[data[i]] == nil or MJ_Config.Card_ID[data[j]] == nil then
					local n = 3
				end
				if MJ_Config.Card_ID[data[i]] < MJ_Config.Card_ID[data[j]] then
					local temp = data[i]
					data[i] = data[j]
					data[j] = temp
				end
			end
		end
		data[cardIndex + 1] = ""
		cardIndex = cardIndex + 1
	end
	for i = self.HAND_CARD_COUNT, 1, -1 do
		if data[cardIndex] ~= nil and data[cardIndex] ~= "" then
			self.ShowHands[i]:SetData(data[cardIndex])
			self.ShowHands[i]:Show(true)
		else
			self.ShowHands[i]:Show(false)
		end
		cardIndex = cardIndex - 1
	end
end

function TablePlayer:Set( )
	
end

--设置摆牌
function TablePlayer:SetDownCards(data, posSupport)
	local arr = string.split(data, "|")
	if arr[1] == "" then
		table.remove(arr, 1)
	end
	self:SetFlowerCard(arr)
	local posSupportArr = string.split(posSupport, "|")
	self.DownCardCount = #arr
	for i=1, self.DownCardCount do
		if arr[i] then
			local param = string.split(arr[i], ",")
			if self:Is_AnGang(param[1]) then
				for n=1,4 do
					local img = self.DownCards[i].cards[n].root.transform:GetComponent("Image")
					local nCardType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
					local altlas = (nCardType == 1 and card_altlas or card_altlas2)
					img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(altlas, "Back")--设置牌背
					self.DownCards[i].cards[n].image.gameObject:SetActive(false)    --隐藏牌
					if n == 4 then	--第4张牌显示
						self.DownCards[i].cards[n]:SetBack()
						self.DownCards[i].cards[n].image.gameObject:SetActive(true)    --隐藏牌
						self.DownCards[i].cards[n]:SetData(param[n])
					end
					self.DownCards[i].cards[n]:Show(true)
				end
			else
				for n=1, 4 do
					if param[n] ~= nil then
						local img = self.DownCards[i].cards[n].root.transform:GetComponent("Image")
						local nCardType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
						local altlas = (nCardType == 1 and card_altlas or card_altlas2)
						img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(altlas, "0")
						self.DownCards[i].cards[n]:SetData(param[n])
						self.DownCards[i].cards[n].image.gameObject:SetActive(true)
						self.DownCards[i].cards[n]:Show(true)
					else
						self.DownCards[i].cards[n]:Show(false)
					end
				end
			end
			--设置箭头
			local rotate = self:CalcArrRotate(posSupportArr[i])
			self.DownCards[i].arr.transform.localEulerAngles = UnityEngine.Vector3(0, 0, rotate)

			self.DownCards[i].root:SetActive(true)
			if self.module.roomRule.maxnum < 3 then
				self.DownCards[i].arr.gameObject:SetActive(false)
			end
		else
			self.DownCards[i].root:SetActive(false)
		end
	end
end

--设置花牌
function TablePlayer:SetFlowerCard(arr)
	local nCount = #arr
	for i=1, nCount do
		local param = string.split(arr[i], ",")
		if #param == 1 then  --是花牌
			self:AddFlowerCard(param[1])
			i = i-1
		end
	end

	for i=nCount, 1, -1 do
		local param = string.split(arr[i], ",")
		if #param == 1 then  --是花牌
			table.remove(arr, i)
		end
	end
end

--计算箭头的旋转方向
function TablePlayer:CalcArrRotate(pos)
	local tarPos = self.module:GetPlayerIndexByPcode(pos).PlayerIndex
	local posDiff = tarPos - self.PlayerIndex   --位置差
	if posDiff == 0 then    --自己
		return 180
	elseif posDiff == 1 or posDiff == -3 then   --下家
		return -90
	elseif posDiff == 2 or posDiff == -2 then   --对家
		return 0
	elseif posDiff == 3 or posDiff == -1 then   --上家
		return 90
	end

	return 180
end

--是否是暗杠
function TablePlayer:Is_AnGang(gang)
	if self.gangData == nil or self.gangData == "" then
		return false
	end

	if self.PlayerIndex == 1 then   --玩家自己的暗杠不纠结
		return false
	end

	if string.find(self.gangData, gang) then
		return true
	end

	return false
end

--增加一个摆牌
function TablePlayer:AddDownCard(data, support)
	local downcard = self.DownCards[self.DownCardCount + 1]
	if downcard == nil then
		UnityLogError("AddDownCard error : DownCardCount = " .. tostring(self.DownCardCount))
		return
	end
	local param = string.split(data, ",")
	if #param < 3 then
		return
	end

	local bAnGang = (support == self.seatData.positionCode) and (#param == 4) --4张牌 并且是自己提供的 是暗杠

	if #param == 4 and param[4] ~= "" then --如果有四个 是杠 补杠需要特殊操作
		for i=1, self.DownCardCount do
			if self.DownCards[i].cards[1].value == param[1] then    --补杠的 把第4张牌显示出来就行
				self.DownCards[i].cards[4]:SetData(param[1])
				self.DownCards[i].cards[4]:Show(true)
				return
			end
		end
	end

	for i=1, 4 do
		if param[i] ~= nil then
			downcard.cards[i]:SetData(param[i])
			downcard.cards[i]:Show(true)
		else
			downcard.cards[i]:Show(false)
		end
	end

	--暗杠特殊处理
	for n=1,4 do
		local img = downcard.cards[n].root.transform:GetComponent("Image")
		local nCardType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
		local altlas = (nCardType == 1 and card_altlas or card_altlas2)
		if bAnGang and n ~= 4 then	--第4张牌必显示 不用管
			img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(altlas, "Back")--设置牌背
			downcard.cards[n].image.gameObject:SetActive(false)    --隐藏牌
		else
			downcard.cards[n]:SetBack()
			downcard.cards[n].image.gameObject:SetActive(true)
		end
	end

	local rotate = self:CalcArrRotate(support)
	downcard.arr.transform.localEulerAngles = UnityEngine.Vector3(0, 0, rotate)
	downcard.arr.gameObject:SetActive(self.module.roomRule.maxnum > 2)
	self.DownCardCount = self.DownCardCount + 1
	downcard.root:SetActive(true)
end

--增加一张花牌
function TablePlayer:AddFlowerCard(value)
	self.nFlowerCardCount = self.nFlowerCardCount + 1
	local card = self.FlowerCards[self.nFlowerCardCount]
	if card then
		card:SetData(value)
		card:Show(true)
	end
end

--设置杠牌
function TablePlayer:SetGangCards(data)
	self.gangData = data
end

--设置出牌
function TablePlayer:SetOutCards(data)
	self.nOutCardCount = #data
	for i=1, self.nMaxOutCard do
		if data[i] ~= nil then
			self.OutCards[i]:SetData(data[i])
			self.OutCards[i]:Show(true)
		else
			self.OutCards[i]:Show(false)
		end
	end
end

--取消选中出牌
function TablePlayer:UnCheckAllCard()
	local nCount = #self.HandCards
	for i=1, nCount do
		self.HandCards[i].root.transform.localPosition = self.posHandCard[i]
		self.HandCards[i]:SetYellow(false, true)
	end
end

--选中牌
function TablePlayer:SelectCard(index)
	if self.HandCards[index] == nil then
		return "NOCARD"
	end
	local v3 = UnityEngine.Vector3(self.posHandCard[index].x, self.posHandCard[index].y, self.posHandCard[index].z)
	v3.y = v3.y + 50
	self.HandCards[index].root.transform.localPosition = v3
	self.HandCards[index]:SetYellow(true, true)
	return self.HandCards[index].value
end

function TablePlayer:UnSelectCard(index)
	if self.HandCards[index] == nil then
		return "NOCARD"
	end
	self.HandCards[index]:SetYellow(false)
	self.HandCards[index].root.transform.localPosition = self.posHandCard[index]
	return self.HandCards[index].value
end

--变亮牌
function TablePlayer:LigthCard(value)
	--出牌
	for i=1, self.nOutCardCount do
		local card = self.OutCards[i]
		if card.root.activeSelf then
			if card.value == value then
				card:SetYellow(true, true)
			else
				card:SetYellow(false, true)
			end
		end
	end

	--摆牌
	for i=1, self.DownCardCount do
		local downCards = self.DownCards[i]
		for n=1, #downCards.cards do
			local card = downCards.cards[n]
			if card.value == value then
				card:SetYellow(true, true)
			else
				card:SetYellow(false, true)
			end
		end
	end
end

--增加一张出牌
function TablePlayer:AddOutCard(value)
	self.nOutCardCount = self.nOutCardCount + 1
	if self.OutCards[self.nOutCardCount] then
		self.OutCards[self.nOutCardCount]:SetData(value)
		self.OutCards[self.nOutCardCount]:Show(true)
		--箭头
		local cardRoot = self.OutCards[self.nOutCardCount].root
		self.view.objTarArr.transform.position = cardRoot.transform.position
		self.view.objTarArr.transform:SetParent(cardRoot.transform)
		self.view.objTarArr:SetActive(true)
		self.view:PlaySound("outcard")
		return self.OutCards[self.nOutCardCount]
	end
end

--移除一张出牌
function TablePlayer:RemoveOneOutCard()
	if self.OutCards[self.nOutCardCount] then
		self.OutCards[self.nOutCardCount]:Show(false)
		self.nOutCardCount = self.nOutCardCount - 1
	end
end

--增加一张手牌
function TablePlayer:AddHandCard(value)
	if value == nil or value == "" or value == "1" then     --其他玩家的手牌看不到 显示牌背即可
		self.HandCards[self.HAND_CARD_COUNT]:Show(true)
		return
	end

	self.HandCards[self.HAND_CARD_COUNT]:SetData(value)
	self.HandCards[self.HAND_CARD_COUNT].root.transform.localPosition = self.posHandCard[self.HAND_CARD_COUNT]
	self.HandCards[self.HAND_CARD_COUNT]:Show(true)
	self.HandCardCount = self.HandCardCount + 1
end

--减少一张展示牌
function TablePlayer:RemoveOneShowHand(value)
	for i=1, #self.showhandData do
		if self.showhandData[i] == value then
			table.remove(self.showhandData, i)
			if self.showhandData[#self.showhandData] == "" then
				self.showhandData[#self.showhandData] = nil
			end
			self:SetShowHand(self.showhandData)
			break
		end
	end
end

--减少多张展示牌
function TablePlayer:RemoveShowHands(arr)
	for i=1, #arr do
		local nCount = #self.showhandData
		for n=1, nCount do
			if self.showhandData[n] == arr[i] then
				table.remove(self.showhandData, n)
				break
			end 
		end
	end
	if self.showhandData[#self.showhandData] == "" then
		self.showhandData[#self.showhandData] = nil
	end
	self:SetShowHand(self.showhandData)
end

--增加一张展示牌
function TablePlayer:AddOneShowHand(value)
	local nCount = #self.showhandData
	if self.showhandData[nCount] == "" then
		self.showhandData[nCount] = value
	else
		table.insert(self.showhandData, value)
	end
	self:SetShowHand(self.showhandData)
end

--重置排列手牌功能(这个 先把手牌摆到对应位置, 然后移动牌)
function TablePlayer:SortHandCard()
	local lastCard = self.HandCards[self.HAND_CARD_COUNT]
	local bGetCard = lastCard.root.activeSelf and not lastCard.remove
	local index = 1

	--先找到remove标记的牌 记录出来 
	local oldHandCardData = {}  --老手牌
	local newHandCardData = {}  --新手牌
	--记录手牌数据
	for i=1, self.HAND_CARD_COUNT do
		if self.HandCards[i].remove or not self.HandCards[i].root.activeSelf then    --如果被移除 老手牌插入""    
			table.insert(oldHandCardData, "")
		elseif self.HandCards[i].bShow then        --没被移除的牌
			table.insert(oldHandCardData, self.HandCards[i].value)      --老手牌全部记录
			if i < self.HAND_CARD_COUNT and self.HandCards[i].root.activeSelf then
				table.insert(newHandCardData, self.HandCards[i].value)  --新手牌 最后一张需要找对应位置
			end
		end
	end

	--最后一张牌插入
	local nInsertIndex = 0
	local lastIndex = self.HAND_CARD_COUNT
	if bGetCard then
		local CaiCardValue = MJ_Config.mammonCardCode
		local Count = #newHandCardData
		local nLastCardID = MJ_Config.Card_ID[lastCard.value]
		
		for i=1, Count do           
			local id = MJ_Config.Card_ID[newHandCardData[i]]
			if id > nLastCardID then                      
				ModuleCache.FunctionManager.InsertDataToTable(newHandCardData, lastCard.value, i) 
				nInsertIndex = self.HAND_CARD_COUNT - #newHandCardData + i - 1
				break
			end
		end

		if nInsertIndex == 0 then   --找不到插入的位置 说明是最大的牌
			table.insert(newHandCardData, lastCard.value)
			--ModuleCache.FunctionManager.InsertDataToTable(newHandCardData, lastCard.value, 1) 
			nInsertIndex = 16
		end
	end

	--设置新的手牌
	self:SetHandCardValue(newHandCardData)
	self:UnCheckAllCard()
	self:ClearRemoveTag()

	--初始化手牌到对应的位置
	local count = #newHandCardData
	if newHandCardData[count] == "" then
		count = count - 1
	end
	local nOldCardCount = #oldHandCardData
	local CurCardMaxIndex = bGetCard and 17 or 16
	for i=1, count do
		local index = CurCardMaxIndex + 1 - i
		if self.HandCards[index] == nil then
			UnityLogError("index " .. tostring(index))
		end
		local value = self.HandCards[index].value
		local bShow = self.HandCards[index].root.activeSelf
		for n=nOldCardCount, 1, -1 do
			if oldHandCardData[n] == value and bShow then
				self.HandCards[index].root.transform.localPosition = self.posHandCard[n]
				oldHandCardData[n] = ""
				break
			end
		end
	end

	--开始移动动画
	local testRatio = 1
	local seq = DG.Tweening.DOTween.Sequence()
	for i=1, self.HAND_CARD_COUNT do
		if self.HandCards[i].bShow and i ~= nInsertIndex then
		   local pos = self.posHandCard[i]
		   seq:Insert(0, self.HandCards[i].root.transform:DOLocalMove(pos, 0.5 * testRatio))
		end
	end
	--插牌的动画
	if nInsertIndex ~= 0 then
		local tran = self.HandCards[nInsertIndex].root.transform
		self.view:start_lua_coroutine(function()
			tran.localPosition = self.posHandCard[self.HAND_CARD_COUNT]  --插入的牌 起始位置是最后
			local posTar = self.posHandCard[nInsertIndex]
			if nInsertIndex < 16 then           --需要插入
				tran:DOLocalMoveY(130, 0.15 * testRatio)
				coroutine.wait(0.15 * testRatio)
				local pos = UnityEngine.Vector3(posTar.x, 130)
				tran:DOLocalMove(pos, 0.2 * testRatio)
				coroutine.wait(0.2 * testRatio)
				tran:DOLocalMove(posTar, 0.15 * testRatio)
				self.view:PlaySound("sortcard")
			else        --最后一张牌 平移就行
				tran:DOLocalMove(posTar, 0.5 * testRatio)       
			end     
		end)
	end 
end

--重新排列手牌
function TablePlayer:ResortHandCard()
	local arr = {}
	for i=1, self.HAND_CARD_COUNT do
		local card = self.HandCards[i]
		if card.root.activeSelf then
			table.insert(arr, card.value)
		end
	end
	--重新排序
	local nCount = #arr
	for i=1, nCount - 1 do
		for j=i,nCount do
			local id1 = MJ_Config.Card_ID[arr[i]]
			local id2 = MJ_Config.Card_ID[arr[j]]
			if id1 > id2 then
				local temp = arr[i]
				arr[i] = arr[j]
				arr[j] = temp
			end
		end
	end
	self:SetHandCards(arr)
end

--重新排列展示牌
function TablePlayer:ResortShowCard()
	local arr = {}
	for i=1, self.HAND_CARD_COUNT do
		local card = self.ShowHands[i]
		if card.root.activeSelf then
			table.insert(arr, card.value)
		end
	end
	--重新排序
	local nCount = #arr
	for i=1, nCount - 1 do
		for j=i,nCount do
			local id1 = MJ_Config.Card_ID[arr[i]]
			local id2 = MJ_Config.Card_ID[arr[j]]
			if id1 > id2 then
				local temp = arr[i]
				arr[i] = arr[j]
				arr[j] = temp
			end
		end
	end
	self:SetShowHand(arr)
end

--重置牌背
function TablePlayer:ResetCardBack()
	local nCount = #self.HandCards
	for i=1, nCount do
		self.HandCards[i]:SetBack()
	end

	nCount = #self.ShowHands
	for i=1, nCount do
		self.ShowHands[i]:SetBack()
	end

	nCount = #self.DownCards
	for i=1, nCount do
		local nSubCount = #self.DownCards[i].cards
		for n=1, nSubCount do
			self.DownCards[i].cards[n]:SetBack()
		end
	end
	
	nCount = #self.OutCards
	for i=1, nCount do
		self.OutCards[i]:SetBack()
	end
end

--发牌动画
function TablePlayer:PlayLicensingAni(delayTime)
	if self.seatData == nil or self.seatData.uid == nil or self.seatData.uid == "" then    --空位置的玩家不发牌
		return
	end
	if self.corouLicensAni then
		self.view:stop_lua_coroutine(self.corouLicensAni)    
		self.corouLicensAni = nil
	end
	self.corouLicensAni = self.view:start_lua_coroutine(function()
		coroutine.wait(delayTime)       --延迟的时间 4个不同的玩家 拉开间隔发牌
		if self.PlayerIndex == 1 then   --自己的动画特殊处理
			self:PlaySelfLicensAni(1,4)
			coroutine.wait(0.2)
			self:PlaySelfLicensAni(5,8)
			coroutine.wait(0.2)
			self:PlaySelfLicensAni(9,12)
			coroutine.wait(0.2)
			self:PlaySelfLicensAni(13,16)
			self.bNeedShowHandAni = true
		else    --其他人 直接发手牌即可
			self:PlayOtherLicensAni(1,4)
			coroutine.wait(0.2)
			self:PlayOtherLicensAni(5,8)
			coroutine.wait(0.2)
			self:PlayOtherLicensAni(9,12)
			coroutine.wait(0.2)
			self:PlayOtherLicensAni(13,16)
		end
	end)
end

--我自己的手牌动画
function TablePlayer:PlaySelfLicensAni(nStart, nCount)
	local nCardType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
	local altlas = (nCardType == 1 and card_altlas or card_altlas2)
	self.view:PlaySound("licensingcard")
	for i=nStart, self.HAND_CARD_COUNT do
		if i <= nCount then
			self.HandCards[i].imgRoot.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(altlas, "Back")
			self.HandCards[i].image.gameObject:SetActive(false)
			--先把牌的位置移动到余牌位置
			self.HandCards[i].root.transform.position = self.view.objLeftCard.root.transform.position
			self.HandCards[i]:Show(true)
			--移动到手牌动画
			self.HandCards[i].root.transform:DOLocalMove(self.posHandCard[i], 0.1)
			coroutine.wait(0)
			
		else
			self.HandCards[i]:Show(false)
		end
	end
end

--重置手牌
function TablePlayer:ResetHandCard( )
	for i=1, self.HAND_CARD_COUNT do
		self.HandCards[i]:SetBack()
		self.HandCards[i].image.gameObject:SetActive(true)
	end
end


--他人手牌动画
function TablePlayer:PlayOtherLicensAni(nStart, nCount)
	self.view:PlaySound("licensingcard")
	for i=nStart, self.HAND_CARD_COUNT do
		if i <= nCount then
			self.HandCards[i].root.transform.position = self.view.objLeftCard.root.transform.position
			self.HandCards[i]:Show(true)
			self.HandCards[i].root.transform:DOLocalMove(self.posHandCard[i], 0.3)
			coroutine.wait(0)
		else
			self.HandCards[i]:Show(false)
		end
	end
end

--获取手牌 如果是回放则使用showhand返回
function TablePlayer:GetHandCardValue(isPlayback)
	local handcards = (isPlayback and self.showhandData or self.handcardData)
	local nCount = #handcards
	local ret = {}
	for i=1, nCount do
		if handcards[i] ~= nil and handcards[i] ~= "" then
			table.insert(ret, handcards[i])
		end
	end
	return ret
end

--清空remove的tag
function TablePlayer:ClearRemoveTag()
	for i=1, self.HAND_CARD_COUNT do
		self.HandCards[i].remove = nil
	end
end


---------------------------------------------------------
-------------牌控制-End-------------------------------
---------------------------------------------------------


return TablePlayer