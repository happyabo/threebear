
local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
-- ==========================================================================

---@class RecordPartView
local RecordPartView = Class('RecordPartView', View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/record/public_record.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')

function RecordPartView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/recordpart/public_recordpart.prefab", "Public_RecordPart", 1)

    
    self.modelData = {}
    self.GameNameobj = GetComponentWithPath(self.root, "BG/GameName", ComponentTypeName.Transform).gameObject
    self.LeagueNameobj = GetComponentWithPath(self.root, "BG/LeagueName", ComponentTypeName.Transform).gameObject
    self.RoomNOobj = GetComponentWithPath(self.root, "BG/RoomNO", ComponentTypeName.Transform).gameObject
    self.iconobj = GetComponentWithPath(self.root, "BG/icon", ComponentTypeName.Transform).gameObject

    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject
    self.gamenameText = GetComponentWithPath(self.root, "BG/GameName/Text", ComponentTypeName.Text)
    self.leaguenameText = GetComponentWithPath(self.root, "BG/LeagueName/Text", ComponentTypeName.Text)
    self.roomidText = GetComponentWithPath(self.root, "BG/RoomNO/Text", ComponentTypeName.Text)
    self.txtBaseScore = GetComponentWithPath(self.root, "BG/BaseScore/Text", ComponentTypeName.Text)
    self.imgCountWinLost = GetComponentWithPath(self.root, "BG/GameName/ico", ComponentTypeName.Image)
    self.closeButton = GetComponentWithPath(self.root, "BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.ruletxt=GetComponentWithPath(self.root, "BG/rule", ComponentTypeName.Text)


    self.gamerecordList = {}
    self.gamerecordParent =  GetComponentWithPath(self.root, "BG/List/S/Content", ComponentTypeName.Transform).gameObject
    --self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "BG/List", ComponentTypeName.LoopVerticalScrollRect)

    self.gameItemClass = {} --对应的游戏生成item方法
    local basePath = "package.public.module.recordpart."
    self.gameItemClass[Game_Data.GameID.WZMJ] = require(basePath .. "recordpart_majiang")
    self.gameItemClass[Game_Data.GameID.YQMJ] = require(basePath .. "recordpart_majiang")
    self.gameItemClass[Game_Data.GameID.PDK] = require(basePath .. "recordpart_pdk")
    self.gameItemClass[Game_Data.GameID.DGN] = require(basePath .. "recordpart_bullfight")
    self.gameItemClass[Game_Data.GameID.DouNiu] = require(basePath .. "recordpart_douniu")
    self.gameItemClass[Game_Data.GameID.SSS] = require(basePath .. "recordpart_sss")
    self.gameItemClass[Game_Data.GameID.ZJH] = require(basePath .. "recordpart_goldflower")
    self.gameItemClass[Game_Data.GameID.SSSMP] = require(basePath .. "recordpart_sssmp")
    self.gameItemClass[Game_Data.GameID.SGD] = require(basePath .. "recordpart_sgd")
    self.gameItemClass[Game_Data.GameID.MPQZ] = require(basePath .. "recordpart_mpqz")


    local modelData = require("package.public.model.model_data")
    for k,v in pairs(self.gameItemClass) do
        v.view = self
        v.modelData = modelData
    end
end

function RecordPartView:SetHasRecordPart( hasvalue )

    if hasvalue then
        self.GameNameobj:SetActive(true)
        self.LeagueNameobj:SetActive(true)
        self.RoomNOobj:SetActive(true)
        self.iconobj:SetActive(false)
    else
        self.GameNameobj:SetActive(false)
        self.LeagueNameobj:SetActive(false)
        self.RoomNOobj:SetActive(false)
        self.iconobj:SetActive(true)
    end
end

--显示
function RecordPartView:on_show()
    local rTran = GetComponentWithPath(self.gamerecordParent, "", ComponentTypeName.RectTransform)
    local v2 = rTran.anchoredPosition
    rTran.anchoredPosition = UnityEngine.Vector2(v2.x, 0)
end

function RecordPartView:SetCountWinLost(recordList)
    local module = ModuleCache.ModuleManager.get_module("public", "hall")
    local myName = module.userInfo.nickname
    local nCount = #recordList
    local nScoreCount = 0
    for i=1, nCount do
        local nPlayerCount = #recordList[i].plist
        for n=1, nPlayerCount do
            if recordList[i].plist[n].nickname == myName then
                nScoreCount = nScoreCount + tonumber(recordList[i].plist[n].point)
            end
        end
        
    end
    if nScoreCount >= 0  then
        self.imgCountWinLost.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "Record_ico_win")
    else
        self.imgCountWinLost.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(atlasPath, "Record_ico_lose")
    end
