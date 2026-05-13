local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")

--- @class HallView : View
local HallView = class("hallView", View)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ComponentTypeName
local atlasPath = "public/module/hall/public_hall.atlas"
local Room_Request_Data = require("package.public.model.Room_Request_Data")
-- HallView.AdaptScreen = true
local Time = Time

function HallView:initialize(...)
    View.initialize(self, "public/module/hall/public_windowhall.prefab", "Public_WindowHall")

    --[[
    玩家信息
    ]]
    -- 玩家头像
    self.imgPlayerHeadIcon = GetComponentWithPath(self.root, "hall_playerInfo/head/playerInfo/headSprite", ComponentTypeName.Image)
    -- 玩家名称
    self.textPlayerName = GetComponentWithPath(self.root, "hall_playerInfo/head/playerInfo/name", ComponentTypeName.Text)
    -- 玩家金币
    self.textGold = GetComponentWithPath(self.root, "hall_playerInfo/head/gold/value", ComponentTypeName.Text)
    --玩家ID
    self.textID = GetComponentWithPath(self.root, "hall_playerInfo/head/playerInfo/id", ComponentTypeName.Text)

    --跑马灯
    self.paoMaDengText = GetComponentWithPath(self.root, "hall_paomadeng/bounceanno/tip/Text", ComponentTypeName.Text)

    --游戏类型父对像
    self.gameListParent = GetComponentWithPath(self.root, "hall_GameList/V/C", ComponentTypeName.Transform)
    self.gameList = {}
    for i = 0, self.gameListParent.childCount - 1 do
        local temp = {}
        temp.obj = self.gameListParent:GetChild(i).gameObject
        temp.gameid = tonumber(temp.obj.name)
        temp.loadobj = GetComponentWithPath(temp.obj, "loadobj", ComponentTypeName.Transform).gameObject
        temp.bgobj = GetComponentWithPath(temp.obj, "GameBg", ComponentTypeName.Transform).gameObject
        temp.ProTxt = GetComponentWithPath(temp.obj, "loadobj/ProTxt", ComponentTypeName.Text)
        temp.loadimg = GetComponentWithPath(temp.obj, "loadobj/loadimg", ComponentTypeName.Transform).gameObject
        self.gameList[temp.gameid] = temp
    end

    --设置按钮
    self.setButton = GetComponentWithPath(self.root, "hall_playerInfo/right/topbutton/V/C/settingBtn", ComponentTypeName.Transform).gameObject
    self.ruleButton = GetComponentWithPath(self.root, "hall_down/btn/ruleBtn", ComponentTypeName.Transform).gameObject
    self.noticeButton = GetComponentWithPath(self.root, "hall_down/btn/noticeBtn", ComponentTypeName.Transform).gameObject
    self.noticeButton = GetComponentWithPath(self.root, "hall_down/btn/noticeBtn", ComponentTypeName.Transform).gameObject

    self.objLeftRoot = GetComponentWithPath(self.root, "hall_left", ComponentTypeName.Transform).gameObject
    self.createLeagueBtn = GetComponentWithPath(self.objLeftRoot, "hall_left/button/createBtn", ComponentTypeName.Transform).gameObject
    self.joinLeagueBtn = GetComponentWithPath(self.objLeftRoot, "hall_left/button/joinBtn", ComponentTypeName.Transform).gameObject

    --联盟部分
    --没有联盟部分
    self.noLeaguePart = GetComponentWithPath(self.objLeftRoot, "hall_left/noleague", ComponentTypeName.Transform).gameObject
    --单个联盟
    self.singleLeaguePart = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague", ComponentTypeName.Transform).gameObject
    self.leagueNameText = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/name", ComponentTypeName.Text)
    self.leagueheadImage = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/touxiang/icon", ComponentTypeName.Image)
    self.leagueStatusText = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/status", ComponentTypeName.Text)
    self.leagueCodeText = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/code", ComponentTypeName.Text)
    self.leaguePlayerCountText = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/playerCount", ComponentTypeName.Text)
    self.leagueOnlineCountText = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/onlineCount", ComponentTypeName.Text)
    self.leagueIconImage = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/icon", ComponentTypeName.Image)
    self.leagueFlagImage = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/flag", ComponentTypeName.Image)
    self.leagueEnterBnt = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/enterBtn", ComponentTypeName.Transform).gameObject
    self.leagueListPart = GetComponentWithPath(self.objLeftRoot, "hall_left/List", ComponentTypeName.Transform).gameObject
    self.leagueItemList = {}
    self.leagueItemParent = GetComponentWithPath(self.objLeftRoot, "hall_left/List/V/C", ComponentTypeName.Transform).gameObject
    self.leagueItemList[1] = GetComponentWithPath(self.objLeftRoot, "hall_left/List/V/C/1", ComponentTypeName.Transform).gameObject
    self.singleLeagueBG = GetComponentWithPath(self.objLeftRoot, "hall_left/singleleague/bk2", ComponentTypeName.Transform).gameObject

    self:HideGameList()

    self.feedbackButton = GetComponentWithPath(self.root, "hall_playerInfo/right/topbutton/V/C/feedbackBtn", ComponentTypeName.Transform).gameObject
    self.mailButton = GetComponentWithPath(self.root, "hall_down/btn/mailBtn", ComponentTypeName.Transform).gameObject
    self.mailnoticeImage = GetComponentWithPath(self.root, "hall_down/btn/mailBtn/hongdian", ComponentTypeName.Transform).gameObject
    self.btnShare = GetComponentWithPath(self.root, "hall_down/btn/shareBtn", ComponentTypeName.Transform).gameObject    --分享按钮
    self.btnService = GetComponentWithPath(self.root, "hall_down/btn/kefuBtn", ComponentTypeName.Transform).gameObject   --客服按钮
    self.playerInfoButton = GetComponentWithPath(self.root, "hall_playerInfo/head/playerInfo", ComponentTypeName.Transform).gameObject
    self.tiePhoneButton = GetComponentWithPath(self.root, "hall_playerInfo/right/topbutton/V/C/bindingBtn", ComponentTypeName.Transform).gameObject

    self.btnShare.gameObject:SetActive(not AppData.isAppStore)  --分享按钮 非审核打开

    self.goldrecordBtn = self.CachedComponents["goldrecordBtn"]

    ModuleCache.PackageManager.assetBundleDownloadProgress["HallView"] = function(intentData)
        self:OnAssetBundleDownloadProgress(intentData)
    end
    ModuleCache.PackageManager.assetBundleDecompressProgress["HallView"] = function(intentData)
        self:OnAssetBundleDecompressProgress(intentData)
    end
    ModuleCache.PackageManager.loadingAssetBundleFinish["HallView"] = function(intentData)
        self:OnLoadingAssetBundleFinish(intentData)
    end
    
    self.recordButton = GetComponentWithPath(self.root, "hall_down/btn/historyBtn", ComponentTypeName.Transform).gameObject
    self.shopButton = GetComponentWithPath(self.root, "hall_down/shopBtn", ComponentTypeName.Transform).gameObject
    self.goldPanelButton = GetComponentWithPath(self.root, "hall_playerInfo/head/gold/bk", ComponentTypeName.Transform).gameObject
    self.goldStoreButton = GetComponentWithPath(self.root, "hall_playerInfo/head/gold/add", ComponentTypeName.Transform).gameObject

    if ScreenAdaptat.OpenTag then
        ScreenAdaptat.SetTranXScale(self.objLeftRoot.transform)
    end
    ModuleCache.ComponentUtil.SafeSetActive(self.goldrecordBtn, false)

