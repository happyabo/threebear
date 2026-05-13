




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesSendCLRedView = class('RedEnvelopesSendCLRedView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesSendCLRedView:initialize(...)
    View.initialize(self, "redenvelopes/module/sendclred/redenvelopes_sendclred.prefab", "RedEnvelopes_SendCLRed", 1)

    self.closeButon = GetComponentWithPath(self.root, "root/top/btn_back", ComponentTypeName.Transform).gameObject
    self.sendButton = GetComponentWithPath(self.root, "root/content/btn_send_re", ComponentTypeName.Button)
    self.HBJBInputField = GetComponentWithPath(self.root, "root/content/hbje", ComponentTypeName.InputField)
    self.HBGSDropdown = GetComponentWithPath(self.root, "root/content/hbgs", ComponentTypeName.Dropdown)
    self.HBFADropdown = GetComponentWithPath(self.root, "root/content/hbfa", ComponentTypeName.Dropdown)

    self.numberToggle = {}
    for i = 1, 10 do
        local tempToogle = GetComponentWithPath(self.root, "root/content/DiLeiButtons/" .. (i -1), ComponentTypeName.Toggle)
        self.numberToggle[i] = tempToogle
        self.numberToggle[i].onValueChanged:AddListener(function(choose)
            self:NumberChoose(tempToogle, choose)
         end)
    end


    self.HBGSDropdown.onValueChanged:AddListener(function(index)
        self:OnHBGSValueChange(index)
     end)

     self.HBFADropdown.onValueChanged:AddListener(function(index)
        self:OnHFASValueChange(index)
     end)

     self.HBJBInputField.onValueChanged:AddListener(function(str)
        self:IsCanSend()
     end)
end

function RedEnvelopesSendCLRedView:ShowPanel(CLSchemas)
    self.CLSchemas = CLSchemas
    self:InitHBGSDropdown(CLSchemas)
end


function RedEnvelopesSendCLRedView:InitHBGSDropdown(CLSchemas)
    self.HBGSDropdown.options:Clear()
    self.HBGSList = {}
    local count = 1
    for k, v in pairs(CLSchemas.items) do
        self.HBGSList[count] = k
        local optionData = UnityEngine.UI.Dropdown.OptionData(k)
        self.HBGSDropdown.options:Add(optionData)
        count = count + 1
    end


     self.HBGSDropdown.value = 0
     self.HBGSDropdown.captionText.text = self.HBGSList[1]
     self.currentGSChoose = -1
     self:OnHBGSValueChange(0)
end

function RedEnvelopesSendCLRedView:OnHBGSValueChange(index)
    if self.currentGSChoose ~= index then
        self.currentGSChoose  = index
        self.HBFADropdown.options:Clear()
        self.HBFAList = self.CLSchemas.items[self.HBGSList[index + 1]].items
        for i = 1, #self.HBFAList do
            local optionData = UnityEngine.UI.Dropdown.OptionData(self.HBFAList[i].de)
            self.HBFADropdown.options:Add(optionData)
        end
        self.currentFaChoose = 0
        self.HBFADropdown.value = 0
        self.HBFADropdown.captionText.text = self.HBFAList[1].de

        self:ClearAllToggle()
    end
end

function RedEnvelopesSendCLRedView:OnHFASValueChange(index)
    if self.currentFaChoose ~= index then
        self:ClearAllToggle()
        self.currentFaChoose = index
    end
end

function RedEnvelopesSendCLRedView:ClearAllToggle( )
    for i = 1, #self.numberToggle do
        self.numberToggle[i].isOn = false
    end

    self.currenNumberSelect = {}
    self:IsCanSend()
end

function RedEnvelopesSendCLRedView:NumberChoose(toggle, isChoose)
    --添加
    if isChoose == true then
        self.currenNumberSelect[#self.currenNumberSelect + 1] = toggle
    else
      local clone = {}
      local count = 1
      for i = 1, #self.currenNumberSelect do
        if self.currenNumberSelect[i].isOn == true then
            clone[count] = self.currenNumberSelect[i]
            count  = count + 1 
        end
      end
      self.currenNumberSelect = clone
    end

    if isChoose == true then
       if #self.currenNumberSelect > self.HBFAList[self.currentFaChoose + 1].max then
        self.currenNumberSelect[1].isOn = false
       end
    end

    self:IsCanSend()
end


function RedEnvelopesSendCLRedView:IsCanSend()
    if #self.currenNumberSelect >= self.HBFAList[self.currentFaChoose + 1].min then
        local val = tonumber(self.HBJBInputField.text)
        if val ~= nil and val > 0 then
            self.sendButton.interactable = true
        else
            self.sendButton.interactable = false
        end
    else
        self.sendButton.interactable = false
    end
end

function RedEnvelopesSendCLRedView:GetRedCount( )
    return tonumber(self.HBGSList[self.currentGSChoose + 1])
end

function RedEnvelopesSendCLRedView:GetRedSchemaID()
    return self.HBFAList[self.currentFaChoose + 1].si
end

function RedEnvelopesSendCLRedView:GetRedLeiNumbers()
    local leiNumbers = {}
    for i = 1, #self.currenNumberSelect do
        table.insert(leiNumbers, tonumber(self.currenNumberSelect[i].name))
    end
    return leiNumbers
end

return  RedEnvelopesSendCLRedView