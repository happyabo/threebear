local class = require("lib.middleclass")
local stringutil = require("util.string_util")
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local ModuleManager = ModuleCache.ModuleManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local CardMessageManager = require("manager.cardmessage_manager")
local json = require("cjson")
local bull_static_data = require("package.bullfight.model.bull_static_data")
local gameutil = require("util.game_util")
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
require("package.bullfight.model.bull_netjsonconf")

math.randomseed(tonumber(tostring(os.time()):reverse():sub(1, 6)))

local bull_gamecontroller = class("bull_gamecontroller")

function bull_gamecontroller:initialize(_obj)
    self.gameObject = _obj --这个obj是DN_TABLE的gameobject
end

function bull_gamecontroller:init(view, _players)
    local _TipFlow = view.tipflow
    local _MenuObject = view.douniu_menuscript
    local _gamestate = view.DNGameState
    local _settingpanel = view.SettingPanel

    self.Players = _players
    self.TipFlow = _TipFlow
    self.MenuObject = _MenuObject
    self.DNGameState = _gamestate
    self.SettingPanel = _settingpanel
    self.MySelfPcode = 0
    self.bankerType = 1
    self.module = nil --start的时候会赋值
    self.view = view

    self:RegEvent()
end

function bull_gamecontroller:RegEvent(...)
    local cast = bull_static_data.Message_ID.CAST
    for k, v in pairs(cast) do
        local id = v.id
        local funname = v.funname
        EventSystem.AddEventListener(
            id,
            function(data)
                --HelpFun.LogMain("事件id:" .. tostring(id) .. ",data=" .. tostring(data))
                local jsdata = json.decode(data)
                local csharpdt = gameutil.Change2CSharpData(id, jsdata, Bull_NetJsonConf)
                bull_gamecontroller[funname](self, csharpdt)
            end
        )
    end
end

function bull_gamecontroller:RemoveEvent(...)
    print("bull_gamecontroller:RemoveEvent")
    local cast = bull_static_data.Message_ID.CAST
    for k, v in pairs(cast) do
        local id = v.id
        EventSystem.RemoveEventListener(id)
    end
end

function bull_gamecontroller:ExitComfirm_Receive(jsdata)
    self.MenuObject:OpenExitConfigPanel(jsdata.msg)
end

function bull_gamecontroller:TotalSummary_Receive(jsdata)
    self.MenuObject.mTotalSummaryData = jsdata
    self.MenuObject:OpenTotalSummaryPanel(self.MenuObject.mTotalSummaryData)
end

function bull_gamecontroller:CardsStatusList_Receive(jsdata)
    -- --HelpFun.LogMain("jsdata:"..tostring(jsdata))
    local len = #jsdata.items
    for i = 1, len do
        local item = jsdata.items[i]
        local player = self:FindPlayerByPCode(item.pcode)
        if player ~= nil then
            player:ClearCoins(false)
            -- player:PlayerCardStatus(item, item.pcode == self.Players[1].PositionCode)
            player:PlayerCardStatus(item, self:isMyPosition( item.pcode ))
            if item.RoundPlaying then
                player.ReadyIcon:SetActive(false)
            end
            -- if item.pcode == self.Players[1].PositionCode then
            if self:isMyPosition( item.pcode ) then
                player:ClearCoins(item.difen > 0)
                if item.niuResult ~= nil and not self.MenuObject.BtnReady.activeSelf then
                    if item.RoundPlaying then
                        self.MenuObject:CheckShowTangPai(player)
                    else
                        self.MenuObject:SetAllBtnOff()
                    end
                else
                    if item.handCardsCount > 4 and item.niuResult == nil then
                        -- --HelpFun.LogMain("douniu_menuscript:MiltiBtn CardsStatusList_Receive=")
                        self.MenuObject:CheckShowTangPai(player)
                        --self.MenuObject:OnOptParent(false)
                    else
                        self.MenuObject:SetAllBtnOff()
                    end
                end
            end
        end
    end
end


