local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local class = require("lib.middleclass")
local Model = require('core.mvvm.model_base')
---@class PaoHuZiTableBaseModel
local TableBaseModel = class('tablelBaseModel', Model)
local NetClientManager = ModuleCache.net.NetClientManager

function TableBaseModel:initialize(...)
    Model.initialize(self, ...)
end

return  TableBaseModel