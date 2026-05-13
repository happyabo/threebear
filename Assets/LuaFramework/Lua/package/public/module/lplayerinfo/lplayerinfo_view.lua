local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
local stringutil = require('util.string_util')
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LPlayerInfoView = Class('LPlayerInfoView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/lplayerinfo/public_lplayerinfo.atlas"

function LPlayerInfoView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/lplayerinfo/public_lplayerinfo.prefab", "Public_LPlayerInfo", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/back/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.headImg = GetComponentWithPath(self.root, "BG/head/icon", ComponentTypeName.Image)
    self.nameText = GetComponentWithPath(self.root, "BG/info/name", ComponentTypeName.Text)
    self.changenameButton = GetComponentWithPath(self.root, "BG/info/xiugaiBtn", ComponentTypeName.Transform).gameObject
    self.idText = GetComponentWithPath(self.root, "BG/info/id", ComponentTypeName.Text)
    self.ipText = GetComponentWithPath(self.root, "BG/info/ip", ComponentTypeName.Text)
    self.phoneText = GetComponentWithPath(self.root, "BG/info/phone", ComponentTypeName.Text)
    self.phoneButton = GetComponentWithPath(self.root, "BG/info/bangdingBtn", ComponentTypeName.Transform).gameObject
    self.changeHeadButton = GetComponentWithPath(self.root, "BG/touxiangBtn", ComponentTypeName.Transform).gameObject
    
    self.bindingphoneButton = GetComponentWithPath(self.root, "BG/info/bangdingBtn", ComponentTypeName.Transform).gameObject

    self.bindingphoneSprite = GetComponentWithPath(self.root, "BG/bangdingshouji", ComponentTypeName.Transform).gameObject

    self.changePasswordButton = GetComponentWithPath(self.root, "BG/mimaBtn", ComponentTypeName.Transform).gameObject

    self.switchaccounButton = GetComponentWithPath(self.root, "BG/qiehuanBtn", ComponentTypeName.Transform).gameObject

    self.bgobj = GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject

    self.sexImage = GetComponentWithPath(self.root, "BG/info/sex", ComponentTypeName.Image)

    self.pos_v = GetComponentWithPath(self.root, "BG/info/pos_v", ComponentTypeName.Text)

    self.location_guanbi = GetComponentWithPath(self.root, "BG/info/location_kaiguan/guanbi", ComponentTypeName.Transform).gameObject

    self.location_kaiqi = GetComponentWithPath(self.root, "BG/info/location_kaiguan/kaiqi", ComponentTypeName.Transform).gameObject

    self.location_kaiguan = GetComponentWithPath(self.root, "BG/info/location_kaiguan", ComponentTypeName.Transform).gameObject

    self.changenameButton.gameObject:SetActive(AppData.isAppStore)
    self.changeHeadButton.gameObject:SetActive(AppData.isAppStore)
end

function LPlayerInfoView:SetPlayerInfo(playerinfo)
    HelpFun.DownLoadAndSetImage(playerinfo.customface, self.headImg)
    self.nameText.text = "昵称: " .. playerinfo.nickname
    self.idText.text = "ID: " .. playerinfo.id
    self.ipText.text = "IP: " .. Const.ClientIp
    if playerinfo.mobile == nil or playerinfo.mobile == "" then
        self.phoneText.text = "手机号: 手机暂未绑定"
    else
        self.phoneText.text = "手机号: " .. playerinfo.mobile
    end
    
    if playerinfo.showLocation ==  1 then
        --开启定位
        ModuleCache.ComponentUtil.SafeSetActive(self.location_guanbi, false)
        ModuleCache.ComponentUtil.SafeSetActive(self.location_kaiqi, true)
        self:begin_location(function(data)
            if data.address then
                self.pos_v.text = data.address
            end
        end)
    else
        --关闭定位
        ModuleCache.ComponentUtil.SafeSetActive(self.location_guanbi, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.location_kaiqi, false)
        self.pos_v.text = "未开启定位"
    end

    if playerinfo.gender == 2 then
        self.sexImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "PlayerInfo_ico_girl")
    else
        self.sexImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "PlayerInfo_ico_boy")
    end
    
    if playerinfo.mobile == "" then
        ModuleCache.ComponentUtil.SafeSetActive(self.bindingphoneButton, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.bindingphoneSprite, true)
        ModuleCache.ComponentUtil.SafeSetActive(self.changePasswordButton, false)
        -- self.switchaccounButton.transform.anchoredPosition = Vector3.New(365, -414.2, 0)
        self.switchaccounButton.transform.anchoredPosition = Vector3.New(0, -180, 0)
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.bindingphoneButton, false)
        ModuleCache.ComponentUtil.SafeSetActive(self.bindingphoneSprite, false)
        ModuleCache.ComponentUtil.SafeSetActive(self.changePasswordButton, true)
        -- self.switchaccounButton.transform.anchoredPosition = Vector3.New(200.1, -414.2, 0)
        self.switchaccounButton.transform.anchoredPosition = Vector3.New(146, -180, 0)
        self.changePasswordButton.transform.anchoredPosition = Vector3.New(-166, -180, 0)
    end
end

function LPlayerInfoView:format_location_address(address)
    local str = address
    local startPos, endPos = string.find(address, '市')
    if (endPos and endPos > 1) then
        str = string.sub(address, 1, endPos)
    end
    return str
end


return LPlayerInfoView
