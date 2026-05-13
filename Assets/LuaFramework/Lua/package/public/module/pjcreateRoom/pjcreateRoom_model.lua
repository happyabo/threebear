
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local CreateRoomModel = Class("pjcreateRoomModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function CreateRoomModel:initialize(...)
	Model.initialize(self, ...)
	

end


return CreateRoomModel