function bull_gamecontroller:BankerPlayer_Receive(jsdata)
    self.view.panelContinueBanker:SetActive(false)
    self.view.btn_CancelBanker:SetActive(false)
    local len = #self.Players
    local pcode = jsdata.pcode
    local animstatus = 1
    for i = 1, len do
        local p = self.Players[i]
        p.mixGrabBG:SetActive(false)
        p.Img_Buqiang.gameObject:SetActive(false)
        p.ZhuangImg:SetActive(false)
        p.IsBanker = false
        if p.PositionCode == pcode then
            local douniuModule = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
            local menu = douniuModule.douniu_gamecontroller.MenuObject
            coroutine.start(function ()
                -- ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/qiangzhuangchenggong.bytes', 'qiangzhuangchenggong')
                p.dzAni.gameObject:SetActive(true)
                p.dzAni:Play('dingzhuang',0,0)
                p.mixGrabBG:SetActive(true)
                p.mixGrabTimes.text = "x" .. tostring(jsdata.nBankerContinueTimes)
                p.mixGrabTimes.gameObject:SetActive(true)

                if self.module.watchstatus == false then
                    if self.bFirstShowZhuang == nil then
                        self.bFirstShowZhuang = true
                    end
                end

                if self.bFirstShowZhuang or self.module.watchstatus then
                    self.DNGameState.startAni.transform.localPosition=Vector3.New(0,0,0)
                    self.DNGameState.startAni.gameObject:SetActive(true)
                    self.DNGameState.startAni:Play('startgame',0,0)
                    local kaishisound = 'kaishiyouxi'
                    if menu.mRoomInfo.bankertype == menu.BankerType.NoBanker then
                    kaishisound = 'game_start'
                    end
                    ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/'..kaishisound..'.bytes', kaishisound)

                    if not   self.module.watchstatus then
                        self.bFirstShowZhuang = false
                    end
                    coroutine.wait(1)
                    --原来的庄都隐藏
                    self:HideZhuangImg(p.rootindex)
                    self.MenuObject:StartMoveZhuang(tonumber(p.gameObject.transform.parent.gameObject.name))
                else
                    local kaishisound = 'kaishiyouxi'
                    if menu.mRoomInfo.bankertype == menu.BankerType.NoBanker then
                        kaishisound = 'game_start'
                    end
                    ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/'..kaishisound..'.bytes', kaishisound)
                    self:HideZhuangImg(p.rootindex)
                    self.view:ShowTrunBanker(jsdata.nBankerContinueTimes)
                end
                coroutine.wait(1)
                self:TakeBankerCoin(jsdata)
            end)
        end
    end

    local player = self:FindPlayerByPCode(pcode)
    if player ~= nil then
        --player:DingZhuang(false)
        player.IsBanker = true
    end
end

function bull_gamecontroller:Start(_module)
    self.module = _module
    self.MenuObject:Start()
end

function bull_gamecontroller:DiFen_Receive(data)
    local dnmodule = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
    local pcode = data.pcode
    local player = self:FindPlayerByPCode(pcode)

    if player ~= nil then
        if data.status == 0 then
            -- if pcode == self.Players[1].PositionCode then
            if self:isMyPosition( pcode ) then
                self.view:ShowBetPanel(true, data.difen)
            end
        else
            local len = #data.difen
            if len > 0 then
                if self:isMyPosition( pcode ) then
                    self.view:ShowBetPanel(false)
                end
                player:ShowChipInAnim(data.difen[1])
            end
        end

        --射门
        if not self:isMyPosition(pcode) then
            if data.isshemen then
                player:ShowShot()
            end
        end
    end
end

function bull_gamecontroller:QiangZhuang_Receive(data)
    ----HelpFun.LogMain('--抢庄-----------QiangZhuang_Receive:'..stringutil.table2string (data))
    local pcode = data.pcode
    local player = self:FindPlayerByPCode(pcode)
    if data.status == 0 then
        self.MenuObject:SetGrabBankerBtns(data.qzlist, data.nCanQiang)
    else
        if player ~= nil and #data.qzlist > 0 then
            player:ShowGrabBankerMulti(data.qzlist[1])
        end
    end
    -- elseif data.status == 1 and pcode == self.Players[1].mPositionStatus.pcode then
    if self:isWatch() or (data.status == 1 and self:isMyPosition( pcode )) then
        self.MenuObject:HideGrabBtn()
    end
