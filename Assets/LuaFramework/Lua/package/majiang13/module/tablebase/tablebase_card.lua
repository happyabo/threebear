
local Manager = require("package.public.module.function_manager")
local AssetBundleManager = ModuleCache.AssetBundleManager
local class       = require("lib.middleclass")
local TableBase_Card = class('TableBase_Card')
local card_altlas = "majiang/module/table/majiang_tablemahjong1.atlas"
local card_altlas2 = "majiang/module/table/majiang_tablemahjong2.atlas"
local MJ_Config = require("package.majiang13.module.tablebase.mjconfig")

--[[
    @desc: 初始化
    --@objRoot:	 主节点
	--@cardType: 类型  0是竖的牌,  1是横的牌
]]
function TableBase_Card:Init(objRoot, cardType, playerIndex)
	self.root = objRoot
	self.PlayerIndex = playerIndex
	self.cardType = cardType
	self.imgRoot = objRoot:GetComponent("Image")
	self.image = Manager.GetImage(objRoot, "Image")
	if self.imgRoot then
		self.szRootImgName = self.imgRoot.sprite.name	--记录牌背的名字 更换牌背需要用到
	end
	
	self.id = 0
	self.value = ""
	self.isGray = false
end

function TableBase_Card:SetData(szCard)
	if szCard == "" then
		self:Show(false)
		return
	end
	self.value = szCard
	if MJ_Config.Card_ID[szCard] then
		self.id = MJ_Config.Card_ID[szCard]
	else
		self.id = 0
	end
	
	if self.cardType ~= 0 then
		szCard = "H" .. szCard
	end
	self.image.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(card_altlas, szCard)
	self:SetBack()	
	self:CheckCaiCard()
end

--设置牌背
function TableBase_Card:SetBack()
	local backType = ModuleCache.PlayerPrefsManager.GetInt(MJ_Config.KEY_CARD_BACK, 1)
	if self.imgRoot and self.szRootImgName then
		local altlas = (backType == 1 and card_altlas or card_altlas2)
		self.imgRoot.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(altlas, self.szRootImgName)
	end
end

--检查是否是财神牌
function TableBase_Card:CheckCaiCard()
	self.tranCai = self.image.transform:Find("cai1")
	if self.tranCai == nil then
		self.tranCai = self.image.transform:Find("cai2")
	end
	if self.tranCai ~= nil then
		self.tranCai.gameObject:SetActive(false)	--有的话先隐藏
	end
	if MJ_Config.mammonCardCode == self.value then	--财神牌
		if self.tranCai == nil then	--没有则创建
			if self.PlayerIndex == 2	then --右玩家
				local obj = ModuleCache.FunctionManager.CloneObject(MJ_Config.caiTemp1, self.image.gameObject)
				local rTran = obj.transform:GetComponent("RectTransform")
				rTran.localScale = UnityEngine.Vector3(0.5, 0.5, 0)
				rTran.localEulerAngles = UnityEngine.Vector3(0, 0, -90)
				rTran.anchoredPosition = UnityEngine.Vector2(21.8, 6.3)
				self.tranCai = obj.transform
				obj:SetActive(true)
			elseif self.PlayerIndex == 4	then --右玩家
				local obj = ModuleCache.FunctionManager.CloneObject(MJ_Config.caiTemp1, self.image.gameObject)
				local rTran = obj.transform:GetComponent("RectTransform")
				rTran.localScale = UnityEngine.Vector3(0.5, 0.5, 0)
				rTran.localEulerAngles = UnityEngine.Vector3(0, 0, -90)
				rTran.anchoredPosition = UnityEngine.Vector2(22.4, 2.2)
				self.tranCai = obj.transform
				obj:SetActive(true)
			elseif self.isPlayerHandCard == nil then	--玩家手牌
				local obj = ModuleCache.FunctionManager.CloneObject(MJ_Config.caiTemp1, self.image.gameObject)
				local rTran = obj.transform:GetComponent("RectTransform")
				if self.cardType == 0 then
					rTran.anchoredPosition = UnityEngine.Vector2(-21.3, 22.5)
				else
					rTran.localScale = UnityEngine.Vector3(0.4, 0.4, 0)
					rTran.localEulerAngles = UnityEngine.Vector3(0, 0, -90)
					rTran.anchoredPosition = UnityEngine.Vector2(-21.3, 22.5)
				end
				self.tranCai = obj.transform
				obj:SetActive(true)
			else
				local obj = ModuleCache.FunctionManager.CloneObject(MJ_Config.caiTemp2, self.image.gameObject)
				local rTran = obj.transform:GetComponent("RectTransform")
				rTran.anchoredPosition = UnityEngine.Vector2(-6.5, 53.3)
				self.tranCai = obj.transform
				obj:SetActive(true)
			end
			
		else
			self.tranCai.gameObject:SetActive(true)			--有的话直接显示
		end
	end
end

function TableBase_Card:SetGray(bGray, bRoot)

	local imgRoot = self.root.transform:GetComponent("Image")
    if bGray ~= nil and bGray == true then	--变灰
		self.image.color = Color(0.6,0.6,0.6, 1)
		imgRoot.color = Color(0.6,0.6,0.6, 1)
		self.isGray = true
		if self.tranCai then
			local img = self.tranCai:GetComponent("Image")
			img.color = Color(0.6,0.6,0.6, 1)
		end
	else
		self.image.color = Color(1,1,1, 1)
		imgRoot.color = Color(1,1,1, 1)
		if self.tranCai then
			local img = self.tranCai:GetComponent("Image")
			img.color = Color(1,1,1, 1)
		end
		self.isGray = false
	end
end

function TableBase_Card:SetYellow(bYellow, bRoot)
	if self.isGray then
		return
	end
	local imgRoot = self.image.transform.parent:GetComponent("Image")
    if bYellow ~= nil and bYellow == true then	--变黄
		self.image.color = Color(231 / 255, 174/255, 134/255, 1)
		imgRoot.color = Color(231 / 255, 174/255, 134/255, 1)
	else
		self.image.color = Color(1,1,1, 1)
		imgRoot.color = Color(1,1,1, 1)
	end
end

function TableBase_Card:Show(bShow)
    if self.root ~= nil then
        self.root:SetActive(bShow)
	end
	self.bShow = bShow
end



return TableBase_Card