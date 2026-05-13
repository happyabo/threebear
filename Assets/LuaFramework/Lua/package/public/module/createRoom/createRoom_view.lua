local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')
local Room_Type_Data = require('package.public.model.Room_Type_Data')
local CreateRoomView = Class('createRoomView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function CreateRoomView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/createroom/public_windowcreateroom.prefab", "Public_WindowCreateRoom", 1)
    --View.set_1080p(self)
    --所有的游戏
    self.gameTypeData=Room_Type_Data;
    self.gameTypeData.pdkTypeData={
        playrNum = 3,    --人数：2/3
        type=2,          --1:经典玩法 / 2:十五张玩法
        souJu=1,         --1：黑桃三  /  2:随机
        boomChoose=1,    --1：炸弹可拆 / 2:不可拆
        fourForCards=1,  --1：不能带  /  2:四个带牌
        gamePlayOne=1,   --1：显示剩余手牌开启 /0:关闭 
        gamePlayTow=1,   --1：红桃10鸟开启 / 0:关闭
    }
    self.gameTypeToggles = {}
    self.gameTypePart={}
    for i = 1, 2 do
        self.gameTypeToggles[i] = GetComponentWithPath(self.root, "BG/LeftToggles/Toggle_" .. tostring(i), ComponentTypeName.Toggle)
    end
    self.SSSPart = GetComponentWithPath(self.root, "BG/SSS", ComponentTypeName.Transform).gameObject
    self.pdkPart = GetComponentWithPath(self.root, "BG/PDK", ComponentTypeName.Transform).gameObject
    self.gameTypePart[1]=self.SSSPart;
    self.gameTypePart[2]=self.pdkPart;
    for i=1,#self.gameTypeToggles do
       self.gameTypeToggles[i].onValueChanged:AddListener(
        function(state)
            if state then
                for j=1,#self.gameTypePart do
                    if j~=i then
                        self.gameTypePart[j]:SetActive(false);
                    end
                end
                self.gameTypePart[i]:SetActive(true);
            end
        end)
    end
    self:InitSSSUI()
    self:InitPDKUI()
    self:InitEvent()
    self:pdkToogleListener()
end

function CreateRoomView:InitSSSUI()
    
    --[[
    十三水
    ]]

    local sssJson = PlayerPrefsManager.GetString("SSSRoomInfo", "")
    local sssSetInfo = nil
    if sssJson ~= "" then
        sssSetInfo = ModuleCache.Json.decode(sssJson)
    end

    --局数
    self.SSSRoundToggle = {}
    self.SSSRoundText = {}
   
    --local roundStr = RoomTypeConfig[Room_Request_Data.GameType.DDZ].round
    --local rounds = {}
    --self.DDZRonds = {}
    --if roundStr ~= nil and roundStr ~= "" then
    --    rounds = override_split(roundStr, '|')
   -- end
   self.SSSRound = {10, 20, 30}
    for i = 1, 3 do
        local text = GetComponentWithPath(self.root, string.format("BG/SSS/GameTime/Toggle_%d/Label", i), ComponentTypeName.Text)
        self.SSSRoundToggle[i] = GetComponentWithPath(self.root, string.format("BG/SSS/GameTime/Toggle_%d", i), ComponentTypeName.Toggle)
        text.text = tostring((self.SSSRound[i])) .. "局"
        --[[if #rounds >= i then
            self.DDZRoundText[i] = text
            self.DDZRoundToggle[i] = toggle

            local info = override_split(rounds[i], ':')
            self.DDZRoundText[i].text = info[1] .. "局" .. "(" .. info[2] .. "钻)"
            self.DDZRonds[i] = info[1]
            ModuleCache.ComponentUtil.SafeSetActive(self.DDZRoundToggle[i].gameObject, true)

            if ddzSetInfo ~= nil then
                self.DDZRoundToggle[i].isOn = info[1] == ddzSetInfo.round
            end

        else 
            ModuleCache.ComponentUtil.SafeSetActive(toggle.gameObject, false)
        end--]]
    end
    
    --人数
    self.SSSPlayerCountToggle = {}
    self.SSSPlayerCount = {2, 3, 4, 7}
    for i = 1, 4 do
        self.SSSPlayerCountToggle[i] = GetComponentWithPath(self.root, string.format("BG/SSS/NumberOfPeople/Toggle_%d", i), ComponentTypeName.Toggle)
        --if ddzSetInfo ~= nil then
        --    self.DDZSendTileModeToggle[i].isOn = i == ddzSetInfo.fapaiMode  
        --end
    end
    
    --庄家模式
    self.SSSZhuangTypeToggle = {}
    for i = 1, 3 do
        self.SSSPlayerCountToggle[i] = GetComponentWithPath(self.root, string.format("BG/SSS/ZhuangType/Toggle_%d", i), ComponentTypeName.Toggle)
        --if ddzSetInfo ~= nil then
        --    self.DDZCallDiZhuModelToggle[i].isOn = i == ddzSetInfo.dizhuMode  
        --end
    end
    
    --打枪模式
    self.SSSDaQinagTypeToggle = {}
    for i = 1, 4 do
        self.SSSDaQinagTypeToggle[i] = GetComponentWithPath(self.root, string.format("BG/SSS/daQinagType/Toggle_%d", i), ComponentTypeName.Toggle)
        --if ddzSetInfo ~= nil then
        --    self.DDZOutTileModelToggle[i].isOn = i == ddzSetInfo.chupaiMode   
        --end
    end
    
    --猫代
    self.SSSMaoDaiToggle = {}
    for i = 1, 3 do
        self.SSSMaoDaiToggle[i] = GetComponentWithPath(self.root, string.format("BG/SSS/maodai/Toggle_%d", i), ComponentTypeName.Toggle)
        --if ddzSetInfo ~= nil then
        --    self.DDZOutTileModelToggle[i].isOn = i == ddzSetInfo.chupaiMode   
        --end
    end
    
    --底分
    self.SSSSpecialToggle = GetComponentWithPath(self.root, string.format("BG/SSS/GameRule/Toggle_1"), ComponentTypeName.Toggle)

end


--初始化事件
function CreateRoomView:InitEvent()
   
end


--得到十三水的局数
function CreateRoomView:GetSSSRound()
    for i = 1, #self.SSSRoundToggle do
        if self.SSSRoundToggle[i].isOn then
            return self.SSSRound[i]
        end
    end
    return self.SSSRound[1]
end

--游戏类型
function  CreateRoomView:GetGameType()
    return Room_Request_Data.GameType.SSS
end

--得到十三水游戏选项
function CreateRoomView:GetPlayingMethod( )
    local playingmethod = ""
    playingmethod = playingmethod .. self:GetToggleKey(self.SSSDaQinagTypeToggle) .. (self.SSSSpecialToggle.isOn and "1" or "2") 
    .. self:GetMaoDaiModel() .. self:GetToggleKey(self.SSSZhuangTypeToggle)
    return playingmethod
end

--得到当前表的Key
function CreateRoomView:GetToggleKey(list)
    for i = 1, #list do
        if list.isOn then
            return i
        end
    end
    return 1
end

--猫代模式
function CreateRoomView:GetMaoDaiModel( )
    for i = 1, #self.SSSMaoDaiToggle do
        if self.SSSMaoDaiToggle[i].isOn then
            if i == 3 then
                return 0
            else
                return i
            end
        end
    end
    return 0
end

--人数
function CreateRoomView:GetPlayerCount(  )
    for i = 1, #self.SSSPlayerCountToggle do
        if self.SSSPlayerCountToggle[i].isOn then
            return self.SSSPlayerCount[i]
        end
    end
    return 2
end


---------------------------------------------------------------------跑得快玩法选择界面
function CreateRoomView:InitPDKUI()--初始化跑得快玩法选择界面
    self.pdkPlayerNumToggle = {};
    self.pdkTypeToggle = {};
    self.pdkFirstChooseToggle = {};
    self.pdkBoomChooseToggle = {};
    self.pdFourForCardsToggle = {};
    self.pdkGamePlayToggle = {};
    for i = 1, 2 do
        self.pdkPlayerNumToggle[i] = GetComponentWithPath(self.root, string.format("BG/PDK/content/playerTimes/Toggle_%d", i), ComponentTypeName.Toggle);
        self.pdkTypeToggle[i] = GetComponentWithPath(self.root, string.format("BG/PDK/content/gameType/Toggle_%d", i), ComponentTypeName.Toggle);
        self.pdkFirstChooseToggle[i] = GetComponentWithPath(self.root, string.format("BG/PDK/content/firstChoose/Toggle_%d", i), ComponentTypeName.Toggle);
        self.pdkBoomChooseToggle[i] = GetComponentWithPath(self.root, string.format("BG/PDK/content/boomChoose/Toggle_%d", i), ComponentTypeName.Toggle);
        self.pdFourForCardsToggle[i] = GetComponentWithPath(self.root, string.format("BG/PDK/content/fourForCards/Toggle_%d", i), ComponentTypeName.Toggle);
        self.pdkGamePlayToggle[i] = GetComponentWithPath(self.root, string.format("BG/PDK/content/moreGamePlay/Toggle_%d", i), ComponentTypeName.Toggle);
    end    
end

function CreateRoomView:pdkToogleListener()
    if self.gameTypeData.pdkTypeData.playrNum==2 then
        self.pdkPlayerNumToggle[1].isOn=true
    else
        self.pdkPlayerNumToggle[2].isOn=true
    end
    if self.gameTypeData.pdkTypeData.type==1 then
        self.pdkTypeToggle[1].isOn=true
    else
        self.pdkTypeToggle[2].isOn=true
    end
    if self.gameTypeData.pdkTypeData.souJu==1 then
        self.pdkFirstChooseToggle[2].isOn=true
    else
        self.pdkFirstChooseToggle[1].isOn=true
    end
    if self.gameTypeData.pdkTypeData.boomChoose==1 then
        self.pdkBoomChooseToggle[1].isOn=true
    else
        self.pdkBoomChooseToggle[2].isOn=true
    end
    if self.gameTypeData.pdkTypeData.fourForCards==1 then
        self.pdFourForCardsToggle[2].isOn=true
    else
        self.pdFourForCardsToggle[1].isOn=true
    end

    if self.gameTypeData.pdkTypeData.gamePlayOne==1 then
        self.pdkGamePlayToggle[1].isOn=true
    else
        self.pdkGamePlayToggle[1].isOn=false
    end
    if self.gameTypeData.pdkTypeData.gamePlayTow==1 then
        self.pdkGamePlayToggle[2].isOn=true
    else
        self.pdkGamePlayToggle[2].isOn=false
    end

    for i=1,#self.pdkPlayerNumToggle do
        self.pdkPlayerNumToggle[i].onValueChanged:AddListener(
            function(state)
                if state then
                    if i==1 then
                        self.gameTypeData.pdkTypeData.playrNum=2;
                    else
                        self.gameTypeData.pdkTypeData.playrNum=3;
                    end
                end
            end
        )
     end
     for i=1,#self.pdkTypeToggle do
        self.pdkTypeToggle[i].onValueChanged:AddListener(
            function(state)
                if state then
                    if i==1 then
                        self.gameTypeData.pdkTypeData.type=1;
                    else
                        self.gameTypeData.pdkTypeData.type=2;
                    end
                end
            end
        )
     end
     for i=1,#self.pdkFirstChooseToggle do
        self.pdkFirstChooseToggle[i].onValueChanged:AddListener(
            function(state)
                if state then
                    if i==1 then
                        self.gameTypeData.pdkTypeData.souJu=2;
                    else
                        self.gameTypeData.pdkTypeData.souJu=1;
                    end
                end
            end
        )
     end
     for i=1,#self.pdkBoomChooseToggle do
        self.pdkBoomChooseToggle[i].onValueChanged:AddListener(
            function(state)
                if state then
                    if i==1 then
                        self.gameTypeData.pdkTypeData.boomChoose=1;
                    else
                        self.gameTypeData.pdkTypeData.boomChoose=2;
                    end
                end
            end
        )
     end
     for i=1,#self.pdFourForCardsToggle do
        self.pdFourForCardsToggle[i].onValueChanged:AddListener(
            function(state)
                if state then
                    if i==1 then
                        self.gameTypeData.pdkTypeData.fourForCards=2;
                    else
                        self.gameTypeData.pdkTypeData.fourForCards=1;
                    end
                end
            end
        )
     end
     for i=1,#self.pdkGamePlayToggle do
        self.pdkGamePlayToggle[i].onValueChanged:AddListener(
            function(state)
                if state then
                    if i==1 then
                        self.gameTypeData.pdkTypeData.gamePlayOne=1;
                    else
                        self.gameTypeData.pdkTypeData.gamePlayTow=1;
                    end
                else
                    if i==1 then
                        self.gameTypeData.pdkTypeData.gamePlayOne=2;
                    else
                        self.gameTypeData.pdkTypeData.gamePlayTow=2;
                    end
                end
            end
        )
     end

end


return CreateRoomView
