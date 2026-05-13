
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class RechargeView
local RechargeView = Class('RechargeView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function RechargeView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/recharge/public_recharge.prefab", "Public_Recharge", 1)
  

    self.closeButton1 = GetComponentWithPath(self.root, "main/maskbg", ComponentTypeName.Transform).gameObject
    self.closeButton2 = GetComponentWithPath(self.root, "main/bg/btn_close", ComponentTypeName.Transform).gameObject
    self.submitButton = GetComponentWithPath(self.root, "main/bg/ChargeSelect/chongzhi/Btn_Submit", ComponentTypeName.Transform).gameObject

    self.goVipPart = GetComponentWithPath(self.root, "main/bg/VIPSelect", ComponentTypeName.Transform).gameObject
    self.goNorPart =  GetComponentWithPath(self.root, "main/bg/ChargeSelect", ComponentTypeName.Transform).gameObject

    self.idText = GetComponentWithPath(self.root, "main/bg/VIPSelect/Img_VIP/Image/Text_ID", ComponentTypeName.Text)
    self.alipayToggle = GetComponentWithPath(self.root, "main/bg/ModeSelect/Toggle_AliPay", ComponentTypeName.Toggle)
    self.WXToggle = GetComponentWithPath(self.root, "main/bg/ModeSelect/Toggle_WX", ComponentTypeName.Toggle)
    self.bankToggle = GetComponentWithPath(self.root, "main/bg/ModeSelect/Toggle_Bank", ComponentTypeName.Toggle)
    self.VIPToggle = GetComponentWithPath(self.root, "main/bg/ModeSelect/Toggle_VIP", ComponentTypeName.Toggle)
    self.keFuToggle = GetComponentWithPath(self.root, "main/bg/ModeSelect/Toggle_KeFu", ComponentTypeName.Toggle)

    self.cardInputField = GetComponentWithPath(self.root, "main/bg/ChargeSelect/zhanghao/Input_Card", ComponentTypeName.InputField)
    self.moneyInputField = GetComponentWithPath(self.root, "main/bg/ChargeSelect/chongzhi/Input_Money", ComponentTypeName.InputField)


    self.normalPart =  GetComponentWithPath(self.root, "main/bg/content/charge", ComponentTypeName.Transform).gameObject
    self.noralItemParent = GetComponentWithPath(self.root, "main/bg/content/charge/charge_c", ComponentTypeName.Transform).gameObject
    self.noralItemList = {}
    self.noralItemList[1] = GetComponentWithPath(self.root, "main/bg/content/charge/charge_c/1", ComponentTypeName.Transform).gameObject
    self.noralInfoList = {}

    
    self.VIPPart =  GetComponentWithPath(self.root, "main/bg/content/vipvharge", ComponentTypeName.Transform).gameObject
    self.VIPItemParent = GetComponentWithPath(self.root, "main/bg/content/vipvharge/vipcharge_c", ComponentTypeName.Transform).gameObject
    self.VIPItemList = {}
    self.VIPItemList[1] = GetComponentWithPath(self.root, "main/bg/content/vipvharge/vipcharge_c/1", ComponentTypeName.Transform).gameObject
    self.VIPInfoList = {}


    self.ProxyInfoPanel = GetComponentWithPath(self.root, "main/ProxyInfoPanel", ComponentTypeName.Transform).gameObject
    self.ProxyInfoCloseButton1 = GetComponentWithPath(self.root, "main/ProxyInfoPanel/maskbg", ComponentTypeName.Transform).gameObject
    self.ProxyInfoCloseButton2 = GetComponentWithPath(self.root, "main/ProxyInfoPanel/btn_close", ComponentTypeName.Transform).gameObject
    self.ProxyNameText = GetComponentWithPath(self.root, "main/ProxyInfoPanel/name", ComponentTypeName.Text)
    self.ProxyWXText = GetComponentWithPath(self.root, "main/ProxyInfoPanel/content/Text_wx", ComponentTypeName.Text)
end


function RechargeView:on_view_init() 
    
end

function RechargeView:InitUI(UserInfo)
    if UserInfo ~= nil then
        self.idText.text = UserInfo.name
    end

    self.alipayToggle.gameObject:SetActive(BasicSettings.enableAlipayBuy == "true")
    self.bankToggle.gameObject:SetActive(BasicSettings.enableBankpayBuy == "true")
    self.keFuToggle.gameObject:SetActive(BasicSettings.enableKFpayBuy == "true")
    self.VIPToggle.gameObject:SetActive(BasicSettings.enableVipBuy == "true")
    self.WXToggle.gameObject:SetActive(BasicSettings.enableWXBuy == "true")
    
    self.currentMode = -1
    if BasicSettings.enableAlipayBuy == "true" then
    
        self.alipayToggle.isOn = true
        self.bankToggle.isOn = false
        self.keFuToggle.isOn = false
        self.VIPToggle.isOn = false
        self.WXToggle.isOn = false
        self.currentMode = 1
    elseif BasicSettings.enableBankpayBuy == "true" then
        self.alipayToggle.isOn = false
        self.bankToggle.isOn = true
        self.keFuToggle.isOn = false
        self.VIPToggle.isOn = false
        self.WXToggle.isOn = false
        self.currentMode = 2 
    elseif BasicSettings.enableVipBuy == "true" then
        self.alipayToggle.isOn = false
        self.bankToggle.isOn = false
        self.keFuToggle.isOn = false
        self.VIPToggle.isOn = true
        self.WXToggle.isOn = false
        self.currentMode = 3 
    elseif BasicSettings.enableWXBuy == "true" then
        self.alipayToggle.isOn = false
        self.bankToggle.isOn = false
        self.keFuToggle.isOn = false
        self.VIPToggle.isOn = false
        self.WXToggle.isOn = true
        self.currentMode = 4
    elseif BasicSettings.enableKFpayBuy == "true" then
        self.alipayToggle.isOn = false
        self.bankToggle.isOn = false
        self.keFuToggle.isOn = true
        self.VIPToggle.isOn = false
        self.WXToggle.isOn = false
        self.currentMode = 5
    end
    
    self:OnModeChange()
end

function RechargeView:OnModeChange()
    
    ModuleCache.ComponentUtil.SafeSetActive(self.cardInputField.gameObject, self.currentMode == 2 )
    ModuleCache.ComponentUtil.SafeSetActive(self.goVipPart, self.currentMode == 3)
    ModuleCache.ComponentUtil.SafeSetActive(self.goNorPart, self.currentMode ~= 3)

    if self.currentMode == 1 then
        self:ShowNormalItemList(BasicSettings.ybmod_pay_preset)
    elseif self.currentMode == 2 then
        self:ShowNormalItemList(BasicSettings.ybmod_cardpay_preset)
    elseif self.currentMode == 3 then
        self:ShowVIPItemList(BasicSettings.vipBuyList)
    elseif self.currentMode == 4 then
        self:ShowNormalItemList(BasicSettings.ybmod_wxpay_preset)
    end

    

end


function RechargeView:ShowNormalItemList(itemStr)
    self:HideVIPItem()

    ModuleCache.ComponentUtil.SafeSetActive(self.normalPart, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.VIPPart, false)

    if itemStr == nil or itemStr == "" then
        return
    end

    local money = string.split(itemStr, ',')

    for i = 1, #money do
        local item = nil
        if i > #self.noralItemList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.noralItemList[1], self.noralItemParent)
            self.noralItemList[i] = item
            item.name = tostring(i)
        else
            item = self.noralItemList[i]
        end

        ModuleCache.ComponentUtil.SafeSetActive(self.noralItemList[i], true)
        local valText = GetComponentWithPath(item, "Text_Money", ComponentTypeName.Text)
        valText.text = money[i] .. "X"
        self.noralInfoList[i] = money[i]
    end
end


function RechargeView:HideNormalItem()
    for i = 1, #self.noralItemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.noralItemList[i], false)
    end
end


function RechargeView:ShowVIPItemList(itemStr)
    self:HideNormalItem()

    ModuleCache.ComponentUtil.SafeSetActive(self.normalPart, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.VIPPart, true)

    if itemStr == nil or itemStr == "" then
        return
    end

    local money = string.split(itemStr, '|')

    for i = 1, #money do
        local info = string.split(money[i], ',')
        local item = nil
        if i > #self.VIPItemList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.VIPItemList[1], self.VIPItemParent)
            self.VIPItemList[i] = item
            item.name = tostring(i)
        else
            item = self.VIPItemList[i]
        end

        ModuleCache.ComponentUtil.SafeSetActive(self.VIPItemList[i], true)
        local valText = GetComponentWithPath(item, "Text_Desc", ComponentTypeName.Text)
        valText.text = info[1]
        self.VIPInfoList[i] = info 
    end
end


function RechargeView:HideVIPItem()
    for i = 1, #self.VIPItemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.VIPItemList[i], false)
    end
end


function RechargeView:ShowProxyPanel(info)
    ModuleCache.ComponentUtil.SafeSetActive(self.ProxyInfoPanel, true)
    self.ProxyNameText.text = info[1]
    self.ProxyWXText.text = info[2]
end


function RechargeView:HideProxyPanel(  )
    ModuleCache.ComponentUtil.SafeSetActive(self.ProxyInfoPanel, false)
end

return RechargeView