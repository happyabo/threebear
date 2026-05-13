
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

local LeaguePartnerAddView = Class('LeaguePartnerAddView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponent = ModuleCache.ComponentManager.GetComponent
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

local HelpFun = HelpFun

local Manager = require("manager/function_manager")

function LeaguePartnerAddView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguepartneradd/public_leaguepartneradd.prefab", "Public_LeaguePartnerAdd", 1)
    self.roomNumText = GetComponentWithPath(self.root, "BG/RoomNum/InputedNums/num", ComponentTypeName.Text)	
    
    self.roomNum = ""
    self.bgobj=GetComponentWithPath(self.root, "mask", ComponentTypeName.Transform).gameObject
end

function LeaguePartnerAddView:on_view_init()

end


--增加 返回非空表示发现加入房间请求
function  LeaguePartnerAddView:AddRoomID(num)
    if #self.roomNum == 6 then
        return nil
    end
    self.roomNum = self.roomNum .. num	
    
    if #self.roomNum == 6 then
        return self.roomNum
    end
    return nil
end

--清除
function  LeaguePartnerAddView:RomoveRoomID(num)
    self.roomNum = ""
end

--删除
function  LeaguePartnerAddView:DelRoomID(num)
    if #self.roomNum ~= "" then
        self.roomNum = string.sub(self.roomNum, 1, -2)
    end
end

--显示数字
function LeaguePartnerAddView:ShowRoomId()
    self.roomNumText.text = self.roomNum
end

return LeaguePartnerAddView