local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local AppData = AppData
local class = require("lib.middleclass")
local Model = require('core.mvvm.model_base')
local ModuleEventBase = require('core.mvvm.module_event_base')
---@class TableManager
local TableManager = class('TableManager', Model)
local CSmartTimer = ModuleCache.SmartTimer.instance
local Net_Hall_Login = "Msg_Hall_Login"
local max_reconnect_game_server_times = 7
local Buffer = ModuleCache.net.Buffer
local Application = UnityEngine.Application
local Time = Time



TableManager:initialize("public")

return TableManager