end

--玩家摊牌
function bull_gamecontroller:CardShowNiu_Request()
    local ShowNiu = {}
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(bull_static_data.Message_ID.REQUEST.CMS_REQUEST_ShowCard.id, json.encode(CardMessageManager.GetBaseMsg(ShowNiu)))
    end
end

function bull_gamecontroller:CardValidNiu_Request()
    local vn = {}
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(bull_static_data.Message_ID.REQUEST.CMS_REQUEST_ValidNiu.id, json.encode(CardMessageManager.GetBaseMsg(vn)))
    end
end

function bull_gamecontroller:CardQiangZhuang_Request(xuanxiang)
    local qz = {}
    qz.qs = {xuanxiang}
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(bull_static_data.Message_ID.CAST.CMS_CAST_QiangZhuang.id, json.encode(CardMessageManager.GetBaseMsg(qz)))
    end
end

function bull_gamecontroller:CardMilti_Request(beishu)
    self:CardDiFen_Request(self.MenuObject.mDifengList[beishu])
end

function bull_gamecontroller:CardDiFen_Request(fenshu)
    local df = {}
    -- df.pcode = self.Players[1].PositionCode
    df.pcode = self:getMyPosition()
    df.df = {fenshu}
    df.isshemen = (fenshu == self.view.difen[2])
    local clientSocket = LuaBridge.ClientSocket.GetInstance()
    if clientSocket ~= nil then
        clientSocket:SendMessageForLua(bull_static_data.Message_ID.CAST.CMS_CAST_DiFen.id, json.encode(CardMessageManager.GetBaseMsg(df)))
    end
end

function bull_gamecontroller:SetRoomNum(info)
    self.MenuObject:setRoomInfo(info)
end

function bull_gamecontroller:PositionCode(data)
    self.MySelfPcode = data.pcode
    if data.pcode >= 0 then
        local playerCount = #self.Players
        local pcodeOfPlayer = data.pcode
        for i = 1, playerCount do
            local pc = pcodeOfPlayer % playerCount
            self.Players[i]:SetPositionCode(pc)
            pcodeOfPlayer = pcodeOfPlayer + 1
        end
    else
        local playerCount = #self.Players
        local pcodeOfPlayer = playerCount-1
        for i = 1, playerCount do
            local pc = pcodeOfPlayer % playerCount
            self.Players[i]:SetPositionCode(pc)
            pcodeOfPlayer = pcodeOfPlayer + 1
        end
    end
end

function bull_gamecontroller:Countdown_Cast(data)
    self.MenuObject:Countdown_Cast(data)
    self.DNGameState:OnCountDown(data)
end

function bull_gamecontroller:PointsChange_Cast(data)
    local pcode = data.pcode
    local points = data.points

    local player = self:FindPlayerByPCode(pcode)
    if self:isMyPosition( pcode ) then
        --第一人称角度筹码全部飞向庄家.
        self.MenuObject:ChipsToBanker(data)
        --self:ShowAnime_Cast(points > 0 and 1 or 2)
    end

    if player ~= nil then
        player:OnPointsChange(points, false)
    end
end

function bull_gamecontroller:PointsChange_FlyCoint_Cast(data)

    self.view:start_lua_coroutine(function()
        local nWinCount = 0
        local nLoseCount = 0
        for i=1, #data.items do
            if data.items[i].pcode ~= data.pBankerCode then
                if data.items[i].points >= 0 then
                    nWinCount = nWinCount + 1
                else
                    nLoseCount = nLoseCount + 1
                end
            end
        end        

        --不管怎样 先播放输的
        for i=1, #data.items do
            if data.items[i].pcode ~= data.pBankerCode and data.items[i].points < 0 then
                self.MenuObject:FlyChipsOnePlayer(data.pBankerCode, data.items[i].pcode, data.items[i].points)
            end
        end

        if nWinCount > 0 and nLoseCount > 0 then --有人赢 有人输的情况
            coroutine.wait(1)
        end
        
        for i=1, #data.items do
            if data.items[i].pcode ~= data.pBankerCode and data.items[i].points >= 0 then
                self.MenuObject:FlyChipsOnePlayer(data.pBankerCode, data.items[i].pcode, data.items[i].points)
            end
        end  
    end)
