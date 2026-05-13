local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class ChangeUserTipModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local ChangeUserTipModule = require('lib.middleclass')('BullFight.ChangeUserTipModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function ChangeUserTipModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'changeusertip_view', 'changeusertip_model', ...)


end

function ChangeUserTipModule:on_show()
    
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function ChangeUserTipModule:on_module_inited()


end

-- 绑定module层的交互事件
function ChangeUserTipModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function ChangeUserTipModule:on_model_event_bind()

end


function ChangeUserTipModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj.name == "btn_close" then --
        ModuleCache.ModuleManager.hide_module('public', 'changeusertip')
    elseif obj.name == "btn_change" then
        self:dispatch_package_event("Event_HallState", "")
        ModuleCache.ModuleManager.show_module_only('public', 'login')
    elseif obj.name == "btn_account_up" then
        self:dispatch_package_event("Event_HallState", "")
        ModuleCache.ModuleManager.hide_module('public', 'changeusertip')
        ModuleCache.ModuleManager.show_module('public', 'accountup', 3)
    end
end

return ChangeUserTipModule
