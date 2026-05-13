
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class FeedBackModel
local FeedBackModel = Class("FeedBackModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function FeedBackModel:initialize(...)
    Model.initialize(self, ...)
end





return FeedBackModel