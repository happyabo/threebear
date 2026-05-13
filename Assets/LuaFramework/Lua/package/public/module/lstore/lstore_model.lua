
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LStoreModel = Class("LStoreModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LStoreModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LStoreModel