
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class AccountUpModel
local TiePhoneModel = Class("TiePhoneModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function TiePhoneModel:initialize(...)
    Model.initialize(self, ...)
end





return TiePhoneModel