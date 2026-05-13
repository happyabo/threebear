local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
local leaguegivegold_model = class('leaguegivegold_model', Model)


function leaguegivegold_model:initialize(...)
    Model.initialize(self, ...)

	
end

return  leaguegivegold_model