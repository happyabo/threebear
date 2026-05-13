
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class HallDownModel
local SuggestModel = Class("SuggestModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function SuggestModel:initialize(...)
    Model.initialize(self, ...)
end





return SuggestModel