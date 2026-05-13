local stringutil = require("util.string_util")
local Model = require("core.mvvm.model_base")
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local GetComponent = ModuleCache.ComponentManager.GetComponent
local CSmartTimer = ModuleCache.SmartTimer.instance
local FunctionManager = ModuleCache.FunctionManager
local ModuleManager = ModuleCache.ModuleManager
local AssetBundleManager = LuaBridge.AssetBundleManager.instance
local CardMessageManager = require("manager.cardmessage_manager")
local json = require("cjson")
local douniu_static_data = require("package.douniu.model.douniu_static_data")
local gameutil = require("util.game_util")
local bqIconAtlasPath = "public/module/biaoqing/public_biaoqingbiaoqing.atlas"
require("package.douniu.model.douniu_netjsonconf")

math.randomseed(tonumber(tostring(os.time()):reverse():sub(1, 6)))

return function(_obj)
    local douniu_gamecontroller = {}
    douniu_gamecontroller.gameObject = _obj --这个obj是DN_TABLE的gameobject

    function douniu_gamecontroller:init(view, _players)
        local _TipFlow = view.tipflow
        local _MenuObject = view.douniu_menuscript
        local _gamestate = view.DNGameState
        local _settingpanel = view.SettingPanel

        --HelpFun.LogMain("douniu_gamecontroller:init")
        self.Players = _players
        self.BiaoQingStoragePrefab = GetComponentWithPath(self.gameObject, "BiaoQingStroagePrefab", ComponentTypeName.Transform).gameObject
        self.TipFlow = _TipFlow
        self.MenuObject = _MenuObject
        self.DNGameState = _gamestate
        self.SettingPanel = _settingpanel
        self.douniu_roomnumber = view.douniu_roomnumber
        self.MySelfPcode = 0
        self.bankerType = 1
        self.module = nil --start的时候会赋值

        self.baibiancolor=Color.New(1,242/255,173/255,1)

        self:RegEvent()
    end

    --重置player 人数不同 player位置不同
    function douniu_gamecontroller:ResetPlayer(data)
        if self.bResetPlayer then
            return
        end
        local limitPlayer = data.lpc    --限制玩家数量
        local nCount = #self.Players
        if #self.Players == douniu_static_data.MAX_PLAYERNUM and limitPlayer < nCount then  --需要空位
            --先隐藏所有节点
            for i=1, nCount do
                self.Players[i].gameObject:SetActive(false)
            end
            local temp = {} --缓存
            if limitPlayer == 4 then
                temp[1] = self.Players[1]
                temp[2] = self.Players[3]
                temp[3] = self.Players[6]
                temp[4] = self.Players[9]
    
            elseif limitPlayer == 8 then
                temp[1] = self.Players[1]
                temp[2] = self.Players[3]
                temp[3] = self.Players[4]
                temp[4] = self.Players[5]
                temp[5] = self.Players[6]
                temp[6] = self.Players[7]
                temp[7] = self.Players[8]
                temp[8] = self.Players[9]
            else
                temp= self.Players
            end
            for i=1, #temp do
                -- temp[i].gameObject:SetActive(true)
                temp[i].rootindex = i
                temp[i].index = i
            end
            self.Players = temp
        end

        self.bResetPlayer = true
    end

    function douniu_gamecontroller:RegEvent(...)
        local cast = douniu_static_data.Message_ID.CAST
        for k, v in pairs(cast) do
            local id = v.id
            local funname = v.funname
            EventSystem.AddEventListener(
                id,
                function(data)
                    --HelpFun.LogMain("事件id:" .. tostring(id) .. ",data=" .. tostring(data))
                    local jsdata = json.decode(data)
                    local csharpdt = gameutil.Change2CSharpData(id, jsdata, DouNiu_NetJsonConf)
                    douniu_gamecontroller[funname](self, csharpdt)
                end
            )
        end
    end

    function douniu_gamecontroller:RemoveEvent(...)
        print("douniu_gamecontroller:RemoveEvent")
        local cast = douniu_static_data.Message_ID.CAST
        for k, v in pairs(cast) do
            local id = v.id
            EventSystem.RemoveEventListener(id)
        end
    end

    function douniu_gamecontroller:ExitComfirm_Receive(jsdata)
        self.MenuObject:OpenExitConfigPanel(jsdata.msg)
    end

    function douniu_gamecontroller:TotalSummary_Receive(jsdata)
        self.MenuObject.mTotalSummaryData = jsdata
        self.MenuObject:OpenTotalSummaryPanel(self.MenuObject.mTotalSummaryData)
    end

    function douniu_gamecontroller:CardsStatusList_Receive(jsdata)
        --UnityLogError("jsdata:"..tostring(jsdata))

        local istongbi=self.MenuObject.BankerType.NoBanker == self.MenuObject.mRoomInfo.bankertype

        if jsdata.baibianCard ~= json.null then
            self.module.view:Setbaibian(jsdata.baibianCard)
        end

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
                    player:ClearCoins(item.difen > 0 and not istongbi)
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


    function douniu_gamecontroller:BankerPlayer_Receive(jsdata)
        
        local qzanialltime = 1.5--抢庄动画总时间
        local qzanitime = 0.05--每个抢庄动画的时间

        local len = #self.Players
        local pcode = jsdata.pcode
        local animstatus = jsdata.animstatus
        ----HelpFun.LogMain('--------------jsdatajsdatajsdatajsdata:--------'..stringutil.table2string (jsdata))
        for i = 1, len do
            local p = self.Players[i]
            p.Img_Buqiang.gameObject:SetActive(false)
            p.ZhuangImg:SetActive(false)
            if not p.mixGrabTimes.transform.parent.gameObject.activeSelf then
                p.mixGrabTimes.text = "x1"
            end
            -- coroutine.start(function ()
            --     coroutine.wait(qzanialltime)
            --     p.qzAni.gameObject:SetActive(false)
            -- end)
            if p.PositionCode == pcode then
                p.IsBanker = true
                coroutine.start(function ()
                    coroutine.wait(qzanialltime)

                    --强制关闭所有动画
                    local len = #self.Players
                    for i = 1, len do
                        local player = self.Players[i]
                        if player ~= nil then
                            player:CloseQZAni()
                        end
                    end
                    -- ModuleCache.SoundManager.play_sound('douniu', 'douniu/sound/other/qiangzhuangchenggong.bytes', 'qiangzhuangchenggong')
                    p.dzAni.gameObject:SetActive(true)
                    p.dzAni:Play('dingzhuang',0,0)
                    p.mixGrabTimes.transform.parent.gameObject:SetActive(true)
                    p.mixGrabTimes.transform.parent.gameObject:SetActive(p.PositionCode == pcode and not stringutil.IsNullOrEmpty(p.mixGrabTimes.text))
                    -- p.IsBanker = true

                    --原来的庄都隐藏
                    self:HideZhuangImg(p.rootindex)
                    self.MenuObject:SrartMoveZhuang(p.UserAvatar.transform.position)
                end)
            else
                coroutine.start(function ()
                    coroutine.wait(qzanialltime)
                    p.mixGrabTimes.transform.parent.gameObject:SetActive(p.PositionCode == pcode and not stringutil.IsNullOrEmpty(p.mixGrabTimes.text))
                end)
            end
        end
        if animstatus == 1 then
            local len = #jsdata.pcodelist
            local qzplayerlist = {}
            local hasqzplayer = false
            for i = 1, len do
                local pc = jsdata.pcodelist[i]
                local player = self:FindPlayerByPCode(pc)
                if player ~= nil then
                    qzplayerlist[player.rootindex] =  player
                    hasqzplayer = true
                end
            end
            if len<=0 then
                qzplayerlist = self.Players
                len = #self.Players
                if len > 0 then
                    hasqzplayer = true
                end
            end
            
            if not hasqzplayer then
                --容错 没有抢庄的玩家
                HelpFun.LogErrorMain("BankerPlayer_Receive not hasqzplayer")
                return
            end
            --计算起始坐标  每个动画时间：qzanitime

            local qzaniallcounts = qzanialltime /qzanitime --总共会播放多少次动画
            local startindex = self:CalStartShowQZAni( len, qzaniallcounts, qzplayerlist, pcode )
            if startindex == nil then
                return
            end
            --开始转圈 最后转到定庄的位置
            if len >  0 then
                local qzruncount = 0
                local i = 0
                while qzruncount < qzaniallcounts do
                    if startindex + i > #self.Players then
                        i = 1 - startindex
                    end
                    local j = startindex + i
                    i = i + 1
                    if qzplayerlist[j] ~=  nil then
                        local starttime = qzanitime * qzruncount
                        local endtime = starttime + qzanitime
                        qzruncount = qzruncount + 1
                        
                        qzplayerlist[j]:ShowQZ( starttime, endtime )
                    end
                end
            end
        else
            local player = self:FindPlayerByPCode(pcode)
            if player ~= nil then
                --player:DingZhuang(false)
                player.IsBanker = true
            end
        end
    end

    --[[ 
    计算抢庄动画开始时间 len抢庄的人数 qzaniallcounts抢庄动画总次数 qzplayerlist抢庄的玩家列表 pcode是定庄的人
    ]]
    function douniu_gamecontroller:CalStartShowQZAni( len, qzaniallcounts, qzplayerlist, pcode )
        local zplayer = self:FindPlayerByPCode(pcode)

        local zindex = zplayer.rootindex --庄的位置
        local startindex = 1

        local hasplayer = false
        if qzplayerlist ~= nil then
            for _,v in pairs(qzplayerlist) do
                if v ~= nil then
                    hasplayer = true
                end
            end
        end
        if not hasplayer then
            HelpFun.LogErrorMain("CalStartShowQZAni not hasqzplayer")
            return
        end

        local resttime = qzaniallcounts%len
        if resttime == 0 then
            --庄的下家
            resttime = len
        end
        local choosenum = 0
        local i = zindex
        while choosenum < resttime do
            i = i -  1
            if i == 0 then
                i = #self.Players
            end
            if qzplayerlist[i] ~= nil then
                choosenum = choosenum + 1
                startindex = i
            end
        end
        return startindex
    end

    function douniu_gamecontroller:Start(_module)
        self.module = _module
        self.MenuObject:Start()
    end

    function douniu_gamecontroller:DiFen_Receive(data)
        local dnmodule = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")
        local pcode = data.pcode
        local player = self:FindPlayerByPCode(pcode)

        if player ~= nil then
            if data.st == 0 then
                -- if pcode == self.Players[1].PositionCode then
                if self:isMyPosition( pcode ) then
                    self.MenuObject:SetMultuBtns(data.df)
                end
            else
                local len = #data.df
                if len > 0 then
                    -- if pcode == self.Players[1].PositionCode then
                    if self:isMyPosition( pcode ) then
                        self.MenuObject:ShowMultiBtns(false)
                    end
                    player:ShowChipInAnim(data.df[1])
                end
            end
        end
    end

    function douniu_gamecontroller:QiangZhuang_Receive(data)
        ----HelpFun.LogMain('--抢庄-----------QiangZhuang_Receive:'..stringutil.table2string (data))
        local pcode = data.pcode
        local player = self:FindPlayerByPCode(pcode)
        if data.status == 0 then
            self.MenuObject:SetGrabBankerBtns(data.qzlist, data.nCanQiang)
        else
            if player ~= nil and #data.qzlist > 0 then
                player:ShowGrabBankerMulti(data.qzlist[1])
                --player.qzAni.gameObject:SetActive(true)
            end
        end
        -- elseif data.status == 1 and pcode == self.Players[1].mPositionStatus.pcode then
        if self:isWatch() or (data.status == 1 and self:isMyPosition( pcode )) then
            self.MenuObject:HideGrabBtn()
        end
    end

    --玩家摊牌
    function douniu_gamecontroller:CardShowNiu_Request()
        local ShowNiu = {}
        local clientSocket = LuaBridge.ClientSocket.GetInstance()
        if clientSocket ~= nil then
            clientSocket:SendMessageForLua(douniu_static_data.Message_ID.REQUEST.CMS_REQUEST_ShowCard.id, json.encode(CardMessageManager.GetBaseMsg(ShowNiu)))
        end
    end

    function douniu_gamecontroller:CardValidNiu_Request()
        local vn = {}
        local clientSocket = LuaBridge.ClientSocket.GetInstance()
        if clientSocket ~= nil then
            clientSocket:SendMessageForLua(douniu_static_data.Message_ID.REQUEST.CMS_REQUEST_ValidNiu.id, json.encode(CardMessageManager.GetBaseMsg(vn)))
        end
    end

    function douniu_gamecontroller:CardQiangZhuang_Request(xuanxiang)
        local qz = {}
        qz.qs = {xuanxiang}
        local clientSocket = LuaBridge.ClientSocket.GetInstance()
        if clientSocket ~= nil then
            clientSocket:SendMessageForLua(douniu_static_data.Message_ID.CAST.CMS_CAST_QiangZhuang.id, json.encode(CardMessageManager.GetBaseMsg(qz)))
        end
    end

    function douniu_gamecontroller:CardMilti_Request(beishu)
        self:CardDiFen_Request(self.MenuObject.mDifengList[beishu])
    end

    function douniu_gamecontroller:CardDiFen_Request(fenshu)
        local df = {}
        -- df.pcode = self.Players[1].PositionCode
        df.pcode = self:getMyPosition()
        df.df = {fenshu}
        local clientSocket = LuaBridge.ClientSocket.GetInstance()
        if clientSocket ~= nil then
            clientSocket:SendMessageForLua(douniu_static_data.Message_ID.DouNiuDifen, json.encode(CardMessageManager.GetBaseMsg(df)))
        end
    end

    function douniu_gamecontroller:SetRoomNum(info)
        self.douniu_roomnumber.bReadyInit = true
        self.MenuObject:setRoomInfo(info)
    end

    function douniu_gamecontroller:PositionCode(data)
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

    function douniu_gamecontroller:Countdown_Cast(data)
        self.MenuObject:Countdown_Cast(data)

        --self.DNGameState:OnCountDown(data)
        -- Model.dispatch_event(
        -- 	self.module,
        -- 	douniu_static_data.Event.Countdown,
        -- 	data
        -- )
    end

    function douniu_gamecontroller:OnStartround()
        self.DNGameState:OnStartround()
    end






    function douniu_gamecontroller:PointsChange_Cast(data,subgame)

        if subgame==100006 then
            return
        end

        local pcode = data.pcode
        local points = data.points

        local player = self:FindPlayerByPCode(pcode)
        -- if pcode == self.Players[1].PositionCode then
        if self:isMyPosition( pcode ) then
            --第一人称角度筹码全部飞向庄家.
                self.MenuObject:ChipsToBanker(data)
                self:ShowAnime_Cast(points > 0 and 1 or 2)
        end

        if player ~= nil then
            if player.PositionCode ~= data.pcodelist[1] and math.abs(points) > 0.00001 then
                --self.MenuObject:FlyChips(data)    --飞金币动画由另一个协议处理
            end
            player:OnPointsChange(points, true)
        end
    end

    function douniu_gamecontroller:PointsChange_FlyCoint_Cast(data)
        --找出庄家 --如果pBankerCode不是-1 则该值为庄家  如果为-1 则为通比牛牛 需要找出赢家(可能有多个)
        --有庄家
        if data.pBankerCode ~= -1 then
            for i=1, #data.items do
                if data.items[i].pcode ~= data.pBankerCode then
                    self.MenuObject:FlyChipsOnePlayer(data.pBankerCode, data.items[i].pcode, data.items[i].points)
                end
            end
        else    --通比牛牛
            local ZhuangList = {}
            local BigestPoints = 0
            ZhuangList[1] = 0
            --先找出最大的
            for i=1,#data.items do
                if data.items[i].points > BigestPoints then
                    BigestPoints = data.items[i].points
                    ZhuangList[1] = data.items[i].pcode
                end
            end
            --找出重复最大的
            for i=1,#data.items do
                if data.items[i].points == BigestPoints and data.items[i].pcode ~= ZhuangList[1] then
                    table.insert(ZhuangList, data.items[i].pcode)
                end
            end
            --输钱的给每个赢钱的都飘
            for i=1,#data.items do
                if data.items[i].points < 0 then
                    for n=1, #ZhuangList do
                        self.MenuObject:FlyChipsOnePlayer(ZhuangList[n], data.items[i].pcode, data.items[i].points)
                    end
                end
            end
        end
    end

    function douniu_gamecontroller:ShowAnime_Cast(_type)
        self.DNGameState:OnShowAnime(_type)
        -- Model.dispatch_event(
        --  self.module,
        --  douniu_static_data.Event.Countdown,
        --  data
        -- )
    end

    function douniu_gamecontroller:FindPlayerByPCode(pcode)
        local playerlen = #self.Players
        for j = 1, playerlen do
            local player = self.Players[j]
            if player ~= nil and player.PositionCode ~= nil and player.PositionCode == pcode then
                return player
            end
        end
        return nil
    end

    function douniu_gamecontroller:FindPlayerIndex(p)
        local playerlen = #self.Players
        for j = 1, playerlen do
            local player = self.Players[j]
            if player == p then
                return j
            end
        end
        return -1
    end

    function douniu_gamecontroller:OnPlayerState_Cast(data)
        --HelpFun.LogMain("OnPlayerState_Cast items:" .. tostring(data.items))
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

        for i = 1, len do
            local positionStatus = data.items[i]
            local pcode = positionStatus.pcode
            local playerlen = #self.Players
            local player = self:FindPlayerByPCode(pcode)
            if player ~= nil then
                if not stringutil.IsNullOrEmpty(positionStatus.uid) then
                    player:InitUser(positionStatus)
                else
                    player:RemoveUser()
                end
            end
        end
        
    end

    function douniu_gamecontroller:OnPlayerStatus_Cast(data)
        local pcode = data.pcode
        local player = self:FindPlayerByPCode(pcode)
        local dnmodule = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")
        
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
            end
        end
        
    end

    function douniu_gamecontroller:ShowButtons_Cast(data)
        self.MenuObject:ShowButtons_Cast(data)
    end

    function douniu_gamecontroller:BeforeExit_Cast(data)
        --HelpFun.LogMain("douniu_gamecontroller:BeforeExit_Cast " .. stringutil.table2string(data))
        if data.exittype == 1 then
            self:BackToMainsceneFromTable()
        else
            self.MenuObject:DoExitGame()
        end
    end

    function douniu_gamecontroller:CleanNetwork(...)
        CardMessageManager.ExitRoom()
    end

    function douniu_gamecontroller:BackToMainsceneFromTable(...)
        CardMessageManager.ExitRoom()
        --self:CleanNetwork()
        --ModuleCache.ModuleManager.destroy_package("douniu")
        --ModuleCache.SoundManager.play_music("public", "public/sound/bgmmusic/main.bytes", "main", true)
    end

    function douniu_gamecontroller:SendCard_Cast(data)
        local pcode = data.pcode
        local bankerType = data.bankerType

        print("data.bankerType="..tostring(data.bankerType))
        print("data="..stringutil.table2string(data))
        self.bankerType = bankerType 

        local player = self:FindPlayerByPCode(pcode)
        if player ~= nil then
            -- if pcode == self.Players[1].PositionCode then
            if self:isMyPosition( pcode ) then
                if bankerType == self.MenuObject.BankerType.ShowCardBanker then
                    player:AddHandCards(data.cards, data.cardsCount, bankerType, data.status == 1)
                    -- self.MenuObject.btn_FanCard:SetActive(data.status == 1)
                    
                    -- self.MenuObject.btn_FanCard:SetActive(false)
                elseif data.status==2 then
                    player:RefreshHandCardsData(data.cards)    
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

    function douniu_gamecontroller:PointsRemain_Cast(data)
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

    function douniu_gamecontroller:Finish_Cast(data)
        self.MenuObject.Finish_Cast(data)
    end

    function douniu_gamecontroller:ShowNiuResult_Receive(data)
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

    function douniu_gamecontroller:NiuResult_Receive(data)
        if self.Players[1] ~= nil then --自己玩家
            self.Players[1]:ShowTipsNiu(data)
        end
    end

    function douniu_gamecontroller:ShowPlayerBq(index, bIndex) ---玩家表情显示
        local playerUI = self:FindPlayerByPCode(index) --self.playerList[1]
        local sps = {}
        local list = string.split(douniu_static_data.BqConfig[bIndex], ",")
        local count = list[2]
        for i = 1, count do
            local spName = "desk_bq" .. bIndex .. "_" .. i
            sps[i] = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(bqIconAtlasPath, spName)
        end
        playerUI.AnimationController:PlayAnimation(1, sps, true, true, 0.13, 2.3, 0.8, false)

        local sex = playerUI.mPositionStatus.sex
        local path = sex == 2 and "public/sound/biaoqing/female/" or "public/sound/biaoqing/male/"
        local randindex = 1
        local soundnum = string.split(douniu_static_data.REExpressionConfig[bIndex], ",")[2]
        local randindex = math.random( 1, soundnum)
        local soundName = "biaoqing"..bIndex.."_"..randindex
        path = path..soundName..".bytes"
        ModuleCache.SoundManager.play_sound('public', path, soundName)
    end

    function douniu_gamecontroller:ShowPlayerSaid(index, sIndex) ---玩家快捷语显示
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
        sText.text = douniu_static_data.KuaiJieYu[sIndex]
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
    function douniu_gamecontroller:isMyPosition( pcode )
        local dnmodule = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")
        if pcode == dnmodule.myPCode then
            return true
        end 
        return false
    end

    --[[
    获取自己的pcode
    ]]
    function douniu_gamecontroller:getMyPosition( )
        local dnmodule = ModuleCache.ModuleManager.get_module("douniu", "douniu_table") 
        return dnmodule.myPCode
    end

    --[[
        是不是在观战
    ]]
    function douniu_gamecontroller:isWatch( )
        local dnmodule = ModuleCache.ModuleManager.get_module("douniu", "douniu_table")
        return dnmodule.watchstatus
    end

    --[[
        隐藏所有庄
    ]]
    function douniu_gamecontroller:HideZhuangImg( exceptindex )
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

    return douniu_gamecontroller
end
