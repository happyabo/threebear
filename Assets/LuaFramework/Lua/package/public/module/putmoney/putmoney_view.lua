
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class PutMoneyView
local PutMoneyView = Class('PutMoneyView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local atlasPath = "public/module/putmoney/public_putmoney.atlas"

function PutMoneyView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/putmoney/public_putmoney.prefab", "Public_PutMoney", 1)
  

    self.closeButon1 = GetComponentWithPath(self.root, "main/maskbg", ComponentTypeName.Transform).gameObject
    self.closeButon2 = GetComponentWithPath(self.root, "main/bg/btn_close", ComponentTypeName.Transform).gameObject
    self.maxButton = GetComponentWithPath(self.root, "main/bg/slider/Slider_Operation/Btn_Max", ComponentTypeName.Transform).gameObject
    self.confirmButton = GetComponentWithPath(self.root, "main/bg/duihuan/Btn_Confirm", ComponentTypeName.Transform).gameObject
    self.bindButton = GetComponentWithPath(self.root, "main/bg/bangding/btn_bd", ComponentTypeName.Transform).gameObject
    self.logButton = GetComponentWithPath(self.root, "main/bg/gold/btn_log", ComponentTypeName.Transform).gameObject
    self.bankToggle = GetComponentWithPath(self.root, "main/bg/ModeSelect/Toggle_Bank", ComponentTypeName.Toggle)
    self.alipayToggle = GetComponentWithPath(self.root, "main/bg/ModeSelect/Toggle_AliPay", ComponentTypeName.Toggle)
    self.alipayToggle = GetComponentWithPath(self.root, "main/bg/ModeSelect/Toggle_AliPay", ComponentTypeName.Toggle)
    self.numberSlider = GetComponentWithPath(self.root, "main/bg/slider/Slider_Operation", ComponentTypeName.Slider)
    self.numberInputField = GetComponentWithPath(self.root, "main/bg/duihuan/Input_PutMoney", ComponentTypeName.InputField)
    self.tipText =  GetComponentWithPath(self.root, "main/bg/bangding/Text_Tip", ComponentTypeName.Text)
    self.goldText =  GetComponentWithPath(self.root, "main/bg/gold/gold_bg/glod_text", ComponentTypeName.Text)

    self.bindImgae =  GetComponentWithPath(self.root, "main/bg/bangding/btn_bd", ComponentTypeName.Image)
    self.stateImgae =  GetComponentWithPath(self.root, "main/bg/bangding/img_bd", ComponentTypeName.Image)


    --绑定支付宝界面
    self.bindAlipayPanel = GetComponentWithPath(self.root, "main/Panel_AddAlipay", ComponentTypeName.Transform).gameObject
    self.bindAlipayCloseButton = GetComponentWithPath(self.root, "main/Panel_AddAlipay/Img_BG/Btn_Close", ComponentTypeName.Transform).gameObject
    self.bindAlipayNameInputField = GetComponentWithPath(self.root, "main/Panel_AddAlipay/Img_BG/Input_Name", ComponentTypeName.InputField)
    self.bindAlipayCardInputField = GetComponentWithPath(self.root, "main/Panel_AddAlipay/Img_BG/Input_CardNumber", ComponentTypeName.InputField)
    self.bindAlipaySureButon = GetComponentWithPath(self.root, "main/Panel_AddAlipay/Img_BG/Btn_AddCard", ComponentTypeName.Transform).gameObject

    --兑换记录
    self.recordPanel = GetComponentWithPath(self.root, "main/PutMoneyRecord", ComponentTypeName.Transform).gameObject
    self.recordCloseButton = GetComponentWithPath(self.root, "main/PutMoneyRecord/Img_BG/btn_close", ComponentTypeName.Transform).gameObject
    self.recordList = {}
    self.recordList[1] =  GetComponentWithPath(self.root, "main/PutMoneyRecord/Img_BG/ScrollView/Viewport/Content/item", ComponentTypeName.Transform).gameObject
    self.recordItemParent = GetComponentWithPath(self.root, "main/PutMoneyRecord/Img_BG/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.recordScrollbar = GetComponentWithPath(self.root, "main/PutMoneyRecord/Img_BG/ScrollView/ScrollbarVertical", ComponentTypeName.Scrollbar)


end


function PutMoneyView:ShowBindState(state )
    if state == 1 then
        self.bindImgae.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hb_duihuan_btn_bangding")
    else
        self.bindImgae.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hb_duihuan_btn_genghuan")
    end
end

function PutMoneyView:ShowImageState(state )
    if state == 1 then
        self.stateImgae.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hb_duihuan_zi_weibangding")
    elseif state == 2 then
        self.stateImgae.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hb_duihuan_zi_yibangding")
    elseif state == 3 then
        self.stateImgae.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hb_duihuan_zhifubao_weibangding")
    elseif state == 4 then
        self.stateImgae.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hb_duihuan_zhifubao_yibangding")
    end
end

function PutMoneyView:ShowButonSate(gold)
    self.goldText.text = gold

    local min = tonumber(BasicSettings.ybmod_extract_min)

    if min ~= nil and gold ~= nil then
        if min > gold then
            self.numberInputField.interactable = false
            self.numberSlider.interactable = false
        else
            self.numberInputField.interactable = true
            self.numberSlider.interactable = true
        end
    else
        self.numberInputField.interactable = false
        self.numberSlider.interactable = false
    end

    self:ShowBindAlipayPanel(false)
    self:ShowRecordPanel(false)
end


function PutMoneyView:on_view_init() 
end

function PutMoneyView:ShowBindAlipayPanel( isShow )
    ModuleCache.ComponentUtil.SafeSetActive(self.bindAlipayPanel, isShow)
    if isShow then
        self.bindAlipayNameInputField.text = ""
        self.bindAlipayCardInputField.text = ""
    end
end


function PutMoneyView:ShowRecordPanel( isShow )
    ModuleCache.ComponentUtil.SafeSetActive(self.recordPanel, isShow)
end

function PutMoneyView:ShowRecordList(ExchangeRecordListItem, cout) 
    local item = nil
    if #self.recordList < cout then
        item = ModuleCache.ComponentUtil.InstantiateLocal(self.recordList[1], self.recordItemParent)
        self.recordList[cout] = item
    else
        item = self.recordList[cout]
    end

    ModuleCache.ComponentUtil.SafeSetActive(item, true)

    local codeText =  GetComponentWithPath(item, "code", ComponentTypeName.Text)
    codeText.text = ExchangeRecordListItem.code

    local typeText =  GetComponentWithPath(item, "type", ComponentTypeName.Text)
    typeText.text = ExchangeRecordListItem.type

    local timeText =  GetComponentWithPath(item, "time", ComponentTypeName.Text)
    timeText.text = ExchangeRecordListItem.time

    local statusText =  GetComponentWithPath(item, "status", ComponentTypeName.Text)
    statusText.text = ExchangeRecordListItem.status

end

function PutMoneyView:HideAllRecordList(  )
    for i = 1, #self.recordList do
        ModuleCache.ComponentUtil.SafeSetActive(self.recordList[i], false)
    end
end

return PutMoneyView