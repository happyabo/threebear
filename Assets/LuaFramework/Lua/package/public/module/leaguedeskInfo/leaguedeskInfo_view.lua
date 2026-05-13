local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueDeskInfoView = Class('LeagueDeskInfoView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local json = require("cjson")

function LeagueDeskInfoView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leaguedeskinfo/public_leaguedeskinfo.prefab", "Public_LeagueDeskInfo", 0)

    self.closeButton = GetComponentWithPath(self.root, "BG/BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.joinButton = GetComponentWithPath(self.root, "BG/BG/btn/jinruBtn", ComponentTypeName.Transform).gameObject
    self.joinButtonImg = GetComponentWithPath(self.root, "BG/BG/btn/jinruBtn", ComponentTypeName.Image)

    self.jiesanBtn = GetComponentWithPath(self.root, "BG/BG/btn/jiesanBtn", ComponentTypeName.Transform).gameObject
    
    self.nameText = GetComponentWithPath(self.root, "BG/BG/bg2/gameType/name", ComponentTypeName.Text)
    self.numText = GetComponentWithPath(self.root, "BG/BG/bg2/peopleAmount/renshu", ComponentTypeName.Text)
    self.numshuomingtipObj = GetComponentWithPath(self.root, "BG/BG/bg2/peopleAmount/renshushuomtip", ComponentTypeName.Transform).gameObject
    self.tsText =  GetComponentWithPath(self.root, "BG/BG/bg2/peopleAmount/renshushuomtip/bg1/name", ComponentTypeName.Text)
    self.difenDesText =  GetComponentWithPath(self.root, "BG/BG/bg2/deskdifen", ComponentTypeName.Text)
    self.difenText =  GetComponentWithPath(self.root, "BG/BG/bg2/deskdifen/dizhu", ComponentTypeName.Text)
    self.joinfenText =  GetComponentWithPath(self.root, "BG/BG/bg2/deskjoinfen/fenshu", ComponentTypeName.Text)
    self.outfenText =  GetComponentWithPath(self.root, "BG/BG/bg2/deskoutfen/fenshu", ComponentTypeName.Text)

    self.desText =  GetComponentWithPath(self.root, "BG/BG/bg3/info", ComponentTypeName.Text)

    self.headItemList = {}
    self.headItemParent = GetComponentWithPath(self.root, "BG/BG/HeadList/V/C", ComponentTypeName.Transform).gameObject
    self.headItemList[1] = GetComponentWithPath(self.root, "BG/BG/HeadList/V/C/1", ComponentTypeName.Transform).gameObject
    self.headPromptObj = GetComponentWithPath(self.root, "BG/BG/prompt", ComponentTypeName.Transform).gameObject

    --提示界面
    self.promptObj = GetComponentWithPath(self.root, "prompt", ComponentTypeName.Transform).gameObject
    self.promptCloseBtn = GetComponentWithPath(self.root, "prompt/BG/ImageBack", ComponentTypeName.Transform).gameObject
    self.promptDeleteBtn = GetComponentWithPath(self.root, "prompt/BG/btn/xiaohuiBtn", ComponentTypeName.Transform).gameObject
    self.promptClearBtn = GetComponentWithPath(self.root, "prompt/BG/btn/jiesanBtn", ComponentTypeName.Transform).gameObject

    self.bgobj=GetComponentWithPath(self.root, "BG/MaskBG", ComponentTypeName.Transform).gameObject     
    
    self.observeButton = GetComponentWithPath(self.root, "BG/BG/btn/pangguanBtn", ComponentTypeName.Transform).gameObject
   
    self.chashuitxt= self.CachedComponents["chashuitxt"] 
    self.chashuiobj=self.CachedComponents["chashuiobj"] 

end

function LeagueDeskInfoView:ShowPanel_Simple(data, ModelData)
    -- data.LeagueTableS2C = deskdata
    -- data.leagueData = self.leagueData

    self.nameText.text = ModelData.GetGameName(data.LeagueTableS2C.gameid)
    self.numText.text = "人"
    self.difenText.text = "金币"
    self.joinfenText.text = "金币"
    self.outfenText.text = "金币"
    ModuleCache.ComponentUtil.SafeSetActive(self.numshuomingtipObj, false)
    self:HideHeadList()
    for i = 1, #data.LeagueTableS2C.playerimg do
        local item = self.headItemList[i]
        if item == nil then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.headItemList[1], self.headItemParent)
            self.headItemList[i] = item
        end
        item.name = tostring(i)

        local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
        nameText.text = ""
        
        local headHeadImage = GetComponentWithPath(item, "headSprite", ComponentTypeName.Image)
        HelpFun.DownLoadAndSetImage(data.LeagueTableS2C.playerimg[i], headHeadImage)
        ModuleCache.ComponentUtil.SafeSetActive(item, true)
    end

    self:ShowPromptUI(false)

    ModuleCache.ComponentUtil.SafeSetActive(self.jiesanBtn, data.leagueData.role == 2)
    ModuleCache.ComponentUtil.SafeSetActive(self.chashuiobj, data.leagueData.role == 2 or data.leagueData.role==1)

    ModuleCache.ComponentUtil.SafeSetActive(self.headPromptObj, #data.LeagueTableS2C.playerimg == 0)
    if data.LeagueTableS2C.gameid == Room_Request_Data.GameType.PDK then
        self.tsText.text='跑得快需要固定人数参与对局 不能随时加入'
    else
        self.tsText.text='人数可自由组局 玩家准备后可随时开始游戏'
    end
    self.chashuitxt.text= "%"
end

function LeagueDeskInfoView:ShowPanel(data, ModelData)
    self.nameText.text = ModelData.GetGameName(data.deskInfo.gameid)
    local op = json.decode(data.deskInfo.op)
    self.numText.text = op.maxnum .. "人"
    if data.deskInfo.gameid == Game_Data.GameID.DGN then
        self.difenText.text = op.potchip .. "金币"
        self.difenDesText.text = "锅底："
    elseif data.deskInfo.gameid == Game_Data.GameID.SGD or (data.deskInfo.gameid == Game_Data.GameID.DouNiu and
    data.deskInfo.subgameid==100006)then
        self.difenText.text = op.potchip .. "金币"
        self.difenDesText.text = "封顶："
    else
        self.difenText.text = op.basechip .. "金币"
        self.difenDesText.text = "底注："
    end
    self.joinfenText.text = op.inchip .. "金币"
    self.outfenText.text = op.outchip .. "金币"
    ModuleCache.ComponentUtil.SafeSetActive(self.numshuomingtipObj, false)
    self:HideHeadList()
    for i = 1, #data.deskInfo.users do
        local item = self.headItemList[i]
        if item == nil then
            item = ModuleCache.ComponentUtil.InstantiateLocal(self.headItemList[1], self.headItemParent)
            self.headItemList[i] = item
        end
        item.name = tostring(i)

        local nameText = GetComponentWithPath(item, "name", ComponentTypeName.Text)
        nameText.text = data.deskInfo.users[i].nickname 
        
        local headHeadImage = GetComponentWithPath(item, "headSprite", ComponentTypeName.Image)


        if data.deskInfo.users[i].playerimg and data.deskInfo.users[i].playerimg~="" then
            HelpFun.DownLoadAndSetImage(data.deskInfo.users[i].playerimg, headHeadImage)        
        else
            headHeadImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle("public/module/public/public_public.atlas", "defaultUnion")
        end
        ModuleCache.ComponentUtil.SafeSetActive(item, true)
    end

    self:ShowPromptUI(false)

    ModuleCache.ComponentUtil.SafeSetActive(self.jiesanBtn, data.leagueData.role == 2)

    ModuleCache.ComponentUtil.SafeSetActive(self.headPromptObj, #data.deskInfo.users == 0)
    if data.deskInfo.gameid == Room_Request_Data.GameType.PDK then
        self.tsText.text='跑得快需要固定人数参与对局 不能随时加入'
    else
        self.tsText.text='人数可自由组局 玩家准备后可随时开始游戏'
    end
    self.chashuitxt.text=op.chashui .. "%"
end

--隐藏头像
function LeagueDeskInfoView:HideHeadList( )
    for i = 1, #self.headItemList do
        ModuleCache.ComponentUtil.SafeSetActive(self.headItemList[i], false)
    end
end

--显示提示界面
function LeagueDeskInfoView:ShowPromptUI(isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.promptObj, isShow)
end

return LeagueDeskInfoView
