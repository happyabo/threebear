local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")
local stringutil = require("util.string_util")
--- @class MailView : View
local MailView = class("mailView", View)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ComponentTypeName
local atlasPath = "public/module/mail/public_mail.atlas"


-- MailView.AdaptScreen = true
function MailView:initialize(...)
    View.initialize(self, "public/module/mail/public_mail.prefab", "Public_Mail")

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject

    self.mailList = {}
    self.mailItme = GetComponentWithPath(self.root, "BG/item", ComponentTypeName.Transform).gameObject
    self.mailListParent = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopScrollerController)

    self.noneImage = GetComponentWithPath(self.root, "BG/none", ComponentTypeName.Transform).gameObject

    self.goleagueButton = GetComponentWithPath(self.root, "GoBtn", ComponentTypeName.Transform).gameObject
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject
end

function MailView:ShowMailItemInfo(obj,maillist, index)
    if maillist == nil  then
        return nil
    end
    local item = obj
    if item then
        item.name = tostring(index)
        self.mailList[index] = item
        self:ShowItemInfo(item, maillist, index)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end

    return nil
end

function MailView:ShowItemInfo(item, maillist, index)
    -- msgId 领取发送的ID   addTime 显示时间   content 文本内容 title标题
    --value奖励金币的数值 received 0=未领取 1=已领取 msgType 0文本邮件 1奖励邮件
    local timeText = GetComponentWithPath(item, "time", ComponentTypeName.Text)
    local contentText = GetComponentWithPath(item, "neirong", ComponentTypeName.Text)
    local flagobj = GetComponentWithPath(item, "flag", ComponentTypeName.Transform).gameObject

    local desobj = GetComponentWithPath(item, "shanchuBtn", ComponentTypeName.Transform).gameObject

    local getobj = GetComponentWithPath(item, "tongyiBtn", ComponentTypeName.Transform).gameObject

    if maillist.msgType == 0 then
        ModuleCache.ComponentManager.SafeSetActive(flagobj, false)
        ModuleCache.ComponentManager.SafeSetActive(getobj, false)
        ModuleCache.ComponentManager.SafeSetActive(desobj, true)
        timeText.text = maillist.addTime
        contentText.text = maillist.content
    else
        timeText.text = maillist.addTime
        contentText.text = maillist.content

        if maillist.received == 0 then
            ModuleCache.ComponentManager.SafeSetActive(flagobj, false)
            ModuleCache.ComponentManager.SafeSetActive(getobj, true)
            ModuleCache.ComponentManager.SafeSetActive(desobj, false)
        else
            ModuleCache.ComponentManager.SafeSetActive(flagobj, true)
            ModuleCache.ComponentManager.SafeSetActive(getobj, false)
            ModuleCache.ComponentManager.SafeSetActive(desobj, true)
        end
    end
end

function MailView:NoneImageState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.noneImage, state)
end

return MailView
