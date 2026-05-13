
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local ChangeUserNameModel = Class("ChangeUserNameModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function ChangeUserNameModel:initialize(...)
	Model.initialize(self, ...)
	

end


return ChangeUserNameModel