
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueCardModel = Class("LeagueCardModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueCardModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueCardModel