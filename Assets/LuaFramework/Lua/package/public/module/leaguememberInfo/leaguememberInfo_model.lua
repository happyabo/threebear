
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueMemberInfoModel = Class("LeagueMemberInfoModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueMemberInfoModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueMemberInfoModel