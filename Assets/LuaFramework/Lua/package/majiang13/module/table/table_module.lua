
local class = require("lib.middleclass")

local packageHead = "package.majiang.module."
local ModuleBase = require("package.majiang.module.table." .. AppData.Game_Name ..  "." .. AppData.Game_Name .. "_module")
local TableModule = class("majiang.TableModule", ModuleBase)


return TableModule
