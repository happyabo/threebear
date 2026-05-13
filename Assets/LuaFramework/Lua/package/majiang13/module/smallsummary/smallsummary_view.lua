local ModuleCache = ModuleCache
local GameObject = UnityEngine.GameObject
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentUtil.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local GameSDKInterface = ModuleCache.GameSDKInterface
local ComponentUtil = ModuleCache.ComponentUtil
local class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local SmallSummaryView = class('SmallSummaryView', View)
local PlayerPrefs = UnityEngine.PlayerPrefs
local coroutine = require("coroutine")
local Manager = require("package.public.module.function_manager")
local publicAtlasPath = "public/module/public/public_public.atlas"
local TableCard = require("package.majiang.module.tablebase.tablebase_card")
local DOTween = DG.Tweening.DOTween



function SmallSummaryView:initialize(...)
	-- 初始View
	View.initialize(self, "majiang/module/smallsummary/smallsummary.prefab", "SmallSummary", 1)

	--主节点
	self.objPanel = GetComponentWithPath(self.root, "panel", ComponentTypeName.Transform).gameObject

	--胡牌动画
	self.objHu = GetComponentWithPath(self.root, "MJ_hu", ComponentTypeName.Transform).gameObject
	self.imgHu1 = GetComponentWithPath(self.objHu, "Desk_hu/ico_1", ComponentTypeName.Image)
	self.imgHu2 = GetComponentWithPath(self.objHu, "Desk_hu/ico_2", ComponentTypeName.Image)

	--文字描述
	self.txtRoomNum = GetComponentWithPath(self.root, "panel/bg/roomid", ComponentTypeName.Text)
	self.txtRoundNum = GetComponentWithPath(self.root, "panel/bg/roundnum", ComponentTypeName.Text)
	self.txtRule = GetComponentWithPath(self.root, "panel/bg/rule", ComponentTypeName.Text)
	self.imgHuTitle = ""
	--胜利失败
	self.objWin = GetComponentWithPath(self.root, "panel/title/win", ComponentTypeName.Transform).gameObject
	self.objLose = GetComponentWithPath(self.root, "panel/title/lose", ComponentTypeName.Transform).gameObject

	--按钮
	self.tranButtonRoot = GetComponentWithPath(self.root, "panel/Button", ComponentTypeName.RectTransform)
	self.btnNextRound = GetComponentWithPath(self.root, "panel/Button/btnNext", ComponentTypeName.Button)
	self.txtTimeNext = GetComponentWithPath(self.btnNextRound.gameObject, "Text", ComponentTypeName.Text)
	self.btnTotalSummary = GetComponentWithPath(self.root, "panel/Button/btnBigSummary", ComponentTypeName.Button)

	--玩家
	self.Players = {}
	for i=1, 4 do
		local obj = GetComponentWithPath(self.root, "panel/Player/List/" .. i, ComponentTypeName.Transform).gameObject
		self.Players[i] = self:InitPlayer(obj,i)
	end

	self:BindEvent()
end

--绑定事件
function SmallSummaryView:BindEvent()
	ModuleCache.FunctionManager.SetButtonEvent(self.btnNextRound, handler(self, self.OnClick_Next))
	ModuleCache.FunctionManager.SetButtonEvent(self.btnTotalSummary, handler(self, self.OnClick_TotalSummary))
	
end

--点击返回结算
function SmallSummaryView:BackSummary()
	self.objPanel:SetActive(true)
	self:RefreshButton()
end

--刷新按钮
function SmallSummaryView:RefreshButton( )
	--控制按钮显示
	local bHaveTotalSummary = (self.mjTable.totalData ~= nil)
	self.btnNextRound.gameObject:SetActive(not bHaveTotalSummary)
	self.btnTotalSummary.gameObject:SetActive(bHaveTotalSummary)
end


--点击下一局
function SmallSummaryView:OnClick_Next()
	--请求准备
	local table_module = ModuleCache.ModuleManager.get_module("majiang", "table")
	table_module:Request_Ready()
	table_module.view:ClearTable()
	self:hide()
end

