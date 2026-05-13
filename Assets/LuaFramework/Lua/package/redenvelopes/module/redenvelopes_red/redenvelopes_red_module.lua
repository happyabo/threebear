




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesRedModule = class('RedEnvelopesRedModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesRedModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_red_view", "redenvelopes_red_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_red"
	
end

function RedEnvelopesRedModule:on_show(tabel)
	self.tabel = tabel
	self.view:ShowPanel(tabel.HBCheck)
end


function RedEnvelopesRedModule:on_model_event_bind()


end

function RedEnvelopesRedModule:on_module_event_bind()

end



function RedEnvelopesRedModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.openButton then
		
		self.tabel.detailType = 1

		local HBOpen = {}
		HBOpen.ri = self.tabel.HBCheck.ri
		self.tabel.model:HBOpen_Request(HBOpen)

	elseif obj == self.view.lookButton then 
		self.tabel.detailType = 1
		local HBRequestDetail = {}
		HBRequestDetail.ri = self.tabel.HBCheck.ri
		self.tabel.model:HBRequestDetail_Request(HBRequestDetail)

	elseif obj == self.view.closeButon then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_red")
	end
	
end


return RedEnvelopesRedModule 