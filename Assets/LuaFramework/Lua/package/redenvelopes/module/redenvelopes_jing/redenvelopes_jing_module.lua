




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local RedEnvelopesJingModule = class('RedEnvelopesJingModule', ModuleBase)
local RedEnvelopes_Static_Data = require('package.redenvelopes.model.redenvelopes_static_data')
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local WechatManager = ModuleCache.WechatManager


function RedEnvelopesJingModule:initialize(...)

	ModuleBase.initialize(self, "redenvelopes_jing_view", "redenvelopes_jing_model", ...)
	
	self.packageName = "redenvelopes"
	self.moduleName = "redenvelopes_jing"
	
end

function RedEnvelopesJingModule:on_show(module)
	self.redModule = module
	self.view:ShowPanel(module)
end


function RedEnvelopesJingModule:on_model_event_bind()


end

function RedEnvelopesJingModule:on_module_event_bind()

end



function RedEnvelopesJingModule:on_click(obj, arg)	
	ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
	

	--HelpFun.LogMain(obj.name)

	if obj == self.view.closeButon then
		ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_jing")
		self.redModule.view:ShowMainPos(false)
	elseif obj.transform.parent.gameObject == self.view.keyBoardParent then
		local key = tonumber(obj.name)
		if key ~= nil then
			self.view:KeyBoard(obj.name)
		elseif obj.name == "btn_del" then
			self.view:Clear()
		elseif obj.name == "btn_jiabei" then
			self.view:Double()
		end
		
	elseif obj.name == "btn_min" then
		self.view:FastKey(1)
	elseif obj.name == "btn_max" then
		self.view:FastKey(2)
	elseif obj.name == "btn_send" then
		local val = tonumber(self.view.jingStr)
		if val ~= nil then
			if val <= self.redModule.HBShowButtons.ag then
				ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("竞庄失败，有更高的竞庄存在")
				self.view:ShowDefautGold()
				return
			end

			local Auction = {}
			Auction.ap = val
			self.redModule.model:Auction_Request(Auction)
			self.lastJingZ = val
			ModuleCache.ModuleManager.hide_module("redenvelopes", "redenvelopes_jing")
			self.redModule.view:ShowMainPos(false)
		end
	end
	
end


return RedEnvelopesJingModule 