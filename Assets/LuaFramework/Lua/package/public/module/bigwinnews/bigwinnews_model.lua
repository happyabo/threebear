
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local BigWinNewsModel = Class("BigWinNewsModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function BigWinNewsModel:initialize(...)
	Model.initialize(self, ...)
	

end


return BigWinNewsModel