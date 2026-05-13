
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class RechargeModel
local RechargeModel = Class("RechargeModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function RechargeModel:initialize(...)
    Model.initialize(self, ...)
end





return RechargeModel