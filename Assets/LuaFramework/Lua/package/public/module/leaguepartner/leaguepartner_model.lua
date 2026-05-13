
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeaguePartnerModel = Class("LeaguePartnerModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeaguePartnerModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeaguePartnerModel