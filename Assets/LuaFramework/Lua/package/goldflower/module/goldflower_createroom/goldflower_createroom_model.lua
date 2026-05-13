
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class goldflower_createroom_model
local goldflower_createroom_model = Class("goldflower_createroom_model", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function goldflower_createroom_model:initialize(...)
    Model.initialize(self, ...)
end





return goldflower_createroom_model