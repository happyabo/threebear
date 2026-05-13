
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class AccountUpModel
local AccountUpModel = Class("AccountUpModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function AccountUpModel:initialize(...)
    Model.initialize(self, ...)
end





return AccountUpModel