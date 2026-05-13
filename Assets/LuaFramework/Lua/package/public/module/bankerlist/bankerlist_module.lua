local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class BankerListModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local BankerListModule = require('lib.middleclass')('BankerListModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function BankerListModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'bankerlist_view', 'bankerlist_model', ...)


end

function BankerListModule:on_show(data)
    self.view:ShowPanel(data)
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function BankerListModule:on_module_inited()


end

-- 绑定module层的交互事件
function BankerListModule:on_module_event_bind()

    

end

-- 绑定loginModel层事件，模块内交互
function BankerListModule:on_model_event_bind()

end


function BankerListModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton then --
        ModuleCache.ModuleManager.hide_module("public", "bankerlist")
    end
end


return BankerListModule
