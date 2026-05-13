local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueNoticeView = Class('LeagueNoticeView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function LeagueNoticeView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguenotice/public_leaguenotice.prefab", "Public_LeagueNotice", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/Botton/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.noticeInputField = GetComponentWithPath(self.root, "BG/NoticeInputField", ComponentTypeName.InputField)
    
    self.SureButton = GetComponentWithPath(self.root, "BG/Botton/SureBtn", ComponentTypeName.Transform).gameObject
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        
    
end

function LeagueNoticeView:on_destroy()
    self.noticeInputField.text = ''
    self.noticeInputField.enabled = true
end

return LeagueNoticeView
