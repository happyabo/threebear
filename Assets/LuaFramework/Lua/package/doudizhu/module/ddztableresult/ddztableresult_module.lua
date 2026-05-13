





local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local DDZTableResultModule = class("DDZTableResultModule", ModuleBase)
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager
local Util = Util

function DDZTableResultModule:initialize(...)
	ModuleBase.initialize(self, "ddztableresult_view", nil, ...)
end


function DDZTableResultModule:on_show(data)
	self.view:ShowPanel(data, self:GetMyPlayer(data))
end

function DDZTableResultModule:GetMyPlayer(data)
	local myPlayerIndex = self.modelData.curRoomInfo.selfSeatIndex

	for i = 1, #data.userInfo do
		if myPlayerIndex == data.userInfo[i].seatId then
			return data.userInfo[i]
		end
	end

end

function DDZTableResultModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	if obj == self.view.buttonBack.gameObject then
		ModuleCache.ModuleManager.destroy_package('doudizhu')
		--ModuleCache.ModuleManager.show_module("public", "hall")
		return
	elseif obj == self.view.buttonShare.gameObject then
		self:share(ModuleCache.ShareManager().ShareTypeOfChannel.Wechat)
	end
end

function DDZTableResultModule:share(ShareTypeOfChannel)

end

return DDZTableResultModule