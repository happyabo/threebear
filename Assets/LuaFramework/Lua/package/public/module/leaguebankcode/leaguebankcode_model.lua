
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueBankCodeModel = Class("LeagueBankCodeModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueBankCodeModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueBankCodeModel