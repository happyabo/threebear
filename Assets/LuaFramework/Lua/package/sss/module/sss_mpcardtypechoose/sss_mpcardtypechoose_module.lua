




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local SSSMPCardTypeChooseModule = class('SSSMPCardTypeChooseModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')
local json = require("cjson")
local SSS_MP_Static_Data = require('package.sss.module.sss_mp_static_data')


local cardIconAtlasPath = "sssbase/module/table/sssbase_tablecard.atlas"

function SSSMPCardTypeChooseModule:initialize(...)

	ModuleBase.initialize(self, "sss_mpcardtypechoose_view", "sss_mpcardtypechoose_model", ...)

	self.state = 1
end

function SSSMPCardTypeChooseModule:on_show(wnddata)

	self:InitSelectList()
	if self.state == 1 then
		self.view:InitUI()
		self.state = 2
		self.selectList = {}
	end

	self.wnddata=wnddata

	local singleChoices=wnddata.singleChoices

	self.singleChoices = singleChoices
	
	ModuleCache.ComponentUtil.SafeSetActive(self.view.SpecialCardBtn, wnddata.haveSpecial)

	if wnddata.mapai~=nil and wnddata.mapai~="" then
		ModuleCache.ComponentUtil.SafeSetActive(self.view.mapaiobj, true)
		self.view.mapaiimg.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, wnddata.mapai)
	else
		ModuleCache.ComponentUtil.SafeSetActive(self.view.mapaiobj, false)
	end

	if wnddata.baibian~=nil and wnddata.baibian~="" and wnddata.baibian~=json.null then
		ModuleCache.ComponentUtil.SafeSetActive(self.view.wangpaiobj, true)
		self.view.wangpaiimg.sprite =  ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(cardIconAtlasPath, wnddata.baibian)
	else
		ModuleCache.ComponentUtil.SafeSetActive(self.view.wangpaiobj, false)
	end


	self.view:ShowHandCard(singleChoices)
	self.MoveDistance = 30
	self.mChooseType = - 1
	self.nIndex = 1
	
	if string.tostring(singleChoices.lcs) ~= "" then
		self.handCards = string.split(singleChoices.lcs, ',')
	end 
	
	self.isOnPress = false
	self.isOnDrag = false

end




function SSSMPCardTypeChooseModule:on_model_event_bind()
	
	self:subscibe_model_event("Event_ThirteenSingleChoice_Cast", function(eventHead, eventData)     --发牌		
		self:ThirteenSingleChoice_Cast(eventData)
	end)

	
end

function SSSMPCardTypeChooseModule:on_module_event_bind()
	self:subscibe_package_event("Event_CardTypeChosse_UpdateCountDownTime", function(eventHead, eventData)--刷新时间
		self.view:ShowCountDOwnTime(eventData.cd)
	 end)

	 self:subscibe_package_event("Event_CardTypeChosse_Close", function(eventHead, eventData)--刷新时间
		self.state = 1
		ModuleCache.ModuleManager.hide_module("sss", "sss_mpcardtypechoose")
	 end)
end


------------------------------------------

------------------------------------------------------------

function SSSMPCardTypeChooseModule:ThirteenSingleChoice_Cast( data)
	if string.tostring(data.msg)  ~= "" then
		ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(data.msg)
	end

	self.view:HideDaoCardList()

	self.view:ShowDaoCard(0, data.r1c)
	self.view:ShowDaoCardType(1, data.r1t)
	self.view:ShowDaoCard(3, data.r2c)
	self.view:ShowDaoCardType(2, data.r2t)
	self.view:ShowDaoCard(8, data.r3c)
	self.view:ShowDaoCardType(3, data.r3t)

end


------------------------------------------------------

function SSSMPCardTypeChooseModule:on_press_up(obj, arg)
	print("on_press_up", obj.name)

	if self.isOnPress == false and self.isOnDrag == false then
		local count = arg.hovered.Count
		for i=0,count - 1 do
			local go = arg.hovered[i]
			if go  and go.transform.parent and go.transform.parent == self.view.handParent.transform then
				self:SelectCard(tonumber(go.name))
				return
			end
		end
	end

	self.lastSelect = nil
	self.isOnPress = false
	self.isOnDrag = false
end

