local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class RecordModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local RecordModule = require('lib.middleclass')('BullFight.RecordModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local UnityEngine = UnityEngine

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")
local PB_Static_Data = require("package.public.model.pb_static_data")
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

function RecordModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'record_view', 'record_model', ...)
    self.view.module = self

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function RecordModule:on_module_inited()
        
end

-- 绑定module层的交互事件
function RecordModule:on_module_event_bind()

    self.view.ToggleItemScrollRect.onEventCreateFn = function( index )
        local item = self:CreateGameMesageUI(index)
        local itemToggle = ModuleCache.ComponentManager.GetComponent(item.gameObject,ComponentTypeName.Toggle)
        itemToggle.onValueChanged:AddListener(function(state)
            ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
            if state then
                self.gameindex = index + 1
                self.page = 0
                self.recordList = {}
                self.requestFlag = true
                self:GetGameRecord() 
            end
        end)
		return item		
    end

    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj, index )
		return self:CreateMesageUI(obj, index)		
    end
    
    
end

-- 绑定loginModel层事件，模块内交互
function RecordModule:on_model_event_bind()

end

function RecordModule:on_show()

    self.gameindex = 1
    self.gameList = {}
    local count = #self.gameList
    for i=1,#self.modelData.gameList.game do
        if self.modelData.gameList.game[i].status  == 0 then
            self.gameList[#self.gameList + 1] = self.modelData.gameList.game[i].gameid
        end
    end
    table.insert( self.gameList, 1, tonumber(-1) )

    self.view.ToggleItemScrollRect.totalCount = #self.gameList
    self.view.ToggleItemScrollRect:RefillCells()
    -- self:InitToggleListener()

    self.page = 0
    self.recordList = {}
    self.requestFlag = true


    self:GetGameRecord()

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)



end

function RecordModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton   then --
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "record")
        end,self.view.bgobj)
    elseif obj.transform.parent.parent.parent.gameObject == self.view.LoopVerticalScrollRect.gameObject then
        local index = tonumber(obj.transform.parent.name)
        if index ~= nil then
            if obj.name  == "historyBtn"  then
                local roomrealidText = GetComponentWithPath(obj.transform.parent.gameObject, "RoomNO/Text_id", ComponentTypeName.Text)
                local roomid = roomrealidText.text
                ModuleCache.ModuleManager.show_module("public", "recordpart",self.recordList[index])
            end
            
        end
    end

end

function RecordModule:GetGameRecord()
    if self.requestFlag then
        self.requestFlag = false
        local urlParams = string.format("pageindex=%s&pagesize=%s&gametype=%s&leagueid=%d&daytime=%s", 
            self.page + 1, 10,self.gameList[self.gameindex], self.view.selectLeagueID, self.view.selectData)
        Util.GetRestResult("combatgains",nil,urlParams,"",function(ret)
            self.requestFlag = true
            local needSetDataCount=false
            local msg = ModuleCache.Json.decode(ret)
            if msg.error_info == nil then
                --HelpFun.LogMain(" 打印回放记录的东西 :   " .. stringutil.vardump(msg))

                if #msg.logs > 0 then
                    self.page = self.page + 1
                    local count = #self.recordList
                    for i = 1, #msg.logs do
                        self.recordList[count + i] = msg.logs[i]
                    end
                    needSetDataCount=true            
                end
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            end
            if #self.recordList > 0 then
                self.view:IconShowState(false)
            else
                self.view:IconShowState(true)
            end
            if needSetDataCount then
                self.view.LoopVerticalScrollRect:SetDataCount(0)    --防止自动到下一页
                self.view.LoopVerticalScrollRect:SetDataCount(#self.recordList)
            end

        end)
    end
end

--通知创建UI
function RecordModule:CreateMesageUI(obj, index)
	if index + 1 == #self.recordList then --到最后了
        self:GetGameRecord()
	end
	return self.view:ShowRecordItemInfo(obj, self.recordList[index + 1 ], index + 1)
end

function RecordModule:CreateGameMesageUI(index)

	return self.view:ShowGameItemInfo(self.gameList[index + 1 ], index + 1)
end


return RecordModule
