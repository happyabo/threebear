
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class ProxyTipView
local ProxyTipView = Class('ProxyTipView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function ProxyTipView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/proxytip/public_proxytip.prefab", "Public_ProxyTip", 2)
end


function ProxyTipView:on_view_init() 
    
end



return ProxyTipView