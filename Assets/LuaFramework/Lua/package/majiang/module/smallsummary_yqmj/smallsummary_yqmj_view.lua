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
local card_altlas = "majiang/module/table/majiang_tablemahjong1.atlas"
local card_altlas2 = "majiang/module/table/majiang_tablemahjong2.atlas"
local MJ_Config = require("package.majiang.module.tablebase.mjconfig")


function SmallSummaryView:initialize(...)
	-- 初始View
	View.initialize(self, "majiang/module/smallsummary_yqmj/smallsummary_yqmj.prefab", "SmallSummary_YQMJ", 1)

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
		local obj = GetComponentWithPath(self.root, "panel/Player/Scroll/List/" .. i, ComponentTypeName.Transform).gameObject
		self.Players[i] = self:InitPlayer(obj,i)
	end

	local table = ModuleCache.ModuleManager.get_module("majiang", "table")
	self.PlayerCount = table.nMaxPlayer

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

	player.objSelfBG = GetComponentWithPath(player.root, "bgself", ComponentTypeName.Transform).gameObject	--位置图片
	player.objSelf = GetComponentWithPath(player.root, "imgSelf", ComponentTypeName.Transform).gameObject	--位置图片

	--牌
	player.objCardParent = GetComponentWithPath(player.root, "cards", ComponentTypeName.Transform).gameObject
	player.objCardTemp = GetComponentWithPath(player.objCardParent, "temp", ComponentTypeName.Transform).gameObject
	player.objCardTemp:SetActive(false)

	--补花牌
	player.objFlowerParent = GetComponentWithPath(player.root, "Detail/Flower/Grid", ComponentTypeName.Transform).gameObject
	player.objFlowerTemp = GetComponentWithPath(player.objFlowerParent, "temp", ComponentTypeName.Transform).gameObject
	player.objFlowerTemp:SetActive(false)

	--分数
	player.txtLose = GetComponentWithPath(player.root, "txtLose", ComponentTypeName.Text)
	player.txtWin = GetComponentWithPath(player.root, "txtWin", ComponentTypeName.Text)

	--台花条--简单
	player.objSimple = GetComponentWithPath(player.root, "Simple", ComponentTypeName.Transform).gameObject
	player.txtSimpleStage = GetComponentWithPath(player.objSimple, "score/1/Text", ComponentTypeName.Text)
	player.txtSimpleFlower = GetComponentWithPath(player.objSimple, "score/2/Text", ComponentTypeName.Text)
	player.txtSimpleBont = GetComponentWithPath(player.objSimple, "score/3/Text", ComponentTypeName.Text)
	


	--台花条--详细
	player.objDetail = GetComponentWithPath(player.root, "Detail", ComponentTypeName.Transform).gameObject
	player.txtDetailStage = GetComponentWithPath(player.objDetail, "score/1/Text", ComponentTypeName.Text)
	player.txtDetailFlower = GetComponentWithPath(player.objDetail, "score/2/Text", ComponentTypeName.Text)
	player.txtDetailBont = GetComponentWithPath(player.objDetail, "score/3/Text", ComponentTypeName.Text)

	--胡牌信息详细
	player.txtHuMsgTai = {}
	for i=1,6 do
		player.txtHuMsgTai[i] = GetComponentWithPath(player.objDetail, "score/1/Grid/" .. tostring(i), ComponentTypeName.Text)
	end
	player.txtHuMsgHua = {}
	for i=1,8 do
		player.txtHuMsgHua[i] = GetComponentWithPath(player.objDetail, "score/2/Grid/" .. tostring(i), ComponentTypeName.Text)
	end

	--背景事件自己展开 其他缩进
	player.btnBG = GetComponentWithPath(player.root, "bg", ComponentTypeName.Button)
	player.btnBG.onClick:RemoveAllListeners()
	player.btnBG.onClick:AddListener(function()
		if self.nShowDetailIndex == player.index then
			self:ShowPlayerDetail(0)
		else
			self:ShowPlayerDetail(player.index)	
		end
	end)
	player.root:SetActive(false)

	return player 
end

--展开某个玩家
function SmallSummaryView:ShowPlayerDetail(index)
	self.nShowDetailIndex = index
	for n=1, 4 do
		local tarPlayer = self.Players[n]
		local rTranRoot = tarPlayer.root:GetComponent("RectTransform")
		local rTranBG1 = tarPlayer.objSelfBG:GetComponent("RectTransform")
		local rTranBG2 = tarPlayer.btnBG.gameObject:GetComponent("RectTransform")
		if n == index or self.PlayerCount < 3 then	--展开的
			tarPlayer.objSimple:SetActive(false)
			tarPlayer.objDetail:SetActive(true)
			rTranRoot.sizeDelta = UnityEngine.Vector2(1280, 200)
			rTranBG1.sizeDelta = UnityEngine.Vector2(2000, 190)
			rTranBG2.sizeDelta = UnityEngine.Vector2(2000, 190)
		else
			tarPlayer.objSimple:SetActive(true)
			tarPlayer.objDetail:SetActive(false)
			rTranRoot.sizeDelta = UnityEngine.Vector2(1280, 150)
			rTranBG1.sizeDelta = UnityEngine.Vector2(2000, 135)
			rTranBG2.sizeDelta = UnityEngine.Vector2(2000, 135)
		end
	end

	self.Players[1].root.transform.parent.gameObject:SetActive(false)
	self.Players[1].root.transform.parent.gameObject:SetActive(true)	--重置下列表
	local rTran = self.Players[1].root.transform.parent:GetComponent("RectTransform")
	UnityEngine.UI.LayoutRebuilder.ForceRebuildLayoutImmediate(rTran)

	--自动适配下位置 
	--4人模式下 点击第一个 一移动到最上面
	if self.PlayerCount == 4 and index == 1 then
		rTran.anchoredPosition = Vector2(0, 271.6)
	elseif self.PlayerCount == 4 and index == 4 then
		rTran.anchoredPosition = Vector2(0, 330.4)
	end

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
		-- self:PlayHuAni()
		-- coroutine.wait(1.0)	--等待动画1秒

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
	self.huIndex = 0
	for i=1, #self.data.postionsresult do
		local playerData = self.data.postionsresult[i]
		if playerData.iswinner and playerData.stages and #playerData.stages > 0 then
			winType = playerData.stages[1].type
			self.huIndex = i
			break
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
	local createRoom = require("package.public.module.leagueroom.leagueroom_yqmj")
	self.txtRule.text = createRoom.ChangeRuleDescToSummary(ruleInfo)
