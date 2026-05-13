
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local LeagueBankRePassdModel = Class("LeagueBankRePassdModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function LeagueBankRePassdModel:initialize(...)
	Model.initialize(self, ...)
	

end


return LeagueBankRePassdModel