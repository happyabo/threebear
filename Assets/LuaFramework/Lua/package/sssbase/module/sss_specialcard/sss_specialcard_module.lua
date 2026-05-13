




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local SSSSpecialCardModule = class('SSSSpecialCardModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')

function SSSSpecialCardModule:initialize(...)

	ModuleBase.initialize(self, "sss_specialcard_view", "sss_specialcard_model", ...)

end

function SSSSpecialCardModule:on_show(data)
	
	self.view:refresh_view(data.bigAnimation, data.player)

	if self.TimeEventId then
		CSmartTimer:Kill(self.TimeEventId)
	end
	self.opentime=Time.realtimeSinceStartup
end



function SSSSpecialCardModule:on_model_event_bind()
		
end

function SSSSpecialCardModule:on_module_event_bind()

end



function SSSSpecialCardModule:on_update()
	if self.opentime and self.opentime>0 and Time.realtimeSinceStartup-self.opentime>2 then
		ModuleCache.ModuleManager.hide_module("sssbase", "sss_specialcard")
	end
end

------------------------------------------



------------------------------------------------------

function SSSSpecialCardModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	
end



return SSSSpecialCardModule 