local class = require('lib.middleclass')

local ModuleCache = ModuleCache
local Buffer = ModuleCache.net.Buffer
--local CNetworkManager = ModuleCache.net.NetworkManager
local NetMsgHandler = require('core.net.net_msg_handler')
local CSmartTimer = ModuleCache.SmartTimer.instance
local Time = Time
local ApplicationEvent = ApplicationEvent
local GameWebSocketClient = ModuleCache.net.GameWebSocketClient
local NetworkClient = LuaBridge.NetworkClient
require("package.public.ClientSeverTestMng")

-- 类名
local NetClient = class("NetClient")
---@class NetClient

-- 连接间隔时间
local connectIntervalTime = 2
--自循环间隔时间（秒）
local updateIntervalTime = 0.5
--超时检测（秒）
local ConnectTimeOut = 8

function NetClient:initNetCMD()
    self.needreconnect = false --是否强制用新配置重新连接
    self.needclose = false --是否需要关闭
end

-- 初始化init
function NetClient:init(name, msgProtocolType)
    --HelpFun.LogMain("NetClient:init name="..tostring(name))
    local client = NetworkClient.New(name);
    self.client = client
    self.name = name                -- 名字
    self.connectTime = 0            --连接次数
    self.connectSubscriber = {}     -- 连接事件
    self.msgSubscriberDatas = {}    -- 消息订阅
    self.msgProtocolType = msgProtocolType    -- 协议的类型
    self.lastConnecTime = self.lastConnecTime or 0
    self._appLoseFocus = false
    self.host = ""
    self.port = 0
    self.onConnectSucc = nil
    self.isConnecting = false
    self.clientConnected = false

    client.onEventChangeFn = function(state, errorCode, errorMsg)
        -- print(state, errorCode, errorMsg)
        self:handle_connect_event(state)
    end
    client.onReceiveMessageFn = function(msgBuffer)
        -- 郁闷，在TCP的协议中，有可能会出现能收包，但不能发包的情况。所以刷新时间需要以心跳为准
        -- 比如有一种情况，在打牌中，我已经不能
        self.lastReceivePackTime = Time.realtimeSinceStartup
        --NetMsgHandler.handle_net_message_pack(self.name, msgBuffer)
        PBEventSystem.FireEventListener(msgBuffer.nMsgID, msgBuffer.dataBuffer)
    end

    self:initNetCMD()
    -- 自循环逻辑 0.5秒执行一次
    self.updateTimeId = CSmartTimer:Subscribe(updateIntervalTime, false, 1):OnComplete(function(t)
        self:client_update()
    end).id
end


function NetClient._updatedo( self )
   if self.needclose then
        --需要关闭连接
        self:_close()
        return
    elseif self.needreconnect then
        self:_close() --先关闭连接
        self:_connect_server(self.host, self.port)
    else

        if self.isConnecting then

            local now = Time.realtimeSinceStartup
            local dec = now - self.lastConnecTime
            --HelpFun.LogMain("ConnectTimeOut="..tostring(ConnectTimeOut).."dec="..tostring(dec))
            if dec > ConnectTimeOut then
                --连接超时 --发起重连
                if not self.clientConnected then
                    --HelpFun.LogMain('connect check not clientConnected --------')
                    self:_connect_server(self.host, self.port)
                end
            end
        end
    end
end

function NetClient:client_update()
    -- --HelpFun.LogMain("NetClient:client_update start")
    
    --执行update
    pcall(NetClient._updatedo, self)

    --处理一次后重置状态
    self:initNetCMD()

    -- --HelpFun.LogMain("NetClient:client_update add updateTimeId")
    self.updateTimeId = CSmartTimer:Subscribe(updateIntervalTime, false, 1):OnComplete(function(t)
        self:client_update()
    end).id
end


function NetClient:close( applicationquit )
    UnityLogBlue("NetClient:close")
    if applicationquit then
        --进程退出了 直接执行
        self:_close()
    else
        self.needclose = true
    end

end

--连接网络，带有连接间隔的判断。因为在断线重连的时候，网络出于不可用时一连接就会触发错误。所以连接需要带有一定延时
function NetClient:connect(host, port, onConnectSucc)
    self.host = host
    self.port = port
    self.onConnectSucc = onConnectSucc

    self.needreconnect = true
    ModuleCache.ModuleManager.show_module("public", "lwaiting")
end

function NetClient:_connect_server(host, port)
    self.clientConnected=false
    self.isConnecting = true
    self.lastConnecTime = Time.realtimeSinceStartup
    --HelpFun.LogMain('connect -'..tostring(host) .. ":" .. tostring(port))
    ModuleCache.ModuleManager.show_module("public", "lwaiting")
    self.client:Disconnect()        --连接之前 先断开
    self.client:Connect(host, port)
