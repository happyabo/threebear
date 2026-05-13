
local class = require("lib.middleclass")
local Model = require("core.mvvm.model_base")
-- ==========================================================================
local json = require("cjson")
local login_Request_Data = require('package.public.model.Login_Request_Data')
--local pbData = require('package.public.model.net.loginMessage_pb')
--local Room_Request_Data = require('package.public.model.Room_Request_Data')


local ModuleCache = ModuleCache

--- @class LeagueMainModel : Model
local LeagueMainModel = class("LeagueMainModel", Model)
local Util = Util

function LeagueMainModel:initialize(...)
    Model.initialize(self, ...)
end


return LeagueMainModel