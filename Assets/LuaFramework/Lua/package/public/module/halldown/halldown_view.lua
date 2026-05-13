
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class HallDownView
local HallDownView = Class('HallDownView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function HallDownView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/halldown/public_halldown.prefab", "Public_HallDown", 2)
  

    self.chooseObj = GetComponentWithPath(self.root, "root/btn/choose", ComponentTypeName.Transform).gameObject
    self.btn_hall = GetComponentWithPath(self.root, "root/btn/btn_hall", ComponentTypeName.Transform).gameObject
    self.btn_recharge = GetComponentWithPath(self.root, "root/btn/btn_recharge", ComponentTypeName.Transform).gameObject
    self.btn_putmoney = GetComponentWithPath(self.root, "root/btn/btn_putmoney", ComponentTypeName.Transform).gameObject
    self.btn_agent = GetComponentWithPath(self.root, "root/btn/btn_agent", ComponentTypeName.Transform).gameObject
    self.btn_kefu = GetComponentWithPath(self.root, "root/btn/btn_kefu", ComponentTypeName.Transform).gameObject
    self.btn_account = GetComponentWithPath(self.root, "root/btn/btn_account", ComponentTypeName.Transform).gameObject
    self:ShowChoose(self.btn_hall)
end


function HallDownView:on_view_init() 
    
end


function HallDownView:ShowChoose(btn)

    if self.currentObj ~= nil and self.currentObj == btn then
        return
    end

    self.currentObj = btn
    self.chooseObj.transform:SetParent(btn.transform)
    self.chooseObj.transform.localPosition = Vector3.New(0,0,0) 
    self.chooseObj.transform:SetSiblingIndex(0)
end

return HallDownView