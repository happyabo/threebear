local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local paomadeng_view = class("paomadeng_view", View)
local Manager = require("manager.function_manager")


function paomadeng_view:initialize(...)
    View.initialize(self, "public/module/paomadeng/public_paomadeng.prefab", "Public_Paomadeng", 2)

    self.paoMaDengParent = GetComponentWithPath(self.root, "hall_paomadeng", ComponentTypeName.Transform).gameObject
    self.paoMaDengtextTr = GetComponentWithPath(self.root, "hall_paomadeng/bounceanno/tip", ComponentTypeName.Transform).gameObject
    self.paoMaDengText = GetComponentWithPath(self.root, "hall_paomadeng/bounceanno/tip/root/Text", ComponentTypeName.Text)
end





return paomadeng_view
