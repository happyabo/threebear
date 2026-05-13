
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class QRCodeView
local QRCodeView = Class('QRCodeView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

function QRCodeView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/qrcode/public_qrcode.prefab", "Public_QRCode", 1)
    self.qrCodeImage = GetComponentWithPath(self.root, "main/panelbg/Img_QRCode", ComponentTypeName.Image)
    
end


function QRCodeView:on_view_init() 
    
end



return QRCodeView