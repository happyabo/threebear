

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
---@class GpsModule : ModuleBase
---@field gpsView GpsView
local GpsModule = class("gpsModule", ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local UnityEngine = UnityEngine
local PlayerPrefs = UnityEngine.PlayerPrefs
local ComponentUtil = ModuleCache.ComponentUtil



function GpsModule:initialize(...)
    ModuleBase.initialize(self, "gps_view", nil, ...)
end


function GpsModule:on_show(rewarData)
    self.gpsView:refreshView(rewarData)
end



function GpsModule:on_click(obj, arg)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    ModuleCache.ModuleManager.hide_module("public", "gps")
end


return GpsModule
