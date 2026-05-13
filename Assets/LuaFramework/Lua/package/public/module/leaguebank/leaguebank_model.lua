
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueBankModel = Class("LeagueBankModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueBankModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueBankModel