
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class RuleModel
local RecordPartModel = Class("RecordPartModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function RecordPartModel:initialize(...)
    Model.initialize(self, ...)
end





return RecordPartModel