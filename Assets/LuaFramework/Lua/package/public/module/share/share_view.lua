local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class ShareView
local ShareView = Class('shareView', View)

local ModuleCache = ModuleCache
local ViewUtil = ModuleCache.ViewUtil;
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

function ShareView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/share/public_share.prefab", "Public_Share", 1)

    self.btnBG = GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Button)    --底板 点击关闭
    self.objBG = GetComponentWithPath(self.root, "BG", ComponentTypeName.Transform).gameObject    --主面板
    self.btnClose = GetComponentWithPath(self.root, "btnClose", ComponentTypeName.Button)    --返回按钮
    self.btnShareChat = GetComponentWithPath(self.root, "BG/btn/btn_haoyou", ComponentTypeName.Button)    --分享到群聊
    self.btnShareFriend = GetComponentWithPath(self.root, "BG/btn/btn_pengyouquan", ComponentTypeName.Button)    --分享到朋友圈
    self.objShareImg = GetComponentWithPath(self.root, "ShareImg", ComponentTypeName.Transform).gameObject    --分享的大图
    self.objShareChoose = GetComponentWithPath(self.root, "PanelChoose", ComponentTypeName.Transform).gameObject    --分享的选择界面
    self.imgShareCode = GetComponentWithPath(self.root, "ShareImg/ShareCode", ComponentTypeName.Image)    --分享的二维码
    self.txtShareCode = GetComponentWithPath(self.root, "ShareImg/Text", ComponentTypeName.Text)    --分享的分享码
end



return ShareView
