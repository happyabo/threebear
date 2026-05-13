-- local atlasPath = "public/module/store/public_storestore.atlas"
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================
local FaceIconConfig = require("package.public.config.faceicon_config")-- 得到表情的配置表
local ChatInfoConfig = require("package.public.config.chatinfo_config")-- 得到表情的配置表

-- 引用
local TableChatToolsView = Class('tableChatToolsView', View)

local ModuleCache = ModuleCache

local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ModuleCache.ComponentTypeName
local ComponentUtil = ModuleCache.ComponentUtil

local controllWidth = 432
local vChildWidth = 34
local CSmartTimer = ModuleCache.SmartTimer.instance

-- local atlasPath = "public/module/tablechattools/public_tablechattoolsdonghua.atlas"
function TableChatToolsView:initialize(...)
    -- self.curTableData = TableManager.curTableData
    -- self.config = Config
    -- 初始View
    View.initialize(self, "public/module/tablechattools/public_tablechattools.prefab", "Public_TableChatTools", 1)
    
    self:InitTableChatTools()

    self:refrensh_faceicon_view()-- 初始化item
end


--[[
聊天工具(组件)
]]
function TableChatToolsView:InitTableChatTools()
    
    --[[
    ToggleOption
    ]]
    self.toggleOption = GetComponentWithPath(self.root, "chat_ToggleOption", ComponentTypeName.ToggleGroup)
    -- 表情界面Toggle
    self.toggle_FaceIcon = GetComponentWithPath(self.root, "chat_ToggleOption/toggle_FaceIcon", ComponentTypeName.Toggle)
    -- 聊天界面Toggle
    self.toggle_ChatInfo = GetComponentWithPath(self.root, "chat_ToggleOption/toggle_ChatInfo", ComponentTypeName.Toggle)
    
    --[[
    表情列表
    ]]
    self.face_IconList = GetComponentWithPath(self.root, "face_IconList", ComponentTypeName.Transform)
    
    self.face_Icon_Content = GetComponentWithPath(self.root, "face_IconList/Viewport/Content", ComponentTypeName.Transform)
    
    self.faceIncon_Item = GetComponentWithPath(self.root, "face_IconList/Viewport/Content/FaceIcon_Item", ComponentTypeName.Transform)
    
    --[[
    聊天列表
    ]]
    self.chat_InfoList = GetComponentWithPath(self.root, "chat_InfoList", ComponentTypeName.Transform)
    
    self.chat_Info_Content = GetComponentWithPath(self.root, "chat_InfoList/Viewport/Content", ComponentTypeName.Transform)
    
    self.chatInfo_Item = GetComponentWithPath(self.root, "chat_InfoList/Viewport/Content/ChatInfo_Item", ComponentTypeName.Transform)
    
    self.btn_Close = GetComponentWithPath(self.root, "btn_Close", ComponentTypeName.Button)
    
    -- 存放所有的item
    self.items = {}
    
    -- 存放faceIcon_Item
    self.faceIcon_ItemList_isInit = false
    
    -- 存放chatInfo_Item
    self.chatInfo_ItemList_isInit = false

end

-- 初始化生成所有Item
function TableChatToolsView:refrensh_faceicon_view()
    if not self.faceIcon_ItemList_isInit then -- chat_Info_Content
        for i, v in ipairs(FaceIconConfig) do
            local item_FaceIcon = {}
            local temp = ComponentUtil.InstantiateLocal(self.faceIncon_Item.gameObject, self.face_Icon_Content.gameObject)
            ComponentUtil.SafeSetActive(temp, true)
            self:refrensh_item_info(temp, v)
            item_FaceIcon.index = i
            temp.gameObject.name = 'faceIcon_' .. i
            item_FaceIcon.gameObject = temp
            self.items[temp.name] = item_FaceIcon
        end
        self.faceIcon_ItemList_isInit = true
    end
    ComponentUtil.SafeSetActive(self.face_IconList.gameObject, true)
    ComponentUtil.SafeSetActive(self.chat_InfoList.gameObject, false)
end

-- 刷新chatinfo_view
function TableChatToolsView:refrensh_chatinfo_view(data)-- ChatInfoConfig
    if not self.chatInfo_ItemList_isInit then
        for i, v in ipairs(ChatInfoConfig) do
            local item_ChatInfo = {}
            local temp = ComponentUtil.InstantiateLocal(self.chatInfo_Item.gameObject, self.chat_Info_Content.gameObject)
            ComponentUtil.SafeSetActive(temp, true)
            self:refrensh_item_info(temp, v)
            item_ChatInfo.index = i
            temp.gameObject.name = 'chatInfo_' .. i
            item_ChatInfo.gameObject = temp
            self.items[temp.name] = item_ChatInfo
        end
        self.chatInfo_ItemList_isInit = true
    end
    ComponentUtil.SafeSetActive(self.face_IconList.gameObject, false)
    ComponentUtil.SafeSetActive(self.chat_InfoList.gameObject, true)
end

function TableChatToolsView:get_item_info(itemName)
    return self.items[itemName]
end


-- 刷新具体Item的显示数据
function TableChatToolsView:refrensh_item_info(item_Prefab, item_Data)
    if self.toggle_FaceIcon.isOn then
        local face_Icon = GetComponentWithPath(self.face_Icon_Content.gameObject, item_Prefab.name, ComponentTypeName.Image)
        face_Icon.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(item_Data.AssetBundle_Path, item_Data.Icon_Name)
    elseif self.toggle_ChatInfo.isOn then
        local chat_Info = GetComponentWithPath(item_Prefab.gameObject, 'text_Content', ComponentTypeName.Text)
        chat_Info.text = item_Data['chat_Info']
    end
end

return TableChatToolsView
