
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

local JoinLeagueView = Class('JoinLeagueView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponent = ModuleCache.ComponentManager.GetComponent
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

local HelpFun = HelpFun

local Manager = require("manager/function_manager")

function JoinLeagueView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/joinleague/public_joinleague.prefab", "Public_JoinLeague", 1)
    self.roomNumText = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/RoomNum/InputedNums/num", ComponentTypeName.Text)	
    
    self.roomNum = ""
    self.bgobj=GetComponentWithPath(self.root, "BaseBackground/mask", ComponentTypeName.Transform).gameObject        

end

function JoinLeagueView:on_view_init()

end


--增加 返回非空表示发现加入房间请求
function  JoinLeagueView:AddRoomID(num)
    if #self.roomNum == 7 then
        return nil
    end
    self.roomNum = self.roomNum .. num	
    
    if #self.roomNum == 7 then
        return self.roomNum
    end
    return nil
end

--清除
function  JoinLeagueView:RomoveRoomID(num)
    self.roomNum = ""
end

--删除
function  JoinLeagueView:DelRoomID(num)
    if #self.roomNum ~= "" then
        self.roomNum = string.sub(self.roomNum, 1, -2)
    end
end

--显示数字
function JoinLeagueView:ShowRoomId()
    self.roomNumText.text = self.roomNum
end

return JoinLeagueView