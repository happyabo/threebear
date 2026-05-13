
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class douniu_table_model
local bull_table_model = Class("bull_table_model", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance
local bull_static_data = require('package.bullfight.model.bull_static_data')
local HelpFun = HelpFun


function bull_table_model:initialize(...)
    Model.initialize(self, ...)
end


return bull_table_model