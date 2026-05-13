local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueBankRePassdView = Class('LeagueBankRePassdView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function LeagueBankRePassdView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguebankrepassd/public_leaguebankrepassd.prefab", "Public_LeagueBankRePassd", 1)

    self.closeButton = GetComponentWithPath(self.root, "root/ImageBack", ComponentTypeName.Transform).gameObject

    self.phoneInputField = GetComponentWithPath(self.root, "root/phone/input", ComponentTypeName.InputField)
    self.codeInputField = GetComponentWithPath(self.root, "root/code/input", ComponentTypeName.InputField)
    self.pass1InputField = GetComponentWithPath(self.root, "root/pass1/input", ComponentTypeName.InputField)
    self.pass2InputField = GetComponentWithPath(self.root, "root/pass2/input", ComponentTypeName.InputField)
   
    self.cdTimeText =  GetComponentWithPath(self.root, "root/code/timing", ComponentTypeName.Text)
    self.getCodeButton =  GetComponentWithPath(self.root, "root/code/getcode", ComponentTypeName.Button)

    self.bgobj=GetComponentWithPath(self.root, "root", ComponentTypeName.Transform).gameObject 

    self.confirmButon = GetComponentWithPath(self.root, "root/confirm", ComponentTypeName.Transform).gameObject
end

function LeagueBankRePassdView:Clear()
    -- self.phoneInputField.text = ""
    self.codeInputField.text = ""
    self.cdTimeText.text = ""
    self.pass1InputField.text = ""
    self.pass2InputField.text = ""

end

function LeagueBankRePassdView:ShowCodeCDTime(  )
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

function LeagueBankRePassdView:ResetTime()
    if self.clockEventID ~= nil then
        CSmartTimer:Kill(self.clockEventID)
    end
    self.cdTimeText.text = ""
    self.getCodeButton.interactable = true
end



return LeagueBankRePassdView
