local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueBankCodeView = Class('LeagueBankCodeView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function LeagueBankCodeView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguebankcode/public_leaguebankcode.prefab", "Public_LeagueBankCode", 1)

    self.closeButton = GetComponentWithPath(self.root, "bg/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.sureButton = GetComponentWithPath(self.root, "bg/sureBtn", ComponentTypeName.Transform).gameObject

    self.passInput = GetComponentWithPath(self.root, "bg/InputField_account", ComponentTypeName.InputField)

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject 

    self.fcodeButton = GetComponentWithPath(self.root, "bg/fcodeBtn", ComponentTypeName.Transform).gameObject
end

function LeagueBankCodeView:Clear()
    self.passInput.text = ""
end

function LeagueBankCodeView:ButtnState(state)
    ModuleCache.ComponentUtil.SafeSetActive(self.fcodeButton, state == "" and false or true)
end


return LeagueBankCodeView
