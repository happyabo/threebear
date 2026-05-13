
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class AccountUpView
local AccountUpView = Class('AccountUpView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function AccountUpView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/accountup/public_accountup.prefab", "Public_AccountUp", 1)
  

    self.closeButon = GetComponentWithPath(self.root, "root/ImageBack", ComponentTypeName.Transform).gameObject
    self.confirmButon = GetComponentWithPath(self.root, "root/confirm", ComponentTypeName.Transform).gameObject
    self.getCodeButton =  GetComponentWithPath(self.root, "root/code/getcode", ComponentTypeName.Button)
    self.title1 = GetComponentWithPath(self.root, "root/top_bg/Image1", ComponentTypeName.Transform).gameObject
    self.title2 = GetComponentWithPath(self.root, "root/top_bg/Image2", ComponentTypeName.Transform).gameObject

    self.phoneInputField = GetComponentWithPath(self.root, "root/phone/input", ComponentTypeName.InputField)
    self.codeInputField = GetComponentWithPath(self.root, "root/code/input", ComponentTypeName.InputField)
    self.pass1InputField = GetComponentWithPath(self.root, "root/pass1/input", ComponentTypeName.InputField)
    self.pass2InputField = GetComponentWithPath(self.root, "root/pass2/input", ComponentTypeName.InputField)
   
    self.cdTimeText =  GetComponentWithPath(self.root, "root/code/timing", ComponentTypeName.Text)

    self.movePart = GetComponentWithPath(self.root, "root", ComponentTypeName.RectTransform)
end


function AccountUpView:on_view_init(state) 
    ModuleCache.ComponentUtil.SafeSetActive(self.title1, state ~= 2)
    ModuleCache.ComponentUtil.SafeSetActive(self.title2, state == 2)

    self:ResetTime()
    self.clockTime = 0
    if state ~= 2 then
        self.phoneInputField.text = ""
    end
    self.pass1InputField.text = ""
    self.pass2InputField.text = ""
    self.codeInputField.text = ""
end


function AccountUpView:ShowCodeCDTime(  )
    if self.clockEventID ~= nil then
        CSmartTimer:Kill(self.clockEventID)
    end
    self.getCodeButton.interactable = false
   self.clockTime = 60
   self.cdTimeText.text = tostring(60) .. "s"
   local timeEvent = self:subscibe_time_event(60, false, 0):SetIntervalTime(1, function(t)
         if( self.clockTime > 0)then
             self.clockTime = self.clockTime - 1
         end
         self.cdTimeText.text = tostring(self.clockTime) .. "s"
    end):OnComplete(function(t)			
       self:ResetTime()
    end)

    self.clockEventID = timeEvent.id
end

function AccountUpView:ResetTime()
    if self.clockEventID ~= nil then
        CSmartTimer:Kill(self.clockEventID)
    end
    self.cdTimeText.text = ""
    self.getCodeButton.interactable = true
end

return AccountUpView