end

--庄家上庄金币动画
function bull_gamecontroller:TakeBankerCoin(data)
    if data.bShowBankerAnimation ~= true then
        return
    end
    --飞金币
    self.MenuObject:FlyChipsOnePlayer(data.pcode, data.pcode, math.floor(data.dShangZhuangScore * -1))

    --刷新庄家身上金币
    local player = self:FindPlayerByPCode(data.pcode)
    data.dBankerRemain = math.floor((data.dBankerRemain * 100)+0.5)*0.01   
    player.TextPoints.text = tostring(data.dBankerRemain)
end

--庄家下庄金币动画
function bull_gamecontroller:ResignBankerCoin(data)
    if data.dPotRemain == 0 then
        return
    end

    self.view:start_lua_coroutine(function()
        coroutine.wait(1)
        --飞金币
        data.dPotRemain = math.floor((data.dPotRemain * 100)+0.5)*0.01   
        self.MenuObject:FlyChipsOnePlayer(data.pcode, data.pcode, math.floor(data.dPotRemain))

        --清空底池
        self.view.txtPotBooms.text = "0"

        --刷新庄家身上金币
        local player = self:FindPlayerByPCode(data.pcode)
        data.dBankerRemain = math.floor((data.dBankerRemain * 100)+0.5)*0.01  
        player.TextPoints.text = tostring(data.dBankerRemain)

        --显示飘字
        player:OnPointsChange(data.dPotRemain ,true)
    end)
    
end

function bull_gamecontroller:ShowAnime_Cast(_type)
    self.DNGameState:OnShowAnime(_type)
end

function bull_gamecontroller:FindPlayerByPCode(pcode)
    local playerlen = #self.Players
    for j = 1, playerlen do
        local player = self.Players[j]
        if player ~= nil and player.PositionCode ~= nil and player.PositionCode == pcode then
            return player
        end
    end
    return nil
end

function bull_gamecontroller:FindPlayerIndex(p)
    local playerlen = #self.Players
    for j = 1, playerlen do
        local player = self.Players[j]
        if player == p then
            return j
        end
    end
    return -1
end

function bull_gamecontroller:OnPlayerState_Cast(data)
    --HelpFun.LogMain("OnPlayerState_Cast items:" .. tostring(data.items))
    self.view.objWaitFriend:SetActive(false)
    self.userInfo = data
    local len = 0
    if data.items ~= nil then
        len = #data.items
    end

    local freshplayerlist = {}
    for i = 1, len do
        local positionStatus = data.items[i]
        local pcode = positionStatus.pcode
        freshplayerlist[pcode] = positionStatus
    end
    --清空空位
    local playerlen = #self.Players
    for j = 1, playerlen do
        local player = self.Players[j]
        if player ~= nil and player.PositionCode ~= nil  then
            if freshplayerlist[player.PositionCode] == nil then
                --这个作为变成 空的了
                player:RemoveUser()
            end
        end
    end

    local nCurPlayerCount = 0
    for i = 1, len do
        local positionStatus = data.items[i]
        local pcode = positionStatus.pcode
        local playerlen = #self.Players
        local player = self:FindPlayerByPCode(pcode)
        if player ~= nil then
            if not stringutil.IsNullOrEmpty(positionStatus.uid) then
                player:InitUser(positionStatus)
                nCurPlayerCount = nCurPlayerCount + 1
            else
                player:RemoveUser()
            end
        end
    end

    if nCurPlayerCount <= 1 then    --牌桌上只有一个人了
        local player = self:FindPlayerByPCode(self.MySelfPcode)
        if player then
            player:ClearMyUI(true)
        end
    end
