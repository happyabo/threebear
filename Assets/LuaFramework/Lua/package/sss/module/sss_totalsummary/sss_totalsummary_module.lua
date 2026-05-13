




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local SSSTotalSummaryModule = class('SSSTotalSummaryModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')

function SSSTotalSummaryModule:initialize(...)

	ModuleBase.initialize(self, "sss_totalsummary_view", "sss_totalsummary_model", ...)

end

function SSSTotalSummaryModule:on_show(data)
	
	self.view:refresh_view(data.TotalSummary, data.roomInfo, self.modelData.userInfo)
end



function SSSTotalSummaryModule:on_model_event_bind()
		
end

function SSSTotalSummaryModule:on_module_event_bind()

end


------------------------------------------



------------------------------------------------------

function SSSTotalSummaryModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.exitButton then
		self:dispatch_package_event("Event_SSS_ExitGame", "")
	elseif obj == self.view.againButton.gameObject then
		self:dispatch_package_event("Event_SSS_Again", "")
	end
	
end



return SSSTotalSummaryModule 