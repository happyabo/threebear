




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesSendCLRedModule = class('RedEnvelopesSendCLRedModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesSendCLRedModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_sendclred_view", "redenvelopes_sendclred_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_sendclred"
	
end

function RedEnvelopesSendCLRedModule:on_show(module)
	self.redModel = module
	self.view:ShowPanel(module.CLSchemas)
end


function RedEnvelopesSendCLRedModule:on_model_event_bind()


end

function RedEnvelopesSendCLRedModule:on_module_event_bind()

end



function RedEnvelopesSendCLRedModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_sendclred")
	elseif obj.name == "btn_send_re" then
		local val = tonumber(self.view.HBJBInputField.text)
		if val ~= nil then
			local CLSendHongBao = {}
			CLSendHongBao.p = val
			CLSendHongBao.pc = self.view:GetRedCount()
			CLSendHongBao.si = self.view:GetRedSchemaID()
			CLSendHongBao.ln = self.view:GetRedLeiNumbers()
			self.redModel.model:CLSendHongBao_Request(CLSendHongBao)
			ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_sendclred")
		end
	end
	
end


return RedEnvelopesSendCLRedModule 