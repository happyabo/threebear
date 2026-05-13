local Class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================
---@class StoreView
local StoreView = Class("storeView", View)

local ModuleCache = ModuleCache
local UnityEngine = UnityEngine
local Util = Util
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentUtil = ModuleCache.ComponentUtil
local ViewUtil = ModuleCache.ViewUtil

local bean_Config = require("package.public.config.bean_config")
local diamond_Config = require("package.public.config.diamond_config")
local prop_Config = require("package.public.config.prop_config")

local ComponentTypeName = ComponentTypeName

local items_Content = {}

local atlasPath = "public/module/store/public_storestore.atlas"

local items_BeanList = {}
local items_DiamondList = {}
local items_PropList = {}


function StoreView:initialize(...)
    View.initialize(self, "public/module/store/public_windowstore.prefab", "Public_WindowStore", 1)
    --[[
    商城组件(添加货币)
    ]]
    -- 添加金币按钮
    self.btn_AddBea = GetComponentWithPath(self.root, "store_CurrencyInfo/Beans/btn_AddBea", ComponentTypeName.Button)
    -- 添加钻石按钮
    self.btn_AddDiam = GetComponentWithPath(self.root, "store_CurrencyInfo/Diamond/btn_AddDiam", ComponentTypeName.Button)
    -- 添加点券按钮
    self.btn_AddCoup = GetComponentWithPath(self.root, "store_CurrencyInfo/Coupon/btn_AddCoup", ComponentTypeName.Button)
    
    -- 货币数量显示
    self.text_Beans = GetComponentWithPath(self.root, "store_CurrencyInfo/Beans/text_Beans", ComponentTypeName.Text)
    self.text_Diamond = GetComponentWithPath(self.root, "store_CurrencyInfo/Diamond/text_Diamond", ComponentTypeName.Text)
    self.text_Coupon = GetComponentWithPath(self.root, "store_CurrencyInfo/Coupon/text_Coupon", ComponentTypeName.Text)
    
    
    --[[
    区分商品类型组件
    ]]
    -- ToggleGroup
    self.store_OptionToggleGroup = GetComponentWithPath(self.root, "store_OptionGroup", ComponentTypeName.ToggleGroup)
    -- 金币Toggle
    self.toggle_Bean = GetComponentWithPath(self.root, "store_OptionGroup/toggle_Bean", ComponentTypeName.Toggle)
    -- 钻石Toggle
    self.toggle_Diamond = GetComponentWithPath(self.root, "store_OptionGroup/toggle_Diamond", ComponentTypeName.Toggle)
    -- 道具Toggle
    self.toggle_Prop = GetComponentWithPath(self.root, "store_OptionGroup/toggle_Prop", ComponentTypeName.Toggle)
    
    
    
    -- 存放item_bean_Prefab的容器
    self.store_bean_ItemList = GetComponentWithPath(self.root, 'store_bean_ItemList', ComponentTypeName.Transform)
    
    -- 存放item_diamond_Prefab的容器
    self.store_diamond_ItemList = GetComponentWithPath(self.root, 'store_diamond_ItemList', ComponentTypeName.Transform)
    
    -- item_prop_Prefab的容器
    self.store_prop_ItemList = GetComponentWithPath(self.root, 'store_prop_ItemList', ComponentTypeName.Transform)
    
    -- item_StoreElement预制体
    self.item_bean_Prefab = GetComponentWithPath(self.root, 'store_bean_ItemList/Item_StoreElement', ComponentTypeName.Transform)
    self.item_diamond_Prefab = GetComponentWithPath(self.root, 'store_diamond_ItemList/Item_StoreElement', ComponentTypeName.Transform)
    self.item_prop_Prefab = GetComponentWithPath(self.root, 'store_prop_ItemList/Item_StoreElement', ComponentTypeName.Transform)
    
    -- 关闭按钮
    self.store_CloseBtn = GetComponentWithPath(self.root, "store_CloseBtn", ComponentTypeName.Button)
    
    -- Vip特权按钮
    self.store_VipBtn = GetComponentWithPath(self.root, "store_VipBtn", ComponentTypeName.Button)
    
    --
    self.products = {}
    
    -- 默认显示bean_itemlist
    self:refrensh_store_bean_itemlist()

end


