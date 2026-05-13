
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class ProxyTipModel
local ProxyTipModel = Class("ProxyTipModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function ProxyTipModel:initialize(...)
    Model.initialize(self, ...)
end





return ProxyTipModel