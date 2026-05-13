
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class LoginModel
local LoginModel = Class("loginModel", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance

local HelpFun = HelpFun


function LoginModel:initialize(...)
    Model.initialize(self, ...)
end

return LoginModel