end

function HallView:on_show()
    for k, v in pairs(self.gameList) do
        local temp = self.gameList[k]
        if temp ~= nil then
            ModuleCache.ComponentUtil.SafeSetActive(temp.bgobj, true)
            ModuleCache.ComponentUtil.SafeSetActive(temp.loadobj, false)
        end
    end

end

function HallView:OnAssetBundleDownloadProgress(intentData)
    if intentData then
        local temp = nil
        for k,v in pairs(Game_Data.GamePackageName) do
            if v == intentData.updatePackageName then
                temp = self.gameList[k]
                break
            end
        end
        
        if temp then
            ModuleCache.ComponentUtil.SafeSetActive(temp.bgobj, false)
            ModuleCache.ComponentUtil.SafeSetActive(temp.loadobj, true)
            if intentData.downloadProgress < 0 then
                temp.ProTxt.text = "等待中"
            else
                local progress = math.floor(intentData.downloadProgress * 100)
                temp.ProTxt.text = tostring(progress) .. "%"
            end
        end
    end
end

function HallView:OnAssetBundleDecompressProgress(intentData)
    if intentData then
        local temp = nil
        for k,v in pairs(Game_Data.GamePackageName) do
            if v == intentData.updatePackageName then
                temp = self.gameList[k]
                break
            end
        end
        if temp then
            ModuleCache.ComponentUtil.SafeSetActive(temp.bgobj, false)
            ModuleCache.ComponentUtil.SafeSetActive(temp.loadobj, true)
            temp.ProTxt.text = tostring(50 + math.floor(intentData.downloadProgress * 50)) .. "%"
        end
    end
