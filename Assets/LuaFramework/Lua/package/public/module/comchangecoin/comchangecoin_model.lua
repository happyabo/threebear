
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local ComChangeCoinModel = Class("ComChangeCoinModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function ComChangeCoinModel:initialize(...)
	Model.initialize(self, ...)
	

end


return ComChangeCoinModel