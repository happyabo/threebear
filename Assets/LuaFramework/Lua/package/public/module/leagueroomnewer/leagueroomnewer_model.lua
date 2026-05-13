
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueRoomNewerModel = Class("LeagueRoomNewerModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueRoomNewerModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueRoomNewerModel