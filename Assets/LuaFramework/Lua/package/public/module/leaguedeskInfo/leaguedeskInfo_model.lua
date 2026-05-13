
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueDeskInfoModel = Class("LeagueDeskInfoModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueDeskInfoModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueDeskInfoModel