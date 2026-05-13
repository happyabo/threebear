
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class mpqz_table_model
local mpqz_table_model = Class("mpqz_table_model", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance
local douniu_static_data = require('package.mpqz.model.mpqz_static_data')
local HelpFun = HelpFun


function mpqz_table_model:initialize(...)
    Model.initialize(self, ...)
    local funevent = douniu_static_data.Event
    for k,v in pairs(funevent) do
    	local id = v.id
    	local funname = v.funname

    	DouNiuFuncEveSystem.AddEventListener(
			id,
			function(data)
				Model.dispatch_event(self, funname, data)
			end
		)
    end
	
end


return mpqz_table_model