--点击大结算
function SmallSummaryView:OnClick_TotalSummary()
	local table_module = ModuleCache.ModuleManager.get_module("majiang", "table")
	table_module:ShowTotalSummary()
	self.module:hide()
end

function SmallSummaryView:InitPlayer(objRoot, index)
	local player = {}
	player.root = objRoot
	player.index = index

	player.imgHead = GetComponentWithPath(player.root, "info/mask/head", ComponentTypeName.Image)	--头像
	player.txtNick = GetComponentWithPath(player.root, "info/txt/nick", ComponentTypeName.Text)		--昵称
	player.txtID = GetComponentWithPath(player.root, "info/txt/id", ComponentTypeName.Text)			--ID
	player.objHu = GetComponentWithPath(player.root, "info/tag/hu", ComponentTypeName.Transform).gameObject	--胡
	player.objDianPao = GetComponentWithPath(player.root, "info/tag/dianpao", ComponentTypeName.Transform).gameObject	--点炮
	player.objBanker = GetComponentWithPath(player.root, "info/tag/banker", ComponentTypeName.Transform).gameObject	--庄
	player.imgPos = GetComponentWithPath(player.root, "info/tag/pos", ComponentTypeName.Image)	--位置图片
	player.objSanbei = GetComponentWithPath(player.root, "info/tag/sanbei", ComponentTypeName.Transform).gameObject	--位置图片

	player.objSelfBG = GetComponentWithPath(player.root, "bgself", ComponentTypeName.Transform).gameObject	--位置图片
	player.objSelf = GetComponentWithPath(player.root, "imgSelf", ComponentTypeName.Transform).gameObject	--位置图片

	--状态
	player.laozhuang = GetComponentWithPath(player.root, "score/List/laozhuang", ComponentTypeName.Transform).gameObject
	player.dingdi = GetComponentWithPath(player.root, "score/List/dingdi", ComponentTypeName.Transform).gameObject
	player.dishu = GetComponentWithPath(player.root, "score/List/dishu", ComponentTypeName.Transform).gameObject
	player.maidi = GetComponentWithPath(player.root, "score/List/maidi", ComponentTypeName.Transform).gameObject
	player.ruanpai = GetComponentWithPath(player.root, "score/List/ruanpai", ComponentTypeName.Transform).gameObject
	player.yingpai = GetComponentWithPath(player.root, "score/List/yingpai", ComponentTypeName.Transform).gameObject
	player.caishen = GetComponentWithPath(player.root, "score/List/caishen", ComponentTypeName.Transform).gameObject
	player.minggang = GetComponentWithPath(player.root, "score/List/minggang", ComponentTypeName.Transform).gameObject
	player.angang = GetComponentWithPath(player.root, "score/List/angang", ComponentTypeName.Transform).gameObject
	player.bugang = GetComponentWithPath(player.root, "score/List/bugang", ComponentTypeName.Transform).gameObject
	player.genfeng = GetComponentWithPath(player.root, "score/List/genfeng", ComponentTypeName.Transform).gameObject

	--牌
	player.objCardParent = GetComponentWithPath(player.root, "cards", ComponentTypeName.Transform).gameObject
	player.objCardTemp = GetComponentWithPath(player.objCardParent, "temp", ComponentTypeName.Transform).gameObject

	--分数
	player.txtLose = GetComponentWithPath(player.root, "txtLose", ComponentTypeName.Text)
	player.txtWin = GetComponentWithPath(player.root, "txtWin", ComponentTypeName.Text)

	return player 
end

--显示信息
function SmallSummaryView:ShowInfo(data)
	self.data = data
	self.mjTable = ModuleCache.ModuleManager.get_module("majiang", "table")
	self.mjTable.view.btnReady.gameObject:SetActive(false)
	--用携程控制 有动画
	self:start_lua_coroutine(function( )
		--先播放胡的动画
		self.bShowHuOver = false
		self.objPanel:SetActive(false)
		self.tranButtonRoot.gameObject:SetActive(false)
		self:PlayHuAni()
		coroutine.wait(1.0)	--等待动画1秒

		self.bShowHuOver = true
		self:BackSummary()
		self:ShowSummary()
		self.tranButtonRoot.gameObject:SetActive(true)
		self.objHu:SetActive(false)
	end)
