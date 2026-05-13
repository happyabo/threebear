local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local bankbind_module = class('bankbind_module', ModuleBase)

function bankbind_module:initialize(...)
    ModuleBase.initialize(self, "bankbind_view", "bankbind_model", ...)
end

function bankbind_module:on_show(intentdata)
	local wndtype = intentdata.RechargeType
    self.view:RefreshWnd(wndtype)

end

function bankbind_module:on_model_event_bind()

end

function bankbind_module:on_module_event_bind()

end

function bankbind_module:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closebtn then
        ModuleCache.ModuleManager.hide_module("public", "bankbind")
    elseif obj == self.view.qudingbtn then
        self.view:BindBankCard()
    elseif obj == self.view.btn_alter then
    	self.view:ClickAlter()
    end

end

return bankbind_module
