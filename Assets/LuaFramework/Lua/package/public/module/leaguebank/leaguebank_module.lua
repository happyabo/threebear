local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueBankModule = class("LeagueBankModule", ModuleBase)
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local stringutil = require('util.string_util')
local HelpFun = HelpFun

function LeagueBankModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguebank_view", "leaguebank_model", ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueBankModule:on_module_inited()
    for i = 1, #self.view.ToggleItemList do
        self.view.ToggleItemList[i].onValueChanged:AddListener(
            function(state)
                ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
                self.view:ShowListPanel(i)
                if i ~= 3 then
                    self.view:RestPassInput()
                end
                if i == 2 then
                    self.showindex = i
                    self:FreshBankRecord(  )
                end
                if i == 4 then
                    self.showindex = i
                    self:FreshZSList(  )
                end
            end
        )
    end
end

-- 绑定module层的交互事件
function LeagueBankModule:on_module_event_bind()
    self.view.LoopVerticalScrollRect.onEventCreateFn = function( obj,index )
		return self:CreateMesageUI(obj,index)		
	end
    self.view.zsLoopVerticalScrollRect.onEventCreateFn = function( obj,index )
        return self:ZSCreateMesageUI(obj,index)       
    end
    self:subscibe_package_event(
        "Event_LeagueBank_Update",
        function(eventHead, eventData) --刷新玩家信息
            self:GetBankInfo()
        end
    )
    
    self:subscibe_package_event(
        "Event_UpdateGold",
        function(eventHead, eventData) --刷新玩家信息
            self:GetBankInfo()
        end
    )

    self:subscibe_package_event(
        "Event_FreshZSList",
        function(eventHead, eventData) --刷新玩家信息
            self:FreshZSList()
        end
    )
    
end

-- 绑定Model层事件，模块内交互
function LeagueBankModule:on_model_event_bind()
end

function LeagueBankModule:on_show()

    --未绑定手机 跳转绑定手机页面 --测试时 先取消功能
    -- if self.modelData.userInfo.mobile == nil or self.modelData.userInfo.mobile == "" then
    --     ModuleCache.ModuleManager.hide_module("public", "leaguebank")
    --     ModuleCache.ModuleManager.show_module("public", "tiephone")
    --     ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~请您先绑定手机喔~")
    --     return
    -- end
    self.view.LoopVerticalScrollRect:SetDataCount(0)
    self.view.zsLoopVerticalScrollRect:SetDataCount(0)
    self.view:IconShowState(false)

    self.page = self.page or 0
    self.bankrecordList = self.bankrecordList or {}
    self.requestFlag = true

    self.requestZSFlag = true
    self.pagezs = 0
    self.zsrecordList = {}

    self.bagGold = 0
    self.bankGold = 0

    self.view:ShowPlayerInfo(self.modelData.userInfo)

    self:GetBankInfo()
    if self.view.ToggleItemList[1] ~= nil then
        self.view.ToggleItemList[1].isOn = true
    end
end

function LeagueBankModule:FreshBankRecord( ... )
    self.page = 0
    --self.bankrecordList = {}
    self.requestFlag = true
    self:GetBankRecord()
end


function LeagueBankModule:FreshZSList( ... )
    self.requestZSFlag = true
    self.pagezs = 0
    --self.zsrecordList = {}
    self:GetZSRecord()
end

function LeagueBankModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        ModuleCache.ModuleManager.hide_module("public", "leaguebank")
    elseif obj == self.view.depositButton then
        local data = {}
        data.index = 1
        ModuleCache.ModuleManager.show_module("public", "leaguesafebox", data)
    elseif obj == self.view.fetchbankButton then
        local data = {}
        data.index = 2
        ModuleCache.ModuleManager.show_module("public", "leaguebankcode", data)
        
    elseif obj == self.view.surePassButton then
        self:ChangePassword()
    elseif obj == self.view.goldButton then
        ModuleCache.ModuleManager.show_module("public", "lgoldlog")
    elseif obj == self.view.zengsongBtn then
        local mingold = BasicSettings.sendgold_restgold + BasicSettings.sendgold_mingold
        if self.bagGold < mingold then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("携带金币必须大于"..mingold)
            return
        end
        local data = {}
        data.bagGold = self.bagGold-self.bagGold%0.01
        data.bankGold= self.bankGold-self.bankGold%0.01
        ModuleCache.ModuleManager.show_module("public", "leaguegivegold", data)
    elseif obj == self.view.fcodeBtn then
        ModuleCache.ModuleManager.show_module('public', 'leaguebankrepassd')
    end
end

