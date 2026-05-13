
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class ChangeUserTipModel
local ChangeUserTipModel = Class("ChangeUserTipModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function ChangeUserTipModel:initialize(...)
    Model.initialize(self, ...)
end





return ChangeUserTipModel