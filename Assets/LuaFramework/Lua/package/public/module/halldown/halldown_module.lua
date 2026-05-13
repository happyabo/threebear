local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class HallDownModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local HallDownModule = require('lib.middleclass')('BullFight.HallDownModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function HallDownModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'halldown_view', 'halldown_model', ...)


end

function HallDownModule:on_show()

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function HallDownModule:on_module_inited()


end

-- 绑定module层的交互事件
function HallDownModule:on_module_event_bind()

    self:subscibe_package_event("Event_HallState", function(eventHead, eventData)--刷新到主界面状态
        self:HallBt_Event()
    end)

    self:subscibe_package_event("Event_HallEnterRecharge", function(eventHead, eventData)--跳转到充值界面
        self:RechargeBt_Event()
    end)

end

-- 绑定loginModel层事件，模块内交互
function HallDownModule:on_model_event_bind()

end


function HallDownModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.btn_hall then --
       self:HallBt_Event()
    elseif obj == self.view.btn_recharge then --
        self:RechargeBt_Event()
    elseif obj == self.view.btn_putmoney then
        self:PutMoneyBt_Event()
    elseif obj == self.view.btn_agent then
        self:AgentBt_Event()
    elseif obj == self.view.btn_kefu then
        self:KeFuBt_Event()
    elseif obj == self.view.btn_account then
        self:AccountBt_Event()
    
    end
end

function HallDownModule:HallBt_Event( )
    if self.view.currentObj ~= self.view.btn_hall then
        self:CloseOtherUI()
    end
    self.view:ShowChoose(self.view.btn_hall)
end

function HallDownModule:RechargeBt_Event( )
    if self.view.currentObj ~= self.view.btn_recharge then
        self:CloseOtherUI()
        ModuleCache.ModuleManager.show_module('public', 'recharge')
    end
    self.view:ShowChoose(self.view.btn_recharge)
end

function HallDownModule:PutMoneyBt_Event( )
    if self.view.currentObj ~= self.view.btn_putmoney then
        self:CloseOtherUI()
        ModuleCache.ModuleManager.show_module('public', 'putmoney')
    end
    self.view:ShowChoose(self.view.btn_putmoney)
end

function HallDownModule:AgentBt_Event( )
    if self.view.currentObj ~= self.view.btn_agent then
        self:CloseOtherUI()
        ModuleCache.ModuleManager.show_module('public', 'qrcode')
    end
    self.view:ShowChoose(self.view.btn_agent)
end

function HallDownModule:KeFuBt_Event( )
    if self.view.currentObj ~= self.view.btn_kefu then
        self:CloseOtherUI()
        ModuleCache.ModuleManager.show_module('public', 'messagecenter')
    end
    self.view:ShowChoose(self.view.btn_kefu)
end

function HallDownModule:AccountBt_Event( )
    if self.view.currentObj ~= self.view.btn_account then
        self:CloseOtherUI()
        ModuleCache.ModuleManager.show_module('public', 'account')
    end
    self.view:ShowChoose(self.view.btn_account)
end

function HallDownModule:CloseOtherUI()
    ModuleCache.ModuleManager.hide_module('public', 'gameroom')
    ModuleCache.ModuleManager.hide_module('public', 'qrcode')
    ModuleCache.ModuleManager.hide_module('public', 'recharge')
    ModuleCache.ModuleManager.hide_module('public', 'putmoney')
    ModuleCache.ModuleManager.hide_module('public', 'account')
    ModuleCache.ModuleManager.hide_module('public', 'accountup')
    ModuleCache.ModuleManager.hide_module('public', 'messagecenter')
end

return HallDownModule
