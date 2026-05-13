local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local ClassName = class('ClassName', ModuleBase)




function ClassName:initialize(...)
	ModuleBase.initialize(self, "ModuleName_view", "ModuleName_model", ...)
end

function ClassName:on_show()

end




function ClassName:on_model_event_bind()

	
end

function ClassName:on_module_event_bind()

end





function ClassName:on_click(obj, arg)	
	
end




return ClassName 