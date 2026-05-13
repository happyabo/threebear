
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class NoticeModel
local NoticeModel = Class("NoticeModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function NoticeModel:initialize(...)
    Model.initialize(self, ...)
end





return NoticeModel