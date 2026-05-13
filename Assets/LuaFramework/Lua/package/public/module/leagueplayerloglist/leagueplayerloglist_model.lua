
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeaguePlayerLogListModel = Class("LeaguePlayerLogListModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeaguePlayerLogListModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeaguePlayerLogListModel