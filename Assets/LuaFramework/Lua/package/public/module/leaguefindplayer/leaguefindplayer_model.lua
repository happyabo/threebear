
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueFindPlayerModel = Class("LeagueFindPlayerModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueFindPlayerModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueFindPlayerModel