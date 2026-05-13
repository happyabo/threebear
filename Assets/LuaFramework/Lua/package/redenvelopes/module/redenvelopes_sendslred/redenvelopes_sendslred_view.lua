




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesSendSLRedView = class('RedEnvelopesSendSLRedView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')


function RedEnvelopesSendSLRedView:initialize(...)
    View.initialize(self, "redenvelopes/module/sendslred/redenvelopes_sendslred.prefab", "RedEnvelopes_SendSLRed", 1)

    self.closeButon = GetComponentWithPath(self.root, "root/top/btn_back", ComponentTypeName.Transform).gameObject
    self.sendButton = GetComponentWithPath(self.root, "root/content/btn_send_re", ComponentTypeName.Button)
    self.HBJBText = GetComponentWithPath(self.root, "root/content/hbje/Text", ComponentTypeName.Text)
    self.HBGSText = GetComponentWithPath(self.root, "root/content/hbgs/Label", ComponentTypeName.Text)
    self.goldText = GetComponentWithPath(self.root, "root/content/gold", ComponentTypeName.Text)

    self.numberToggle = {}
    for i = 1, 10 do
        local tempToogle = GetComponentWithPath(self.root, "root/content/DiLeiButtons/" .. (i -1), ComponentTypeName.Toggle)
        self.numberToggle[i] = tempToogle
        self.numberToggle[i].onValueChanged:AddListener(function(choose)
            self:NumberChoose(tempToogle, choose)
         end)
    end
    self:ClearAllToggle()
end

function RedEnvelopesSendSLRedView:ShowPanel(SLSchema)
    
    self.SLSchema = SLSchema
    self.HBJBText.text = "" .. SLSchema.Price 
    self.goldText.text = "" .. SLSchema.Price .. ".00"
    self.HBGSText.text = "" .. SLSchema.HBCount
end


function RedEnvelopesSendSLRedView:ClearAllToggle( )
    for i = 1, #self.numberToggle do
        self.numberToggle[i].isOn = false
    end
    self.sendButton.interactable = false
end

function RedEnvelopesSendSLRedView:NumberChoose(toggle, isChoose)
    --添加
    if isChoose == true then
        self.sendButton.interactable = true
        self.currentToggle = toggle
    end
end

function RedEnvelopesSendSLRedView:GetRedLeiNumber()
    return tonumber(self.currentToggle.name)
end

return  RedEnvelopesSendSLRedView