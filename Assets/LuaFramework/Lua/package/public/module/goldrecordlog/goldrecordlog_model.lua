local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local goldrecordlog_model = class('goldrecordlog_model', Model)


function goldrecordlog_model:initialize(...)
    Model.initialize(self, ...)

	
end

return  goldrecordlog_model