end

-- 主动断线关闭，会抛出错误信息
function NetClient:disconnect()
    -- if self._appLoseFocus then
    --     self.lastConnecTime = Time.realtimeSinceStartup + 0.7
    -- else
    --     -- 暂时性的延迟关闭，加这个判断因为Android长时间后台运行再激活是，有可能触发ANR卡顿
    --     if self.lastConnecTime < Time.realtimeSinceStartup then
    --         self.lastConnecTime = Time.realtimeSinceStartup
    --     end
    -- end

    self.clientConnected = false
    -- 郁闷，之前的本地代码是先抛出异常，再清空关闭Close，就会出现问题。所以现在Lua代码中处理
    -- self.client:ForceDisconnect(false)
    --HelpFun.LogMain("NetClient:disconnect()")
    self.client:Disconnect()
    self:handle_connect_event("ConnectError")
end

-- 直接关闭不会有抛出异常
function NetClient:_close(notTriggerCloseEvent)
    --HelpFun.LogMain("NetClient:_close")
    --HelpFun.LogMain(debug.traceback())
    if self.client and self.clientConnected then
        if not notTriggerCloseEvent then
            self:handle_connect_event("Closed")
        end
        --HelpFun.LogMain("NetClient:_close()")
        self.client:Disconnect()
    end

    self:_clearStatus()

    ModuleCache.ModuleManager.hide_module("public", "lwaiting")
end

--[[
清除网络状态
]]
function NetClient:_clearStatus( ... )
    self.clientConnected=false
    self.isConnecting = false
    self.lastConnecTime = 0
    self:initNetCMD()
end

-- 给服务器发送数据，data为pbc数据
function NetClient:send_msg(proData, messageID)
    if ClientSeverTestMng.SendPBData(tonumber(messageID))then
    else
        local mid =  tonumber(messageID)
        local pb_data = proData:SerializeToString()
        self.client:SendPkg(pb_data, mid)
        print("茶楼发送消息 id = " .. messageID)
    end
end

--给服务器发送数据 不是PB包
function NetClient:send_msg_no_pb(Data, messageID)
    self.client:SendPkg(Data, messageID)
end

-- 添加连接事件监听，只有唯一的一个监听者
function NetClient:subscibe_connect_event(fun)
    self.connectSubscriber = fun
--    local data = self.connectSubscriber
--    data[#data + 1] = fun
--    print_table(data, "subscibe_connect_event")
end

-- 取消订阅连接事件监听
function NetClient:clear_subscibe_connect_event()
    self.connectSubscriber = nil
end


-- 销毁
function NetClient:destroy()
    --HelpFun.LogMain("NetClient:destroy")
    self.client.onEventChangeFn = nil
    self.client.onReceiveMessageFn = nil
    self.client = nil
    self.name = nil
    self.connectSubscriber = nil
    self.msgSubscriberDatas = nil
    self:_close()
end

-- 服务器状态改变
-- Closed               网络关闭
-- Connecting           网络正在连接
-- Connected            网络已经连接
-- Disconnected         网络断线，上一次状态为连接状态
-- ConnectingTimeout    网络连接超时
-- Error                网络连接错误
-- DnsParseError        DNS解析错误。有可能是网络无法连接
-- DnsParseTimeout      DNS解析超时。网络状态不太好
function NetClient:handle_connect_event(state)
    --HelpFun.LogMain('handle_connect_event --------'..tostring(state))
    -- self.isConnecting = false
    -- 清空事件回调
    if state == "ConnectError" then
        -- self.client:CloseWebSocket()
    end

    local lastState = self.state
    if lastState == "Connected" and state == "ConnectError" then
        -- self.lastConnecTime = Time.realtimeSinceStartup - 0.8
        state = "Disconnected"
    end


    --HelpFun.LogMain('handle_connect_event self.connectTimeId='..tostring(self.connectTimeId))
    
    self.state = state
    if state == "Connected" then
        --HelpFun.LogMain('handle_connect_event 222222222222222')
        self.clientConnected = true
        self.isConnecting = false
        ModuleCache.ModuleManager.hide_module("public", "lwaiting")

        self.lastReceivePackTime = Time.realtimeSinceStartup
        if self.onConnectSucc ~= nil then
            --HelpFun.LogMain('handle_connect_event onConnectSucc')
            self:onConnectSucc()
        end
    else
        self.clientConnected = false
    end
end

--发送心跳
function NetClient:HeartBeat()
    
end

return NetClient