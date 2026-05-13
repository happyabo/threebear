
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class NoticeView
local NoticeView = Class('NoticeView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function NoticeView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/feedback/public_feedback.prefab", "Public_FeedBack", 2)
    
    self.feedBackInputField = GetComponentWithPath(self.root, "main/panelbg/InputField", ComponentTypeName.InputField)
    self.weiXinText = GetComponentWithPath(self.root, "main/panelbg/wx/tip", ComponentTypeName.Text)
    self.weiXinObj = GetComponentWithPath(self.root, "main/panelbg/wx", ComponentTypeName.Transform).gameObject
    self:WeiXin()
end


function NoticeView:on_view_init() 
    
end


function NoticeView:WeiXin()

    if  BasicSettings.kefuWeixin ~= nil and BasicSettings.kefuWeixin ~= ""  then
        ModuleCache.ComponentUtil.SafeSetActive(self.weiXinObj, true)
        self.weiXinText.text = "官方客服微信：" .. BasicSettings.kefuWeixin
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.weiXinObj, false)
    end

end



return NoticeView