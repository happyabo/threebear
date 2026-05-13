
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueSetModel = Class("LeagueSetModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueSetModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueSetModel