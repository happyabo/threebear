
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LPlayerInfoModel = Class("LPlayerInfoModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LPlayerInfoModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LPlayerInfoModel