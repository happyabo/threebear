local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local ClassName = class("ClassName", View)
local Manager = require("manager.function_manager")


function ClassName:initialize(...)
    View.initialize(self, "prefababpath", "prefabname", 0)
end





return ClassName