end

--播放胡动画
function SmallSummaryView:PlayHuAni()
	--找到胡的类型
	local winType = nil
	for i=1, #self.data.postionsresult do
		local playerData = self.data.postionsresult[i]
		if playerData.iswinner and playerData.stages and #playerData.stages > 0 then
			winType = playerData.stages[1].type
		end
	end

	local atlas = "majiang/module/table/majiang_tablehu.atlas"
	if winType ~= nil then	--有胡牌
		self.imgHu1.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlas, tostring(winType) .. "-1")
		self.imgHu2.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlas, tostring(winType) .. "-2")
	else	--流局
		self.imgHu1.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlas, "hu_liuju_1")
		self.imgHu2.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlas, "hu_liuju_2")
	end

	self.imgHu1:SetNativeSize()
	self.imgHu2:SetNativeSize()
	
	self.objHu:SetActive(true)

end

--显示结算面板
function SmallSummaryView:ShowSummary()
	self:SetWinLost()
	self:SetRoomInfo()
	self:SetPlayerInfo()
	local mjTable = ModuleCache.ModuleManager.get_module("majiang", "table")
	if mjTable.isPlayback then
		self.btnNextRound.gameObject:SetActive(false)
		self.btnTotalSummary.gameObject:SetActive(false)
	end
end

--设置输赢
function SmallSummaryView:SetWinLost()
	for i=1, #self.data.postionsresult do
		local player = self.data.postionsresult[i]
		if player.uid == self.modelData.userInfo.name then
			local bLose = player.pointsChange <= 0
			self.objLose:SetActive(bLose)
			self.objWin:SetActive(not bLose)

			--播放声音
			local mjTable = ModuleCache.ModuleManager.get_module("majiang", "table")
			local soundName = bLose and "lose" or "win"
			mjTable.view:PlaySound(soundName)
			return
		end
	end
end

--设置基本信息
function SmallSummaryView:SetRoomInfo()
	local majiang_table = ModuleCache.ModuleManager.get_module("majiang", "table")
	self.txtRoomNum.text = "房间: " .. tostring(majiang_table.roomInfo.roomnum)
	self.txtRoundNum.text = "局数: "  .. self.data.roundProgress
	--self.txtRule.text = self.data.roundName
	local ruleInfo = majiang_table.roomRule
	local createRoom = require("package.public.module.leagueroom.leagueroom_wzmj")
	self.txtRule.text = createRoom.ChangeRuleDescToSummary(ruleInfo)
end

--隐藏玩家的计分描述
function SmallSummaryView:HidePlayerScore(player)
	player.laozhuang:SetActive(false)
	player.dingdi:SetActive(false)
	player.dishu:SetActive(false)
	player.maidi:SetActive(false)
	player.ruanpai:SetActive(false)
	player.yingpai:SetActive(false)
	player.caishen:SetActive(false)
	player.minggang:SetActive(false)
	player.angang:SetActive(false)
	player.bugang:SetActive(false)
	player.genfeng:SetActive(false)
end

