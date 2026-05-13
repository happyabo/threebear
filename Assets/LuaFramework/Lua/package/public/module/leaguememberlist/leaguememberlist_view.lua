local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueMemberListView = Class('LeagueMemberListView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager
local Manager = require("manager.function_manager")

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leaguememberlist/public_leaguememberlist.atlas"

function LeagueMemberListView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguememberlist/public_leaguememberlist.prefab", "Public_LeagueMemberList", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.lookAtBtn = GetComponentWithPath(self.root, "BG/Botton/lookAtBtn", ComponentTypeName.Transform).gameObject
    self.addBtn = GetComponentWithPath(self.root, "BG/Botton/addBtn", ComponentTypeName.Transform).gameObject
    self.idInputField = GetComponentWithPath(self.root, "BG/Botton/IDInputField", ComponentTypeName.InputField)
    
    self.managerPart =  GetComponentWithPath(self.root, "BG/Botton", ComponentTypeName.Transform).gameObject

    self.memberList = {}
    self.memberItme = GetComponentWithPath(self.root, "BG/Item", ComponentTypeName.Transform).gameObject
    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopScrollerController)
   
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject  

    self.iconObj = self.CachedComponents["icon"]
end

function LeagueMemberListView:ShowMemberInfo(obj, LeagueMemberS2C, index, id)
    local item = obj
    if item then
        item.name = tostring(index)
        self.memberList[index] = item
        self:ShowInfo(item, LeagueMemberS2C, index, id)
        ModuleCache.ComponentManager.SafeSetActive(item, true)
        return ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.RectTransform)
    end
    return nil
end

function LeagueMemberListView:UpdateMemeberInfo(LeagueMemberS2C, index, id)
    local item = self.memberList[index]
    if not HelpFun.GameObjectIsNull(item) then
        self:ShowInfo(item, LeagueMemberS2C, index, id)
    end
end

function LeagueMemberListView:ShowInfo(itemRoot, LeagueMemberS2CList, index, id)
    --循环4个
    for i=1, 4 do
        local item = itemRoot.transform:GetChild(i-1).gameObject
        item:SetActive(false)
    end
    for i=1, 4 do
        local curIndex = (index - 1) * 4 + i
        if LeagueMemberS2CList[curIndex] == nil then
            break
        end
        local item = itemRoot.transform:GetChild(i-1).gameObject
        local LeagueMemberS2C = LeagueMemberS2CList[curIndex]
        local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
        nameText.text = LeagueMemberS2C.name
        
        local bkImage = ModuleCache.ComponentManager.GetComponent(item, ComponentTypeName.Image)
        --自己
        if LeagueMemberS2C.uid == id then
            bkImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_bg_1")
            nameText.color = Color.New(1,1,1,1)
        --盟主 合伙人 管理员
        elseif LeagueMemberS2C.role == 1 or LeagueMemberS2C.role == 2 or LeagueMemberS2C.ismanage == 1 then
            bkImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_bg_2")
            nameText.color = Color.New(21/255,76/255,130/255,1)
        --普通玩家
        else
            bkImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_bg_3")
            nameText.color = Color.New(21/255,76/255,130/255,1)
        end

        
        local headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)
        headImage.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/public/public_public.atlas", "defaultUnion")
        local copy= ModuleCache.ComponentUtil.InstantiateLocal(headImage.gameObject, headImage.gameObject.transform.parent.gameObject)
        Manager.DestroyObject(headImage.gameObject)
        copy.name="headSprite"
        headImage = GetComponentWithPath(item, "head/headSprite", ComponentTypeName.Image)

        HelpFun.DownLoadAndSetImage(LeagueMemberS2C.headurl, headImage)

        local stateImgae = GetComponentWithPath(item, "online", ComponentTypeName.Image)
        if LeagueMemberS2C.online == 0 then
            stateImgae.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_zi_lixian")
        else
            stateImgae.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_zi_zaixian")
        end

        --显示标志
        local flagImage = GetComponentWithPath(item, "flag", ComponentTypeName.Image)
        if LeagueMemberS2C.role == 1 or LeagueMemberS2C.role == 2 or LeagueMemberS2C.ismanage == 1 then
            ModuleCache.ComponentManager.SafeSetActive(flagImage.gameObject, true)
            if LeagueMemberS2C.role == 2 then
                flagImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_mengzhu")
            elseif LeagueMemberS2C.ismanage == 1 then
                flagImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_guanliyuan")
            else
                flagImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_hehuoren")
            end
            flagImage:SetNativeSize()
        else
            ModuleCache.ComponentManager.SafeSetActive(flagImage.gameObject, false)
        end
        item.name = tostring(curIndex)
        if LeagueMemberS2CList[curIndex] ~= nil then
            item:SetActive(true)
        else
            item:SetActive(false)
        end
        --item:SetActive(LeagueMemberS2CList[curIndex] ~= nil)
    end

    
end

function LeagueMemberListView:ShowState(LeagueData)
    ModuleCache.ComponentManager.SafeSetActive(self.managerPart, LeagueData.role == 1 or LeagueData.role == 2)
end


function LeagueMemberListView:IconShowState(state)
    ModuleCache.ComponentManager.SafeSetActive(self.iconObj,state)
    ModuleCache.ComponentManager.SafeSetActive(self.LoopVerticalScrollRect.gameObject,not state)
end


return LeagueMemberListView
