
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeaguePartnerInfoModel = Class("LeaguePartnerInfoModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeaguePartnerInfoModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeaguePartnerInfoModel