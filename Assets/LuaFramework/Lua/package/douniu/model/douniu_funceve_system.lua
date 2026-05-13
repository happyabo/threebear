--此模块用来监听与派发功能事件
local douniu_static_data = require('package.douniu.model.douniu_static_data')

DouNiuFuncEveSystem = {}
DouNiuFuncEveSystem.tabEvent = {}

--添加事件监听
function DouNiuFuncEveSystem.AddEventListener(eventID, eventHandler)
    DouNiuFuncEveSystem.tabEvent = DouNiuFuncEveSystem.tabEvent or {}
    if eventID ~= nil then
        DouNiuFuncEveSystem.tabEvent[eventID] = eventHandler
    end
end


--移除事件监听
function DouNiuFuncEveSystem.RemoveEventListener(eventID)
    if DouNiuFuncEveSystem.tabEvent ~= nil then
        DouNiuFuncEveSystem.tabEvent[eventID] = nil
    end
    
end

--清空事件监听
function DouNiuFuncEveSystem.ClearEventListener(eventID, eventHandler)
    DouNiuFuncEveSystem.tabEvent = {}
end

--派发事件监听
function DouNiuFuncEveSystem.FireEventListener(eventID, data)
    if DouNiuFuncEveSystem.tabEvent ~= nil and DouNiuFuncEveSystem.tabEvent[eventID] ~= nil then
        DouNiuFuncEveSystem.tabEvent[eventID](data)
    else
        print("DouNiuFuncEveSystem没找到对应的消息监听函数， 消息ID = " .. eventID)
    end
end

--派发普通事件
--[[
eventHandler格式
    {name="",uniquetag="",param={}}
]]
function DouNiuFuncEveSystem.FireNormalEventListener(data)
    local eventID = douniu_static_data.Event.NORMAL.id
    DouNiuFuncEveSystem.FireEventListener(eventID, data)
end

--派发携程事件
--[[
eventHandler格式
    --函数  或者 gamecontrol的函数名称
]]
function DouNiuFuncEveSystem.FireCoroutineEventListener(data)
    local eventID = douniu_static_data.Event.COROUTINE.id
    DouNiuFuncEveSystem.FireEventListener(eventID, data)
end
