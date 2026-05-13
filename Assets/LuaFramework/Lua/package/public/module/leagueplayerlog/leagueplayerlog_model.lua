
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeaguePlayerLogModel = Class("LeaguePlayerLogModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeaguePlayerLogModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeaguePlayerLogModel