local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueMemberInfoView = Class('LeagueMemberInfoView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leaguememberlist/public_leaguememberlist.atlas"
local stringutil = require('util.string_util')
function LeagueMemberInfoView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguememberinfo/public_leaguememberinfo.prefab", "Public_LeagueMemberInfo", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.lookAtBtn = GetComponentWithPath(self.root, "BG/logBtn", ComponentTypeName.Transform).gameObject
    self.deleteBtn = GetComponentWithPath(self.root, "BG/Botton/deleteBtn", ComponentTypeName.Transform).gameObject
    self.setParnterBtn = GetComponentWithPath(self.root, "BG/Botton/group/SetPartnerBtn", ComponentTypeName.Transform).gameObject
    self.setParnterFlag = GetComponentWithPath(self.root, "BG/Botton/group/SetPartnerBtn/Checkmark", ComponentTypeName.Transform).gameObject
    self.setManageBtn = GetComponentWithPath(self.root, "BG/Botton/group/SetManageBtn", ComponentTypeName.Transform).gameObject
    self.setManageFlag = GetComponentWithPath(self.root, "BG/Botton/group/SetManageBtn/Checkmark", ComponentTypeName.Transform).gameObject
    self.nameText = GetComponentWithPath(self.root, "BG/info/name", ComponentTypeName.Text)
    self.sexImage = GetComponentWithPath(self.root, "BG/info/sex", ComponentTypeName.Image)
    self.idText = GetComponentWithPath(self.root, "BG/info/id", ComponentTypeName.Text)
    self.ipText = GetComponentWithPath(self.root, "BG/info/ip", ComponentTypeName.Text)
    self.haedImage = GetComponentWithPath(self.root, "BG/info/head/headSprite", ComponentTypeName.Image)
    self.powerPart = GetComponentWithPath(self.root, "BG/Botton", ComponentTypeName.Transform).gameObject

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject   
    
    self.ShowepartnerInfo = GetComponentWithPath(self.root, "BG/Botton/group/ShowepartnerInfo", ComponentTypeName.Transform).gameObject

end

function LeagueMemberInfoView:ShowMemberInfo(data, id)
    -- --HelpFun.LogMain(stringutil.vardump(data))
    HelpFun.DownLoadAndSetImage(data.memberInfo.headurl, self.haedImage)
    self.nameText.text = "昵称：" .. data.memberInfo.name
    self.ipText.text = "IP：" .. data.memberInfo.ip
    self.idText.text = "ID：" .. data.memberInfo.uid

    ModuleCache.ComponentManager.SafeSetActive(self.powerPart, data.leagueData.role == 1 or data.leagueData.role == 2 and data.memberInfo.uid ~= id)
    if data.leagueData.role == 1 or data.leagueData.role == 2 then
        -- ModuleCache.ComponentManager.SafeSetActive(self.deleteBtn, false)
        ModuleCache.ComponentManager.SafeSetActive(self.setManageBtn, data.leagueData.role == 2)

        ModuleCache.ComponentManager.SafeSetActive(self.setParnterFlag, data.memberInfo.role == 1)
        ModuleCache.ComponentManager.SafeSetActive(self.setParnterBtn,  data.memberInfo.role == 0)
        ModuleCache.ComponentManager.SafeSetActive(self.ShowepartnerInfo, data.memberInfo.role == 1 and data.memberInfo.uid ~= id )
        ModuleCache.ComponentManager.SafeSetActive(self.setManageFlag, data.memberInfo.ismanage == 1)
        --ModuleCache.ComponentManager.SafeSetActive(self.sexImage.gameObject, false)
        if data.leagueData.role == 2 then
            --self.setParnterBtn.transform.localPosition = Vector3.New(137, -64, 0)
            -- self.lookAtBtn.transform.localPosition = Vector3.New(0, 90, 0)
        else
            --self.setParnterBtn.transform.localPosition = Vector3.New(0, -64, 0)
            -- self.lookAtBtn.transform.localPosition = Vector3.New(0, 54, 0)
            
        end



    end

    if data.memberInfo.sex == 2 then
        self.sexImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_v")
    else
        self.sexImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_n")
    end

    if data.memberInfo.role == 1 or data.memberInfo.role == 2  then
        ModuleCache.ComponentManager.SafeSetActive(self.deleteBtn, false)
    else
        ModuleCache.ComponentManager.SafeSetActive(self.deleteBtn, true)
    end
    local newrecttrans =  self.lookAtBtn.transform:GetComponent("RectTransform") 
    if (data.leagueData.role == 1 or data.leagueData.role == 2)  and data.memberInfo.uid == id then
        newrecttrans.offsetMax = Vector2(newrecttrans.offsetMax.x,90)
        newrecttrans.offsetMin = Vector2(newrecttrans.offsetMin.x,90)
        newrecttrans.sizeDelta = Vector2(238,71)
    else
        newrecttrans.offsetMax = Vector2(newrecttrans.offsetMax.x,54)
        newrecttrans.offsetMin = Vector2(newrecttrans.offsetMin.x,54)
        newrecttrans.sizeDelta = Vector2(238,71)
    end
    -- --HelpFun.LogMain(stringutil.vardump(self.lookAtBtn.transform) )
end


return LeagueMemberInfoView
