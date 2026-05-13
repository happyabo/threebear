local packageHead       = "package.majiang.module."
require(packageHead .. "tablebase.mjconfig")
local ModuleCache       = ModuleCache
local class             = require("lib.middleclass")
local list              = require("list")
local ModuleBase        = require('core.mvvm.module_base')

local Manager           = require("package.public.module.function_manager")
local SmallSummaryModule   = class('SmallSummaryModule', ModuleBase)
local Time              = UnityEngine.Time
local TableManager      = TableManager
local ComponentTypeName = ModuleCache.ComponentTypeName
local CSmartTimer       = ModuleCache.SmartTimer.instance
local GameSDKInterface  = ModuleCache.GameSDKInterface
local WechatManager     = ModuleCache.WechatManager
local audioMusic        = ModuleCache.SoundManager.audioMusic
local string            = string
local json              = ModuleCache.Json

function SmallSummaryModule:initialize(...)
    ModuleBase.initialize(self, "smallsummary_yqmj_view", nil, ...)
end

function SmallSummaryModule:on_show(data)
    self.data = data
    self.view:ShowInfo(data)
end

function SmallSummaryModule:on_click(obj, arg)
    ModuleCache.FunctionManager.PlayBtnSound()  --播放按钮声音
end

function SmallSummaryModule:on_press(obj, arg)
    if obj.name == "bgback" then
        self:CalcTimeHidePanel()
    end
end



function SmallSummaryModule:on_press_up(obj, arg)
    if obj.name == "bgback" then
        self:ShowPanel()
    end
end

--计时显示面板
function SmallSummaryModule:CalcTimeHidePanel( )
    if not self.view.bShowHuOver then
        return
    end
    self.corouShowTable = self:start_lua_coroutine(function( )
        coroutine.wait(0.5)
        self.view.objPanel:SetActive(false)
    end)
end

--显示面板
function SmallSummaryModule:ShowPanel( )
    if not self.view.bShowHuOver then
        return
    end
    if self.corouShowTable then
        self:stop_lua_coroutine(self.corouShowTable)
        self.corouShowTable = nil
    end
    self.view.objPanel:SetActive(true)
end

return SmallSummaryModule