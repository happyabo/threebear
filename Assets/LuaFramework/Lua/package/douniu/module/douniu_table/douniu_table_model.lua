
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class douniu_table_model
local douniu_table_model = Class("douniu_table_model", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance
local douniu_static_data = require('package.douniu.model.douniu_static_data')
local HelpFun = HelpFun


function douniu_table_model:initialize(...)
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


return douniu_table_model