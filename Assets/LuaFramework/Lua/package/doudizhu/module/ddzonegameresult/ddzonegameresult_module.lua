





local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require('core.mvvm.module_base')
local DDZOneGameResultModule = class('DDZOneGameResultModule', ModuleBase)

function DDZOneGameResultModule:initialize(...)
    ModuleBase.initialize(self, "ddzonegameresult_view", nil, ...)
	self.packageName = "doudizhu"
	self.moduleName = "ddzonegameresult"
end


function DDZOneGameResultModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	--if(self.lastClickInviteTime and self.lastClickInviteTime + 1 > Time.realtimeSinceStartup)then
	--	return
	--end
	if(obj.name == "BtnReady" ) then --继续游戏
		ModuleCache.ModuleManager.hide_module(self.packageName, self.moduleName)
		self:dispatch_package_event("Event_Ready_Game", true)
	elseif(obj.name == "BtnShare") then
		--ModuleCache.ShareManager().shareImage(false)
	elseif(obj.name == "BtnResult") then --大结算
		ModuleCache.ModuleManager.destroy_module(self.packageName, self.moduleName)
		ModuleCache.ModuleManager.show_module("doudizhu", "ddztableresult", self.resultData)
	end
end

function DDZOneGameResultModule:on_show(data)
	self.view:ShowPanel(data, self:GetMyPlayer(data))
	self.resultData = data
end

function DDZOneGameResultModule:GetMyPlayer(data)
	local myPlayerIndex = self.modelData.curRoomInfo.selfSeatIndex

	for i = 1, #data.userInfo do
		if myPlayerIndex == data.userInfo[i].seatId then
			return data.userInfo[i]
		end
	end
end


return  DDZOneGameResultModule