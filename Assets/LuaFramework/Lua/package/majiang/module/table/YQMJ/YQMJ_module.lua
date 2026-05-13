local class = require("lib.middleclass")
local packageHead = "package.majiang.module."
local ModuleBase = require(packageHead .. "tablebase.tablebase_module")
local TableModule = class("majiang.TableModule", ModuleBase)

function TableModule:initialize(...)
    local viewPath = AppData.Game_Name .. "." .. AppData.Game_Name .. "_view"
    local modelPath = AppData.Game_Name .. "." .. AppData.Game_Name .. "_model"
    ModuleBase.initialize(self, viewPath, modelPath, ...)
end

function TableModule:InitEx( )
    EventSystem.AddEventListener(2116, handler(self, self.SamllSummary_Cast))      --小结算
    EventSystem.AddEventListener(2110, handler(self, self.PlayHuAni_Cast))      --小结算
end

function TableModule:SamllSummary_Cast(msg)
    local data = ModuleCache.Json.decode(msg)
    self.samllSummary = ModuleCache.ModuleManager.show_module("majiang", "smallsummary_yqmj", data)
    self.view.OperatControl:Show(false)
end

function TableModule:PlayHuAni_Cast(msg)
    local data = ModuleCache.Json.decode(msg)
    self.view:PlayHuAni(data)
end

function TableModule:Licensing_Cast(msg)
    ModuleBase.Licensing_Cast(self, msg)

    local data = ModuleCache.Json.decode(msg)

    --财神牌背景加宽 显示杠头牌  showCardCode  247
    if data.mammonCardCode ~= nil and type(data.mammonCardCode) == "string" and data.mammonCardCode ~= "" then
        self.view.cardGangtou:SetData(data.showCardCode)
        self.view.cardGangtou:Show(true)
    end
    
end

return TableModule
