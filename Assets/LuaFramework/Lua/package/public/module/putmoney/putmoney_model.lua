
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class PutMoneyModel
local PutMoneyModel = Class("PutMoneyModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function PutMoneyModel:initialize(...)
    Model.initialize(self, ...)
end





return PutMoneyModel