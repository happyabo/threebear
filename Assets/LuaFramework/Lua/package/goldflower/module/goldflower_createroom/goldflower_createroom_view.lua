local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class goldflower_createroom_view
local goldflower_createroom_view = Class('goldflower_createroom_view', View)
local stringutil = require('util.string_util')
local ModuleCache = ModuleCache
local Manager = require("manager.function_manager")
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

local dialogmodule = ModuleCache.ModuleManager.show_public_module_alertdialog()

function goldflower_createroom_view:initialize(...)
    -- 初始View
    View.initialize(self,
                    "goldflower/module/createroom/goldflower_createroom.prefab",
                    "GoldFlower_CreateRoom", 0)

    self.CloseBtn = GetComponentWithPath(self.root, "content/btn_close",
                                         ComponentTypeName.Transform).gameObject

    self.CreatRoomBtn = GetComponentWithPath(self.root,
                                             "content/BottomParents/btn_create_room",
                                             ComponentTypeName.Transform).gameObject

    self.YazhuToggles = {}
    for i = 1, 4 do
        self.YazhuToggles[i] = GetComponentWithPath(self.root,
                                                    "content/ContentParent/VerticalLayout/Yazhu/" ..
                                                        tostring(i),
                                                    ComponentTypeName.Toggle)
        Manager.AddToggleListener(self.YazhuToggles[i],
                                  function() self:YazhuChange() end)

    end
    self.GameTypeToggles = {}
    for i = 1, 2 do
        self.GameTypeToggles[i] = GetComponentWithPath(self.root,
                                                       "content/ContentParent/VerticalLayout/Wanfa/" ..
                                                           tostring(i),
                                                       ComponentTypeName.Toggle)
        Manager.AddToggleListener(self.GameTypeToggles[i],
                                  function() self:GameTypeChange() end)

    end

    self.MenTypeToggles = {}
    for i = 1, 4 do
        self.MenTypeToggles[i] = GetComponentWithPath(self.root,
                                                      "content/ContentParent/VerticalLayout/BimenWanfa/" ..
                                                          tostring(i-1),
                                                      ComponentTypeName.Toggle)
        Manager.AddToggleListener(self.MenTypeToggles[i],
                                  function() self:MenTypeChange() end)
    end

    self.FlowNumToggles = {}
    for i = 1, 3 do
        self.FlowNumToggles[i] = GetComponentWithPath(self.root,
                                                      "content/ContentParent/VerticalLayout/Genzhucishu/" ..
                                                          tostring(i),
                                                      ComponentTypeName.Toggle)
        Manager.AddToggleListener(self.FlowNumToggles[i],
                                  function() self:FlowNumChange() end)
    end

    self.BaoziTonghuaJiafen = GetComponentWithPath(self.root,
                                                   "content/ContentParent/VerticalLayout/Gaojixuanxiang/GridLayout/1",
                                                   ComponentTypeName.Toggle)
    Manager.AddToggleListener(self.BaoziTonghuaJiafen,
                              function() self:BaoziTonghuaJiafenChange() end)

    self.ShunziDayuJinhua = GetComponentWithPath(self.root,
                                                 "content/ContentParent/VerticalLayout/Gaojixuanxiang/GridLayout/2",
                                                 ComponentTypeName.Toggle)
    Manager.AddToggleListener(self.ShunziDayuJinhua,
                              function() self:BaoziTonghuaJiafenChange() end)

    self.JinzhiCuopai = GetComponentWithPath(self.root,
                                             "content/ContentParent/VerticalLayout/Gaojixuanxiang/GridLayout/3",
                                             ComponentTypeName.Toggle)
    Manager.AddToggleListener(self.JinzhiCuopai,
                              function() self:JinzhiCuopaiChange() end)

    self.TimeLimit = GetComponentWithPath(self.root,
                                          "content/ContentParent/VerticalLayout/Gaojixuanxiang/GridLayout/4",
                                          ComponentTypeName.Toggle)
    Manager.AddToggleListener(self.TimeLimit,
                              function() self:TimeLimitChange() end)

    self.DizhuInput = GetComponentWithPath(self.root,
                                           "content/ContentParent/VerticalLayout/Dizhushezhi/ru_InputField",
                                           ComponentTypeName.InputField)
    self.DizhuInput.onEndEdit:AddListener(
        function(value) self:OnDizhuInputChange(value) end)

    self.RuchangJinbiInput = GetComponentWithPath(self.root,
                                                  "content/ContentParent/VerticalLayout/RuChangChuChang_HorizontalLayout/ru_InputField",
                                                  ComponentTypeName.InputField)
    self.RuchangJinbiInput.onEndEdit:AddListener(
        function(value) self:OnRuchangJinbiChange(value) end)

    self.ChuchangJinbiInput = GetComponentWithPath(self.root,
                                                   "content/ContentParent/VerticalLayout/RuChangChuChang_HorizontalLayout/chu_InputField",
                                                   ComponentTypeName.InputField)

    self.ChuchangJinbiInput.onEndEdit:AddListener(
        function(value) self:OnChuchangJinbiInputChange(value) end)