end

--重置所有玩家UI
function bull_gamecontroller:ClearAllPlayerUI()
    for i=1, #self.Players do
        self.Players[i]:ClearMyUI(true)
        self.Players[i]:HideBanker()
    end
end

function bull_gamecontroller:OnPlayerStatus_Cast(data)
    local pcode = data.pcode
    local player = self:FindPlayerByPCode(pcode)
    local dnmodule = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
    
    if pcode == dnmodule.myPCode then
        if data.watchstatus then
            if PB_Message_Manager.NeedSitDown then
                local WatchSitdown = {}
                CardMessageManager.WatchSitDown_Request(WatchSitdown)
                PB_Message_Manager.NeedSitDown=false
            end
        end
    end
    if player ~= nil and player.mPositionStatus ~= nil then
        local msg = nil
        if not data.online and not player.OfflineIcon.activeSelf then
            msg = player.mPositionStatus.username .. " 离线了..."
        elseif data.online and player.OfflineIcon.activeSelf then --若之前是离线状态，则提示回到了房间
            local name = player.mPositionStatus.username
            if player.mPositionStatus.uid == Const.Username then
                name = "您"
            end

            msg = name .. " 回到了房间..."
        end

        if msg ~= nil then
            ModuleManager.show_public_module_textprompt():show_center_tips(msg)
        end

        player:OnDNPlayerPlayerStatus(data)

        if pcode == dnmodule.myPCode then
            self.MenuObject.BtnReady:SetActive(not data.ready)
            if not data.ready then
                self.MenuObject.btn_FanCard:SetActive(false)
            end
        end
    end
    
end

function bull_gamecontroller:ShowButtons_Cast(data)
    self.MenuObject:ShowButtons_Cast(data)
end

function bull_gamecontroller:BeforeExit_Cast(data)
    --HelpFun.LogMain("bull_gamecontroller:BeforeExit_Cast " .. stringutil.table2string(data))
    PB_Message_Manager.BullFightInRoomTag = false
    if data.exittype == 1 then
        self:BackToMainsceneFromTable()
    else
        self.MenuObject:DoExitGame()
    end
end

function bull_gamecontroller:CleanNetwork(...)
    CardMessageManager.ExitRoom()
end

function bull_gamecontroller:BackToMainsceneFromTable(...)
    CardMessageManager.ExitRoom()
    --self:CleanNetwork()
    --ModuleCache.ModuleManager.destroy_package("douniu")
    --ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
end

function bull_gamecontroller:SendCard_Cast(data)
    local pcode = data.pcode
    local bankerType = data.bankerType
    self.bankerType = bankerType 

    local player = self:FindPlayerByPCode(pcode)
    if player ~= nil then
        -- if pcode == self.Players[1].PositionCode then
        if self:isMyPosition( pcode ) then
            if bankerType == self.MenuObject.BankerType.ShowCardBanker then
                player:AddHandCards(data.cards, data.cardsCount, bankerType, data.status == 1)
            else
                player:AddHandCards(data.cards, data.cardsCount, bankerType)
            end

            self.MenuObject:CheckShowTangPai(player)
        else
            if bankerType == self.MenuObject.BankerType.ShowCardBanker then
                player:AddOtherHandCards(data.cardsCount, data.status == 1)
            else
                player:AddOtherHandCards(data.cardsCount)
            end
        end
    end

    -- if pcode == self.Players[1].PositionCode then
    if self:isMyPosition( pcode ) then
        ModuleCache.SoundManager.play_sound("douniu", "douniu/sound/fapai.bytes", "fapai")
    end
end

function bull_gamecontroller:PointsRemain_Cast(data)
    if data.items ~= nil then
        local len = #data.items
        for i = 1, len do
            local item = data.items[i]
            local player = self:FindPlayerByPCode(item.pcode)
            if player ~= nil then
                player.TextPoints.text = string.format("%.2f", tonumber(item.points))
            end
        end
    end