end

function HallView:OnLoadingAssetBundleFinish(intentData)
    UnityLogError("OnLoadingAssetBundleFinish:" .. intentData.updatePackageName )
    if intentData then
        local temp = nil
        for k,v in pairs(Game_Data.GamePackageName) do
            if v == intentData.updatePackageName then
                temp = self.gameList[k]
                break
            end
        end
        if temp then
            ModuleCache.ComponentUtil.SafeSetActive(temp.bgobj, true)
            ModuleCache.ComponentUtil.SafeSetActive(temp.loadobj, false)
        end
    end
end

function HallView:HideGameList()
    for k, v in pairs(self.gameList) do
        ModuleCache.ComponentUtil.SafeSetActive(self.gameList[k].obj, false)
    end
end

function HallView:ShowPlayerInfo(userInfo)
    self.textPlayerName.text = userInfo.nickname
    self.textGold.text = Util.filterPlayerGoldNumWan(tonumber(userInfo.goldyb))
    self.textID.text = "ID：" .. userInfo.id
    HelpFun.DownLoadAndSetImage(userInfo.customface, self.imgPlayerHeadIcon)
end

function HallView:ShowNoLeaguePart()
    ModuleCache.ComponentUtil.SafeSetActive(self.noLeaguePart, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.singleLeaguePart, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.leagueListPart, false)
end

function HallView:ShowSingleLeaguePart(LeagueData)
    self.LeagueData = LeagueData
    ModuleCache.ComponentUtil.SafeSetActive(self.noLeaguePart, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.singleLeaguePart, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.leagueListPart, false)

    self.leagueNameText.text = LeagueData.name
    HelpFun.DownLoadAndSetImage(LeagueData.icon, self.leagueheadImage)
    if LeagueData.role == 1 or LeagueData.role == 2 then
        self.leagueCodeText.text = "我的邀请码: " .. LeagueData.invitationcode
    else
        self.leagueCodeText.text = "上级合伙人邀请码: " .. LeagueData.invitationcode
    end
    self.leagueStatusText.text = "我的身份: " .. self:GetStatusName(LeagueData)
    self.leaguePlayerCountText.text = "联盟总人数: " .. LeagueData.maxnum
    -- self.leagueOnlineCountText.text = "在线人数: " .. LeagueData.onlinenum

    local sprite = self:GetStatusSprite(LeagueData)

    if sprite ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(self.leagueFlagImage.gameObject, true)
        self.leagueFlagImage.sprite = sprite
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.leagueFlagImage.gameObject, false)
    end
end

