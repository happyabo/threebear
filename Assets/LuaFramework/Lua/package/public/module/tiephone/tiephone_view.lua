
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class TiePhoneView
local TiePhoneView = Class('TiePhoneView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function TiePhoneView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/tiephone/public_tiephone.prefab", "Public_TiePhone", 1)
  

    self.closeButon = GetComponentWithPath(self.root, "root/btn_close", ComponentTypeName.Transform).gameObject
    self.confirmButon = GetComponentWithPath(self.root, "root/confirm", ComponentTypeName.Transform).gameObject
    self.getCodeButton =  GetComponentWithPath(self.root, "root/code/getcode", ComponentTypeName.Button)
    self.phoneInputField = GetComponentWithPath(self.root, "root/phone/input", ComponentTypeName.InputField)
    self.codeInputField = GetComponentWithPath(self.root, "root/code/input", ComponentTypeName.InputField)
    self.pass1InputField = GetComponentWithPath(self.root, "root/pass1/input", ComponentTypeName.InputField)
    self.pass2InputField = GetComponentWithPath(self.root, "root/pass2/input", ComponentTypeName.InputField)
   
    self.cdTimeText =  GetComponentWithPath(self.root, "root/code/timing", ComponentTypeName.Text)

    self.movePart = GetComponentWithPath(self.root, "root", ComponentTypeName.RectTransform)

    self.bgobj=GetComponentWithPath(self.root, "Image", ComponentTypeName.Transform).gameObject
end


function TiePhoneView:ShowCodeCDTime(  )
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

function TiePhoneView:ResetTime()
    if self.clockEventID ~= nil then
        CSmartTimer:Kill(self.clockEventID)
    end
    self.cdTimeText.text = ""
    self.getCodeButton.interactable = true
end

return TiePhoneView