end

function bull_gamecontroller:Finish_Cast(data)
    self.MenuObject.Finish_Cast(data)
end

function bull_gamecontroller:ShowNiuResult_Receive(data)
    local pcode = data.pcode
    local niuResult = data.niuResult

    local player = self:FindPlayerByPCode(pcode)
    if player ~= nil then
        -- if pcode == self.Players[1].PositionCode then
        if self:isMyPosition( pcode ) then
            self.MenuObject:SetAllBtnOff()
            player:ShowNiu(niuResult)
        else
            player:ShowOtherNiu(niuResult)
        end
    end
end

function bull_gamecontroller:NiuResult_Receive(data)
    if self.Players[1] ~= nil then --自己玩家
        self.Players[1]:ShowTipsNiu(data)
    end
end

function bull_gamecontroller:ShowPlayerBq(index, bIndex) ---玩家表情显示
    local playerUI = self:FindPlayerByPCode(index) --self.playerList[1]
    local sps = {}
    local list = string.split(bull_static_data.BqConfig[bIndex], ",")
    local count = list[2]
    for i = 1, count do
        local spName = "desk_bq" .. bIndex .. "_" .. i
        sps[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(bqIconAtlasPath, spName)
    end
    playerUI.AnimationController:PlayAnimation(1, sps, true, true, 0.13, 2.3, 0.8, false)

    local sex = playerUI.mPositionStatus.sex
    local path = sex == 2 and "public/sound/biaoqing/female/" or "public/sound/biaoqing/male/"
    local randindex = 1
    local soundnum = string.split(bull_static_data.REExpressionConfig[bIndex], ",")[2]
    local randindex = math.random( 1, soundnum)
    local soundName = "biaoqing"..bIndex.."_"..randindex
    path = path..soundName..".bytes"
    ModuleCache.SoundManager.play_sound('public', path, soundName)
end

function bull_gamecontroller:ShowPlayerSaid(index, sIndex) ---玩家快捷语显示
    local playerUI = self:FindPlayerByPCode(index)
    local sex = playerUI.mPositionStatus.sex
    local path = ""
    if sex == 2 then
        path = "public/sound/biaoqing/female/"
    else
        path = "public/sound/biaoqing/male/"
    end
    local soundName = tostring(sIndex)
    ModuleCache.SoundManager.play_sound("public", path .. soundName .. ".bytes", soundName)
    local sText = ModuleCache.ComponentManager.GetComponentInChildren(playerUI.yyBg, ComponentTypeName.Text)
    sText.text = bull_static_data.KuaiJieYu[sIndex]
    ModuleCache.ComponentUtil.SafeSetActive(playerUI.yyBg, true)
    coroutine.start(
        function()
            coroutine.wait(2)
            local canvas = ModuleCache.ComponentManager.GetComponent(playerUI.yyBg, ComponentTypeName.CanvasGroup)
            DoTweenBridge.DOFade(canvas, 0, 0.8):OnComplete(
                function()
                    playerUI.yyBg:SetActive(false)
                    canvas.alpha = 1
                end
            )
        end
    )
end



--[[
    是不是自己
]]
function bull_gamecontroller:isMyPosition( pcode )
    local dnmodule = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
    if pcode == dnmodule.myPCode then
        return true
    end 
    return false
end

--[[
获取自己的pcode
]]
function bull_gamecontroller:getMyPosition( )
    local dnmodule = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
    return dnmodule.myPCode
end

--[[
    是不是在观战
]]
function bull_gamecontroller:isWatch( )
    local dnmodule = ModuleCache.ModuleManager.get_module("bullfight", "bull_table")
    return dnmodule.watchstatus
end

--[[
    隐藏所有庄
]]
function bull_gamecontroller:HideZhuangImg( exceptindex )
    local playerlen = #self.Players
    for j = 1, playerlen do
        if j ~= exceptindex then
            local player = self.Players[j]
            if player ~= nil then
                player:HideZhuang()
            end
        end
    end
end

return bull_gamecontroller
