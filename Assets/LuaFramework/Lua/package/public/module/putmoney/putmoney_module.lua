local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class PutMoneyModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local PutMoneyModule = require('lib.middleclass')('BullFight.PutMoneyModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function PutMoneyModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'putmoney_view', 'putmoney_model', ...)


    
end

function PutMoneyModule:on_show()
    self.bindAlipay = ""
    self.bindkBank = ""
    self.gold = tonumber(self.modelData.userInfo.goldyb)
    self.minPut = tonumber(BasicSettings.ybmod_extract_min)
    self:GetBindInfo(0)
    self:GetBindInfo(1)
    self:InitPutMode()
    self:ShowModel()
    self.view:ShowButonSate(self.gold)

    if self.modelData.soundFlag.IsPlayDH == false then
        ModuleCache.SoundManager.play_sound("public", "public/sound/duihuan_enter.bytes", "duihuan_enter")
        self.modelData.soundFlag.IsPlayDH = true
    end
    
end


function PutMoneyModule:InitPutMode()
    
    self.view.bankToggle.isOn = true
    self.view.alipayToggle.isOn = false

    if BasicSettings.enableAlipay == "false" then
        self.view.alipayToggle.gameObject:SetActive(false)
    end

    if BasicSettings.enableBankpay == "false" then
        self.view.bankToggle.isOn = false
        self.view.alipayToggle.isOn = true
        self.view.bankToggle.gameObject:SetActive(false)
    end

    
    if BasicSettings.enableAlipay == "false" and  BasicSettings.enableBankpay == "false" then
        ModuleCache.ModuleManager.hide_module('public', 'putmoney')
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("暂无兑换通道!", nil, nil, nil, "确 定")
    end
end

function PutMoneyModule:ShowModel( )
    self.view.tipText.text = "<color=#FF0000>提现的最小金额不能低于" .. BasicSettings.ybmod_extract_min .. "元。</color>提现五分钟到账，提现前确认绑定的"
     ..  (self.view.alipayToggle.isOn and "支付宝" or "银行卡") .. "账号准确无误，提现收取提现金额2%的手续费。"
                            

    if self.view.alipayToggle.isOn then
        self.view:ShowBindState(self.bindAlipay == "" and 1 or 2)
        self.view:ShowImageState(self.bindAlipay == "" and 3 or 4)
    else
        self.view:ShowBindState(self.bindkBank == "" and 1 or 2)
        self.view:ShowImageState(self.bindkBank == "" and 1 or 2)
    end
end

function PutMoneyModule:GetBindInfo(bindType)

    local parm = string.format("type=%s", bindType)
    Util.GetRestResult("yb.bind", nil, parm, "", function(ret)
        --HelpFun.LogMain("绑定信息" .. ret)
        local bindInfo = ModuleCache.Json.decode(ret)

        if bindInfo.error_info == nil then
            if bindInfo.type == "1" then
                self.bindAlipay = bindInfo.account
            else
                self.bindkBank = bindInfo.account
            end

            self:ShowModel()
        end
    end)

end



-- 模块初始化完成回调，包含了view，loginModel初始化完成
function PutMoneyModule:on_module_inited()

    self.view.bankToggle.onValueChanged:AddListener(
    function(state)
        self:ShowModel()
    end)

    self.view.numberSlider.onValueChanged:AddListener(
        function(value)
            self:OnSliderChange(value)
        end)

    self.view.numberInputField.onEndEdit:AddListener(
        function(str)
            self:OnInputFieldChange(str)
        end)

    self.view.recordScrollbar.onValueChanged:AddListener(
        function(value)
            if value <= 0 then
                self:GetRecordList()
            end
        end
    )
end

-- 绑定module层的交互事件
function PutMoneyModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function PutMoneyModule:on_model_event_bind()

end


function PutMoneyModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    
    if obj == self.view.closeButon1 or obj == self.view.closeButon2 then --
       self:Close()
    elseif obj == self.view.maxButton  then
        self:OnInputFieldChange(self.modelData.userInfo.goldyb)
    elseif obj == self.view.confirmButton  then
        self:SureBt_Event()
    elseif obj == self.view.bindAlipayCloseButton  then
        self.view:ShowBindAlipayPanel(false)
    elseif obj == self.view.bindButton  then
       self:OpenBindPanle()
    elseif obj == self.view.bindAlipaySureButon  then
        self:BindAlipayBt_Event()
    elseif obj == self.view.logButton  then
        self:RecordBt_Event()
    elseif obj == self.view.recordCloseButton  then
        self.view:ShowRecordPanel(false)
    end
    
end

function PutMoneyModule:Close(  )
    ModuleCache.ModuleManager.hide_module('public', 'putmoney')
    self:dispatch_package_event("Event_HallState", "")
end

function PutMoneyModule:OnSliderChange(value)
    --HelpFun.LogMain(value)
    local showValue = nil
    showValue = value * self.gold
    self.view.numberInputField.text =  tostring(math.floor(showValue / self.minPut) * self.minPut)
end

function PutMoneyModule:OnInputFieldChange(str)
    --HelpFun.LogMain(str)
    local number = tonumber(str)
    local p = nil
    if number == nil or number <= 0 then
       p = 0
       self.view.numberInputField.text = "0"
    else
        local currentValue = nil
        if number >= self.gold then
            currentValue = self.gold
       else
            currentValue = number
       end

       p = currentValue / self.gold
       currentValue = currentValue - currentValue % self.minPut
       self.view.numberInputField.text = tostring(currentValue)
    end
    self.view.numberSlider.onValueChanged:RemoveAllListeners()
    self.view.numberSlider.value = p
    self.view.numberSlider.onValueChanged:AddListener(
     function(value)
         self:OnSliderChange(value)
     end)
end




function PutMoneyModule:SureBt_Event(  )
    
    if self.view.alipayToggle.isOn then
        if self.bindAlipay == "" then
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请先绑定支付宝!", nil, nil, nil, "确 定")
            return 
        end
    else
        if self.bindkBank == "" then
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请先绑定银行卡!", nil, nil, nil, "确 定")
            return 
        end
    end

    local type = self.view.alipayToggle.isOn and 1 or 0
    local number = tonumber(self.view.numberInputField.text)
    if number ~= nil and number > 0 then
        local authParams = string.format("value=%s&type=%s", self.view.numberInputField.text, type)
        Util.PostRestResult("yb.extract", authParams, 3000, function(ret)
            local msg = ModuleCache.Json.decode(ret)
            if msg.error_info == nil then
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
                
                --刷新界面
                self:dispatch_package_event("Event_UpdatePlayer", "")
                self:Close()
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            end
    
        end)
    else
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请输入正确的提取数量!", nil, nil, nil, "确 定")
    end

end


function PutMoneyModule:OpenBindPanle ()
    if self.view.alipayToggle.isOn then
        self.view:ShowBindAlipayPanel(true)
    end
end

function PutMoneyModule:BindAlipayBt_Event(  )
    if self.view.bindAlipayNameInputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请输入姓名!", nil, nil, nil, "确 定")
        return
    end

    if self.view.bindAlipayCardInputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请输入支付宝账号!", nil, nil, nil, "确 定")
        return
    end

    local authParams = string.format("realname=%s&account=%s", self.view.bindAlipayNameInputField.text, self.view.bindAlipayCardInputField.text)
    Util.PostRestResult("user.alipayinfo", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        if msg.error_info == nil then
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
            
            self:GetBindInfo(1)
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
        end

    end)
end


function PutMoneyModule:RecordBt_Event()
    self.currentPage = 1
    self.allCount = 1
    self.view:HideAllRecordList()
    self:GetRecordList()
    self.view:ShowRecordPanel(true)
end

function PutMoneyModule:GetRecordList(  )
    local parm = string.format("pageindex=%s&pagesize=%s", self.currentPage, 10)
    Util.GetRestResult("yb.exchangerecord", nil, parm, "", function(ret)
        --HelpFun.LogMain("记录" .. ret)
        local recordInfo = ModuleCache.Json.decode(ret)

        if recordInfo.error_info == nil then
            if #recordInfo.list > 0 then
                self.currentPage = self.currentPage + 1
                for i = 1, #recordInfo.list do
                    self.view:ShowRecordList(recordInfo.list[i], self.allCount)
                    self.allCount = self.allCount + 1
                end
            end
        end
    end)
end

return PutMoneyModule
