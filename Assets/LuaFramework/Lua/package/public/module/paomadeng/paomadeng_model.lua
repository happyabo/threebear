local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local paomadeng_model = class('paomadeng_model', Model)


function paomadeng_model:initialize(...)
    Model.initialize(self, ...)

	
end

return  paomadeng_model