
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueAllRecordModel = Class("LeagueAllRecordModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueAllRecordModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueAllRecordModel