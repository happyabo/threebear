
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class douniu_createroom_view
local douniu_createroom_view = Class('douniu_createroom_view', View)
local stringutil = require('util.string_util')
local ModuleCache = ModuleCache
local Manager = require("manager.function_manager")
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local dn_createroomAtlasPaht = "douniu/module/createroom/dn_createroom.atlas"


function douniu_createroom_view:initwithdata( ... )
    self.GameTypeToggles[1].isOn = true
    self.PaiShuToggles[1].isOn = true
    self.DiFenToggles[1].isOn = true
    self.FanBeiGuiZeDropdown.value = 0
    self.ShangZhuangFenShuToggles[1].isOn = true
    self.ZuiDaQiangZhuangToggles[1].isOn = true

    self:GameTypeChange()
    self:OnPaiFuShuLiangToggleColor()
    self:OnDiFenXuanZeToggleColor()
    self:OnDiZhuSheZhiChange(0)
    self:OnShangZhuangFenShuToggleColor()
    self:OnZuiDaQiangZhuangToggleColor()
    self:OnTeShuPaiXingZeToggleColor()
    self:OnGaoJiXuanXiangToggleColor()
    
end

function douniu_createroom_view:initialize(...)
    -- 初始View
    View.initialize(self, "douniu/module/createroom/dn_createroom.prefab", "DN_CreateRoom", 2)
    

    self.closeButton = GetComponentWithPath(self.root, "content/btn_close", ComponentTypeName.Transform).gameObject

    local contentparentpath = "content/ContentParent/"..tostring(Room_Request_Data.GameType.DouNiu)
	self.douniuroot = GetComponentWithPath(self.root, contentparentpath, ComponentTypeName.Transform).gameObject
    self.GameTypeToggleGroup = GetComponentWithPath(self.root, contentparentpath.."/TopParent", ComponentTypeName.ToggleGroup)
    
    self.GameTypeToggles = {}
    for i=1,5 do
     	self.GameTypeToggles[i] = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/TopParent/"..tostring(i), 
     		ComponentTypeName.Toggle
     	)
        Manager.AddToggleListener(self.GameTypeToggles[i], function()
                self:GameTypeChange()
             end)
    end


    self.PaiShuToggles = {}
    for i=1,2 do
        self.PaiShuToggles[i] = GetComponentWithPath(
         		self.root, 
         		contentparentpath.."/VerticalLayout/PaiShuAndFanBeiGuiZe_HorizontalLayout/"..tostring(i), 
         		ComponentTypeName.Toggle
         	)
        Manager.AddToggleListener(self.PaiShuToggles[i], function()
                self:OnPaiFuShuLiangToggleColor()
             end)
    end

    self.DiFenToggles = {}
    for i=1,5 do
     	self.DiFenToggles[i] = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/DiFen_HorizontalLayout/"..tostring(i), 
     		ComponentTypeName.Toggle
     	)
        Manager.AddToggleListener(self.DiFenToggles[i], function()
                self:OnDiFenXuanZeToggleColor()
             end)
    end

    self.FanBeiGuiZeDropdown = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/PaiShuAndFanBeiGuiZe_HorizontalLayout/Dropdown", 
     		ComponentTypeName.Dropdown
     	)
    self.FanBeiGuiZeDropdown.onValueChanged:AddListener(
            function(value)
                self:OnDiZhuSheZhiChange(value)
            end
        )

    self.ShangZhuangFenShuToggles = {}
    for i=1,4 do
     	self.ShangZhuangFenShuToggles[i] = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/ShangZhuangFenShu_HorizontalLayout/"..tostring(i), 
     		ComponentTypeName.Toggle
     	)
        Manager.AddToggleListener(self.ShangZhuangFenShuToggles[i], function()
                self:OnShangZhuangFenShuToggleColor()
             end)
    end

    self.ZuiDaQiangZhuangToggles = {}
    for i=1,4 do
     	self.ZuiDaQiangZhuangToggles[i] = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/ZuiDaQiangZhuang_HorizontalLayout/"..tostring(i), 
     		ComponentTypeName.Toggle
     	)
        Manager.AddToggleListener(self.ZuiDaQiangZhuangToggles[i], function()
                self:OnZuiDaQiangZhuangToggleColor()
             end)
    end

    self.TeShuPaiXingToggles = {}
    for i=1,7 do
     	self.TeShuPaiXingToggles[i] = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/TeShuPaiXing_HorizontalLayout/GridLayout/"..tostring(i), 
     		ComponentTypeName.Toggle
     	)
        Manager.AddToggleListener(self.TeShuPaiXingToggles[i], function()
                self:OnTeShuPaiXingZeToggleColor()
             end)
    end

    self.OptToggles = {}
    for i=1,3 do
     	self.OptToggles[i] = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/GaoJiXuanXiang_HorizontalLayout/"..tostring(i), 
     		ComponentTypeName.Toggle
     	)
        Manager.AddToggleListener(self.OptToggles[i], function()
                self:OnGaoJiXuanXiangToggleColor()
             end)
    end

    self.BaseInputField = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/DiZhuSheZhi_HorizontalLayout/InputField", 
     		ComponentTypeName.InputField
     	)
    self.BaseInputField.onEndEdit:AddListener(
        function(value)
            self:OnDiZhuSheZhiChange(value)
        end
    )

    self.BaseRanageText = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/DiZhuSheZhi_HorizontalLayout/score_range", 
     		ComponentTypeName.Text
     	)

    self.InInputField = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/RuChangChuChang_HorizontalLayout/ru_InputField", 
     		ComponentTypeName.InputField
     	)
    self.InInputField.onEndEdit:AddListener(
        function(value)
            self:OnRuChangJinBiChange(value)
        end
    )

    self.OutInputField = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/RuChangChuChang_HorizontalLayout/chu_InputField", 
     		ComponentTypeName.InputField
     	)
    self.OutInputField.onEndEdit:AddListener(
        function(value)
            self:OnChuChangJinBiChange(value)
        end
    )

    self.ShangZhuangFenShuHorizontalLayout = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/ShangZhuangFenShu_HorizontalLayout", 
     		ComponentTypeName.Transform
     	).gameObject

    self.ZuiDaQiangZhuangHorizontalLayout = GetComponentWithPath(
     		self.root, 
     		contentparentpath.."/VerticalLayout/ZuiDaQiangZhuang_HorizontalLayout", 
     		ComponentTypeName.Transform
     	).gameObject
    self.inchip = 0
    self.outchip = 0
    self.basechip = ""

    
