local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueSafeBoxModule = class("LeagueSafeBoxModule", ModuleBase)
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeagueSafeBoxModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguesafebox_view", "leaguesafebox_model", ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueSafeBoxModule:on_module_inited()
    -- 存入
    self.view.depositSlider.onValueChanged:AddListener(function(value)
        self:OnDepositSliderChange(value)
    end)

    self.view.depositInput.onValueChanged:AddListener(function(str)
        self:OnDepositInputFieldChange(str)
    end)

    self.view.fetchSlider.onValueChanged:AddListener(function(value)
        self:OnFetchSliderChange(value)
    end)

    self.view.fetchInput.onValueChanged:AddListener(function(str)
        self:OnFetchInputFieldChange(str)
    end)

end

-- 绑定module层的交互事件
function LeagueSafeBoxModule:on_module_event_bind()
end

-- 绑定Model层事件，模块内交互
function LeagueSafeBoxModule:on_model_event_bind()
end

function LeagueSafeBoxModule:on_end_drag(obj, arg)
    -- if obj == self.view.depositSlider.gameObject then
    --     self:OnDepositSliderChange(self.view.depositSlider.value)
    -- elseif obj == self.view.fetchSlider.gameObject then
    --     self:OnFetchSliderChange(self.view.fetchSlider.value)
    -- end
end

function LeagueSafeBoxModule:on_show(data)
    self.index = data.index
    self.pass = data.pass
    self.view:ShowListPanel(self.index)

    self.bagGold = 0
    self.bankGold = 0

    self:GetBankInfo()

    DOTweenTool.UIOpenShake(self.view.root.transform, function()
    end, self.view.bgobj)
end

function LeagueSafeBoxModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        self.view:Clear(self.index)
        DOTweenTool.UICloseShake(self.view.root.transform, function()
            ModuleCache.ModuleManager.hide_module("public", "leaguesafebox")
        end, self.view.bgobj)
    elseif obj == self.view.depositCunrnButton then
        self:SaveGold()
    elseif obj == self.view.fetchCunrnButton then
        self:GetGold()
    end
end

function LeagueSafeBoxModule:GetBankInfo()
    Util.GetRestResult("bank", nil, "", "", function(ret)
        -- HelpFun.LogMain("银行信息" .. ret)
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

            self.view:ShowGold(self.bagGold, self.bankGold, self.index)
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(BankInfo.error_info.message,
                nil, nil, nil, "确 定")
        end
    end)
end

function LeagueSafeBoxModule:OnDepositSliderChange(value)
    local showValue = nil

    -- --HelpFun.LogMain("value="..tostring(value)..",self.bagGold="..tostring(self.bagGold))

    showValue = value * (self.bagGold - self.bagGold % 1)

    showValue = math.floor(showValue - showValue % 0.01)

    local depositcarrygoldText = self.bagGold - showValue
    local depositbankgoldText = self.bankGold + showValue
    depositcarrygoldText = depositcarrygoldText - depositcarrygoldText % 0.01
    depositbankgoldText = depositbankgoldText - depositbankgoldText % 1
    self.view.depositcarrygoldText.text = Util.formatnumberthousands(tonumber(depositcarrygoldText))
    self.view.depositbankgoldText.text = Util.formatnumberthousands(tonumber(depositbankgoldText))

    showValue = tostring(showValue)

    if self.view.depositInput.text ~= showValue then
        self.view.depositInput.onValueChanged:RemoveAllListeners()
        self.view.depositInput.text = showValue
        self.view.depositInput.onValueChanged:AddListener(function(str)
            self:OnDepositInputFieldChange(str)
        end)
    end

end

function LeagueSafeBoxModule:OnDepositInputFieldChange(str)

    local number = tonumber(str)
    if number == nil or number <= 0 then
        self.view:Clear(self.index)
    else
        local currentValue = nil
        local p = nil

        local num = (self.bagGold - self.bagGold % 1)

        if number > num then
            currentValue = num
            self.view.depositInput.text = tostring(num)
            return
        else
            currentValue = number
        end
        p = currentValue / num

        local depositcarrygoldText = self.bagGold - currentValue
        local depositbankgoldText = self.bankGold + currentValue
        depositcarrygoldText = depositcarrygoldText - depositcarrygoldText % 0.01
        depositbankgoldText = depositbankgoldText - depositbankgoldText % 1
        self.view.depositcarrygoldText.text = Util.formatnumberthousands(tonumber(depositcarrygoldText))
        self.view.depositbankgoldText.text = Util.formatnumberthousands(tonumber(depositbankgoldText))

        if self.view.depositSlider.value ~= p then
            self.view.depositSlider.onValueChanged:RemoveAllListeners()
            self.view.depositSlider.value = p
            self.view.depositSlider.onValueChanged:AddListener(
                function(value)
                    self:OnDepositSliderChange(value)
                end)
        end
    end
