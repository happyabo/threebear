local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local stringutil = require("util.string_util")

---@class clientsevertest_testwnd_module:ModuleBase
---@field model goldflower_createroom_model
---@field view goldflower_createroom_view
local clientsevertest_testwnd_module = class("clientsevertest_testwnd_module", ModuleBase)
local dialogmodule = ModuleCache.ModuleManager.show_public_module_alertdialog()
-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun


function clientsevertest_testwnd_module:initialize(...)
    print("初始化！！！！！！！！！！！！！！clientsevertest_testwnd_module")
    -- 开始初始化
    ModuleBase.initialize(self, "clientsevertest_testwnd_view", "clientsevertest_testwnd_model", ...)

end

function clientsevertest_testwnd_module:on_show(data)
    self.view:RefreshWnd()
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function clientsevertest_testwnd_module:on_module_inited()
end

-- 绑定module层的交互事件
function clientsevertest_testwnd_module:on_module_event_bind()
end

-- 绑定Model层事件，模块内交互
function clientsevertest_testwnd_module:on_model_event_bind()
end


function clientsevertest_testwnd_module:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    local _cmd = obj.name
    --HelpFun.LogMain("clientsevertest_testwnd_module _cmd:" .. _cmd)
    if obj == self.view.addBtn then
        self.view:ToAddWnd()
    elseif obj == self.view.confirmBtn then
        self.view:ClickConfirmBtn()
    elseif obj == self.view.saveBtn then
        self.view:ClickSaveBtn()
    elseif obj == self.view.backBtn then
        self.view:ClickBackBtn()
    elseif obj == self.view.cleanAllBtn then
        self.view:ClickCleanAllBtn()
    elseif obj == self.view.closeBtn then
        ModuleCache.ModuleManager.hide_module("clientsevertest", "clientsevertest_testwnd") 
    else
        self.view:ClickDataitem(obj)
    end
end









return clientsevertest_testwnd_module
