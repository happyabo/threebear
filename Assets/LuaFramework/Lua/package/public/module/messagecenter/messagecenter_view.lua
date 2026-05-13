
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class MessageCenterView
local MessageCenterView = Class('MessageCenterView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function MessageCenterView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/messagecenter/public_messagecenter.prefab", "Public_MessageCenter", 1)

    self.closeButton =  GetComponentWithPath(self.root, "main/maskbg", ComponentTypeName.Transform).gameObject
    self.faqToggle = GetComponentWithPath(self.root, "main/bg/panel/Tabs/faq", ComponentTypeName.Toggle)
    self.chatToggle = GetComponentWithPath(self.root, "main/bg/panel/Tabs/chat", ComponentTypeName.Toggle)

    --常见部分
    self.faqPart = GetComponentWithPath(self.root, "main/bg/panel/Content/faq", ComponentTypeName.Transform).gameObject
    self.faqText = GetComponentWithPath(self.root, "main/bg/panel/Content/faq/ScrollView/Viewport/Content", ComponentTypeName.Text)
    

    --联系客服
    self.chatPart = GetComponentWithPath(self.root, "main/bg/panel/Content/chat", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "main/bg/panel/Content/chat/ScrollView", ComponentTypeName.LoopVerticalScrollRect)
    self.RightMessagePrefab = GetComponentWithPath(self.root, "main/bg/panel/Content/chat/pre/Item_R", ComponentTypeName.Transform).gameObject
    self.LeftMessagePrefab = GetComponentWithPath(self.root, "main/bg/panel/Content/chat/pre/Item_L", ComponentTypeName.Transform).gameObject
    self.itemParent = GetComponentWithPath(self.root, "main/bg/panel/Content/chat/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.messageList = {}    
    self.msgInputField = GetComponentWithPath(self.root, "main/bg/panel/Content/chat/InputField", ComponentTypeName.InputField)
    self.sendMsgButton = GetComponentWithPath(self.root, "main/bg/panel/Content/chat/Btn_Send", ComponentTypeName.Transform).gameObject
   
end


function MessageCenterView:on_view_init() 
    self.faqToggle.isOn = true
    self.chatToggle.isOn = false
    
    ModuleCache.ComponentUtil.SafeSetActive(self.faqPart, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.chatPart, false)
end

function MessageCenterView:ShowMessage(ChatData, pos)
    local item = nil
    if ChatData.replyType == 1 then
        item = ModuleCache.ComponentUtil.InstantiateLocal(self.RightMessagePrefab, self.itemParent)
    else    
        item = ModuleCache.ComponentUtil.InstantiateLocal(self.LeftMessagePrefab, self.itemParent)
    end
    self.messageList[pos] = item
    ModuleCache.ComponentUtil.SafeSetActive(item, true)
    item.name = tonumber(pos)

    local infoText =  GetComponentWithPath(item, "Img_BG/Text_Msg", ComponentTypeName.Text)
    local picImage =  GetComponentWithPath(item, "Img_BG/Img_Pic", ComponentTypeName.Image)
    if ChatData.msgType == 1 then
        ModuleCache.ComponentUtil.SafeSetActive(infoText.gameObject, true)
        ModuleCache.ComponentUtil.SafeSetActive(picImage.gameObject, false)

        infoText.text = ChatData.content

        local layoutElement = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.LayoutElement)
        layoutElement.minHeight =  infoText.preferredHeight + 70

        local  bg = GetComponentWithPath(item, "Img_BG", ComponentTypeName.RectTransform)
        bg.sizeDelta = Vector2.New(bg.sizeDelta.x, infoText.preferredHeight + 30)

    else
        ModuleCache.ComponentUtil.SafeSetActive(infoText.gameObject, false)
        ModuleCache.ComponentUtil.SafeSetActive(picImage.gameObject, true)

        HelpFun.DownLoadAndSetImage(ChatData.content, picImage)
    end

    local timeText = GetComponentWithPath(item, "Text_Time", ComponentTypeName.Text)
    timeText.text = ChatData.time


    return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
end

return MessageCenterView