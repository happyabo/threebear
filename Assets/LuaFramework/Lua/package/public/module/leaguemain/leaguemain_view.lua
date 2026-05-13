local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================
local ModuleCache = ModuleCache
local PlayModeUtil = ModuleCache.PlayModeUtil
local Util = require("util.game_util")
local stringutil = require("util.string_util")
--- @class LeagueMainView : View
local LeagueMainView = class("LeagueMainView", View)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ComponentTypeName = ComponentTypeName
local atlasPath = "public/module/hall/public_hall.atlas"
local gameIconAtlasPath = "public/module/leaguemain/public_leaguemainlab.atlas"
local gameIconLMainAPath = "public/module/leaguemain/public_leaguemain.atlas"
local Room_Request_Data = require("package.public.model.Room_Request_Data")

-- LeagueMainView.AdaptScreen = true
function LeagueMainView:initialize(...)
    View.initialize(self, "public/module/leaguemain/public_leaguemain.prefab", "Public_LeagueMain")

    --[[
    玩家信息
    ]]
    -- 玩家头像
    self.leagueIconImage = GetComponentWithPath(self.root, "hall_top/center/icon", ComponentTypeName.Image)
    -- 联盟名称
    self.leagueNameText = GetComponentWithPath(self.root, "hall_top/center/name", ComponentTypeName.Text)
    -- 玩家金币
    self.goldText = GetComponentWithPath(self.root, "hall_down/gold/value", ComponentTypeName.Text)
    --邀请码
    self.invateCodeText = GetComponentWithPath(self.root, "hall_left/code/code", ComponentTypeName.Text)
    --返回
    self.closeButton = GetComponentWithPath(self.root, "hall_top/closeBtn", ComponentTypeName.Transform).gameObject

    --跑马灯
    self.paoMaDengText = GetComponentWithPath(self.root, "hall_paomadeng/bounceanno/tip/root/Text", ComponentTypeName.Text)

    --游戏类型父对像
    self.gameListParent = GetComponentWithPath(self.root, "hall_left/List/V/C", ComponentTypeName.Transform).gameObject
    self.gameList = {}
    local temp = {}
    self.gameList[0] = temp
    temp.obj = GetComponentWithPath(self.root, "hall_left/List/V/C/0", ComponentTypeName.Transform).gameObject

    --游戏子类型
    self.childObjPart = GetComponentWithPath(self.root, "hall_deskTypeList", ComponentTypeName.Transform).gameObject
    self.gameChildListParent = GetComponentWithPath(self.root, "hall_deskTypeList/V/C", ComponentTypeName.Transform).gameObject
    self.gameChildList = {}
    self.gameChildList[1] = GetComponentWithPath(self.root, "hall_deskTypeList/V/C/1", ComponentTypeName.Transform).gameObject

    --按钮
    self.settingBtn = GetComponentWithPath(self.root, "hall_top/right/settingBtn", ComponentTypeName.Transform).gameObject
    self.applyBtn = GetComponentWithPath(self.root, "hall_top/right/applyBtn", ComponentTypeName.Transform).gameObject
    self.totalLogBtn = GetComponentWithPath(self.root, "hall_top/right/totalLogBtn", ComponentTypeName.Transform).gameObject

    self.shopBtn = GetComponentWithPath(self.root, "hall_down/shopBtn", ComponentTypeName.Transform).gameObject
    self.memberListBtn = GetComponentWithPath(self.root, "hall_down/btn/memberListBtn", ComponentTypeName.Transform).gameObject
    self.bankBtn = GetComponentWithPath(self.root, "hall_down/btn/bankBtn", ComponentTypeName.Transform).gameObject
    self.memberLogBtn = GetComponentWithPath(self.root, "hall_down/btn/memberLogBtn", ComponentTypeName.Transform).gameObject
    self.partnerBtn = GetComponentWithPath(self.root, "hall_down/btn/partnerBtn", ComponentTypeName.Transform).gameObject
    self.cardBtn = GetComponentWithPath(self.root, "hall_down/btn/cardBtn", ComponentTypeName.Transform).gameObject
    self.createRoomBtn = GetComponentWithPath(self.root, "hall_down/btn/createRoomBtn", ComponentTypeName.Transform).gameObject
    self.privateRoomBtn = GetComponentWithPath(self.root, "hall_down/btn/privateRoomBtn", ComponentTypeName.Transform).gameObject
    self.noticeBtn = GetComponentWithPath(self.root, "hall_down/btn/noticeBtn", ComponentTypeName.Transform).gameObject


    self.deskItemList = {}
    self.deskItem = GetComponentWithPath(self.root, "hall_deskList/hall_deskList/Item", ComponentTypeName.Transform).gameObject
    self.deskItemParent = GetComponentWithPath(self.root, "hall_deskList/hall_deskList/V/C", ComponentTypeName.Transform).gameObject
    self.LoopHorizontalScrollRect = GetComponentWithPath(self.root, "hall_deskList/hall_deskList/V/C", "UGUIWrapContent")
    ModuleCache.ComponentUtil.SafeSetActive(self.deskItem, false)

    self.paoMaDengParent = GetComponentWithPath(self.root, "hall_paomadeng", ComponentTypeName.Transform).gameObject
    self.paoMaDengtextTr = GetComponentWithPath(self.root, "hall_paomadeng/bounceanno/tip", ComponentTypeName.Transform).gameObject
    self.changeLeagueButton = GetComponentWithPath(self.root, "hall_top/center/changeLeagueBtn", ComponentTypeName.Transform).gameObject

    self.LeagueDropdown = GetComponentWithPath(self.root, "hall_top/center/changeLeagueBtn", ComponentTypeName.Dropdown)

    --设置按钮事件
    self.quitMaskButton = GetComponentWithPath(self.root, "hideQuitButton", ComponentTypeName.Transform).gameObject
    self.SettingPanel = GetComponentWithPath(self.root, "SettingBG", ComponentTypeName.Transform).gameObject
    self.quitButton = GetComponentWithPath(self.SettingPanel, "quitBtn", ComponentTypeName.Transform).gameObject
    self.btnSetting = GetComponentWithPath(self.SettingPanel, "setBtn", ComponentTypeName.Transform).gameObject
    self.btnAudio = GetComponentWithPath(self.SettingPanel, "audioBtn", ComponentTypeName.Transform).gameObject

    self.goldPanelButton = GetComponentWithPath(self.root, "hall_down/gold/bk", ComponentTypeName.Transform).gameObject
    self.goldStoreButton = GetComponentWithPath(self.root, "hall_down/gold/add", ComponentTypeName.Transform).gameObject


    self.isShowTabelEmptyMode=false
    self.fullModeToggles = GetComponentWithPath(self.root, "select/full", ComponentTypeName.Toggle)
    self.emptyModeToggles = GetComponentWithPath(self.root, "select/empty", ComponentTypeName.Toggle)
    self.fullModeToggles.onValueChanged:AddListener(
        function(state)
            ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
            if state then
                self.isShowTabelEmptyMode=false
                self.module:ClearDesk()
                self.module:LeagueDeskListS2C_Request()
            end
        end
    )
    self.emptyModeToggles.onValueChanged:AddListener(
        function(state)
            ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
            if state then
                self.isShowTabelEmptyMode=true
                self.module:ClearDesk()
                self.module:LeagueDeskListS2C_Request()
            end
        end
    )



    self.applyNotice = GetComponentWithPath(self.root, "hall_top/right/applyBtn/notice", ComponentTypeName.Transform).gameObject
    --[[
    玩家信息
    ]]
    -- 玩家头像
    self.imgPlayerHeadIcon = GetComponentWithPath(self.root, "hall_playerInfo/head/playerInfo/headSprite", ComponentTypeName.Image)
    -- 玩家名称
    self.textPlayerName = GetComponentWithPath(self.root, "hall_playerInfo/head/playerInfo/name", ComponentTypeName.Text)
    --玩家ID
    self.textID = GetComponentWithPath(self.root, "hall_playerInfo/head/playerInfo/id", ComponentTypeName.Text)
    self.playerInfoButton = GetComponentWithPath(self.root, "hall_playerInfo/head/playerInfo", ComponentTypeName.Transform).gameObject

    --刘海屏适配控制
    if ScreenAdaptat.OpenTag then
        self.tranHallLeft = GetComponentWithPath(self.root, "hall_left", ComponentTypeName.Transform)
        ScreenAdaptat.SetTranXScale(self.tranHallLeft, 0.94)
        self.tranDesk = GetComponentWithPath(self.root, "hall_deskList", ComponentTypeName.Transform)
        ScreenAdaptat.SetTranXScale(self.tranDesk, 0.96)
    end    
