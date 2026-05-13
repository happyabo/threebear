local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueFindPlayerView = Class('LeagueFindPlayerView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leaguememberlist/public_leaguememberlist.atlas"

function LeagueFindPlayerView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguefindplayer/public_leaguefindplayer.prefab", "Public_LeagueFindPlayer", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.lookButton = GetComponentWithPath(self.root, "BG/bg/findBtn", ComponentTypeName.Transform).gameObject
    self.idInputField = GetComponentWithPath(self.root, "BG/bg/bg_find", ComponentTypeName.InputField)

    self.playerInfoObj = GetComponentWithPath(self.root, "BG/playerInfo", ComponentTypeName.Transform).gameObject
    self.powerPart = GetComponentWithPath(self.root, "BG/playerInfo/Botton", ComponentTypeName.Transform).gameObject
    self.setParnterToggle = GetComponentWithPath(self.root, "BG/playerInfo/Botton/SetPartnerBtn", ComponentTypeName.Toggle)
    self.setManageToggle = GetComponentWithPath(self.root, "BG/playerInfo/Botton/SetManageBtn", ComponentTypeName.Toggle)
    self.nameText = GetComponentWithPath(self.root, "BG/playerInfo/info/name", ComponentTypeName.Text)
    self.sexImage = GetComponentWithPath(self.root, "BG/playerInfo/info/sex", ComponentTypeName.Image)
    self.idText = GetComponentWithPath(self.root, "BG/playerInfo/info/id", ComponentTypeName.Text)
    self.ipText = GetComponentWithPath(self.root, "BG/playerInfo/info/ip", ComponentTypeName.Text)
    self.addPlayerButton = GetComponentWithPath(self.root, "BG/playerInfo/Botton/addBtn", ComponentTypeName.Transform).gameObject
    self.cancelButton = GetComponentWithPath(self.root, "BG/playerInfo/Botton/cancelBtn", ComponentTypeName.Transform).gameObject

    self.addPlayerObj =  GetComponentWithPath(self.root, "BG/find", ComponentTypeName.Transform).gameObject
    self.invateCode = GetComponentWithPath(self.root, "BG/find/code", ComponentTypeName.Text)

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject
    self.haedImage = GetComponentWithPath(self.root, "BG/playerInfo/info/head/headSprite", ComponentTypeName.Image)
    self.copyButton = GetComponentWithPath(self.root, "BG/find/copyBtn", ComponentTypeName.Transform).gameObject
    self.btnAddInvate = GetComponentWithPath(self.root, "BG/find/findBtn", ComponentTypeName.Transform).gameObject
end

function LeagueFindPlayerView:ShowMemberInfo(data, id)

    if data.memberInfo then
        ModuleCache.ComponentManager.SafeSetActive(self.addPlayerObj, false)
        ModuleCache.ComponentManager.SafeSetActive(self.playerInfoObj, true)
        HelpFun.DownLoadAndSetImage(data.memberInfo.headurl, self.haedImage)
        self.nameText.text = "昵称：" .. data.memberInfo.name
        self.ipText.text = "IP：" .. data.memberInfo.ip
        self.idText.text = "ID：" .. data.memberInfo.uid
    
        ModuleCache.ComponentManager.SafeSetActive(self.setManageToggle.gameObject, data.leagueData.role == 2)
    
        if data.leagueData.role == 2 then
            self.setParnterToggle.transform.localPosition = Vector3.New(137, -64, 0)
        else
            self.setParnterToggle.transform.localPosition = Vector3.New(0, -64, 0)
        end
    
        if data.memberInfo.sex == 2 then
             self.sexImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_n")
        else
             self.sexImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_v")
        end
    else
        ModuleCache.ComponentManager.SafeSetActive(self.addPlayerObj, true)
        ModuleCache.ComponentManager.SafeSetActive(self.playerInfoObj, false)
        self.invateCode.text = "我的邀请码: " .. data.leagueData.invitationcode
    end

end


return LeagueFindPlayerView
