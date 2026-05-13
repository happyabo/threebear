






local NetClient = require("core.net.net_client")

local NetClientManager = {
    _clientDatas = {},
    _connectSubscriberData = {}
}


function NetClientManager.init_client(name)
    local netClient = NetClientManager._clientDatas[name]
    if not netClient then
        --HelpFun.LogMain("NetClientManager.init_client name:"..tostring(name))
        netClient = NetClient()
        netClient:init(name)
        NetClientManager._clientDatas[name] = netClient
    end
    return netClient
end

function NetClientManager.get_client(name)
    return NetClientManager._clientDatas[name]
end

function NetClientManager.connect_client(name, adress, port, connectEvent)
    local netClient = NetClientManager.get_client(name)
    if netClient == nil then
        HelpFun.LogMain("NetClientManagerconnect_client init_client name:"..tostring(name))
        netClient = NetClientManager.init_client(name)
    end
    netClient:connect(adress, port, connectEvent)
    NetClientManager._connectSubscriberData[netClient.name] = connectEvent
end

function NetClientManager.close(name)
    local netClient = NetClientManager._clientDatas[name]
    if netClient ~= nil then
        netClient:close()
        NetClientManager._clientDatas[name] = nil
    end
    return netClient
end


function NetClientManager.subscibe_connect_event(netClient, callback)
    NetClientManager._connectSubscriberData[netClient.name] = callback
end

function NetClientManager.unsubscibe_connect_event(netClient, callback)
    NetClientManager._connectSubscriberData[netClient.name] = callback
end


function NetClientManager.disconnect_all_client(applicationquit)
    for k, client in pairs(NetClientManager._clientDatas) do
        if client then
             UnityLogBlue("disconnect_all_client")
            client:clear_subscibe_connect_event()
            client:close(applicationquit)
        end
    end
    NetClientManager._clientDatas = {}
    NetClientManager._connectSubscriberData = {}
end

return NetClientManager