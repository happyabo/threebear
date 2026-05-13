
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class ServerSelectModel
local ServerSelectModel = Class("ServerSelectModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function ServerSelectModel:initialize(...)
    Model.initialize(self, ...)
end



return ServerSelectModel