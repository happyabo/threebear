local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class ProxyTipModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local ProxyTipModule = require('lib.middleclass')('BullFight.ProxyTipModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function ProxyTipModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'proxytip_view', 'proxytip_model', ...)


end

function ProxyTipModule:on_show()

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function ProxyTipModule:on_module_inited()


end

-- 绑定module层的交互事件
function ProxyTipModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function ProxyTipModule:on_model_event_bind()

end


function ProxyTipModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj.name == "close"  then --
        ModuleCache.ModuleManager.hide_module('public', 'proxytip')
        
    elseif obj.name == "proxy_bg" then
        self:DaiLiBt_Event()
    end
end


function ProxyTipModule:DaiLiBt_Event(  )
    Util.GetRestResult("yb.proxyurl", nil, "", "", function(ret)
        local GetDynamicPassword = ModuleCache.Json.decode(ret)

        if GetDynamicPassword.error_info == nil then
            UnityEngine.Application.OpenURL(GetDynamicPassword.url)
        end
       
    end)
end



return ProxyTipModule
