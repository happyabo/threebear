
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class BankerListModel
local BankerListModel = Class("BankerListModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function BankerListModel:initialize(...)
    Model.initialize(self, ...)
end





return BankerListModel