end


function RecordPartView:ShowRecordItemInfo(List,index,subgameid)
    local ret = self:ShowItemInfo(List, index,subgameid)
    return ModuleCache.ComponentManager.GetComponent(ret, ComponentTypeName.RectTransform)
end

function RecordPartView:ShowItemInfo(list, index,subgameid)
    -- --HelpFun.LogMain(" 战绩 UI显示 数据 =  "..stringutil.vardump(list))
    
    local str = ""
    for i=1,#self.modelData.gameList.game do
        if tonumber(self.modelData.gameList.game[i].gameid)  == tonumber(list.gametype)  then
            str = self.modelData.gameList.game[i].name
        end
    end
    self.gamenameText.text = str
    self.leaguenameText.text = list.leaguename
    self.roomidText.text = "房间号:"..list.roomnumber
    if list.lgop then
        self.lgop = list.lgop
    end
    -- local op = ModuleCache.Json.decode(list.lgop)
    -- self.txtBaseScore.text = "底分：" .. op.basechip
    -- if list.gametype == Game_Data.GameID.DGN then   --斗公牛特别
    --     self.txtBaseScore.text = "锅底分数：" .. op.potchip
    -- end

    local item = nil
    if self.gameItemClass[list.gametype] then
        local game = self.gameItemClass[list.gametype]
        local gametemp=game:new(list, index, list.gametype)
        item = gametemp.root
        self.ruletxt.text=gametemp:GetRuleDec(list.lgop,subgameid)
    end
    
    return item
end

function RecordPartView:InitItemNormal(item, list, index)
    
    local partText = GetComponentWithPath(item, "Part", ComponentTypeName.Text) --局数
    partText.text = list.roundnumber .. "/"..list.totalroundnumber .."局"

    local timeText = GetComponentWithPath(item, "Time", ComponentTypeName.Text) --时间
    timeText.text = "时间：" .. list.timestamp

    local xuhaoText = GetComponentWithPath(item, "NO/Text", ComponentTypeName.Text) --编号
    xuhaoText.text = index

    local playerItem = GetComponentWithPath(item, "normal/temp", ComponentTypeName.Transform).gameObject
    local ItemParent =  GetComponentWithPath(item, "normal/PlayerList", ComponentTypeName.Transform).gameObject

    for i=1,#list.plist do
        local plitem = ModuleCache.ComponentUtil.InstantiateLocal(playerItem, ItemParent)
        if plitem then
            plitem.name = tostring(i)

            local headImage = GetComponentWithPath(plitem, "icon/icon", ComponentTypeName.Image)
            HelpFun.DownLoadAndSetImage(list.plist[i].avatar, headImage)
            
            local nameText = GetComponentWithPath(plitem, "name", ComponentTypeName.Text)
            nameText.text = list.plist[i].nickname
            if list.plist[i].userid == self.modelData.userInfo.id then
                nameText.text = string.format('<color=#DA0909FF>%s</color>', nameText.text)
            else
                nameText.text = string.format('<color=#004E7FFF>%s</color>', nameText.text)
            end

            local goldText = GetComponentWithPath(plitem, "point", ComponentTypeName.Text) 
            local gold = tonumber(list.plist[i].point)
            local str = ""
            if gold >= 0  then
                str = string.format('<color=#DA0909FF>+%s</color>',gold )
                
            else
                str = string.format('<color=#1B5803FF>%s</color>',gold )
            end
            goldText.text = str
            
            ModuleCache.ComponentManager.SafeSetActive(plitem.gameObject, true)
        end
    end
end



function RecordPartView:ClearWnd()
    ModuleCache.FunctionManager.DestroyChildren(self.gamerecordParent)
    self.gamenameText.text = ""
    self.leaguenameText.text = ""
    self.roomidText.text = ""
    self.txtBaseScore.text=""
    self.ruletxt.text= ""
end





return RecordPartView