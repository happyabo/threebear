




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesTouModule = class('RedEnvelopesTouModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesTouModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_tou_view", "redenvelopes_tou_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_tou"
	
end

function RedEnvelopesTouModule:on_show(module)
	self.redModule = module
	self.view:ShowPanel()
end


function RedEnvelopesTouModule:on_model_event_bind()


end

function RedEnvelopesTouModule:on_module_event_bind()

end



function RedEnvelopesTouModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_tou")
		self.redModule.view:ShowMainPos(false)
	elseif obj.transform.parent.gameObject == self.view.keyBoardParent then
		local key = tonumber(obj.name)
		if key ~= nil then
			self.view:KeyBoard(obj.name)
		elseif obj.name == "btn_del" then
			self.view:Clear()
		end
	elseif obj.name == "btn_10" then
		self.view:FastKey("10")
	elseif obj.name == "btn_50" then
		self.view:FastKey("50")
	elseif obj.name == "btn_send" then
		local val = tonumber(self.view.touStr)
		if val ~= nil then
			local HBBet = {}
			HBBet.bp = val
			HBBet.bt = self.view:GetBetType()
			self.redModule.model:HBBet_Request(HBBet)
			ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_tou")
			self.redModule.view:ShowMainPos(false)
		end
	end
	
end


return RedEnvelopesTouModule 