-- 重写pairs
local override_pairs = function(sortList)
    local temp = {}
    for key, v in pairs(sortList) do
        temp[#temp + 1] = tonumber(key)
    end
    table.sort(temp)
    local i = 0
    return function()
        i = i + 1
        return temp[i], sortList[temp[i]]
    end
end



function StoreView:refrensh_player_currencyinfo(playerInfo)

    -- -- 刷新Player信息
    -- local result_Bean = (math.floor(playerInfo.coin / 10000) > 0) and ((math.floor(playerInfo.coin / 10000) >= 1000) and string.format("%.0f", playerInfo.coin / 10000) .. "万" or string.format("%.1f", playerInfo.coin / 10000) .. "万") or playerInfo.coin
    -- local result_Diamond = (math.floor(playerInfo.diamond / 10000) > 0) and ((math.floor(playerInfo.diamond / 10000) >= 1000) and string.format("%.0f", playerInfo.diamond / 10000) .. "万" or string.format("%.1f", playerInfo.diamond / 10000) .. "万") or playerInfo.diamond
    -- self.textBeanNum.text = result_Bean
    -- self.textDiamondNum.text = result_Diamond

    -- local result_Bean = 0
    -- local result_Diamond = 0
    -- if (math.floor(playerInfo.coin / 10000) > 0) then
    --     result_Bean = ((math.floor(playerInfo.coin / 10000) >= 1000) and string.format("%.0f", playerInfo.coin / 10000) .. "万" or string.format("%.1f", playerInfo.coin / 10000) .. "万")
    --     else
    --     result_Bean = playerInfo.coin
    -- end

    -- if (math.floor(playerInfo.diamond / 10000) > 0) then
    --     result_Diamond = ((math.floor(playerInfo.diamond / 10000) >= 1000) and string.format("%.0f", playerInfo.diamond / 10000) .. "万" or string.format("%.1f", playerInfo.diamond / 10000) .. "万")
    -- else
    --     result_Diamond = playerInfo.diamond
    -- end

    -- print(Util.format_number(playerInfo.coin))
    -- print(Util.format_number(playerInfo.diamond))


    -- 刷新View数据
    self.text_Diamond.text = Util.format_number(playerInfo.diamond)
    self.text_Beans.text = Util.format_number(playerInfo.coin)

end


function StoreView:get_item_data(obj)
    if obj then
        return  self.products[obj.gameObject.name]
    else
        --HelpFun.LogMain("表中暂不存在该商品信息")
    end
end

-- 刷新bean
function StoreView:refrensh_store_bean_itemlist()
    if #items_BeanList < 2 then
        for key, value in override_pairs(bean_Config) do
            local item = {}
            local temp = ComponentUtil.InstantiateLocal(self.item_bean_Prefab.gameObject, self.store_bean_ItemList.gameObject)
            -- local temp = ViewUtil.InitGameObject("public/module/store/item_storeelement.prefab", "Item_StoreElement", self.store_bean_ItemList.gameObject);
            ComponentUtil.SafeSetActive(temp, true)
            self:refrensh_item_info(temp, value)
            temp.name = "Bean" .. #items_BeanList
            item.index = key
            item.data = value
            item.gameObject = temp
            items_BeanList[#items_BeanList + 1] = item
            self.products[temp.name] = item
        end
    else
        self:refrensh_all_list()
    end
end

-- 刷新diamond
function StoreView:refrensh_store_diamond_itemlist()
    if #items_DiamondList < 2 then
        for key, value in override_pairs(diamond_Config) do
            local item = {}
            local temp = ComponentUtil.InstantiateLocal(self.item_diamond_Prefab.gameObject, self.store_diamond_ItemList.gameObject) -- 复制(克隆)
            -- local temp = ViewUtil.InitGameObject("public/module/store/item_storeelement.prefab", "Item_StoreElement", self.store_diamond_ItemList.gameObject); -- 加载
            ComponentUtil.SafeSetActive(temp, true)
            temp.name = "Diamond" .. #items_DiamondList
            self:refrensh_item_info(temp, value)
            item.index = key
            item.data = value
            item.gameObject = temp
            items_DiamondList[#items_DiamondList + 1] = item
            self.products[temp.name] = item
        end
    else
        self:refrensh_all_list()
    end
end

-- 刷新prop
function StoreView:refrensh_store_prop_itemlist()
    if #items_PropList < 2 then
        for key, value in override_pairs(prop_Config) do
            local item = {}
            local temp = ComponentUtil.InstantiateLocal(self.item_prop_Prefab.gameObject, self.store_prop_ItemList.gameObject)
            -- local temp = ViewUtil.InitGameObject("public/module/store/item_storeelement.prefab", "Item_StoreElement", self.store_prop_ItemList.gameObject);
            ComponentUtil.SafeSetActive(temp, true)
            temp.name = "Prop" .. #items_DiamondList
            self:refrensh_item_info(temp, value)
            item.index = key
            item.data = value
            item.gameObject = temp
            items_PropList[#items_PropList + 1] = item
            self.products[temp.name] = item
        end
    else
        self:refrensh_all_list()
    end
end


-- 显示当前list
function StoreView:refrensh_all_list()
    if self.toggle_Bean.isOn then
        ComponentUtil.SafeSetActive(self.store_bean_ItemList.gameObject, true)
        ComponentUtil.SafeSetActive(self.store_diamond_ItemList.gameObject, false)
        ComponentUtil.SafeSetActive(self.store_prop_ItemList.gameObject, false)
    elseif self.toggle_Diamond.isOn then
        ComponentUtil.SafeSetActive(self.store_bean_ItemList.gameObject, false)
        ComponentUtil.SafeSetActive(self.store_diamond_ItemList.gameObject, true)
        ComponentUtil.SafeSetActive(self.store_prop_ItemList.gameObject, false)
    elseif self.toggle_Prop.isOn then
        ComponentUtil.SafeSetActive(self.store_bean_ItemList.gameObject, false)
        ComponentUtil.SafeSetActive(self.store_diamond_ItemList.gameObject, false)
        ComponentUtil.SafeSetActive(self.store_prop_ItemList.gameObject, true)
    end
end


-- 刷新具体格子的数据
function StoreView:refrensh_item_info(item, item_Data)
    -- Item的图标
    local img_Icon = GetComponentWithPath(item.gameObject, 'Img_Icon', ComponentTypeName.Image)
    -- Item的赠送数量
    local text_PresentNum = GetComponentWithPath(item.gameObject, 'text_PresentNum', ComponentTypeName.Text)
    -- 是否赠送或优惠
    local img_IsPresent = GetComponentWithPath(item.gameObject, 'Img_IsPresent', ComponentTypeName.Image)
    -- Item的信息展示
    local text_Info = GetComponentWithPath(item.gameObject, 'text_Info', ComponentTypeName.Text)
    -- Item的信息展示
    local text_Price = GetComponentWithPath(item.gameObject, 'text_Price', ComponentTypeName.Text)
    
    -- 对应组件进行赋值
    img_Icon.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, item_Data['Icon_Path'])
    
    -- 设置为默认尺寸
    img_Icon:SetNativeSize()
    
    --[[
    区分不同的ToggleType
    ]]
    if self.toggle_Bean.isOn then
        text_Info.text = item_Data['bean_Num'] .. 'D'
        text_PresentNum.text = '+' .. item_Data['present_BeanNum'] .. 'D'
        text_Price.text = 'Y' .. item_Data['need_Money']
        ComponentUtil.SafeSetActive(img_IsPresent.gameObject, item_Data['is_Present'])
        ComponentUtil.SafeSetActive(text_PresentNum.gameObject, item_Data['is_Present'])
    
    elseif self.toggle_Diamond.isOn then
        text_Info.text = item_Data['diamond_Num'] .. 'Z'
        text_PresentNum.text = '+' .. item_Data['present_DiamondNum'] .. 'Z'
        text_Price.text = 'Y' .. item_Data['need_Money']
        ComponentUtil.SafeSetActive(img_IsPresent.gameObject, item_Data['is_Present'])
        ComponentUtil.SafeSetActive(text_PresentNum.gameObject, item_Data['is_Present'])
    
    elseif self.toggle_Prop.isOn then
        text_Info.text = item_Data['tool_Num'] .. 'Q'
        text_Price.text = 'Z' .. item_Data['need_Diamond']
        img_IsPresent.sprite = ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "store_jiaobiao_youhui")
        ComponentUtil.SafeSetActive(img_IsPresent.gameObject, item_Data['is_Discounts'])
        ComponentUtil.SafeSetActive(text_PresentNum.gameObject, false)
    end

end

return StoreView