end


function LeagueMainView:on_show()
    for k, v in pairs(self.gameList) do
        local temp = self.gameList[k]
        if temp ~= nil and temp.loadobj ~= nil then
            ModuleCache.ComponentUtil.SafeSetActive(temp.loadobj, false)
        end
    end

    --等待下载的显示
    local packageNames = ModuleCache.PackageManager.DownLoadList
    for i = 1, #packageNames do
        local data = {}
        data.updatePackageName = packageNames[i]
        data.downloadProgress = -1
        self:OnAssetBundleDownloadProgress(data)
    end
end

function LeagueMainView:OnAssetBundleDownloadProgress(intentData)
    if intentData then
        local temp = nil
        for k,v in pairs(Game_Data.GamePackageName) do
            if v == intentData.updatePackageName then
                temp = self.gameList[k]
                break
            end
        end
        if temp then
            ModuleCache.ComponentUtil.SafeSetActive(temp.loadobj, true)
            if intentData.downloadProgress < 0 then
                temp.ProTxt.text = "等待中"
            else
                temp.ProTxt.text = tostring(math.floor(intentData.downloadProgress * 100)) .. "%"
            end
        end
    end
end

function LeagueMainView:OnAssetBundleDecompressProgress(intentData)
    if intentData then
        local temp = nil
        for k,v in pairs(Game_Data.GamePackageName) do
            if v == intentData.updatePackageName then
                temp = self.gameList[k]
                break
            end
        end
        if temp then
            if not temp.loadobj.activeSelf then
                ModuleCache.ComponentUtil.SafeSetActive(temp.loadobj, true)
            end
            temp.ProTxt.text = tostring(50 + math.floor(intentData.downloadProgress * 50)) .. "%"
        end
    end
