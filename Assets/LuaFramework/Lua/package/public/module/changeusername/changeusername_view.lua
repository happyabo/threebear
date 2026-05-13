local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
local stringutil = require('util.string_util')
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local ChangeUserNameView = Class('ChangeUserNameView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function ChangeUserNameView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/changeusername/public_changeusername.prefab", "Public_ChangeUserName", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/back/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.nicknameInput = GetComponentWithPath(self.root, "BG/input", ComponentTypeName.InputField)

    self.changeButton = GetComponentWithPath(self.root, "BG/touxiangBtn", ComponentTypeName.Transform).gameObject
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        
    

end





return ChangeUserNameView
