
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class RuleModel
local RecordModel = Class("RecordModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function RecordModel:initialize(...)
    Model.initialize(self, ...)
end





return RecordModel