




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesRedView = class('redEnvelopesRedView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesRedView:initialize(...)
    View.initialize(self, "redenvelopes/module/red/redenvelopes_red.prefab", "RedEnvelopes_Red", 1)

    self.closeButon = GetComponentWithPath(self.root, "red_panel", ComponentTypeName.Transform).gameObject
    self.openPart = GetComponentWithPath(self.root, "red_panel/bg/open", ComponentTypeName.Transform).gameObject
    self.lookPart = GetComponentWithPath(self.root, "red_panel/bg/look", ComponentTypeName.Transform).gameObject
    self.openButton = GetComponentWithPath(self.root, "red_panel/bg/open/btn_open", ComponentTypeName.Transform).gameObject
    self.lookButton = GetComponentWithPath(self.root, "red_panel/bg/look/Button", ComponentTypeName.Transform).gameObject
end

function RedEnvelopesRedView:ShowPanel(HBCheck)
    ModuleCache.ComponentUtil.SafeSetActive(self.openPart, HBCheck.cs == 0)
    ModuleCache.ComponentUtil.SafeSetActive(self.lookPart, HBCheck.cs == 1)
end


return  RedEnvelopesRedView