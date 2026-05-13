
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local totalsummary_model = class('totalsummary_model', Model)

function totalsummary_model:initialize(...)
    Model.initialize(self, ...)


	
end



return  totalsummary_model