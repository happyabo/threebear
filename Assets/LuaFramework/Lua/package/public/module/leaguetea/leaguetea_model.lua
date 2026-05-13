
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local leaguetea_model = Class("leaguetea_model", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function leaguetea_model:initialize(...)
	Model.initialize(self, ...)
	
	  
end




return leaguetea_model