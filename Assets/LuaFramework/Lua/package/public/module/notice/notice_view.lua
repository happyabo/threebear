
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
    View.initialize(self, "public/module/notice/public_notice.prefab", "Public_Notice", 2)
    
    self.noticeText = GetComponentWithPath(self.root, "main/panelbg/contentbg/Text", ComponentTypeName.Text)
    self.weiXinText = GetComponentWithPath(self.root, "main/panelbg/wx/tip", ComponentTypeName.Text)
    self.weiXinObj = GetComponentWithPath(self.root, "main/panelbg/wx", ComponentTypeName.Transform).gameObject
end


function NoticeView:on_view_init() 
    
end


function NoticeView:ShowNotice(notice)

    if  BasicSettings.kefuWeixin ~= nil and BasicSettings.kefuWeixin ~= ""  then
        ModuleCache.ComponentUtil.SafeSetActive(self.weiXinObj, true)
        self.weiXinText.text = "官方客服微信：" .. BasicSettings.kefuWeixin
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.weiXinObj, false)
    end

    if notice and notice.content ~= "" then
        self.noticeText.text = notice.content
    else
        self.noticeText.text = "暂无公告"
    end

end

return NoticeView