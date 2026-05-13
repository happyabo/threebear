local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local ClassName = class('ClassName', Model)


function ClassName:initialize(...)
    Model.initialize(self, ...)

	
end

return  ClassName