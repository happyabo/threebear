
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local SSSTotalSummaryModel = class('SSSTotalSummaryModel', Model)
local SSS_Static_Data = require('package.sssbase.model.sss_static_data')
local json = require("cjson")

function SSSTotalSummaryModel:initialize(...)
    Model.initialize(self, ...)


	
end



return  SSSTotalSummaryModel