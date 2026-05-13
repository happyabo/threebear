local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class FeedBackModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local FeedBackModule = require('lib.middleclass')('BullFight.FeedBackModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function FeedBackModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'feedback_view', 'feedback_model', ...)


end

function FeedBackModule:on_show()
   self.view.feedBackInputField.text = ""
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function FeedBackModule:on_module_inited()


end

-- 绑定module层的交互事件
function FeedBackModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function FeedBackModule:on_model_event_bind()

end


function FeedBackModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj.name == "bg"  then --
        ModuleCache.ModuleManager.hide_module('public', 'feedback')
    elseif obj.name == "copy" then

    elseif obj.name == "queding" then
        self:SureBt_Event()
    end

end


function FeedBackModule:SureBt_Event( )
    if self.view.feedBackInputField.text ~= "" then
        local urlParams = string.format("content=%s", self.view.feedBackInputField.text)
        Util.PostRestResult("coupleback", urlParams, 3000, nil)
        ModuleCache.ModuleManager.hide_module('public', 'feedback')
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "您的问题已提交。客服会在5分钟内处理并在游戏消息里回复您，请您注意查收。", nil, nil, nil, "确 定")
    end
end

return FeedBackModule
