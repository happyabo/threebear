




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local SSSHomeRunModule = class('SSSHomeRunModule', ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')

function SSSHomeRunModule:initialize(...)

	ModuleBase.initialize(self, "sss_homerun_view", "sss_homerun_model", ...)

end

function SSSHomeRunModule:on_show(data)
	


	local sex = data.player.sex
    local path = sex == 2 and "sssbase/sound/table/woman/" or "sssbase/sound/table/man/"
    local soundName = "special_"..tostring(data.bigAnimation.code)
    path = path..soundName..".bytes"
    ModuleCache.SoundManager.play_sound('sssbase', path, soundName)
    ModuleCache.SoundManager.play_sound('sssbase', "sssbase/sound/table/homerun.bytes", "homerun")


	if self.TimeEventId then
		CSmartTimer:Kill(self.TimeEventId)
	end

	self.TimeEventId = CSmartTimer:Subscribe(2, false, 0):OnComplete(function(t)
		ModuleCache.ModuleManager.hide_module("sssbase", "sss_homerun")
	end).id
end



function SSSHomeRunModule:on_model_event_bind()
		
end

function SSSHomeRunModule:on_module_event_bind()

end


------------------------------------------



------------------------------------------------------

function SSSHomeRunModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	
end



return SSSHomeRunModule 