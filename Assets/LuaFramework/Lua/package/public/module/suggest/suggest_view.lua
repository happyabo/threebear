
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class SuggestView
local SuggestView = Class('SuggestView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function SuggestView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/suggest/public_suggest.prefab", "Public_Suggest", 2)
  

    self.closeButton = GetComponentWithPath(self.root, "BG/Botton/ImageBack", ComponentTypeName.Transform).gameObject
    self.feedbackInput = GetComponentWithPath(self.root, "BG/InputField", ComponentTypeName.InputField)
    self.sureButton = GetComponentWithPath(self.root, "BG/Botton/SureBtn", ComponentTypeName.Transform).gameObject

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject
end


return SuggestView