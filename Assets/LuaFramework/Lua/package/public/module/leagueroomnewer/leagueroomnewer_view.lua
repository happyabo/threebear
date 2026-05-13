local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueRoomNewerView = Class('LeagueRoomNewerView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function LeagueRoomNewerView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leagueroomnewer/public_leagueroomnewer.prefab", "Public_LeagueRoomNewer", 1)

    self.closeButton = GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject
    
    self.bg = GetComponentWithPath(self.root, "BG", ComponentTypeName.Transform).gameObject

    --整体缩小 背景图放大
    if ScreenAdaptat.OpenTag then
        --ScreenAdaptat.SetTranXScale(self.bg)
    end

end



return LeagueRoomNewerView
