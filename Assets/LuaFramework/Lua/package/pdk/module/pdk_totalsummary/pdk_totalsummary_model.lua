
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local PDKTotalSummaryModel = class('PDKTotalSummaryModel', Model)
local json = require("cjson")

function PDKTotalSummaryModel:initialize(...)
    Model.initialize(self, ...)
end



return  PDKTotalSummaryModel