end

--隐藏玩家的计分描述
function SmallSummaryView:HidePlayerScore(player)
	
end

--设置玩家信息
function SmallSummaryView:SetPlayerInfo()
	local nPlayerCount = 0
	for i=1, #self.data.postionsresult do
		local player = self.Players[i]				--玩家
		local data = self.data.postionsresult[i]	--玩家数据
		if data.uid == nil or data.uid == "" or type(data.uid) ~= "string" then
			player.root:SetActive(false)
			goto continuefor		--使用goto 做continue   goto是慎用代码 谨慎使用
		end
		player.root:SetActive(true)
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

		self:HidePlayerScore(player)

		--设置手牌 吃碰牌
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
				if #arr == 4 and string.find(data.selfBarCodes, arr[m]) and m ~= 1  then	--暗杠后面3张牌显示牌背
					local img = card.root.transform:GetComponent("Image")
					local nCardType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
					local altlas = (nCardType == 1 and card_altlas or card_altlas2)
					img.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(altlas, "Back")--设置牌背
					card.image.gameObject:SetActive(false)    --隐藏牌
				end

				--如果在下面发现了财神标记 把位置处理下
				local tranTagCai = card.image.transform:Find("cai1")
				if tranTagCai then
					local rTranCai = tranTagCai:GetComponent("RectTransform")
					rTranCai.anchoredPosition = Vector2(-25, 28)
				end
			end
			pos.x = pos.x + 15
		end

		--设置花牌
		player.objFlowerTemp:SetActive(false)
		ModuleCache.FunctionManager.DestroyChildren(player.objFlowerParent, player.objFlowerTemp)	--清除原有的
		self:AddFlowerCard(data.CCHbarCodes, player.objFlowerTemp, player.objFlowerParent)
		self:AddFlowerCard(data.hbarcodes, player.objFlowerTemp, player.objFlowerParent)
		self:AddFlowerCard(data.mamoCodes, player.objFlowerTemp, player.objFlowerParent)
		

		--设置分数
		if data.pointsChange >= 0 then
			player.txtWin.text = "+" .. tostring(data.pointsChange)
		else
			player.txtLose.text = tostring(data.pointsChange)
		end
		player.txtWin.gameObject:SetActive(data.pointsChange >= 0)
		player.txtLose.gameObject:SetActive(data.pointsChange < 0)

		--设置玩家简单描述
		player.txtSimpleStage.text = tostring(data.stagesCount)
		player.txtSimpleFlower.text = tostring(data.flowersCount)
		player.txtSimpleBont.text = tostring(data.boutCount)

		--设置玩家详细描述
		player.txtDetailStage.text = tostring(data.stagesCount)
		player.txtDetailFlower.text = tostring(data.flowersCount)
		player.txtDetailBont.text = tostring(data.boutCount)

		--设置台花条 详细描述
		for n=1, #player.txtHuMsgTai do	--先隐藏
			player.txtHuMsgTai[n].gameObject:SetActive(false)
		end
		for n=1, #player.txtHuMsgHua do	--先隐藏
			player.txtHuMsgHua[n].gameObject:SetActive(false)
		end
		for n=1, #data.stages do
			if player.txtHuMsgTai[n] then
				player.txtHuMsgTai[n].text = data.stages[n].name
				player.txtHuMsgTai[n].gameObject:SetActive(true)
			end
		end
		for n=1, #data.flowers do
			if player.txtHuMsgHua[n] then
				player.txtHuMsgHua[n].text = data.flowers[n].name
				player.txtHuMsgHua[n].gameObject:SetActive(true)
			end
		end

		--设置默认展开的
		if #self.data.postionsresult >= 4 then		--4人默认不展开
			self:ShowPlayerDetail(0)
		else	--2人3人展开胡牌的
			if data.iswinner then
				self:ShowPlayerDetail(i)
			end
		end
	end
	::continuefor::
end

function SmallSummaryView:AddFlowerCard(strCards, temp, parent)
	local cards = string.split(strCards, ",")
	for n=1, #cards do	--白板杠
		if cards[n] ~= "" then
			local objCard = ModuleCache.FunctionManager.CloneObject(temp, parent)
			local card = TableCard:new()
			card:Init(objCard, 0)
			card:SetData(cards[n])
			--如果在下面发现了财神标记 把位置处理下
			local tranTagCai = card.image.transform:Find("cai1")
			if tranTagCai then
				local rTranCai = tranTagCai:GetComponent("RectTransform")
				rTranCai.anchoredPosition = Vector2(-41.4, 48)
			end
			card:Show(true)
		end
	end
end

return SmallSummaryView