--设置玩家信息
function SmallSummaryView:SetPlayerInfo()
	for i=1, #self.data.postionsresult do
		local player = self.Players[i]				--玩家
		player.root:SetActive(true)
		local data = self.data.postionsresult[i]	--玩家数据
		player.txtNick.text = data.nickname			--昵称
		player.txtID.text = "ID: " .. data.uid		--ID
		HelpFun.DownLoadAndSetImage(data.atavar, player.imgHead)	--头像
		player.objBanker:SetActive(data.isbanker)
		player.objHu:SetActive(data.iswinner)
		player.objDianPao:SetActive(not data.iswinner and data.isprovide)
		local atlas = "majiang/module/smallsummary/majiang_smallsummary.atlas"
		local mjTable = ModuleCache.ModuleManager.get_module("majiang", "table")
		local posWind = mjTable:GetWindPos(data.positionCode)	--使用风位
		player.imgPos.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlas, "jiesuan_ico_" ..  posWind)

		local bSelf = (data.uid == self.modelData.userInfo.name)
		player.objSelf:SetActive(bSelf)
		player.objSelfBG:SetActive(bSelf)
		player.objSanbei:SetActive(data.nIsSanbei > 0)

		self:HidePlayerScore(player)
		--先显示胡牌的描述
		if data.iswinner and data.stages ~= nil and data.stages[1].type ~= nil then
			if data.stages[1].type == 0 and #data.stages > 0 then	--软牌
				local str = string.gsub(data.stages[1].name, "硬牌", "")
				local str = string.gsub(str , "软牌", "")
				self:SetPlayerScoreData(player.ruanpai, str, data.iswinner)
			elseif data.stages[1].type ~= 0 and #data.stages > 0 then
				local str = string.gsub(data.stages[1].name, "硬牌", "")
				local str = string.gsub(str , "软牌", "")
				self:SetPlayerScoreData(player.yingpai, str, data.iswinner)
			end
		end

		for n=1, #data.flowers do
			if data.nLaoZhuang > 0 then
				self:SetPlayerScoreData(player.laozhuang, data.nLaoZhuang, data.iswinner)
			end

			if data.nDingdiCount >= 0 then
				self:SetPlayerScoreData(player.dingdi, data.nDingdiCount, data.iswinner)
			end

			if data.nMaidiCount > 0 then
				self:SetPlayerScoreData(player.maidi, data.nMaidiCount, data.iswinner)
			end

			if data.nBaseCount > 0 then
				self:SetPlayerScoreData(player.dishu, data.nBaseCount, data.iswinner)
			end

			if string.find(data.flowers[n].name, "财神") then
				self:SetPlayerScoreData(player.caishen, data.flowers[n].value, data.iswinner)
			end

			if string.find(data.flowers[n].name, "明杠") then
				self:SetPlayerScoreData(player.minggang, data.flowers[n].value, data.iswinner)
			end

			if string.find(data.flowers[n].name, "暗杠") then
				self:SetPlayerScoreData(player.angang, data.flowers[n].value, data.iswinner)
			end

			if string.find(data.flowers[n].name, "补杠") then
				self:SetPlayerScoreData(player.bugang, data.flowers[n].value, data.iswinner)
			end

			if data.nGenFengScore > 0 then
				self:SetPlayerScoreData(player.genfeng, data.nGenFengScore, data.iswinner)
			end
		end

		--设置牌
		player.objCardTemp:SetActive(false)
		ModuleCache.FunctionManager.DestroyChildren(player.objCardParent, player.objCardTemp)	--清除原有的
		local cards = string.split(data.cardsCode, "|")
		local pos = UnityEngine.Vector3(80, -15)
		for n=1, #cards do
			local arr = string.split(cards[n], ",")
			for m=1, #arr do
				local objCard = ModuleCache.FunctionManager.CloneObject(player.objCardTemp, player.objCardParent)
				local card = TableCard:new()
				card:Init(objCard, 0)
				card:SetData(arr[m])
				card.root:GetComponent("RectTransform").anchoredPosition = pos
				card:Show(true)
				pos.x = pos.x + 160
			end
			pos.x = pos.x + 15
		end

		--设置分数
		if data.pointsChange >= 0 then
			player.txtWin.text = "+" .. tostring(data.pointsChange)
		else
			player.txtLose.text = tostring(data.pointsChange)
		end
		player.txtWin.gameObject:SetActive(data.pointsChange >= 0)
		player.txtLose.gameObject:SetActive(data.pointsChange < 0)

	end
end

function SmallSummaryView:SetPlayerScoreData(obj, txt, bwin)
	local objLight = GetComponentWithPath(obj, "Image", ComponentTypeName.Transform).gameObject
	objLight:SetActive(bwin)
	local txtDesc = GetComponentWithPath(obj, "Text", ComponentTypeName.Text)
	txtDesc.text = tostring(txt)
	obj:SetActive(true)
end

return SmallSummaryView
