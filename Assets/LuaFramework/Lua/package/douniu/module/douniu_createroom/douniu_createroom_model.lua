
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class douniu_createroom_model
local douniu_createroom_model = Class("douniu_createroom_model", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function douniu_createroom_model:initialize(...)
    Model.initialize(self, ...)
end





return douniu_createroom_model