end

function goldflower_createroom_view:on_view_show()
    self.YazhuToggles[1].isOn = true
    self.GameTypeToggles[1].isOn = true
    self.MenTypeToggles[1].isOn = true
    self.FlowNumToggles[1].isOn = true

    self.BaoziTonghuaJiafen.isOn = false
    self.ShunziDayuJinhua.isOn = false
    self.JinzhiCuopai.isOn = false
    self.TimeLimit.isOn = false

    self:YazhuChange()
    self:GameTypeChange()
    self:MenTypeChange()
    self:FlowNumChange()
    self:BaoziTonghuaJiafenChange()
    self:ShunziDayuJinhuaChange()
    self:JinzhiCuopaiChange()
    self:TimeLimitChange()
    self:OnDizhuInputChange(0)
end

function goldflower_createroom_view:YazhuChange()
    for i = 1, #self.YazhuToggles do
        local v = self.YazhuToggles[i]
        if v.isOn then
            self.YazhuValue = i
            break
        end
    end

end

function goldflower_createroom_view:GameTypeChange()
    for i = 1, #self.GameTypeToggles do
        local v = self.GameTypeToggles[i]
        if v.isOn then
            self.GameTypeValue = i
            break
        end
    end

end

function goldflower_createroom_view:MenTypeChange()
    for i = 1, #self.MenTypeToggles do
        local v = self.MenTypeToggles[i]
        if v.isOn then
            self.MenTypeValue = i
            break
        end
    end
end

function goldflower_createroom_view:FlowNumChange()
    for i = 1, #self.FlowNumToggles do
        local v = self.FlowNumToggles[i]
        if v.isOn then
            self.FlowNumValue = i
            break
        end
    end
end

function goldflower_createroom_view:BaoziTonghuaJiafenChange() end

function goldflower_createroom_view:ShunziDayuJinhuaChange() end

function goldflower_createroom_view:JinzhiCuopaiChange() end

function goldflower_createroom_view:TimeLimitChange() end

function goldflower_createroom_view:OnDizhuInputChange(value)
    local _base = 0;
    if stringutil.IsNullOrEmpty(self.DizhuInput.text) == false then
        _base = tonumber(self.DizhuInput.text)

        if _base <= 0 then
            _base = BasicSettings.yb_100_dz_min
            self.DizhuInput.text = tostring(BasicSettings.yb_100_dz_min)
        end

        self.basechip = tostring(_base)

        self.inchip = _base * BasicSettings.yb_dzrate_100
        self.outchip = self.inchip
    else
        _base = BasicSettings.yb_100_dz_min
        self.DizhuInput.text = tostring(BasicSettings.yb_100_dz_min)

        self.basechip = tostring(_base)

        self.inchip = _base * BasicSettings.yb_dzrate_100
        self.outchip = self.inchip;
    end
    self:OnRuchangJinbiChange(0)
    self:OnChuchangJinbiInputChange(0)

end

function goldflower_createroom_view:OnRuchangJinbiChange(value)
    local _in = 0;
    if stringutil.IsNullOrEmpty(self.RuchangJinbiInput.text) == false then
        _in = tonumber(self.RuchangJinbiInput.text)
        if _in < self.inchip then _in = self.inchip end
        self.RuchangJinbiInput.text = tostring(_in)
    else
        self.RuchangJinbiInput.text = tostring(self.inchip)
    end

end

function goldflower_createroom_view:OnChuchangJinbiInputChange(value)
    local _out = 0;
    if stringutil.IsNullOrEmpty(self.ChuchangJinbiInput.text) == false then
        _out = tonumber(self.ChuchangJinbiInput.text)
        if _out < self.outchip then _out = self.outchip end
        self.ChuchangJinbiInput.text = tostring(_out)
    else
        self.ChuchangJinbiInput.text = tostring(self.outchip)
    end
end

return goldflower_createroom_view
