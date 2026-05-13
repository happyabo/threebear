local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local bankbind_model = class('bankbind_model', Model)


function bankbind_model:initialize(...)
    Model.initialize(self, ...)

	
end

return  bankbind_model