function LeagueBankModule:ChangePassword()
    local oldpwd = self.view.oldpassInput.text
    local newpwd = self.view.newpassInput.text
    local newpwd2 = self.view.snewpassInput.text

    if oldpwd ~= "" or newpwd ~= "" or newpwd2 ~= "" then
        local authParams = string.format("oldpwd=%s&newpwd=%s&newpwd2=%s", oldpwd, newpwd, newpwd2)
        Util.PutRestResult(
            "bank/resetpwd",
            authParams,
            function(ret)
                local msg = ModuleCache.Json.decode(ret)
                --HelpFun.LogMain("修改密码 " .. ret)
                
                self:OpreAfter(msg)
            end
        )
    else
        self.view:RestPassInput()
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请将信息填写完整!")
    end
end

function LeagueBankModule:OpreAfter(msg)
    if msg.error_info == nil then
        self.view:RestPassInput()
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.message)
        --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
    else
        self.view:RestPassInput()
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.error_info.message)
        --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
    end
end

function LeagueBankModule:GetBankRecord()
    if self.requestFlag then
        self.requestFlag = false
        local urlParams = string.format("pageindex=%s&pagesize=%s", self.page + 1, PB_Static_Data.LeagueBankRecordMaxCount)
        Util.GetRestResult("bank/operaterecord",nil,urlParams,"",function(ret)
            self.requestFlag = true
            local msg = ModuleCache.Json.decode(ret)
            if msg.error_info == nil then
                --HelpFun.LogMain(" 打印银行记录的东西 :   " .. stringutil.table2string(msg))
                if #msg.list > 0 then
                    self.page = msg.page
                    local count = #self.bankrecordList
                    for i = 1, #msg.list do
                        self.bankrecordList[(self.page-1)*PB_Static_Data.LeagueBankRecordMaxCount+ i] = msg.list[i]
                    end
            
                    self.view.LoopVerticalScrollRect:SetDataCount(#self.bankrecordList)

                end
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            end

            if msg.code==200 then
                if #self.bankrecordList > 0 then
                    self.view:IconShowState(false)
                else
                    self.view:IconShowState(true)
                end
            end
        end)
    end
end

--通知创建UI
function LeagueBankModule:CreateMesageUI(obj,index)
	if index + 1 == #self.bankrecordList then --到最后了
        self:GetBankRecord()
	end
	return self.view:ShowBankItemInfo(obj,self.bankrecordList[index + 1 ], index + 1)

end

--通知创建UI
function LeagueBankModule:ZSCreateMesageUI(obj,index)
    -- print("ZSCreateMesageUI index="..index)
    if index + 1 == #self.zsrecordList then --到最后了
        self:GetZSRecord()
    end
    return self.view:ShowZSRecordInfo(obj,self.zsrecordList[index + 1 ], index + 1)

end


function LeagueBankModule:GetBankInfo()
    Util.GetRestResult(
        "bank",nil,"","",
        function(ret)
            --HelpFun.LogMain("银行信息" .. ret)
            local BankInfo = ModuleCache.Json.decode(ret)

            local bagGold = 0
            local bankGold = 0
            if BankInfo.error_info == nil then
                bagGold = tonumber(BankInfo.bag)
                if bagGold == nil then
                    bagGold = 0
                end
                bankGold = tonumber(BankInfo.bank)
                if bankGold == nil then
                    bankGold = 0
                end

                self.view:ShowGold(bagGold, bankGold)

                self.bagGold = bagGold
                self.bankGold = bankGold
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(BankInfo.error_info.message, nil, nil, nil, "确 定")
            end
        end
    )
end

function LeagueBankModule:GetZSRecord( ... )
    if self.requestZSFlag then
        local urlParams = string.format("pageindex=%s&pagesize=%s", self.pagezs + 1, PB_Static_Data.LeagueBankRecordMaxCount)
        Util.GetRestResult("goldsenddetailrecord",nil,urlParams,"",function(ret)
            local msg = ModuleCache.Json.decode(ret)
            if msg.error_info == nil then
                --HelpFun.LogMain(" 打印赠送记录的东西 :   " .. stringutil.table2string(msg))
                if #msg.items > 0 then
                    -- print("GetZSRecord additem=")
                    self.pagezs = msg.page
                    local count = #self.zsrecordList
                    for i = 1, #msg.items do
                        self.zsrecordList[(self.pagezs-1)*PB_Static_Data.LeagueBankRecordMaxCount+ i] = msg.items[i]
                    end
            
                    --到最后一面了
                    if #msg.items ~= PB_Static_Data.LeagueBankRecordMaxCount then
                        self.requestZSFlag = false
                    end
                    self.view.zsLoopVerticalScrollRect:SetDataCount(#self.zsrecordList)
                else
                    self.requestZSFlag = false
                end
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            end
            if #self.zsrecordList > 0 then
                self.view:ZSIconShowState(false)
            else
                self.view:ZSIconShowState(true)
            end
        end)
    end
end

return LeagueBankModule
