




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesMoreDetailModule = class('RedEnvelopesMoreDetailModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesMoreDetailModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_moredetail_view", "redenvelopes_moredetail_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_moredetail"
	
end

function RedEnvelopesMoreDetailModule:on_show(HBDetails)
	self.view:ShowPanel(HBDetails)
end


function RedEnvelopesMoreDetailModule:on_model_event_bind()


end

function RedEnvelopesMoreDetailModule:on_module_event_bind()

end



function RedEnvelopesMoreDetailModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon or obj.name == "di" then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_moredetail")
	end
	
end


return RedEnvelopesMoreDetailModule 