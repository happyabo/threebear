
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeaguePartnerAdjustModel = Class("LeaguePartnerAdjustModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeaguePartnerAdjustModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeaguePartnerAdjustModel