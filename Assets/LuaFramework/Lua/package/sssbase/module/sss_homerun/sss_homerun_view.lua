




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local SSSHomeRunView = class('SSSHomeRunView', View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "sssbase/module/table/sssbase_tablecard.atlas"
local sssTableAtlasPath = "sssbase/module/table/sssbase_table.atlas"

local string = string

function SSSHomeRunView:initialize(...)
    View.initialize(self, "sssbase/module/homerun/sss_homerun.prefab", "SSS_HomeRun", 1)

    
	
end

function SSSHomeRunView:refresh_view()
	
end



return  SSSHomeRunView