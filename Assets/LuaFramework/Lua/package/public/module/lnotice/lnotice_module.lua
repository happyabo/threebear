local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")

--- @class LNoticeModule : Module
--- @field view HallView
--- @field hallView HallView
--- @field hallModel HallModel
--- @field model HallModel
local LNoticeModule = class("LNoticeModule", Module)

---@type JumpManager
local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance
local onAppFocusCallback
local PlayerPrefs = UnityEngine.PlayerPrefs

local PlayModeUtil = ModuleCache.PlayModeUtil
local CardMessageManager = require("manager.cardmessage_manager")
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local stringutil = require('util.string_util')
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")
local DOTweenTool = require("package.public.model.DOTweenTool")

function LNoticeModule:initialize(...)
    -- 开始初始化
    Module.initialize(self, "lnotice_view", "lnotice_model", ...)
end

--[[
    绑定模块间的消息传递(个人推送)
]]
function LNoticeModule:on_model_event_bind()
end

function LNoticeModule:on_module_event_bind()


end

-- 模块初始化完成回调，包含了view，Model初始化完成
function LNoticeModule:on_module_inited()
    for i = 1, #self.view.ToggleItemList do
        self.view.ToggleItemList[i].onValueChanged:AddListener(
            function(state)
                ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
                self.view:ShowListPanel(i)
            end
        )
    end
end


--显示
function LNoticeModule:on_show()
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end

-- 点击事件 因为效率的问题不能用C#中绑定Button的方式，
function LNoticeModule:on_click(obj, arg)
    local _cmd = obj.name
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
        ModuleCache.ModuleManager.hide_module("public", "lnotice")
        end,self.view.bgobj)
    end
end



return LNoticeModule
