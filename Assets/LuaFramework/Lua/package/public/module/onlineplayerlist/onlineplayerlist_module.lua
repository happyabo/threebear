local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class OnLinePlayerListModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local OnLinePlayerListModule = require('lib.middleclass')('OnLinePlayerListModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function OnLinePlayerListModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'onlineplayerlist_view', 'onlineplayerlist_model', ...)


end

function OnLinePlayerListModule:on_show(data)
    self.view:ShowPanel(data)
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function OnLinePlayerListModule:on_module_inited()


end

-- 绑定module层的交互事件
function OnLinePlayerListModule:on_module_event_bind()

    

end

-- 绑定loginModel层事件，模块内交互
function OnLinePlayerListModule:on_model_event_bind()

end


function OnLinePlayerListModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton then --
        ModuleCache.ModuleManager.hide_module("public", "onlineplayerlist")
    end
end


return OnLinePlayerListModule
