
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class SplashModel
local SplashModel = Class("SplashModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function SplashModel:initialize(...)
    Model.initialize(self, ...)
end



return SplashModel