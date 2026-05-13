local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local goldrecord_model = class('goldrecord_model', Model)


function goldrecord_model:initialize(...)
    Model.initialize(self, ...)

	
end

return  goldrecord_model