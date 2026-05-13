




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesPlayerNumberModule = class('RedEnvelopesPlayerNumberModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesPlayerNumberModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_playernumber_view", "redenvelopes_playernumber_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_playernumber"
	
end

function RedEnvelopesPlayerNumberModule:on_show(HBPlayerInfos)
	self.view:ShowPanel(HBPlayerInfos)
end


function RedEnvelopesPlayerNumberModule:on_model_event_bind()


end

function RedEnvelopesPlayerNumberModule:on_module_event_bind()

end



function RedEnvelopesPlayerNumberModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_playernumber")
	end
	
end


return RedEnvelopesPlayerNumberModule 