end

function LeagueMainView:OnLoadingAssetBundleFinish(intentData)
    if intentData then
        local temp = nil
        for k,v in pairs(Game_Data.GamePackageName) do
            if v == intentData.updatePackageName then
                temp = self.gameList[k]
                break
            end
        end
        if temp then
            if temp ~= nil and temp.loadobj and temp.loadobj.activeSelf then
                ModuleCache.ComponentUtil.SafeSetActive(temp.loadobj, false)
            end
        end
    end
end

function LeagueMainView:HideGameList()
    for k, v in pairs(self.gameList) do
        ModuleCache.ComponentUtil.SafeSetActive(self.gameList[k].obj, false)
    end
end


function LeagueMainView:ShowPlayerInfo(userInfo)
    self.goldText.text = Util.filterPlayerGoldNumWan(tonumber(userInfo.goldyb))
    self.textPlayerName.text = userInfo.nickname
    self.textID.text = "ID：" .. userInfo.id
    HelpFun.DownLoadAndSetImage(userInfo.customface, self.imgPlayerHeadIcon)
end

function LeagueMainView:ShowLeagueInfo(leagueData)
    self.leagueNameText.text = leagueData.name
    self.invateCodeText.text = leagueData.invitationcode
    HelpFun.DownLoadAndSetImage(leagueData.icon, self.leagueIconImage)
end

function LeagueMainView:HideLeagueList()
    for i = 1, #self.leagueItemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.leagueItemList[i], false)
    end
end