function SSSMPCardTypeChooseModule:on_drag(obj, arg)	
	--print("on_drag ")
	self.isOnDrag = true
	local count = arg.hovered.Count
	for i=0,count - 1 do
		local go = arg.hovered[i]
		if go  and go.transform.parent and go.transform.parent == self.view.handParent.transform then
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

function SSSMPCardTypeChooseModule:on_press(obj, arg)
	print("on_press ")
	self.isOnPress = true
	local count = arg.hovered.Count
	for i=0,count - 1 do
		local go = arg.hovered[i]
		if go  and go.transform.parent and go.transform.parent == self.view.handParent.transform then
			self.lastSelect = go
			self:SelectCard(tonumber(go.name))
			return
		end
	end
end

function SSSMPCardTypeChooseModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj.transform.parent == self.view.handParent.transform then
		local number = tonumber(obj.name)
		--self:SelectCard(number)
	elseif obj.transform.parent == self.view.cardTypeBtnParent.transform then
		local number = tonumber(obj.name)
		self:SelectCardType(number)
	elseif obj.transform.parent == self.view.daoSelectParent.transform then
		local number = tonumber(obj.name)
		self:SelectDaoBt_Event(number)
	elseif obj == self.view.confirmBtn then
		self:ConfirmBt_Event()
	elseif obj == self.view.cancelBtn then
		self:CancelBt_Event()
	elseif obj.transform.parent.gameObject == self.view.daoCloseParent then
		self:CancelDaoBt_Event(tonumber(obj.name))
	elseif obj == self.view.cancelcardbtn then
		self:InitSelectList()
	elseif obj == self.view.SpecialCardBtn then

		local ChooseSpecial = {}
		ChooseSpecial.isSpecialCard=1
		ChooseSpecial.sm = 0
		ChooseSpecial.nic = false
		local clientSocket = LuaBridge.ClientSocket.GetInstance()
		if clientSocket ~= nil then
			UnityLogBlue("发送---------------特殊牌型选择")
			clientSocket:SendMessageForLua(SSS_MP_Static_Data.Message_ID.CMS_CAST_ChooseSpecialCard, json.encode(ChooseSpecial))
		end

	end
	
end


function SSSMPCardTypeChooseModule:ConfirmBt_Event( )
	local ThirteenSingleChoice = {}

	ThirteenSingleChoice.r1c = self:GetDaoCard(1, 3)
	ThirteenSingleChoice.r2c = self:GetDaoCard(4, 8)
	ThirteenSingleChoice.r3c = self:GetDaoCard(9, 13)

	ThirteenSingleChoice.cri = 4

	self.model:ThirteenSingleChoice_Request(ThirteenSingleChoice)
end

function SSSMPCardTypeChooseModule:CancelBt_Event( )
	local ThirteenSingleChoice = {}

	ThirteenSingleChoice.r1c = ""
	ThirteenSingleChoice.r2c = ""
	ThirteenSingleChoice.r3c = ""

	ThirteenSingleChoice.cri = 0

	self.model:ThirteenSingleChoice_Request(ThirteenSingleChoice)
end

function SSSMPCardTypeChooseModule:CancelDaoBt_Event(dao)
	if dao == nil then
		return
	end

	local ThirteenSingleChoice = {}

	
	if dao == 1 then
		ThirteenSingleChoice.r1c = ""
		ThirteenSingleChoice.r2c = self:GetDaoCard(4, 8)
		ThirteenSingleChoice.r3c = self:GetDaoCard(9, 13)
	elseif dao == 2 then
		ThirteenSingleChoice.r1c = self:GetDaoCard(1, 3)
		ThirteenSingleChoice.r2c = ""
		ThirteenSingleChoice.r3c = self:GetDaoCard(9, 13)

	elseif dao == 3 then
		ThirteenSingleChoice.r1c = self:GetDaoCard(1, 3)
		ThirteenSingleChoice.r2c = self:GetDaoCard(4, 8)
		ThirteenSingleChoice.r3c = ""
	end

	ThirteenSingleChoice.cri = 0

	self.model:ThirteenSingleChoice_Request(ThirteenSingleChoice)
end

