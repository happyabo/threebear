
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class AccountModel
local AccountModel = Class("AccountModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function AccountModel:initialize(...)
    Model.initialize(self, ...)
end





return AccountModel