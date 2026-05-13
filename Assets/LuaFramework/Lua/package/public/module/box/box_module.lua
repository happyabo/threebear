local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class BoxModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local BoxModule = require('lib.middleclass')('BullFight.BoxModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function BoxModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'box_view', 'box_model', ...)


    --关闭多点触控
    UnityEngine.Input.multiTouchEnabled = false

    
end

function BoxModule:on_show(state)
    self.state = state
    self.bagGold = 0
    self.bankGold = 0
    self:GetBankInfo()

    if self.modelData.soundFlag.IsPlayBXX == false then
        ModuleCache.SoundManager.play_sound("public", "public/sound/baoxianxiang_enter.bytes", "baoxianxiang_enter")
        self.modelData.soundFlag.IsPlayBXX = true
    end

end


function BoxModule:GetBankInfo()

    Util.GetRestResult("bank", nil, "", "", function(ret)
        --HelpFun.LogMain("银行信息" .. ret)
        local BankInfo = ModuleCache.Json.decode(ret)

        if BankInfo.error_info == nil then
           local bagGold = tonumber(BankInfo.bag)
           if bagGold ~= nil then
                self.bagGold = bagGold
           end
           local bankGold = tonumber(BankInfo.bank)
           if bankGold ~= nil then
                self.bankGold = bankGold
           end

           self.view:ShowGold(self.bagGold, self.bankGold)
           self:ShowUISate()
           --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("热更代码", nil, nil, nil, "确 定")
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(BankInfo.error_info.message, nil, nil, nil, "确 定")
        end
       
    end)

end



-- 模块初始化完成回调，包含了view，loginModel初始化完成
function BoxModule:on_module_inited()

    self.view.saveToggle.onValueChanged:AddListener(
    function(state)
        self:OnModleChange(state)
    end)

    self.view.operationNumberSlider.onValueChanged:AddListener(
        function(value)
            self:OnSliderChange(value)
        end)

    self.view.operationNumberInputField.onValueChanged:AddListener(
        function(str)
            self:OnInputFieldChange(str)
        end)

end

-- 绑定module层的交互事件
function BoxModule:on_module_event_bind()
end

-- 绑定loginModel层事件，模块内交互
function BoxModule:on_model_event_bind()

end


function BoxModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    
    if obj == self.view.closeButon.gameObject then --
        ModuleCache.ModuleManager.hide_module('public', 'box')
    elseif obj == self.view.confirmButon then
        self:ConfirmBt_Event()
    elseif obj == self.view.sureButton then
        self:SureBt_Event()
    elseif obj == self.view.maxButton then
        self.view:ShowMaxValue(self.bagGold, self.bankGold)
    elseif obj == self.view.clearButton then
        self.view:Clear()
    end
end



function BoxModule:OnSliderChange(value)
    --HelpFun.LogMain(value)
    local showValue = nil
    if self.view.saveToggle.isOn then
         showValue = value * self.bagGold
    else
         showValue = value * self.bankGold
    end
    self.view.operationNumberInputField.text =   tostring(showValue - showValue % 0.01)
end

function BoxModule:OnInputFieldChange(str)
    --HelpFun.LogMain(str)
    local number = tonumber(str)
    if number == nil or number <= 0 then
        self.view:Clear()
    else
        local currentValue = nil
        local p = nil
        if self.view.saveToggle.isOn then
           if number >= self.bagGold then
                currentValue = self.bagGold
                self.view.operationNumberInputField.text = tostring(self.bagGold)
           else
             currentValue = number
           end
           p = currentValue / self.bagGold
       else
           if number >= self.bankGold then
              currentValue = self.bankGold
              self.view.operationNumberInputField.text = tostring(self.bankGold)
            else
                currentValue = number
            end
            p = currentValue / self.bankGold
       end
       
       self.view.operationNumberSlider.onValueChanged:RemoveAllListeners()
       self.view.operationNumberSlider.value = p
       self.view.operationNumberSlider.onValueChanged:AddListener(
        function(value)
            self:OnSliderChange(value)
        end)
    end
end


function BoxModule:OnModleChange( state )
    if state then
        self.view.operationText.text = "存入"
        self.view.btnText.text = "存款"
        
    else
        self.view.operationText.text = "取出"
        self.view.btnText.text = "取款"
    end

    self:ShowUISate()
end

function BoxModule:ShowUISate( )
    if self.view.saveToggle.isOn then
        self.view.operationNumberSlider.interactable = self.bagGold > 0 and true or false
        self.view.operationNumberInputField.interactable = self.bagGold > 0 and true  or false
        self.view.maxNumberButton.interactable = self.bagGold > 0 and true  or false
    else
        self.view.operationNumberSlider.interactable = self.bankGold > 0 and true  or false
        self.view.operationNumberInputField.interactable = self.bankGold> 0 and true  or false
        self.view.maxNumberButton.interactable = self.bankGold > 0 and true  or false
    end

    self.view:Clear()
end


function BoxModule:SureBt_Event(  )
    local number = tonumber(self.view.operationNumberInputField.text)
    if number ~= nil and number > 0 then
        if self.view.saveToggle.isOn then
            self:SaveGold(number)
        else
            self:GetGold(number)
        end
    else
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("没有设置正确的存取金额", nil, nil, nil, "确 定")
    end
end


function BoxModule:SaveGold(number)
    local authParams = string.format("value=%s", number)
    Util.PostRestResult("bank/putbank", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("存钱 " .. ret)
        self:OpreAfter(msg)
    end)
end


function BoxModule:GetGold(number)
    local authParams = string.format("value=%s&password=", number)
    Util.PostRestResult("bank/takeout", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("取钱 " .. ret)
        self:OpreAfter(msg)
    end)
end


function BoxModule:OpreAfter(msg)
    if msg.error_info == nil then
        self:GetBankInfo()
        ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")

        if self.state == 1 then
            self:dispatch_package_event("Event_UpdatePlayer", "")
        else
            
            self:dispatch_package_event("Event_ReloadUserInfo", "")
        end

     else
         ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
     end
end

return BoxModule
