
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueApplyLogModel = Class("LeagueApplyLogModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueApplyLogModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueApplyLogModel