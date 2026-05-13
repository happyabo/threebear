
local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance

local class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Game_Base_Data = require('package.public.model.gameBase.game_base_data')
local GameBaseView = class('gameBaseView', View)

local Sequence = DG.Tweening.DOTween.Sequence
local GameSDKInterface = ModuleCache.GameSDKInterface

local Util = Util

function GameBaseView:initialize(...)
    View.initialize(self, ...)

    self.GetComponentWithPath = GetComponentWithPath
    self.ComponentTypeName = ComponentTypeName
    self.CSmartTimer = CSmartTimer
    
    self.buttonReady = GetComponentWithPath(self.root, "PublicButtons/ButtonReady", ComponentTypeName.Button) 
    self.buttonLeave = GetComponentWithPath(self.root, "PublicButtons/ButtonLeave", ComponentTypeName.Button) 
    self.buttonSetting = GetComponentWithPath(self.root, "PublicButtons/ButtonSettings", ComponentTypeName.Button)
    self.buttonMic = GetComponentWithPath(self.root, "PublicButtons/ButtonMic", ComponentTypeName.Button)    
    self.buttonChat = GetComponentWithPath(self.root, "PublicButtons/ButtonChat", ComponentTypeName.Button)
    self.buttonLocation = GetComponentWithPath(self.root, "PublicButtons/ButtonLocation", ComponentTypeName.Button)
    self.ButtonChat = GetComponentWithPath(self.root, "PublicButtons/ButtonChat", ComponentTypeName.Button)

    self.netState = GetComponentWithPath(self.root, "Top/TopInfo/BatteryTime/NetState/state", ComponentTypeName.Image)
    self.textTime = GetComponentWithPath(self.root, "Top/TopInfo/BatteryTime/Time/Text", ComponentTypeName.Text)
  
    self.textRoomNum = GetComponentWithPath(self.root, "Top/TopInfo/RoomInfo/RoomID", ComponentTypeName.Text)
    self.textRoundNum = GetComponentWithPath(self.root, "Top/TopInfo/RoomInfo/RoundNum", ComponentTypeName.Text)
    self.textRoomRule = GetComponentWithPath(self.root, "Top/TopInfo/RoomInfo/ruleInfo", ComponentTypeName.Text)

    self:ShowReadyBtn(false)
    self:InitAllPlayer()
end


function GameBaseView:GetTotalSeatCount()
    return 3
end

function GameBaseView:InitAllPlayer()
    self.allPlayerUI = {}
    for i = 1, self:GetTotalSeatCount() do
        local playerUI = {}
        local playerUIRoot = self.GetComponentWithPath(self.root, "AllPlayer/" .. i, ComponentTypeName.Transform).gameObject
        self:InitPlayer(playerUI, playerUIRoot, i)
        self.allPlayerUI[i] = playerUI
        ModuleCache.ComponentUtil.SafeSetActive(playerUIRoot, true)
        self:ShowPlayerReadyState(i, nil)
        self:ShowPlayerInfoRoot(self.allPlayerUI[i], false)
        self:ShowChatBubble(i, false)
    end
end

function GameBaseView:InitPlayer(playerUI, playerUIRoot, index)
    local root = playerUIRoot
    playerUI.root = root
    playerUI.headImage = self.GetComponentWithPath(root, "headImage", ComponentTypeName.Image) 
    playerUI.btnPlayerInfo = self.GetComponentWithPath(root,"headBk",ComponentTypeName.Button)
    playerUI.readyObj =  self.GetComponentWithPath(root, "ready", ComponentTypeName.Transform).gameObject
    
    playerUI.infoRoot = self.GetComponentWithPath(root, "info", ComponentTypeName.Transform).gameObject
    playerUI.textPlayerName = self.GetComponentWithPath(root, "info/name", ComponentTypeName.Text)
    playerUI.textScore =  self.GetComponentWithPath(root, "info/score", ComponentTypeName.Text)
    playerUI.faceRoot = self.GetComponentWithPath(root, "face", ComponentTypeName.Transform).gameObject
    playerUI.faceList = {}
    playerUI.talkRoot = self.GetComponentWithPath(root, "talk", ComponentTypeName.Transform).gameObject
    playerUI.talkRecTransform =  playerUI.talkRoot:GetComponent("RectTransform")
    playerUI.talkText = self.GetComponentWithPath(root, "talk/text_Content", ComponentTypeName.Text)
end

--显示玩家名字和分数
function GameBaseView:ShowPlayerInfoRoot(playerUI, show)
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.infoRoot, show)    
end

--显示玩家名字
function GameBaseView:ShowPlayerName(playerUI, name)
    playerUI.textPlayerName.text = name
end

--显示玩家准备状态
function GameBaseView:ShowPlayerReadyState(localIndex, userInfo)
    local playerUI = self.allPlayerUI[localIndex]
    if userInfo == nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, false)   
    else
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.readyObj, userInfo.state == Game_Base_Data.Player_State.Already_Ready)   
    end

end

--显示玩家分数
function GameBaseView:ShowPlayerScore(playerUI, score)
    playerUI.textScore.text = tostring(score)
end

function GameBaseView:SetRoomInfo(roomInfo)
    self.textRoomNum.text = "房号: " .. roomInfo.roomId
    self.textRoomRule.text = roomInfo:RuleInfo()
    self:ShowRoundCount(roomInfo)