end


function douniu_createroom_view:on_view_init() 
    
end

function douniu_createroom_view:ShowPanel( data )
    self:initwithdata()
end

function douniu_createroom_view:GetContentParent( ... )
    return self.douniuroot
end

function douniu_createroom_view:GetGameChoose( ... )
    return Room_Request_Data.GameType.DouNiu .. ""
end



local function GetToggleTextComponent(_Parents)
    local _text = ModuleCache.ComponentManager.GetComponentInChildren(_Parents.gameObject, "UnityEngine.UI.Text")
    return _text
end

local function ChangeDiFenWidgetForSizeAndText( obj, width, height, str, b)
    ----HelpFun.LogMain("obj="..tostring(obj))
    local rect = ModuleCache.ComponentManager.GetComponent(obj.gameObject, "UnityEngine.RectTransform")
    rect.sizeDelta = Manager.Vector2(width, height)

    GetToggleTextComponent(obj).text = str

    obj.gameObject:SetActive(b);
end

local function ChangDIFenWidgets(self, b)
    if b then
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[1], 100, 58, "1/2", true);
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[2], 100, 58, "2/4", true);
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[3], 100, 58, "4/8", true);
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[4], 180, 58, "自由分(1-10)", true);
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[5], 180, 58, "自由分(1-20)", true);
    else
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[1], 200, 58, "1", true);
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[2], 200, 58, "2", true);
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[3], 200, 58, "4", true);
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[4], 180, 58, "自由分(1-10)", false);
        ChangeDiFenWidgetForSizeAndText(self.DiFenToggles[5], 180, 58, "自由分(1-20)", false);

        if self.DiFenToggles[4].isOn or self.DiFenToggles[5].isOn then
            self.DiFenToggles[3].isOn = true
            self.DiFenToggles[4].isOn = false
            self.DiFenToggles[5].isOn = false
        end
    end
end

local function SetGameType(self, _GameTypeName)
    if _GameTypeName == nil then
        _GameTypeName = "0"
    end
    if _GameTypeName == "1" then
        --牛牛上庄
        self.ShangZhuangFenShuHorizontalLayout:SetActive(false)
        self.ZuiDaQiangZhuangHorizontalLayout:SetActive(false)
        ChangDIFenWidgets(self, true)
    elseif _GameTypeName == "2" then
        --固定庄家
        self.ShangZhuangFenShuHorizontalLayout:SetActive(true)
        self.ZuiDaQiangZhuangHorizontalLayout:SetActive(false)
        ChangDIFenWidgets(self, true)
    elseif _GameTypeName == "3" then
        --自由抢庄
        self.ShangZhuangFenShuHorizontalLayout:SetActive(false)
        self.ZuiDaQiangZhuangHorizontalLayout:SetActive(false)
        ChangDIFenWidgets(self, true)
    elseif _GameTypeName == "4" then
        --明牌抢庄
        self.ShangZhuangFenShuHorizontalLayout:SetActive(false)
        self.ZuiDaQiangZhuangHorizontalLayout:SetActive(true)
        ChangDIFenWidgets(self, true)
    elseif _GameTypeName == "5" then
        --通比牛牛
        self.ShangZhuangFenShuHorizontalLayout:SetActive(false)
        self.ZuiDaQiangZhuangHorizontalLayout:SetActive(false)
        ChangDIFenWidgets(self, false)
    end
end

