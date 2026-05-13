
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================
local DissolverRoomView = Class('DissolverRoomView', View)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ModuleCache = ModuleCache
local ComponentUtil = ModuleCache.ComponentUtil
local ComponentTypeName = ModuleCache.ComponentTypeName
local curTableData = nil
local GameObject = UnityEngine.GameObject
local stringutil = require('util.string_util')

function DissolverRoomView:initialize(...)
	-- 初始View
	View.initialize(self, "public/module/dissolveroom/public_windowdissolveroom.prefab", "Public_WindowDissolveRoom", 2)
	

	self.promptText = GetComponentWithPath(self.root, "Center/Panel/prompt", ComponentTypeName.Text)
	self.closeButton = GetComponentWithPath(self.root, "Center/Buttons/close", ComponentTypeName.Transform).gameObject

	self.playerList = {}
	self.playerParent = GetComponentWithPath(self.root, "Center/Panel/V/C", ComponentTypeName.Transform).gameObject
	self.playercopy = GetComponentWithPath(self.root, "Center/Panel/V/C/1", ComponentTypeName.Transform).gameObject
	
end

function DissolverRoomView:refresh_view(ExitResult)
	--HelpFun.LogMain(stringutil.vardump(ExitResult))
	
	self.promptText.text = ExitResult.beginplayername .. "发起了解散房间的申请"
	for i = 1, #self.playerList do
		GameObject.Destroy(self.playerList[i])
	end
	self.playerList = {}
	for i = 1, #ExitResult.items do
		local item = self.playerList[i]
		if item == nil then
			item = ModuleCache.ComponentUtil.InstantiateLocal(self.playercopy, self.playerParent)
			self.playerList[i] = item
			ModuleCache.ComponentUtil.SafeSetActive(item, true) 
		end

		local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
		nameText.text = ExitResult.items[i].name

		local headImage =  GetComponentWithPath(item, "Image", ComponentTypeName.Image)
		HelpFun.DownLoadAndSetImage(ExitResult.items[i].ua, headImage)

		local stateText = GetComponentWithPath(item, "txtState", ComponentTypeName.Text)
		stateText.text = ExitResult.items[i].reply
		
	end

end

function DissolverRoomView:HidePlayerList(  )
	for i = 1, #self.playerList do
		ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i], false)   
	end
end





return DissolverRoomView 