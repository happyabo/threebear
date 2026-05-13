local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local fish_main_model = class('fish_main_model', Model)


function fish_main_model:initialize(...)
    Model.initialize(self, ...)

	
end

return  fish_main_model