function LeagueMainView:GetStatusSprite(LeagueData)
    if LeagueData.role == 1 then
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hall_ico_mengzhu")
    elseif LeagueData.role == 2 and LeagueData.ismanage == 0 then
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hall_ico_hehuoren")
    elseif LeagueData.ismanage == 1 then
        return ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "hall_ico_guanliyuan")
    else
        return nil
    end
end

function LeagueMainView:ShowGameList(list)
    self.gameStateList = {}
    ModuleCache.ComponentUtil.SafeSetActive(self.gameList[0].obj, true)
    self.gameStateList[0] = 0
    for i = 1, #list do
        local item = self.gameList[list[i].gameid]
        if item == nil then
            local temp = {}
            item = temp
            temp.obj = ModuleCache.ComponentUtil.InstantiateLocal(self.gameList[0].obj, self.gameListParent)
            self.gameList[list[i].gameid] = item
            temp.obj.name = tostring(list[i].gameid)
            temp.loadobj = GetComponentWithPath(temp.obj, "loadobj", ComponentTypeName.Transform).gameObject
            temp.ProTxt = GetComponentWithPath(temp.obj, "loadobj/ProTxt", ComponentTypeName.Text)
            temp.loadimg = GetComponentWithPath(temp.obj, "loadobj/Image", ComponentTypeName.Transform).gameObject
        end

        self.gameStateList[list[i].gameid] = list[i].status

        item.norImage = ModuleCache.ComponentManager.GetComponent(item.obj, ComponentTypeName.Image)
        item.norImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconAtlasPath, "gameIcon" .. list[i].gameid .. "_2")

        item.showImage = GetComponentWithPath(item.obj, "icon", ComponentTypeName.Image)
        item.showImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconAtlasPath, "gameIcon" .. list[i].gameid .. "_1")
        ModuleCache.ComponentUtil.SafeSetActive(item.obj, true)
    end

    ModuleCache.PackageManager.assetBundleDownloadProgress["LeagueMainView"] = function(intentData)
        self:OnAssetBundleDownloadProgress(intentData)
    end
    ModuleCache.PackageManager.assetBundleDecompressProgress["LeagueMainView"] = function(intentData)
        self:OnAssetBundleDecompressProgress(intentData)
    end
    ModuleCache.PackageManager.loadingAssetBundleFinish["LeagueMainView"] = function(intentData)
        self:OnLoadingAssetBundleFinish(intentData)
    end

    --等待下载的显示
    local packageNames = ModuleCache.PackageManager.DownLoadList
    for i = 1, #packageNames do
        local data = {}
        data.updatePackageName = packageNames[i]
        data.downloadProgress = -1
        self:OnAssetBundleDownloadProgress(data)
    end
end

function LeagueMainView:ShowSelectIcon(gameType)
    for k, v in pairs(self.gameList) do
        if v then
            local showObj = GetComponentWithPath(v.obj, "icon", ComponentTypeName.Transform).gameObject
            ModuleCache.ComponentUtil.SafeSetActive(showObj, k == gameType)
        end
    end
end

function LeagueMainView:ShowChildGameList(subgameList, subgameType)
    ModuleCache.ComponentUtil.SafeSetActive(self.childObjPart, subgameList ~= nil)
    self.childGmaeTypeList = {}
    self.childGmaeTypeList[1] = 0
    local pos = nil
    if subgameList then
        self:HideChildGameList()
        for i = 1, #subgameList do
            local index = i + 1
            local item = nil
            if index > #self.gameChildList then
                item = ModuleCache.ComponentUtil.InstantiateLocal(self.gameChildList[1], self.gameChildListParent)
                self.gameChildList[index] = item
                item.name = tostring(index)
            else
                item = self.gameChildList[index]
            end
            self.childGmaeTypeList[index] = subgameList[i].subgameid
            local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
            nameText.text = subgameList[i].name
            ModuleCache.ComponentUtil.SafeSetActive(item, subgameList[i].status == 0)
            if subgameType then
                if subgameType == subgameList[i].subgameid then
                    pos = index
                end
            end
        end
    end
    return pos
