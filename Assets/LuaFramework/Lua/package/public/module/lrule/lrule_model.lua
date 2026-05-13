
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class RuleModel
local LRuleModel = Class("LRuleModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function LRuleModel:initialize(...)
    Model.initialize(self, ...)
end





return LRuleModel