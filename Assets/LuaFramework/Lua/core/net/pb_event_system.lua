--此模块用来监听与派发事件

PBEventSystem = {}
PBEventSystem.tabEvent = {}

--添加事件监听
function PBEventSystem.AddEventListener(eventID, eventHandler)
    PBEventSystem.tabEvent = PBEventSystem.tabEvent or {}
    if eventID ~= nil then
        PBEventSystem.tabEvent[eventID] = eventHandler
    end
end

--移除事件监听
function PBEventSystem.RemoveEventListener(eventID)
    if PBEventSystem.tabEvent ~= nil then
        PBEventSystem.tabEvent[eventID] = nil
    end
    
end

--清空事件监听
function PBEventSystem.ClearEventListener(eventID, eventHandler)
    PBEventSystem.tabEvent = {}
end

--派发事件监听
function PBEventSystem.FireEventListener(eventID, data)
    if PBEventSystem.tabEvent ~= nil and PBEventSystem.tabEvent[eventID] ~= nil then
        if eventID ~= 0 then    --心跳消息不管
            print("派发消息, 消息ID = " .. eventID)
        end
        
        PBEventSystem.tabEvent[eventID](data)
    else
        print("PB没找到对应的消息监听函数， 消息ID = " .. eventID)
    end
end