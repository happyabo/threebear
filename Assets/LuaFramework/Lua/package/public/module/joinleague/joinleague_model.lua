
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================

-- 
local JoinLeagueModel = Class("JoinLeagueModel", Model)


local HelpFun = HelpFun
local ModuleCache = ModuleCache

function JoinLeagueModel:initialize(...)
	Model.initialize(self, ...)
	
	  
end




return JoinLeagueModel