
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class RuleModel
local LGoldLogModel = Class("LGoldLogModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function LGoldLogModel:initialize(...)
    Model.initialize(self, ...)
end





return LGoldLogModel