function HallView:ShowLeagueList(leagueList)
    ModuleCache.ComponentUtil.SafeSetActive(self.noLeaguePart, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.singleLeaguePart, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.leagueListPart, true)

    self:HideLeagueList()
    for i = 1, #leagueList do
        local item = nil
        if i > #self.leagueItemList then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.leagueItemList[1], self.leagueItemParent)
            self.leagueItemList[i] = item
        else
            item = self.leagueItemList[i]
        end
        item.name = tostring(i)
        local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
        nameText.text = leagueList[i].name

        local headImage = GetComponentWithPath(item, "touxiang/icon", ComponentTypeName.Image)

        HelpFun.DownLoadAndSetImage(leagueList[i].icon, headImage)

        local codeText = GetComponentWithPath(item, "code", ComponentTypeName.Text)
        if leagueList[i].role == 1 or leagueList[i].role == 2 then
            codeText.text = "我的邀请码: " .. leagueList[i].invitationcode
        else
            codeText.text = "上级合伙人邀请码: " .. leagueList[i].invitationcode
        end

        local playerCountText = GetComponentWithPath(item, "playerCount", ComponentTypeName.Text)
        -- playerCountText.text = "在线/总人数: " .. leagueList[i].onlinenum .. "/" .. leagueList[i].maxnum
        playerCountText.text = "总人数: " .. leagueList[i].maxnum


        local sprite = self:GetStatusSprite(leagueList[i])
        local flagImage = GetComponentWithPath(item, "flag", ComponentTypeName.Image)
        if sprite ~= nil then
            ModuleCache.ComponentUtil.SafeSetActive(flagImage.gameObject, true)
            flagImage.sprite = sprite
        else
            ModuleCache.ComponentUtil.SafeSetActive(flagImage.gameObject, false)
        end

        local defaultObj = GetComponentWithPath(item, "default", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(defaultObj, leagueList[i].isdefault == 1)
        ModuleCache.ComponentUtil.SafeSetActive(item, true)
    end
end

function HallView:ShowGoldRecordBtn( leagueList )
    local showbtn=false
    if #leagueList > 0 then
        for i=1,#leagueList do
            -- if leagueList[i].isdefault == 1 then
                if leagueList[i].role==1 or leagueList[i].role==2 then
                    showbtn=true
                end
            -- end
        end
    end
    ModuleCache.ComponentUtil.SafeSetActive(self.goldrecordBtn, showbtn)
end

function HallView:HideLeagueList()
    for i = 1, #self.leagueItemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.leagueItemList[i], false)
    end
end

function HallView:GetStatusName(LeagueData)
    if LeagueData.role == 2 then
        return "盟主"
    elseif LeagueData.role == 1 and LeagueData.ismanage == 0 then
        return "合伙人"
    elseif LeagueData.ismanage == 1 then
        return "管理员"
    else
        return "成员"
    end
end

function HallView:GetStatusSprite(LeagueData)
    if LeagueData.role == 2 then
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hall_ico_mengzhu")
    elseif LeagueData.role == 1 and LeagueData.ismanage == 0 then
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hall_ico_hehuoren")
    elseif LeagueData.ismanage == 1 then
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hall_ico_guanliyuan")
    else
        return nil
    end
end

function HallView:ShowGameList(list)
    self.gameStateList = {}
    for i = 1, #list do
        self.gameStateList[list[i].gameid] = list[i].status
        local temp = self.gameList[list[i].gameid]
        if temp ~= nil then
            --ModuleCache.ComponentUtil.SafeSetActive(temp.obj, list[i].status == 0)
            ModuleCache.ComponentUtil.SafeSetActive(temp.obj, true)
        end
    end
end

local rotangle = Vector3.New(0, 0, 1)
local rotspeed = 90

function HallView:on_update(obj, arg)
    for k, v in pairs(self.gameList) do
        local temp = self.gameList[k]
        if temp ~= nil and temp.loadobj.activeSelf then
            temp.loadimg.transform:Rotate(rotangle * rotspeed * Time.deltaTime)
        end
    end
end

function HallView:TiePhoneState(phone)
    if phone == "" then
        ModuleCache.ComponentUtil.SafeSetActive(self.tiePhoneButton,true)
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.tiePhoneButton,false)
    end
end

function HallView:RefreshGold(userInfo)
    self.textGold.text = Util.filterPlayerGoldNumWan(tonumber(userInfo.goldyb))
end


function HallView:EmailNoticeState(state)
    ModuleCache.ComponentUtil.SafeSetActive(self.mailnoticeImage,state)
end



return HallView
