
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class ChangeUserTipView
local ChangeUserTipView = Class('ChangeUserTipView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function ChangeUserTipView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/changeusertip/public_changeusertip.prefab", "Public_ChangeUserTip", 2)
    
   
end


function ChangeUserTipView:on_view_init() 
    
end



return ChangeUserTipView