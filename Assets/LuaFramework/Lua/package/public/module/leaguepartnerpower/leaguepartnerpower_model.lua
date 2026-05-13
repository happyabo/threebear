
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeaguePartnerPowerModel = Class("LeaguePartnerPowerModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeaguePartnerPowerModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeaguePartnerPowerModel