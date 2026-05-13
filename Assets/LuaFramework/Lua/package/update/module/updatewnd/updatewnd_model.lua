
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class updatewnd_model
local updatewnd_model = Class("updatewnd_model", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance



function updatewnd_model:initialize(...)
    Model.initialize(self, ...)
end





return updatewnd_model