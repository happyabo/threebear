
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class MessageCenterModel
local MessageCenterModel = Class("MessageCenterModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function MessageCenterModel:initialize(...)
    Model.initialize(self, ...)
end





return MessageCenterModel