local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local sss_mp_table_view = class("sss_mp_table_view", View)
local Manager = require("manager.function_manager")


function sss_mp_table_view:initialize(...)
    View.initialize(self, "sss/module/table/sssmp_table.prefab", "SSSMP_Table", 1)

    self.wangpaiani=self.CachedComponents["wangpai"]

    

    self.mapaiobj=self.CachedComponents["mapaiobj"]
    self.baibianobj=self.CachedComponents["baibianobj"]
    self.mapaiimg=self.CachedComponents["mapaiimg"]
    self.baibianimg=self.CachedComponents["baibianimg"]

    self.wp=self.CachedComponents["wp"]
    self.wp_0=self.CachedComponents["wp_0"]
    self.wp_1=self.CachedComponents["wp_1"]

end







return sss_mp_table_view
