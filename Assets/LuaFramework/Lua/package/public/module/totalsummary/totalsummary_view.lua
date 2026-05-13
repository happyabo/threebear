local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local totalsummary_view = class("totalsummary_view", View)
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local atlasPath = "publictable/module/totalsummary/publictable_totalsummary.atlas"

local string = string

function totalsummary_view:initialize(...)
    View.initialize(self, "publictable/module/totalsummary/publictotalsummary.prefab", "PublicTotalSummary", 2)
    self.backbtn = GetComponentWithPath(self.root, "back", ComponentTypeName.Button).gameObject

    self.cg = GetComponentWithPath(self.root, "", ComponentTypeName.CanvasGroup)
    self.exitButton = GetComponentWithPath(self.root, "bg/btn_exit", ComponentTypeName.Transform).gameObject
    self.againButton = GetComponentWithPath(self.root, "bg/btn_again", ComponentTypeName.Button)

    self.promptObj = GetComponentWithPath(self.root, "bg/tishi1", ComponentTypeName.Transform).gameObject

    self.playerList = {}
    self.playerParent = GetComponentWithPath(self.root, "bg/List/V/C", ComponentTypeName.Transform).gameObject
    self.playerWinItem = GetComponentWithPath(self.root, "bg/win", ComponentTypeName.Transform).gameObject
    self.playerLoseItem = GetComponentWithPath(self.root, "bg/lose", ComponentTypeName.Transform).gameObject
    self.gametypeimg = GetComponentWithPath(self.root, "bg/GInfo/gamename", ComponentTypeName.Image)
    self.roominfotxt = GetComponentWithPath(self.root, "bg/GInfo/room", ComponentTypeName.Text)
    self.timetxt = GetComponentWithPath(self.root, "bg/GInfo/time", ComponentTypeName.Text)
    self.texiao1 = GetComponentWithPath(self.root, "bg/stars", ComponentTypeName.Transform).gameObject
    self.texiao2 = GetComponentWithPath(self.root, "bg/title/JieSuan", ComponentTypeName.Transform).gameObject
    self.lminforoot = GetComponentWithPath(self.root, "bg/LInfo", ComponentTypeName.Transform).gameObject
    self.lmname = GetComponentWithPath(self.root, "bg/LInfo/name", ComponentTypeName.Text)
    self.lmid = GetComponentWithPath(self.root, "bg/LInfo/id", ComponentTypeName.Text)
    self.lmhead = GetComponentWithPath(self.root, "bg/LInfo/headSprite", ComponentTypeName.Image)


    self.closemoreinfobtn=self.CachedComponents["closemoreinfobtn"]

    ModuleCache.ComponentUtil.SafeSetActive(self.playerWinItem, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.playerLoseItem, false)
end

