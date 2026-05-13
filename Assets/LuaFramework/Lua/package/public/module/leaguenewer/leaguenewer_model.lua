
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueNewerModel = Class("LeagueNewerModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueNewerModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueNewerModel