local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class RecordPartModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local RecordPartModule = require('lib.middleclass')('BullFight.RecordPartModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")
local PB_Static_Data = require("package.public.model.pb_static_data")

function RecordPartModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'recordpart_view', 'recordpart_model', ...)
    self.view.module = self
end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function RecordPartModule:on_module_inited()
    self.view.modelData = self.modelData
end

-- 绑定module层的交互事件
function RecordPartModule:on_module_event_bind()

    -- self.view.LoopVerticalScrollRect.onEventCreateFn = function( index )
	-- 	return self:CreateMesageUI(index)		
	-- end
end

function RecordPartModule:on_show(data)
    self.roomid = data.roomid
    self.data = data
    self.recordList = {}
    self:GetGameRecordPart()

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end

function RecordPartModule:on_hide()
self.view:ClearWnd()
end


function RecordPartModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton   then --
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "recordpart")
        end,
        self.view.bgobj)
    end
end

--获取战绩信息
function RecordPartModule:GetGameRecordPart()

    local urlParams = string.format("roomId=%s",self.roomid)
    local url = "combatgains/"..self.roomid
    if self.data and (self.data.gametype == Game_Data.GameID.DGN or self.data.gametype == Game_Data.GameID.MPQZ) then
        url = "combatgains/roundinfo"
        urlParams = string.format("roomid=%s&roundnum=%s",self.roomid, tostring(self.data.roundnumber))
    end
    UnityLogError("请求战绩信息：：："..self.roomid)

    Util.GetRestResult(url,nil,urlParams,"",function(ret)
        local msg = ModuleCache.Json.decode(ret)
        if msg.error_info == nil then

            if #msg.settlementlogs.settlementlog > 0 then
                local count = #self.recordList
                for i = 1, #msg.settlementlogs.settlementlog do
                    self.recordList[count + i] = msg.settlementlogs.settlementlog[i]
                end

                self.view:SetHasRecordPart(true)

                ModuleCache.FunctionManager.DestroyChildren(self.view.gamerecordParent)
                for i=1, #self.recordList do
                    self:CreateMesageUI(i-1)
                end
            else
                self.view:SetHasRecordPart(false)
            end
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
        end
    end)
end

--通知创建UI
function RecordPartModule:CreateMesageUI(index)
    --设置总体的输赢
    self.view:SetCountWinLost(self.recordList)
    local nCount = #self.recordList
    local trunIndex = nCount - index
    return self.view:ShowRecordItemInfo(self.recordList[trunIndex], index + 1,self.data.subgameid)
    
end


return RecordPartModule