function SSSMPCardTypeChooseModule:SelectCard(index)
	if index == nil then
		return
	end

	--判断之前是否已经选择过
	if self.selectList[index] == nil then
		self.selectList[index] = self.view.handCardList[index]
		self:MoveCard(self.selectList[index], true)
	else
		self:MoveCard(self.selectList[index], false)
		self.selectList[index] = nil
	end
end

function SSSMPCardTypeChooseModule:MoveCard(obj, isUp)
	local temp = self.view.handImageCardList[tonumber(obj.name)]
	if isUp then
		temp.transform.localPosition =  Vector3.New(0, self.MoveDistance, 0)
	else
		temp.transform.localPosition =  Vector3.New(0, 0, 0)
	end
end

function SSSMPCardTypeChooseModule:InitSelectList()
	if self.selectList ~= nil then
		for k,v in pairs(self.selectList) do
			if v ~= nil then
				self:MoveCard(v, false)
			end
		end
	end
	self.selectList = {}
end

function SSSMPCardTypeChooseModule:GetSelectCardList( )
	local str = ""
	for k,v in pairs(self.selectList) do
		if v ~= nil then
			str = str .. self.handCards[k] .. ","
		end
	end

	if str ~= "" then
		str = string.sub( str, 1, #str - 1 )
	end

	return str
end

function SSSMPCardTypeChooseModule:SelectCardType(tempType)
	if tempType ~= self.mChooseType then
		self.mChooseType = tempType
		self.nIndex = 1
	end

	local index = 1
	for i = 1, #self.singleChoices.items do 
		if self.singleChoices.items[i].roadType == self.mChooseType then
			if index == self.nIndex then
				self:ShowSelectCard(self.singleChoices.items[i].roadCards)
				self.nIndex = self.nIndex + 1
				return
			end
			index = index + 1
		end
    end 

	--上面没找到说明已经到尾部 直接显示第一个
	self.nIndex = 1
	self:SelectCardType(tempType)

end

function SSSMPCardTypeChooseModule:ShowSelectCard( roadCards)
	if roadCards and roadCards ~= "" then
	end
	self:InitSelectList()
	local card = string.split(roadCards, ",")

	for i = 1, #card do
		for j = 1, #self.handCards do
			if self.handCards[j] == card[i] and self.selectList[j]==nil then
				self:SelectCard(j)
				break
			end
		end
	end
	
end

function SSSMPCardTypeChooseModule:SelectDaoBt_Event( dao)
	local str = self:GetSelectCardList()

	if str == "" then
		return
	end

	local cards = string.split(str, ',')
	local cardCount = #cards
	--
	if dao == 1 then
		if cardCount ~= 3 then
			ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("头道需要选起三张牌才可放入")
			return
		end
	elseif dao == 2 then
		if cardCount ~= 5 then
			ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("中道需要选起五张牌才可放入")
			return
		end

	elseif dao == 3 then
		if cardCount ~= 5 then
			ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("尾道需要选起五张牌才可放入")
			return
		end
	end

	local ThirteenSingleChoice = {}

	if dao == 1 then
		ThirteenSingleChoice.r1c = str
		ThirteenSingleChoice.r2c = self:GetDaoCard(4, 8)
		ThirteenSingleChoice.r3c = self:GetDaoCard(9, 13)
	elseif dao == 2 then
		ThirteenSingleChoice.r1c = self:GetDaoCard(1, 3)
		ThirteenSingleChoice.r2c = str
		ThirteenSingleChoice.r3c = self:GetDaoCard(9, 13)

	elseif dao == 3 then
		ThirteenSingleChoice.r1c = self:GetDaoCard(1, 3)
		ThirteenSingleChoice.r2c = self:GetDaoCard(4, 8)
		ThirteenSingleChoice.r3c = str
	end

	ThirteenSingleChoice.cri = dao

	self.model:ThirteenSingleChoice_Request(ThirteenSingleChoice)
end


function SSSMPCardTypeChooseModule:GetDaoCard(startPos, endPos)
	local str = ""
	for i = startPos, endPos do
		if self.view.daoCardList[i].gameObject.activeSelf then
			str = str .. self.view.daoCardList[i].sprite.name .. ","
		end
	end

	if str ~= "" then
		str = string.sub( str, 1, #str - 1 )
	end
	return str
end

return SSSMPCardTypeChooseModule 