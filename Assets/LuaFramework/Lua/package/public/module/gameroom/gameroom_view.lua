local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")

--- @class GameRoomView : View

local GameRoomView = class("GameRoomView", View)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ComponentTypeName

local iconAtlasPath = "public/module/gameroom/public_gameroom.atlas"

-- GameRoomView.AdaptScreen = true
function GameRoomView:initialize(...)
   
    View.initialize(self, "public/module/gameroom/public_windowgameroom.prefab", "Public_WindowGameRoom")
        
   

    self.closeButton = GetComponentWithPath(self.root, "button/btn_close", ComponentTypeName.Transform).gameObject
    self.ruleButton = GetComponentWithPath(self.root, "button/btn_rule", ComponentTypeName.Transform).gameObject
    


    self.roomList = {}

    self.roomListParent =  GetComponentWithPath(self.root, "hall_RoomList/S/V/C", ComponentTypeName.Transform).gameObject

    local roomItem = GetComponentWithPath(self.roomListParent, "1", ComponentTypeName.Transform).gameObject

    self.roomList[1] = self:GetRoomItem(roomItem)

end

function GameRoomView:on_view_init()

end

function GameRoomView:GetRoomItem(root)
    local roomObj = {}

    roomObj.root = root
    roomObj.nameText = GetComponentWithPath(root, "name", ComponentTypeName.Text)
    roomObj.iconImage =  GetComponentWithPath(root, "icon", ComponentTypeName.Image)
    roomObj.playerCountText = GetComponentWithPath(root, "playerCount", ComponentTypeName.Text)
    roomObj.norSliderRoot = GetComponentWithPath(root, "slider_Nor", ComponentTypeName.Transform).gameObject
    roomObj.norSliderImage = GetComponentWithPath(root, "slider_Nor/FillArea/Fill", ComponentTypeName.Image)
    roomObj.fullSliderRoot = GetComponentWithPath(root, "slider_Full", ComponentTypeName.Transform).gameObject
    roomObj.fullSliderImage = GetComponentWithPath(root, "slider_Full/FillArea/Fill", ComponentTypeName.Image)
    return roomObj
end


function GameRoomView:ShowRoomList(data)

    --HelpFun.LogMain(#data.room)
    for i = 1, #data.room do
        if #self.roomList < i then
            --新创建一个
            local temp = ModuleCache.ComponentUtil.InstantiateLocal(self.roomList[1].root, self.roomListParent)
            temp.name = tostring(i)
            self.roomList[i] = self:GetRoomItem(temp)
        end 
        
        self:ShowSingleRoom(self.roomList[i], data.room[i])
    end
end

function GameRoomView:ShowSingleRoom(room, data)

    room.nameText.text = data.title
    room.playerCountText.text = data.online .. "/" .. data.maxplayercount

    local value = data.online / data.maxplayercount

    room.iconImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(iconAtlasPath, "hb_room_ico_" .. data.gametype)


    room.norSliderImage.fillAmount = value
    room.fullSliderImage.fillAmount = value

    local isFull = self:IsFull(value)

    ModuleCache.ComponentUtil.SafeSetActive(room.norSliderRoot, not isFull)
    ModuleCache.ComponentUtil.SafeSetActive(room.fullSliderRoot,  isFull)

    ModuleCache.ComponentUtil.SafeSetActive(room.root, true)
end

function GameRoomView:IsFull( value)
    if value > 0.6 then
        return true
    end
    return false
end


function GameRoomView:HideAllRoom( )
    for i = 1, #self.roomList do
        ModuleCache.ComponentUtil.SafeSetActive(self.roomList[i].root, false)
    end
end

return GameRoomView
