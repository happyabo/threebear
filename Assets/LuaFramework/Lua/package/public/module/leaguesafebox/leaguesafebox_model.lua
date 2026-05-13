
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueSafeBoxModel = Class("LeagueSafeBoxModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueSafeBoxModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueSafeBoxModel