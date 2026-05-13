
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class QRCodeModel
local QRCodeModel = Class("QRCodeModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function QRCodeModel:initialize(...)
    Model.initialize(self, ...)
end





return QRCodeModel