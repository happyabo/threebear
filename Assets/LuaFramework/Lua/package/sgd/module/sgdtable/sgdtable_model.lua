local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local sgdtable_model = class('sgdtable_model', Model)


function sgdtable_model:initialize(...)
    Model.initialize(self, ...)

	
end

return  sgdtable_model