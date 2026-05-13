
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

local JoinRoomView = Class('joinRoomView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponent = ModuleCache.ComponentManager.GetComponent
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

local HelpFun = HelpFun

local Manager = require("manager/function_manager")


function JoinRoomView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/joinroom/public_windowjoinroom.prefab", "Public_WindowJoinRoom", 1)
    self.roomNumTextArray = {}
    for i= 1,6 do
        self.roomNumTextArray[i] = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/RoomNum/InputedNums/text" .. i, ComponentTypeName.Text)
    end	
    
    self.roomNum = ""
    self.bgobj=GetComponentWithPath(self.root, "BaseBackground/mask", ComponentTypeName.Transform).gameObject        

end

function JoinRoomView:on_view_init()

end


--增加 返回非空表示发现加入房间请求
function  JoinRoomView:AddRoomID(num)
    if #self.roomNum == 6 then
        return nil
    end
    self.roomNum = self.roomNum .. num	
    
    if #self.roomNum ==6 then
        return self.roomNum
    end
    return nil
end

--清除
function  JoinRoomView:RomoveRoomID(num)
    self.roomNum = ""
end

--删除
function  JoinRoomView:DelRoomID(num)
    if #self.roomNum ~= "" then
        self.roomNum = string.sub(self.roomNum, 1, -2)
    end
end

--显示数字
function JoinRoomView:ShowRoomId()
    local roomIDLen = #self.roomNum
    for i = 1, 6 do
        if i <= roomIDLen then
	        local strNum = string.sub(self.roomNum, i, i)        
            self.roomNumTextArray[i].text = strNum
        else
            self.roomNumTextArray[i].text = ""
        end 
    end
end

return JoinRoomView