end

function LeagueMainView:HideChildGameList()
    for i = 2, #self.gameChildList do
        ModuleCache.ComponentUtil.SafeSetActive(self.gameChildList[i], false)
    end
end

function LeagueMainView:ShowChildGameIcon(index)
    for i = 1, #self.gameChildList do
        local showObj = GetComponentWithPath(self.gameChildList[i], "select", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(showObj, index == i)
    end
end

--显示按钮状态
function LeagueMainView:ShowBtnState(LeagueData)
    local isCreate = LeagueData.role == 2
    local isPartner = LeagueData.role == 1
    local isManger = LeagueData.ismanage == 1
    ModuleCache.ComponentUtil.SafeSetActive(self.applyBtn, isCreate or isPartner)
    ModuleCache.ComponentUtil.SafeSetActive(self.totalLogBtn, isCreate or isPartner)
    ModuleCache.ComponentUtil.SafeSetActive(self.memberLogBtn, isCreate or isPartner)
    ModuleCache.ComponentUtil.SafeSetActive(self.partnerBtn, isCreate or isPartner)
    ModuleCache.ComponentUtil.SafeSetActive(self.createRoomBtn, isCreate or isManger)
    ModuleCache.ComponentUtil.SafeSetActive(self.noticeBtn, (isCreate or isPartner) or false)
    self:QuitBtnMaskState(false)
end

function LeagueMainView:ShowDeskInfo(LeagueTableS2C, index,item)
    if item then
        item.name=tostring(index)
        self.deskItemList[index] = item
        if LeagueTableS2C then
            self:ShowInfo(item, LeagueTableS2C, index)
        end
        ModuleCache.ComponentManager.SafeSetActive(item, LeagueTableS2C~=nil)
    end
end

function LeagueMainView:UpdateDeskInfo(LeagueTableS2C, index,item)
    if not HelpFun.GameObjectIsNull(item) then
        if LeagueTableS2C then
            self:ShowInfo(item, LeagueTableS2C, index)
        else --不存在则删除
        ModuleCache.ComponentManager.SafeSetActive(item, false)       
     end
    end
end

function LeagueMainView:ShowInfo(item, LeagueTableS2C, index)
--HelpFun.LogMain('--------------ShowInfo'..stringutil.vardump(LeagueTableS2C))
    local infoText = GetComponentWithPath(item, "info", ComponentTypeName.Text)
    infoText.text = LeagueTableS2C.desc

    local gameCountText = GetComponentWithPath(item, "gameCount", ComponentTypeName.Text)
    if LeagueTableS2C.status == 2 then
        gameCountText.text = "已开局" .. (LeagueTableS2C.alljushu > 0 and LeagueTableS2C.jushu .. "/" .. LeagueTableS2C.alljushu or "")
    else
        gameCountText.text = "未开局" .. (LeagueTableS2C.alljushu > 0 and LeagueTableS2C.jushu .. "/" .. LeagueTableS2C.alljushu or "")
    end

    local ispriObj = GetComponentWithPath(item, "Lock", ComponentTypeName.Transform).gameObject
    ModuleCache.ComponentManager.SafeSetActive(ispriObj, LeagueTableS2C.ispri == 1)
    local norImage = GetComponentWithPath(item, 'deskBk',ComponentTypeName.Transform).gameObject
    -- norImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "lmhall_paizhuo_" .. LeagueTableS2C.gameid/100)


    ModuleCache.ViewUtil.DestroyChilds(norImage)



    local newdesk = nil
    if tonumber(LeagueTableS2C.gameid) == Room_Request_Data.GameType.PDK  then
        newdesk = ModuleCache.ViewUtil.InitGameObject("public/module/leaguemain/headny" .. LeagueTableS2C.maxnum .. ".prefab", "headNY" .. LeagueTableS2C.maxnum, norImage)
    elseif tonumber(LeagueTableS2C.gameid) == Game_Data.GameID.WZMJ  then
        newdesk = ModuleCache.ViewUtil.InitGameObject("public/module/leaguemain/headmj" .. LeagueTableS2C.maxnum .. ".prefab", "headMJ" .. LeagueTableS2C.maxnum, norImage)
    else
        newdesk = ModuleCache.ViewUtil.InitGameObject("public/module/leaguemain/headn" .. LeagueTableS2C.maxnum .. ".prefab", "headN" .. LeagueTableS2C.maxnum, norImage)
    end
    
    if newdesk then
        newdesk.name = "desk"
        local deskImage = GetComponentWithPath(newdesk, 'deskBk',ComponentTypeName.Image)
        deskImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "lmhall_paizhuo_" .. LeagueTableS2C.gameid)
        if LeagueTableS2C.gameid==Game_Data.GameID.SSS then
        if LeagueTableS2C.subgameid==SSS_Define.SubGame.MP then
            deskImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "lmhall_paizhuo_mp_" .. LeagueTableS2C.gameid)
        end
        end

        if LeagueTableS2C.gameid==Game_Data.GameID.DouNiu or LeagueTableS2C.gameid==Game_Data.GameID.MPQZ then
            infoText.text = string.gsub(string.gsub(LeagueTableS2C.desc,".王",""),".癞","")
            if string.find(LeagueTableS2C.desc,".王") and string.find(LeagueTableS2C.desc,".癞") then
                if LeagueTableS2C.gameid==Game_Data.GameID.DouNiu then
                    deskImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "lmhall_paizhuo_" .. LeagueTableS2C.gameid.."_1")
                end
                local wangimg = ModuleCache.ViewUtil.InitGameObject("public/module/leaguemain/deskimg.prefab","deskimg", newdesk)
                wangimg=GetComponentWithPath(wangimg, '',ComponentTypeName.Image)
                wangimg.rectTransform.anchoredPosition3D=Vector3.New(-50,65,0)
                wangimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "desk_ico_wangpai")
                local laiimg = ModuleCache.ViewUtil.InitGameObject("public/module/leaguemain/deskimg.prefab","deskimg" , newdesk)
                laiimg=GetComponentWithPath(laiimg, '',ComponentTypeName.Image)
                laiimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "desk_ico_laizi")
                laiimg.rectTransform.anchoredPosition3D=Vector3.New(50,65,0)
            elseif string.find(LeagueTableS2C.desc,".王") then
                if LeagueTableS2C.gameid==Game_Data.GameID.DouNiu then
                    deskImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "lmhall_paizhuo_" .. LeagueTableS2C.gameid.."_1")
                end
                local wangimg = ModuleCache.ViewUtil.InitGameObject("public/module/leaguemain/deskimg.prefab","deskimg", newdesk)
                wangimg=GetComponentWithPath(wangimg, '',ComponentTypeName.Image)
                wangimg.rectTransform.anchoredPosition3D=Vector3.New(-50,65,0)
                wangimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "desk_ico_wangpai")
            elseif string.find(LeagueTableS2C.desc,".癞") then
                if LeagueTableS2C.gameid==Game_Data.GameID.DouNiu then
                    deskImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "lmhall_paizhuo_" .. LeagueTableS2C.gameid.."_1")
                end
                local laiimg = ModuleCache.ViewUtil.InitGameObject("public/module/leaguemain/deskimg.prefab","deskimg" , newdesk)
                laiimg=GetComponentWithPath(laiimg, '',ComponentTypeName.Image)
                laiimg.sprite=ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(gameIconLMainAPath, "desk_ico_laizi")
                laiimg.rectTransform.anchoredPosition3D=Vector3.New(50,65,0)
            end

        end



        for i = 1, LeagueTableS2C.maxnum do
            local image = GetComponentWithPath(newdesk, tostring(i) .. "/ico", ComponentTypeName.Image)
            if image then
                if i>#LeagueTableS2C.playerimg then
                    ModuleCache.ComponentManager.SafeSetActive(image.transform.parent.gameObject, false)
                else
                    if LeagueTableS2C.playerimg[i] and LeagueTableS2C.playerimg[i]~="" then
                        HelpFun.DownLoadAndSetImage(LeagueTableS2C.playerimg[i], image)
                    else
                        image.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/public/public_public.atlas", "defaultUnion")                     
                    end
                    ModuleCache.ComponentManager.SafeSetActive(image.transform.parent.gameObject, true)
                end
            end
        end
    end    

    
    
    -- --头像部分
    -- local headPart = GetComponentWithPath(item, "headPart", ComponentTypeName.Transform)
    -- if headPart then
    --     UnityEngine.GameObject.Destroy(headPart.gameObject)
    -- end

    -- --加载头像
    -- local newheadPart = ModuleCache.ViewUtil.InitGameObject("public/module/leaguemain/head" .. LeagueTableS2C.maxnum .. ".prefab", "head" .. LeagueTableS2C.maxnum, item)
    -- if newheadPart then
    --     newheadPart.name = "headPart"
    --     for i = 1, LeagueTableS2C.maxnum do
    --         local image = GetComponentWithPath(newheadPart, tostring(i) .. "/ico", ComponentTypeName.Image)
    --         if image then
    --             if i>#LeagueTableS2C.playerimg then
    --                 ModuleCache.ComponentManager.SafeSetActive(image.transform.parent.gameObject, false)
    --             else
    --                 HelpFun.DownLoadAndSetImage(LeagueTableS2C.playerimg[i], image)
    --                 ModuleCache.ComponentManager.SafeSetActive(image.transform.parent.gameObject, true)
    --             end
    --         end
    --     end
    -- end
    --if self.isShowTabelEmptyMode then---空桌满桌显示
    --    if  #LeagueTableS2C.playerimg<LeagueTableS2C.maxnum  then
    --        ModuleCache.ComponentManager.SafeSetActive(item, true)
    --    else
    --        ModuleCache.ComponentManager.SafeSetActive(item, false)
     --   end
    --else
        ModuleCache.ComponentManager.SafeSetActive(item, true)
    --end
