
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class OnLinePlayerListModel
local OnLinePlayerListModel = Class("OnLinePlayerListModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function OnLinePlayerListModel:initialize(...)
    Model.initialize(self, ...)
end





return OnLinePlayerListModel