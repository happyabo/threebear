




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesReceiveCLRedModule = class('RedEnvelopesReceiveCLRedModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesReceiveCLRedModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_receiveclred_view", "redenvelopes_receiveclred_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_receiveclred"
	
end

function RedEnvelopesReceiveCLRedModule:on_show(CLHongBaoResult)
	self.view:ShowPanel(CLHongBaoResult)
end


function RedEnvelopesReceiveCLRedModule:on_model_event_bind()


end

function RedEnvelopesReceiveCLRedModule:on_module_event_bind()

end



function RedEnvelopesReceiveCLRedModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_receiveclred")
	end
	
end


return RedEnvelopesReceiveCLRedModule 