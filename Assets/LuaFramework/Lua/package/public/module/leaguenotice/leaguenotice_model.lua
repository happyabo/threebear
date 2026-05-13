
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueNoticeModel = Class("LeagueNoticeModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueNoticeModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueNoticeModel