local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeaguePartnerInfoView = Class('LeaguePartnerInfoView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local atlasPath = "public/module/leaguememberlist/public_leaguememberlist.atlas"
local stringutil = require('util.string_util')
function LeaguePartnerInfoView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguepartnerinfo/public_leaguepartnerinfo.prefab", "Public_LeaguePartnerInfo", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    
    self.nameText = GetComponentWithPath(self.root, "BG/bg_self/name", ComponentTypeName.Text)
    self.sexImage = GetComponentWithPath(self.root, "BG/bg_self/online", ComponentTypeName.Image)
    self.idText = GetComponentWithPath(self.root, "BG/bg_self/id", ComponentTypeName.Text)
    self.ipText = GetComponentWithPath(self.root, "BG/bg_self/ip", ComponentTypeName.Text)
    self.headImage = GetComponentWithPath(self.root, "BG/bg_self/head/headSprite", ComponentTypeName.Image)
    
    self.yesterday_consumeText = GetComponentWithPath(self.root, "BG/up/xiaohao1", ComponentTypeName.Text)
    self.today_consumeText = GetComponentWithPath(self.root, "BG/up/xiaohao2", ComponentTypeName.Text)
    self.pointText = GetComponentWithPath(self.root, "BG/up/dianwei/shul", ComponentTypeName.Text)


    self.dianweiButton = GetComponentWithPath(self.root, "BG/up/dianweiBtn", ComponentTypeName.Transform).gameObject
    self.jiluButton = GetComponentWithPath(self.root, "BG/up/jiluBtn", ComponentTypeName.Transform).gameObject

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        

end


function LeaguePartnerInfoView:ShowPratnerInfo(data)
    self.nameText.text = "昵称：" .. data.name
    self.idText.text = "ID: " .. data.uid
    self.ipText.text = "IP: " .. data.ip

    HelpFun.DownLoadAndSetImage(data.playerimg, self.headImage)
    if data.sex == 2 then
        self.sexImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_v")
    else
        self.sexImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "lmchengyuan_ico_n")
    end

    self.yesterday_consumeText.text = "昨日佣金: " .. stringutil.thousands2(data.commission_yestoday)
    self.today_consumeText.text = "今日佣金: " .. stringutil.thousands2(data.commission_today) 
    self.pointText.text = data.point .. "%"

end

function LeaguePartnerInfoView:UpdataPratnerInfo(point)
    self.pointText.text = point .. "%"
end


return LeaguePartnerInfoView
