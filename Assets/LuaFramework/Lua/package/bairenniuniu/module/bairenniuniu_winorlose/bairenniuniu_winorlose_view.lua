
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class BaiRenNiuNiu_WinOrLoseView
local BaiRenNiuNiu_WinOrLoseView = Class('BaiRenNiuNiu_WinOrLoseView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local baiRenNiuNiuAtlasPaht = "bairenniuniu/module/winorlose/bairenniuniu_winorlose.atlas"

function BaiRenNiuNiu_WinOrLoseView:initialize(...)
    -- 初始View
    View.initialize(self, "bairenniuniu/module/winorlose/bairenniuniu_winorlose.prefab", "BaiRenNiuNiu_WinOrLose", 2)
  

    self.closeButton = GetComponentWithPath(self.root, "root/btn_close", ComponentTypeName.Transform).gameObject
    self.itemList = {}
    self.itemList[1] =  GetComponentWithPath(self.root, "root/winList/V/C/1", ComponentTypeName.Transform).gameObject
    self.itemParent = GetComponentWithPath(self.root, "root/winList/V/C", ComponentTypeName.Transform).gameObject

end


function BaiRenNiuNiu_WinOrLoseView:on_view_init() 
    
end

function BaiRenNiuNiu_WinOrLoseView:ShowPanel( data )
    self:HideItems()
    local count = 1
    local resusltList = {} 
    for i = 1, #data do
        if #data[i] == 4 then
            local item = nil
            if count > #self.itemList then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.itemList[1], self.itemParent)
                self.itemList[count] = item
            else
                item = self.itemList[count]
            end

			for j = 1, 4 do
                local result = string.sub(data[i], j, j)
                local resultImage = GetComponentWithPath(item, tostring(j), ComponentTypeName.Image)
                if result == "1" then
                    resultImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenNiuNiuAtlasPaht, "nn_ico_jilu_shengli")
                    resusltList[j] = (resusltList[j] or 0) + 1
                else
                    resultImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(baiRenNiuNiuAtlasPaht, "nn_ico_jilu_shibai")
                end
            end
            
            count = count + 1
            ModuleCache.ComponentUtil.SafeSetActive(item, true)
		end
	end

    for i = 1, 4 do
        local probabilityText = GetComponentWithPath(self.root, "root/probability/" .. i .. "/value", ComponentTypeName.Text)
        local probability = (resusltList[i] or 0) / (count - 1) * 100
        probabilityText.text = math.floor(probability) .. "%"
    end

end

function BaiRenNiuNiu_WinOrLoseView:HideItems( )
    for i = 1, #self.itemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.itemList[i] , false)
    end
end

return BaiRenNiuNiu_WinOrLoseView