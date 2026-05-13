local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local sss_mp_table_model = class('sss_mp_table_model', Model)


function sss_mp_table_model:initialize(...)
    Model.initialize(self, ...)

	
end

return  sss_mp_table_model