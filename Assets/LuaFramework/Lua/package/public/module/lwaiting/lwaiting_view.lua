
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class RuleView
local RuleView = Class('RuleView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function RuleView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/lwaiting/public_lwaiting.prefab", "Public_Lwaiting", 3)

end


function RuleView:on_view_init() 
    
end



return RuleView