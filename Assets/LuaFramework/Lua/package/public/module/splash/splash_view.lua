
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class SplashView
local SplashView = Class('SplashView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

function SplashView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/splash/public_splash.prefab", "Public_Splash", 0)

    self.inputAccount = GetComponentWithPath(self.root, "PannelTest/InputAccount", ComponentTypeName.InputField)
end



return SplashView