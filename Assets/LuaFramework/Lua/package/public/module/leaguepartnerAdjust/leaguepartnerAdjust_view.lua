local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeaguePartnerAdjustView = Class('LeaguePartnerAdjustView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leaguememberlist/public_leaguememberlist.atlas"

function LeaguePartnerAdjustView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguepartneradjust/public_leaguepartneradjust.prefab", "Public_LeaguePartnerAdjust", 1)

    self.closeButton = GetComponentWithPath(self.root, "BaseBackground/bg/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.pointText = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/RoomNum/dianwei1", ComponentTypeName.Text)

    self.pointNumText = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/RoomNum/InputedNums/dianwei2", ComponentTypeName.Text)
    self.pointNum = ""


    self.sendButton = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/RoomNum/Btn", ComponentTypeName.Transform).gameObject
    self.bgobj=GetComponentWithPath(self.root, "BaseBackground/mask", ComponentTypeName.Transform).gameObject
end

function LeaguePartnerAdjustView:ShowInfo(point)

    self.pointText.text = "当前点位:" ..point .. "%"
end

--增加 返回非空表示发现加入房间请求
function  LeaguePartnerAdjustView:AddPoint(num)

    if #self.pointNum == 3 then
        return self.pointNum
    end
    self.pointNum = string.sub(self.pointNum, 1, -2)
    self.pointNum = self.pointNum .. num .. "%"

    if #self.pointNum <= 3  then
        return self.pointNum
    end
    return ""

end

--清除
function  LeaguePartnerAdjustView:RomovePoint(num)
    self.pointNum = ""
    return ""
end

--删除
function  LeaguePartnerAdjustView:DelPoint(num)
    if self.pointNum ~= "" then
        self.pointNum = string.sub(self.pointNum, 1, -2)
        self.pointNum = string.sub(self.pointNum, 1, -2)
        self.pointNum = self.pointNum .. "%"
        if #self.pointNum== 1 then
            self.pointNum = ""
        end
        return self.pointNum
    end
    return ""
end

--显示数字
function LeaguePartnerAdjustView:ShowPoint()
    self.pointNumText.text = self.pointNum
end



return LeaguePartnerAdjustView
