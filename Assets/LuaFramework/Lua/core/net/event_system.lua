--此模块用来监听与派发事件

EventSystem = {}
EventSystem.tabEvent = {}

--添加事件监听
function EventSystem.AddEventListener(eventID, eventHandler)
    EventSystem.tabEvent = EventSystem.tabEvent or {}
    if eventID ~= nil then
        EventSystem.tabEvent[eventID] = eventHandler
    end
end

--移除事件监听
function EventSystem.RemoveEventListener(eventID)
    if EventSystem.tabEvent ~= nil then
        EventSystem.tabEvent[eventID] = nil
    end
    
end

--清空事件监听
function EventSystem.ClearEventListener(eventID, eventHandler)
    EventSystem.tabEvent = {}
end

--派发事件监听
function EventSystem.FireEventListener(eventID, data)
    if EventSystem.tabEvent ~= nil and EventSystem.tabEvent[eventID] ~= nil then
        EventSystem.tabEvent[eventID](data)
    else
        print("没找到对应的消息监听函数， 消息ID = " .. eventID)
    end
end