
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local JoinRoomModel = Class("joinRoomModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function JoinRoomModel:initialize(...)
	Model.initialize(self, ...)
	
	  
end




return JoinRoomModel