function douniu_createroom_view:GameTypeChange()
    -- --HelpFun.LogMain("GameTypeChange:")
    for i=1,#self.GameTypeToggles do
        local v = self.GameTypeToggles[i]
        if v.isOn then
            local _name = v.gameObject.name

            -- --HelpFun.LogMain("_name:" .. _name)

            self.mGameType = tonumber(_name)
            SetGameType(self, _name)
            break
        end
    end
end

local function TextAnim(text, on)
    -- text:DOColor(
    --     Manager.Color32(
    --         on and 207 or 131, 
    --         on and 93 or 88, 
    --         on and 58 or 43, 
    --         255
    --     ), 
    --     0.5
    -- )
end

local function HandlerTextAnim(self, Togglearr)
    if Togglearr == nil then
        return
    end
    local len = #Togglearr
    for i=1,len do
        TextAnim(GetToggleTextComponent(Togglearr[i]), Togglearr[i].isOn);
    end
end


function douniu_createroom_view:OnPaiFuShuLiangToggleColor()
    
    HandlerTextAnim(self, self.PaiShuToggles);
end

function douniu_createroom_view:OnDiFenXuanZeToggleColor()

    HandlerTextAnim(self, self.DiFenToggles);
end

function douniu_createroom_view:OnTeShuPaiXingZeToggleColor()

    HandlerTextAnim(self, self.TeShuPaiXingToggles);
end

function douniu_createroom_view:OnShangZhuangFenShuToggleColor()

    HandlerTextAnim(self, self.ShangZhuangFenShuToggles);
end

function douniu_createroom_view:OnZuiDaQiangZhuangToggleColor()

    HandlerTextAnim(self, self.ZuiDaQiangZhuangToggles);
end

function douniu_createroom_view:OnGaoJiXuanXiangToggleColor()

    HandlerTextAnim(self, self.OptToggles);
end

function douniu_createroom_view:OnDropdownValueChange(value)
    -- --HelpFun.LogMain("douniu_createroom_view OnDropdownValueChange value="..tostring(value))
    if value == 0 or value == 1 then
        GetToggleTextComponent(self.TeShuPaiXingToggles[1]).text = "五花牛(5倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[2]).text = "炸弹牛(6倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[3]).text = "五小牛(8倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[4]).text = "顺子牛(5倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[5]).text = "同花牛(6倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[6]).text = "葫芦牛(6倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[7]).text = "同花顺(10倍)"
    else
        GetToggleTextComponent(self.TeShuPaiXingToggles[1]).text = "五花牛(12倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[2]).text = "炸弹牛(14倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[3]).text = "五小牛(16倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[4]).text = "顺子牛(12倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[5]).text = "同花牛(12倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[6]).text = "葫芦牛(12倍)"
        GetToggleTextComponent(self.TeShuPaiXingToggles[7]).text = "同花顺(16倍)"
    end
end

function douniu_createroom_view:OnDiZhuSheZhiChange( value)
    local _base = 0;
    if stringutil.IsNullOrEmpty(self.BaseInputField.text) == false then
        _base = tonumber(self.BaseInputField.text)

        if _base <= 0 then
            _base = BasicSettings.yb_100_dz_min
            self.BaseInputField.text = tostring(BasicSettings.yb_100_dz_min)
        end

        self.basechip = tostring(_base)

        self.inchip = _base * BasicSettings.yb_dzrate_100
        self.outchip = self.inchip

        self.InInputField.text = tostring(self.inchip)
        self.OutInputField.text = tostring(self.outchip)
    else
        _base = BasicSettings.yb_100_dz_min
        self.BaseInputField.text = tostring(BasicSettings.yb_100_dz_min)

        self.basechip = tostring(_base)

        self.inchip = _base * BasicSettings.yb_dzrate_100
        self.outchip = self.inchip;

        self.InInputField.text = tostring(inchip)
        self.OutInputField.text = tostring(outchip)
    end
end

function douniu_createroom_view:OnRuChangJinBiChange(value)
    local _in = 0;
    if stringutil.IsNullOrEmpty(self.InInputField.text) == false then
        _in = tonumber(self.InInputField.text)
        if _in < self.inchip then
            _in = self.inchip
            self.InInputField.text = tostring(_in)
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲，你设置的入场金币必须大于等于默认入场金币", nil, nil, nil, "确 定")
        end
    else
        self.InInputField.text = tostring(self.inchip.ToString)
    end
end

function douniu_createroom_view:OnChuChangJinBiChange( value)
    local _out = 0;
    if stringutil.IsNullOrEmpty(self.OutInputField.text) == false then
        _out = tonumber(self.OutInputField.text)
        if _out < self.outchip then
            _out = self.outchip
            self.OutInputField.text = tostring(self.outchip)
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button( "亲，你设置的入场金币必须大于等于默认出场金币", nil, nil, nil, "确 定")
        end
    else
        self.OutInputField.text = tostring(self.outchip)
    end
end

return douniu_createroom_view