end

-- LeagueMainView.isCut = false

function LeagueMainView:InitLeagueDropdownData(date, currentLeague)
    self.LeagueDropdown.options:Clear()
    self.isCut = true
    --HelpFun.LogMain("联盟列表 : " .. stringutil.vardump(date))
    for i = 1, #date do
        local l_i = i


        local optionData = UnityEngine.UI.Dropdown.OptionData(date[l_i].name)
        if optionData then
            self.LeagueDropdown.options:Add(optionData)
            if date[i].leagueid == currentLeague.leagueid then
                
                self.LeagueDropdown.value = i - 1
                
            end

            HelpFun.DownLoadImage(date[i].icon, function(sp)
                optionData.image=sp
            end)

        end
    end
    self.LeagueDropdown:RefreshShownValue()
    self.isCut = false
end

local rotangle = Vector3.New(0, 0, 1)
local rotspeed = 90

function LeagueMainView:on_update(obj, arg)
    for k, v in pairs(self.gameList) do
        local temp = self.gameList[k]
        if temp ~= nil and temp.loadobj and temp.loadobj.activeSelf then
            temp.loadimg.transform:Rotate(rotangle * rotspeed * Time.deltaTime)
        end
    end
end

function LeagueMainView:QuitBtnMaskState(state, roleType)
    
    local bMengZhu = false
    if roleType ~= nil and roleType == 2 then
       bMengZhu = true
    end
    ModuleCache.ComponentUtil.SafeSetActive(self.btnSetting, bMengZhu)
    ModuleCache.ComponentUtil.SafeSetActive(self.quitButton, not bMengZhu)

    ModuleCache.ComponentUtil.SafeSetActive(self.SettingPanel, state)
    ModuleCache.ComponentUtil.SafeSetActive(self.quitMaskButton, state)
end

function LeagueMainView:ApplyNoticeState(state)
    ModuleCache.ComponentUtil.SafeSetActive(self.applyNotice, state)
end

return LeagueMainView
