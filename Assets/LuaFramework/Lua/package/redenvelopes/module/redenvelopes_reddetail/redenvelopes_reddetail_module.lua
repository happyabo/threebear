




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesRedDetailModule = class('RedEnvelopesRedDetailModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesRedDetailModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_reddetail_view", "redenvelopes_reddetail_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_reddetail"
	
end

function RedEnvelopesRedDetailModule:on_show(HBDetails)
	self.view:ShowPanel(HBDetails)
end


function RedEnvelopesRedDetailModule:on_model_event_bind()


end

function RedEnvelopesRedDetailModule:on_module_event_bind()

end



function RedEnvelopesRedDetailModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_reddetail")
	end
	
end


return RedEnvelopesRedDetailModule 