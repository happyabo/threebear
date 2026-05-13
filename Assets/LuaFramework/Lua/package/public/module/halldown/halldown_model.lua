
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class HallDownModel
local HallDownModel = Class("HallDownModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function HallDownModel:initialize(...)
    Model.initialize(self, ...)
end





return HallDownModel