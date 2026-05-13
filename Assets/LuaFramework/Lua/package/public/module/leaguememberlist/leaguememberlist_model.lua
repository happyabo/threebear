
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueMemberListModel = Class("LeagueMemberListModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueMemberListModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueMemberListModel