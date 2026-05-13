
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class BoxView
local BoxView = Class('BoxView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function BoxView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/box/public_box.prefab", "Public_Box", 2)
  

    self.closeButon = GetComponentWithPath(self.root, "main/top_bg/btn_return", ComponentTypeName.Transform).gameObject
    self.sureButton =  GetComponentWithPath(self.root, "main/content/widget/btn_band", ComponentTypeName.Transform).gameObject
    self.maxButton =  GetComponentWithPath(self.root, "main/content/widget/btn_max", ComponentTypeName.Transform).gameObject
    self.clearButton =  GetComponentWithPath(self.root, "main/content/widget/btn_clear", ComponentTypeName.Transform).gameObject
    self.saveToggle = GetComponentWithPath(self.root, "main/content_top/save", ComponentTypeName.Toggle)
    self.operationText =  GetComponentWithPath(self.root, "main/content/widget/Text", ComponentTypeName.Text)
    self.btnText =  GetComponentWithPath(self.root, "main/content/widget/btn_band/Text", ComponentTypeName.Text)
    self.bagGoldText =  GetComponentWithPath(self.root, "main/content/gold/Text", ComponentTypeName.Text)
    self.bankGoldText =  GetComponentWithPath(self.root, "main/content/box/Text", ComponentTypeName.Text)
    self.operationNumberSlider =  GetComponentWithPath(self.root, "main/content/widget/Slider", ComponentTypeName.Slider)
    self.operationNumberInputField =  GetComponentWithPath(self.root, "main/content/widget/InputField", ComponentTypeName.InputField)
    self.maxNumberButton =  GetComponentWithPath(self.root, "main/content/widget/btn_max", ComponentTypeName.Button)

end


function BoxView:ShowGold(bag, bank )
    self.bagGoldText.text = tostring(bag)
    self.bankGoldText.text = tostring(bank)
end

function BoxView:ShowMaxValue( bag, bank  )
    if self.saveToggle.isOn then
        self.operationNumberInputField.text = tonumber(bag)
    else
        self.operationNumberInputField.text = tonumber(bank)
    end
    self.operationNumberSlider.value = 1
end

function BoxView:on_view_init() 
end

function BoxView:Clear()
    self.operationNumberInputField.text = ""
    self.operationNumberSlider.value = 0
end

return BoxView