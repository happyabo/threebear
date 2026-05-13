




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesSendSLRedModule = class('RedEnvelopesSendSLRedModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesSendSLRedModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_sendslred_view", "redenvelopes_sendslred_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_sendslred"
	
end

function RedEnvelopesSendSLRedModule:on_show(module)
	self.redModel = module
	self.view:ShowPanel(module.SLSchema)
end


function RedEnvelopesSendSLRedModule:on_model_event_bind()


end

function RedEnvelopesSendSLRedModule:on_module_event_bind()

end



function RedEnvelopesSendSLRedModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_sendslred")
	elseif obj.name == "btn_send_re" then
		local val = self.view:GetRedLeiNumber()
		if val ~= nil then
			local SLSendHongBao = {}
			SLSendHongBao.ln = val
			self.redModel.model:SLSendHongBao_Request(SLSendHongBao)
			ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_sendslred")
		end
	end
	
end


return RedEnvelopesSendSLRedModule 