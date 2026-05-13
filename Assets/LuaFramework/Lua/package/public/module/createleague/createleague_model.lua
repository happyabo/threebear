
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local CreateLeagueModel = Class("CreateLeagueModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function CreateLeagueModel:initialize(...)
	Model.initialize(self, ...)
	

end


return CreateLeagueModel