local Class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local RoomTypeConfig = require("package.public.config.roomTypeConfig")

local ComChangeCoinView = Class("ComChangeCoinView", View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function ComChangeCoinView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/comchangecoin/public_comchangecoin.prefab", "Public_ComChangeCoin", 1)

    self.closeButton = GetComponentWithPath(self.root, "bg/ImageBack", ComponentTypeName.Transform).gameObject

    self.txtMyCom = GetComponentWithPath(self.root, "bg/panel/SumYongJin/text", ComponentTypeName.Text)
    self.sliderPoint = GetComponentWithPath(self.root, "bg/panel/change/Slider", ComponentTypeName.Slider)
    self.inputChangeCount = GetComponentWithPath(self.root, "bg/panel/input", ComponentTypeName.InputField)
    self.btnChange = GetComponentWithPath(self.root, "bg/panel/cunruBtn", ComponentTypeName.Transform).gameObject
    self.btnRecord = GetComponentWithPath(self.root, "bg/panel/SumYongJin/changecom", ComponentTypeName.Transform).gameObject

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        

    self.sliderPoint.onValueChanged:AddListener(function(value)
        self:OnSliderChange(value)
    end)
    
    self.inputChangeCount.onEndEdit:AddListener(function(value)    --锅底分数变动
        self:OnChangeAmountChange(value)
    end)
    self.ComCount = 0
end


function ComChangeCoinView:Init()
    self.txtMyCom.text = tostring(self.ComCount)
    self.sliderPoint.value = 0
    self.inputChangeCount.text = "0"
end

--滑动条改动
function ComChangeCoinView:OnSliderChange(value)
    local coinAmount = math.floor(self.ComCount * value)
    self.inputChangeCount.text = tostring(coinAmount)
end

--数字改动
function ComChangeCoinView:OnChangeAmountChange(value)
    value = tonumber(value)
    if value <= 0 then
        self.inputChangeCount.text = 0
        self.sliderPoint.value = 0
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("无效的数额")
        return
    end

    if self.ComCount <= 0 then
        self.inputChangeCount = 0
        return
    end

    if value > self.ComCount then
        value = self.ComCount
    end

    local point = value / self.ComCount
    self.sliderPoint.value = point
    self.inputChangeCount.text = tostring(value)
end

return ComChangeCoinView