end

--显示局数
function GameBaseView:ShowRoundCount(roomInfo)
    self.textRoundNum.text = "第" .. roomInfo.currRound .. "/" .. roomInfo.round .. "局"
end

function GameBaseView:ShowPlayerBaseInfo(localIndex, userInfo)
    local playerUI = self.allPlayerUI[localIndex]
    if userInfo ~= nil then
        self:ShowPlayerInfoRoot(playerUI, true)
        self:ShowPlayerName(playerUI, userInfo.nickname)
        self:ShowPlayerScore(playerUI, userInfo.score)
    else
        self:ShowPlayerInfoRoot(playerUI, false)
    end    
end

--刷新玩家分数
function GameBaseView:UpdatePlayerScore( localIndex,  userInfo)
    local playerUI = self.allPlayerUI[localIndex]
    if userInfo ~= nil then
        self:ShowPlayerScore(playerUI, userInfo.score)
    end 
end

function GameBaseView:ShowBatteryAndTimeInfo()

    self.textTime.text = os.date("%H:%M", os.time())

    --[[local batteryValue = GameSDKInterface:GetCurBatteryLevel()
    batteryValue = batteryValue / 100
    self.sliderBattery.value = batteryValue
    ModuleCache.ComponentUtil.SafeSetActive(self.imageBatteryCharging.gameObject, GameSDKInterface:GetCurChargeState())

    local signalType = ModuleCache.SDKInterface().get_cur_signal_type()

    if(signalType == "none")then
        self:showWifiState(true, 0)
        self:show4GState(false)
    elseif(signalType == "wifi")then
        local wifiLevel = ModuleCache.SDKInterface().get_cur_signal_strength()
        self:showWifiState(true, math.ceil(wifiLevel))
        self:show4GState(false)
    else
        self:showWifiState(false)
        self:show4GState(true, signalType)
    end--]]

    
end


function GameBaseView:is_open_voice()
    return (ModuleCache.PlayerPrefsManager.GetInt("openVoice", 1) == 1)
end


function GameBaseView:ShowWifiState(show, wifiLevel)    
   
end

function GameBaseView:Show4GState(show, signalType)
        
end


function GameBaseView:ShowReadyBtn(show)    
    ModuleCache.ComponentUtil.SafeSetActive(self.buttonReady.gameObject, show)   
end


function GameBaseView:ShowLeaveBtn(show)
    ModuleCache.ComponentUtil.SafeSetActive(self.buttonLeave.gameObject, show)
end


--置灰
function GameBaseView:SetGray(go, isGray)
    if(not self._grayMat)then
        return
    end
    local components = ModuleCache.ComponentUtil.GetComponentsInChildren(go, ComponentTypeName.Image)
    local len = components.Length
    for i=0,len - 1 do
        local image = components[i]
        if(isGray)then
            image.material = self._grayMat
        else
            image.material = nil
        end
    end
end



--刷新在线状态
function GameBaseView:refreshSeatOfflineState(seatInfo, localSeatIndex)

end


--显示聊天气泡
function GameBaseView:ShowChatBubble(localIndex, isShow, chatInfo)

    local playerUI = self.allPlayerUI[localIndex]
    if playerUI.ChatEventId ~= nil then
        CSmartTimer:Kill(playerUI.ChatEventId)
    end

    if playerUI ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(playerUI.talkRoot, isShow)
        if isShow == true and chatInfo then
            playerUI.talkText.text = chatInfo.chat_Info 
            --计算聊天框的长度
            local leng = playerUI.talkText.preferredWidth + 50
            playerUI.talkRecTransform.sizeDelta = Vector2.New(leng, playerUI.talkRecTransform.sizeDelta.y)
            if playerUI.talkRecTransform.localRotation.y ~= 0 then
                leng = -leng
            end
            playerUI.talkRecTransform.anchoredPosition = Vector2(leng / 2, playerUI.talkRecTransform.anchoredPosition.y)
             
            local timeEvent = self:subscibe_time_event(2, false, 0):OnComplete(function(t)			
                ModuleCache.ComponentUtil.SafeSetActive(playerUI.talkRoot, false)
           end)
           playerUI.ChatEventId = timeEvent.id
        end
    end  
end

--显示表情
function GameBaseView:ShowEmoji(localIndex, faceicon)
    local playerUI = self.allPlayerUI[localIndex]
    if playerUI ~= nil and faceicon ~= nil then
        if playerUI.faceEventID ~= nil then
            CSmartTimer:Kill(playerUI.faceEventID)
        end

        --创建表情
        local faceUI = playerUI.faceList[faceicon.Face_Id]
        if faceUI == nil then
            faceUI = ModuleCache.ViewUtil.InitGameObject(faceicon.AssetBundleAni_Path, faceicon.Play_Ani, playerUI.faceRoot) --同步加载
            playerUI.faceList[faceicon.Face_Id] = faceUI
        end

        ModuleCache.ComponentUtil.SafeSetActive(faceUI, true)
        local timeEvent = self:subscibe_time_event(2, false, 0):OnComplete(function(t)			
            ModuleCache.ComponentUtil.SafeSetActive(faceUI, false)
        end)
       playerUI.faceEventID = timeEvent.id
    end 
end

return  GameBaseView