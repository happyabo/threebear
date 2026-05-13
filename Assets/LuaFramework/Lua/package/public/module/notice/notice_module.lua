local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class NoticeModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local NoticeModule = require('lib.middleclass')('BullFight.NoticeModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function NoticeModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'notice_view', 'notice_model', ...)


end

function NoticeModule:on_show(notice)
    self.view:ShowNotice(notice)
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function NoticeModule:on_module_inited()


end

-- 绑定module层的交互事件
function NoticeModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function NoticeModule:on_model_event_bind()

end


function NoticeModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj.name == "bg" or obj.name == "queding" then --
        ModuleCache.ModuleManager.hide_module('public', 'notice')
    elseif obj.name == "copy" then

    end
end

return NoticeModule
