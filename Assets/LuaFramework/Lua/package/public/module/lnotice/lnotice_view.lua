local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")
local stringutil = require("util.string_util")
--- @class LNoticeView : View
local LNoticeView = class("LNoticeView", View)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ComponentTypeName
local atlasPath = "public/module/lnotice/public_lnotice.atlas"

-- LNoticeView.AdaptScreen = true
function LNoticeView:initialize(...)
    View.initialize(self, "public/module/lnotice/public_lnotice.prefab", "Public_LNotice")

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject

    self.ToggleItemList = {}
    self.Item = GetComponentWithPath(self.root, "BG/Item", ComponentTypeName.Toggle)
    self.ToggleItemParent =  GetComponentWithPath(self.root, "BG/NoticeList/V/C", ComponentTypeName.Transform).gameObject
    self.ToggleItemScrollRect = GetComponentWithPath(self.root, "BG/NoticeList", ComponentTypeName.ScrollRect)
    ModuleCache.ComponentUtil.SafeSetActive(self.Item.gameObject, false)
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject
    self.panelViewList = {}
    for i=1,4 do
        self.panelViewList[i] = GetComponentWithPath(self.root, "BG/tapy_"..i, ComponentTypeName.Transform).gameObject
    end
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        

    self:initToggleGroud()
end


function LNoticeView:initToggleGroud()
    
    local selected = "LNotice_selected_"
    local notselected = "LNotice_notselected_"

    for i=1,4 do
        local item = ModuleCache.ComponentUtil.InstantiateLocal(self.Item.gameObject, self.ToggleItemParent)
        if item then
            item.name = tostring(i)
            self.ToggleItemList[i] =  ModuleCache.ComponentManager.GetComponent(item,ComponentTypeName.Toggle)
            local Background = GetComponentWithPath(item, "Background", ComponentTypeName.Image)
            Background.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, notselected..i)
            local Checkmark = GetComponentWithPath(item, "Background/Checkmark", ComponentTypeName.Image)
            Checkmark.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, selected..i)
            local itemToggle =  ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Toggle)
            if i == 1 then
                itemToggle.isOn = true
                self:ShowListPanel(i)
            else
                itemToggle.isOn = false
            end
            ModuleCache.ComponentManager.SafeSetActive(item.gameObject, true)
        end
    end
    
end

function LNoticeView:ShowListPanel(index)
    for i=1,#self.panelViewList do
        if i == index then
            ModuleCache.ComponentManager.SafeSetActive(self.panelViewList[i], true)
        else
            ModuleCache.ComponentManager.SafeSetActive(self.panelViewList[i], false)
        end
    end
end





return LNoticeView