function totalsummary_view:refresh_view(TotalSummary, roomInfo)
    self.mTotalSummary=TotalSummary
    self.mroomInfo=roomInfo
    ModuleCache.ComponentUtil.SafeSetActive(self.againButton.gameObject, roomInfo.leagueid > 0 and roomInfo.pri == 0)
    ModuleCache.ComponentUtil.SafeSetActive(self.promptObj, roomInfo.leagueid > 0 and roomInfo.pri == 1)
    ModuleCache.ComponentUtil.SafeSetActive(self.gametypeimg.gameObject, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.lminforoot, TotalSummary.leagueinfo.id ~= 0)
    if TotalSummary.leagueinfo.id ~= 0 then
        -- self.lmname.text = TotalSummary.leagueinfo.name
        self.lmid.text = TotalSummary.leagueinfo.name
        if TotalSummary.leagueinfo.headurl ~= nil and TotalSummary.leagueinfo.headurl ~= "" then
            HelpFun.DownLoadAndSetImage(TotalSummary.leagueinfo.headurl, self.lmhead)
            ModuleCache.ComponentUtil.SafeSetActive(self.lmhead.gameObject, true)
        else
            ModuleCache.ComponentUtil.SafeSetActive(self.lmhead.gameObject, false)
        end
    end

    if roomInfo.gt == Room_Request_Data.GameType.ZJH then
        self.gametypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "game_zi_zhajinhua")
    elseif roomInfo.gt == Room_Request_Data.GameType.SSS then
        self.gametypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "game_zi_shisanshui")
    elseif roomInfo.gt == Room_Request_Data.GameType.PDK then
        self.gametypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "game_zi_paodekuai")
    elseif roomInfo.gt == Room_Request_Data.GameType.DouNiu then
        self.gametypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "game_zi_niuniu")
    elseif roomInfo.gt == Room_Request_Data.GameType.SSSMP then
        self.gametypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "game_zi_fjshisanshui")
    elseif roomInfo.gt == Game_Data.GameID.WZMJ then
        self.gametypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "game_zi_wenzhoumajiang")
    elseif roomInfo.gt == Game_Data.GameID.YQMJ then
        self.gametypeimg.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "game_zi_yueqing")
    else
        ModuleCache.ComponentUtil.SafeSetActive(self.gametypeimg.gameObject, false)
    end
    self.gametypeimg:SetNativeSize()
    self.roominfotxt.text = TotalSummary.lcd
    self.timetxt.text = TotalSummary.rcd

    local indexnum=#TotalSummary.items/2
    for i = 1, #TotalSummary.items do
        local item = self.playerList[i]
        if item == nil then
            item = {}
            item.obj = ModuleCache.ComponentUtil.InstantiateLocal(TotalSummary.items[i].s >= 0 and self.playerWinItem or self.playerLoseItem, self.playerParent)
            self.playerList[i] = item
        end

        local isleft=i>indexnum
        item.nameText = GetComponentWithPath(item.obj, "nickname", ComponentTypeName.Text)
        item.nameText.text = TotalSummary.items[i].nn

        item.idText = GetComponentWithPath(item.obj, "ID", ComponentTypeName.Text)
        item.idText.text = TotalSummary.items[i].uid

        item.scoreText = GetComponentWithPath(item.obj, "allscoreTag/Text", ComponentTypeName.Text)
        item.scoreText.text = TotalSummary.items[i].s

        item.winTimesText = GetComponentWithPath(item.obj, "win/winTimes", ComponentTypeName.Text)
        item.winTimesText.text = "胜局 " .. TotalSummary.items[i].wt

        item.loseTimesText = GetComponentWithPath(item.obj, "lose/loseTimes", ComponentTypeName.Text)
        item.loseTimesText.text = "负局 " .. TotalSummary.items[i].lt

        item.EqualTimesText = GetComponentWithPath(item.obj, "Equa/EqualTimes", ComponentTypeName.Text)
        item.EqualTimesText.text = "平局 " .. TotalSummary.items[i].et

        item.headImage = GetComponentWithPath(item.obj, "avatar/avatar", ComponentTypeName.Image)
        HelpFun.DownLoadAndSetImage(TotalSummary.items[i].a, item.headImage)

        item.fanZhuObj = GetComponentWithPath(item.obj, "fangzhu", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(item.fanZhuObj, TotalSummary.items[i].irc)

        item.allWinIconObj = GetComponentWithPath(item.obj, "all_win", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(item.allWinIconObj, TotalSummary.items[i].ibw)

        item.infoobj = GetComponentWithPath(item.obj,isleft and "morel" or "morer", ComponentTypeName.Transform).gameObject

        item.showinfobtn = GetComponentWithPath(item.obj, "btn_more", ComponentTypeName.Button)

        item.moreinfotxt = GetComponentWithPath(item.obj,isleft and "morel/bg1/name" or "morer/bg1/name" , ComponentTypeName.Text)

        local moreinfo = ""
        for j = 1, #TotalSummary.items[i].rounditems do
            moreinfo = moreinfo .. "第" .. tostring(TotalSummary.items[i].rounditems[j].roundnum) .. "局: " .. tostring(TotalSummary.items[i].rounditems[j].pointschange) .. "  "
            if j % 2 == 0 then
                moreinfo = moreinfo .. "\n"
            end
        end
        item.moreinfotxt.text = moreinfo
        
        
        item.mySelfObj = GetComponentWithPath(item.obj, "self", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(item.mySelfObj, TotalSummary.items[i].uid == Const.Username)

        item.jiesanObj =  GetComponentWithPath(item.obj, "dissolve", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(item.jiesanObj, TotalSummary.items[i].iee)
        
        item.pochanZhuObj =  GetComponentWithPath(item.obj, "bankruptcy", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(item.pochanZhuObj, TotalSummary.items[i].ibr)

        ModuleCache.ComponentUtil.SafeSetActive(item.obj, true)
    end
end


function totalsummary_view:AgainGame(data)
    PB_Message_Manager.GameType = nil
    local opration = {}
    opration.type = 0
    PB_Message_Manager.LeagueTableJoinS2C_Request(self.mroomInfo.leagueid, self.mroomInfo.tableid, ModuleCache.Json.encode(opration))
    LuaBridge.ClientSocket.CloseSocket(false)
    ModuleCache.ModuleManager.destroy_module("public", "totalsummary")
    data.OnExit()
end


function totalsummary_view:ClickMoreinfobtn(obj)
    for i=1,#self.playerList do
        if self.playerList[i].showinfobtn.gameObject==obj then
            ModuleCache.ComponentUtil.SafeSetActive(self.playerList[i].infoobj, true)
            ModuleCache.ComponentUtil.SafeSetActive(self.closemoreinfobtn, true)
            self.lastinfoparent=self.playerList[i].infoobj.transform.parent
            self.curshowmoreinfo=self.playerList[i].infoobj
            self.playerList[i].infoobj.transform:SetParent(self.closemoreinfobtn.transform)
            UnityEngine.UI.LayoutRebuilder.ForceRebuildLayoutImmediate(self.playerList[i].moreinfotxt.transform.parent.gameObject:GetComponent("RectTransform"))
            return
        end
    end
end

function totalsummary_view:Closemoreinfo()
    ModuleCache.ComponentUtil.SafeSetActive(self.curshowmoreinfo, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.closemoreinfobtn, false)
    self.curshowmoreinfo.transform:SetParent(self.lastinfoparent)
end





function totalsummary_view:HideWnd()
    self.cg.alpha = 0
    ModuleCache.ComponentUtil.SafeSetActive(self.texiao1, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.texiao2, false)
end

function totalsummary_view:ShowWnd()
    self.cg.alpha = 1
    ModuleCache.ComponentUtil.SafeSetActive(self.texiao1, true)
    ModuleCache.ComponentUtil.SafeSetActive(self.texiao2, true)
end

return totalsummary_view
