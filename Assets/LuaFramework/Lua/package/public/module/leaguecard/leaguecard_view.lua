local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueCardView = Class('LeagueCardView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leaguecard/public_leaguecard.atlas"
local stringutil = require('util.string_util')

function LeagueCardView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguecard/public_leaguecard.prefab", "Public_LeagueCard", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    

    self.LeagueNameText = GetComponentWithPath(self.root, "BG/bg/lianmeng", ComponentTypeName.Text)

    self.LeagueheadImage = GetComponentWithPath(self.root, "BG/bg/head/headSprite", ComponentTypeName.Image)

    self.playeNameText = GetComponentWithPath(self.root, "BG/bg/name", ComponentTypeName.Text)

    self.invitationcodeText = GetComponentWithPath(self.root, "BG/shangjiBtn/yaoqing", ComponentTypeName.Text)

    self.copyButton = GetComponentWithPath(self.root, "BG/shangjiBtn/copyBtn", ComponentTypeName.Transform).gameObject

    self.erweImage =  GetComponentWithPath(self.root, "BG/erweima", ComponentTypeName.Image)
    
    self.saveButton = GetComponentWithPath(self.root, "BG/Botton/saveBtn", ComponentTypeName.Transform).gameObject

    self.sharelinkButton = GetComponentWithPath(self.root, "BG/Botton/sharelinkBtn", ComponentTypeName.Transform).gameObject

    self.shareButton = GetComponentWithPath(self.root, "BG/Botton/shareBtn", ComponentTypeName.Transform).gameObject
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        

    self.shangjiImage = GetComponentWithPath(self.root, "BG/shangjiBtn", ComponentTypeName.Image)

    self.copyButtonBg = GetComponentWithPath(self.root, "BG/shangjiBtn", ComponentTypeName.Transform).gameObject
    
    self:ShowButtons()
end

function LeagueCardView:InitUiInfo(LeagueInfo,playerInfo)

    self.LeagueNameText.text  = "大联盟: " .. LeagueInfo.name

    HelpFun.DownLoadAndSetImage(LeagueInfo.icon, self.LeagueheadImage)

    self.playeNameText.text = "昵称: " ..playerInfo.nickname

    self.invitationcodeText.text = LeagueInfo.invitationcode

    if LeagueInfo.role  == 2 or LeagueInfo.role  == 1 then
        self.shangjiImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "LeagueCard_btn_wode")
    else
        self.shangjiImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "LeagueCard_btn_shangji")
    end
    
end

function LeagueCardView:ShowButtons()
    self.saveButton.gameObject:SetActive(true)
    self.sharelinkButton.gameObject:SetActive(not AppData.isAppStore)
    self.shareButton.gameObject:SetActive(not AppData.isAppStore)
end


return LeagueCardView
