local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class SuggestModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local SuggestModule = class("SuggestModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function SuggestModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'suggest_view', 'suggest_model', ...)


end

function SuggestModule:on_show()
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function SuggestModule:on_module_inited()


end

-- 绑定module层的交互事件
function SuggestModule:on_module_event_bind()

   

end

-- 绑定loginModel层事件，模块内交互
function SuggestModule:on_model_event_bind()

end


function SuggestModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')

    if obj == self.view.closeButton then 
        self.view.feedbackInput.text = ""
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "suggest")
        end,self.view.bgobj)
    elseif obj == self.view.sureButton then 
        self:FeednackRequest()
    end
end

function SuggestModule:FeednackRequest()
    local str = self.view.feedbackInput.text
    
    if str ~= "" and str ~= nil then
        local authParams = string.format("content=%s", str)
        Util.PostRestResult("coupleback", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        if msg.error_info == nil then
            self.view.feedbackInput.text = ""
            DOTweenTool.UICloseShake(self.view.root.transform,function()
                ModuleCache.ModuleManager.hide_module("public", "suggest")
            end,self.view.bgobj)
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
        else
            self.view.feedbackInput.text = ""
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
        end

        end)
        
    else
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请将反馈信息填写完整", nil, nil, nil, "确 定")
    end
    
end




return SuggestModule