end

function LeagueSafeBoxModule:OnFetchSliderChange(value)
    local showValue = nil

    showValue = value * (self.bankGold - self.bankGold % 1)

    showValue = math.floor(showValue - showValue % 0.01)

    local fetchcarrygoldText = self.bagGold + showValue
    local fetchbankgoldText = self.bankGold - showValue
    fetchbankgoldText = fetchbankgoldText - fetchbankgoldText % 0.01
    fetchcarrygoldText = fetchcarrygoldText - fetchcarrygoldText % 0.01
    self.view.fetchcarrygoldText.text = Util.formatnumberthousands(tonumber(fetchcarrygoldText))
    self.view.fetchbankgoldText.text = Util.formatnumberthousands(tonumber(fetchbankgoldText))

    showValue = tostring(showValue)
    if self.view.fetchInput.text ~= showValue then
        self.view.fetchInput.onValueChanged:RemoveAllListeners()
        self.view.fetchInput.text = showValue
        self.view.fetchInput.onValueChanged:AddListener(function(str)
            self:OnFetchInputFieldChange(str)
        end)
    end

end

function LeagueSafeBoxModule:OnFetchInputFieldChange(str)

    local number = tonumber(str)
    if number == nil or number <= 0 then
        self.view:Clear(self.index)
    else
        local currentValue = nil
        local p = nil

        local num = (self.bankGold - self.bankGold % 1)

        if number > num then
            currentValue = num
            self.view.fetchInput.text = tostring(num)
            return
        else
            currentValue = number
        end
        p = currentValue / num

        local fetchcarrygoldText = self.bagGold + currentValue
        local fetchbankgoldText = self.bankGold - currentValue
        fetchbankgoldText = fetchbankgoldText - fetchbankgoldText % 0.01
        fetchcarrygoldText = fetchcarrygoldText - fetchcarrygoldText % 0.01
        self.view.fetchcarrygoldText.text = Util.formatnumberthousands(tonumber(fetchcarrygoldText))
        self.view.fetchbankgoldText.text = Util.formatnumberthousands(tonumber(fetchbankgoldText))

        if self.view.fetchSlider.value ~= p then
            self.view.fetchSlider.onValueChanged:RemoveAllListeners()
            self.view.fetchSlider.value = p
            self.view.fetchSlider.onValueChanged:AddListener(
                function(value)
                    self:OnFetchSliderChange(value)
                end)
        end
    end
end

function LeagueSafeBoxModule:SaveGold()
    local number = tonumber(self.view.depositInput.text)
    if number ~= nil and number > 0 then
        local authParams = string.format("value=%s", number)
        Util.PostRestResult("bank/putbank", authParams, 3000, function(ret)
            local msg = ModuleCache.Json.decode(ret)
            -- HelpFun.LogMain("存钱 " .. ret)
            self:OpreAfter(msg)
        end)
    else
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("没有设置正确的存款金额!")
        -- ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("没有设置正确的存款金额", nil, nil, nil, "确 定")
    end
end

function LeagueSafeBoxModule:GetGold()
    local number = tonumber(self.view.fetchInput.text)
    if number ~= nil and number > 0 then
        local authParams = string.format("value=%s&password=%s", number, self.pass)
        Util.PostRestResult("bank/fetchbank", authParams, 3000, function(ret)
            local msg = ModuleCache.Json.decode(ret)
            -- HelpFun.LogMain("取钱 " .. ret)
            self:OpreAfter(msg)
        end)
    else
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("没有设置正确的取款金额!")
        -- ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("没有设置正确的取款金额", nil, nil, nil, "确 定")
    end

end

function LeagueSafeBoxModule:OpreAfter(msg)
    if msg.error_info == nil then
        self:GetBankInfo()
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.message)
        -- ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.message, nil, nil, nil, "确 定")
        self.view:Clear(self.index)
        self:dispatch_package_event("Event_UpdatePlayer", "")
        self:dispatch_package_event("Event_LeagueBank_Update", "")
    else
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.error_info.message)
        -- ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
    end
end

return LeagueSafeBoxModule
