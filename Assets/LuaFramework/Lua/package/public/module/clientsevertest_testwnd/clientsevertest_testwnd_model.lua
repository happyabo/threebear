
local Class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

---@class clientsevertest_testwnd_model
local clientsevertest_testwnd_model = Class("clientsevertest_testwnd_model", Model)
local CSmartTimer = ModuleCache.SmartTimer.instance



function clientsevertest_testwnd_model:initialize(...)
    print("初始化！！！！！！！  clientsevertest_testwnd_model")
    Model.initialize(self, ...)
end





return clientsevertest_testwnd_model