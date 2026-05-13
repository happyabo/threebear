local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================
---@class GpsView
local GpsView = Class('gpsView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local ComponentUtil = ModuleCache.ComponentUtil
local Util = require("util.game_util")
local typeSpritePath = 'public/module/reward/public_gps.atlas'

function GpsView:initialize(...)
    
    -- 初始View
    View.initialize(self, "public/module/gps/public_windowgps.prefab", "Public_WindowGPS", 1)
    
    self.allPlayerUI = {}
    for i = 1, 4 do
        self.allPlayerUI[i] = {}
        self.allPlayerUI[i].playerUIRoot = GetComponentWithPath(self.root, 'player/' .. i, ComponentTypeName.Transform).gameObject
        self.allPlayerUI[i].img_HeadICon = GetComponentWithPath(self.root, 'player/' .. i .. '/img_HeadICon', ComponentTypeName.Image)
        self.allPlayerUI[i].text_IP = GetComponentWithPath(self.root, 'player/' .. i .. '/text_IP', ComponentTypeName.Text)
    end

end

-- 刷新界面信息
function GpsView:refreshView(roomInfo)
    for i = 1, #self.allPlayerUI do
        ComponentUtil.SafeSetActive(self.allPlayerUI[i].playerUIRoot, roomInfo.playNum >= i)
        if roomInfo.playerList[i] ~= nil then
            self.allPlayerUI[i].text_IP.text = '192.168.1.4'
        end
        self.allPlayerUI[i].img_HeadICon = nil
    end

-- string.find(sb, "@") == 1 3.671
-- string.find(sb, "^@") ~= 1 3.735
-- string.byte(sa) == 64 2.14
-- string.char(string.byte(sb)) == "@" 4.375
-- string.sub(sb,1,1) == "@" 2.766
-- sb[1] == "@" 0.984
end

function GpsView:refresh_Item(playerInfo, playerUI)

end

return GpsView
