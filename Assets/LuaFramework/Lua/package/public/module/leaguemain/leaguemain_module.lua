local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")
local Module = require("core.mvvm.module_base")
local DOTween = DG.Tweening.DOTween
local Manager = require("manager.function_manager")

--- @class LeagueMainModule : Module
--- @field view HallView
--- @field hallView HallView
--- @field hallModel HallModel
--- @field model HallModel
local LeagueMainModule = class("LeagueMainModule", Module)
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

---@type JumpManager
local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance

local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require "cjson"
local stringutil = require("util.string_util")
local Room_Request_Data = require("package.public.model.Room_Request_Data")
local game_player_guide = require('package.public.model.gameBase.game_player_guide')

function LeagueMainModule:initialize(...)
    -- 开始初始化
    Module.initialize(self, "leaguemain_view", "leaguemain_model", ...)
    self.deskList_Cache = {}
end

-- 点击事件 因为效率的问题不能用C#中绑定Button的方式，
function LeagueMainModule:on_click(obj, arg)
    local _cmd = obj.name
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    if obj.transform.parent.gameObject == self.view.gameListParent then --大游戏选择
        local gameType = tonumber(obj.name)
        self:OnGameSelectClick(gameType)
    elseif obj == self.view.closeButton then
        ModuleCache.ModuleManager.hide_module("public", "leaguemain")
        local hall = ModuleCache.ModuleManager.get_module("public", "hall")
        if hall ~= nil then
            hall.isLeagueBack = true
        end
        ModuleCache.ModuleManager.show_module("public", "hall")
    elseif obj.transform.parent.gameObject == self.view.gameChildListParent then --子游戏选择
        local index = tonumber(obj.name)
        if index then
            self.view:ShowChildGameIcon(index)
            self.leagueData:SetChildSelect(self.gameType, index)
            self.childGameType = self.view.childGmaeTypeList[index]
            self:ClearDesk()
            self:LeagueDeskListS2C_Request(self.start)
        end
    elseif obj == self.view.memberListBtn then
        if self.leagueData.privilege.member == 1 or self.leagueData.role == 1 or self.leagueData.role == 2 then
            ModuleCache.ModuleManager.show_module("public", "leaguememberlist", self.leagueData)
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~盟主限制查看成员列表了喔!")
        end
    elseif obj == self.view.createRoomBtn then --建房
        self:CreateDeskBt_Event()
    elseif obj.transform.parent.parent.gameObject == self.view.deskItemParent then --房间详情
        local index = tonumber(obj.name)

        if index then
            --显示桌子信息
            local data = {}
            local deskdata = self.deskList[index]  --LeagueTableS2C
            if deskdata == nil then
                deskdata  = self.deskList_Cache[index] --从缓存里面拿  因为cleardesk的时候deskList数据被清除了
            end
            if deskdata == nil then
                --弹出提示 网络异常
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~请稍后重试")
                return
            end

            data.LeagueTableS2C = deskdata
            data.leagueData = self.leagueData
            ModuleCache.ModuleManager.show_module("public", "leaguedeskinfo", data)

            PB_Message_Manager.LeagueTableDetailS2C_Request(self.leagueData.leagueid, deskdata.tableid)
        end

    elseif obj == self.view.applyBtn then --申请列表
        ModuleCache.ModuleManager.show_module("public", "leagueapplylog", self.leagueData)
    elseif obj == self.view.partnerBtn then
        ModuleCache.ModuleManager.show_module("public", "leaguepartner", self.leagueData)
    elseif obj == self.view.privateRoomBtn then --加入私密房
        local data = {}
        data.leagueid = self.leagueData.leagueid
        data.tableid = 0
        ModuleCache.ModuleManager.show_module("public", "joinroom", data)
    elseif obj == self.view.settingBtn then
        self.view:QuitBtnMaskState(true, self.leagueData.role)
    elseif obj == self.view.btnSetting then
        if self.leagueData.role == 2 then
            ModuleCache.ModuleManager.show_module("public", "leagueset", self.leagueData)
        end
    elseif obj == self.view.btnAudio then
        ModuleCache.ModuleManager.show_module("public", "roomsetting")
    elseif obj == self.view.noticeBtn then
        ModuleCache.ModuleManager.show_module("public", "leaguenotice", self.leagueData)
    elseif obj == self.view.bankBtn then
        ModuleCache.ModuleManager.show_module("public", "leaguebank")
    elseif obj == self.view.totalLogBtn then 
        ModuleCache.ModuleManager.show_module("public", "leagueallrecord", self.leagueData)
    elseif obj == self.view.cardBtn then
        ModuleCache.ModuleManager.show_module("public", "leaguecard", self.leagueData)
    elseif obj == self.view.memberLogBtn then

        local data = {}
        local daylist = {}
        for i = 1, 7 do
            daylist[i] = self:GetDay(os.date("%Y-%m-%d"),-(i-1))
        end
        data.daylist = daylist
        data.daylistindex = 1
        data.leagueData = self.leagueData
        data.size = PB_Static_Data.LeaguePartnerPageMaxCount
        data.sendId = self.modelData.userInfo.id
        data.downuid = 0
        ModuleCache.ModuleManager.show_module("public", "leagueplayerloglist",data) 
    elseif obj == self.view.quitButton then
        PB_Message_Manager.QuitLeagueC2S_Request(self.leagueData.leagueid)
    elseif obj == self.view.quitMaskButton then
        self.view:QuitBtnMaskState(false) 
    elseif obj == self.view.shopBtn then
        ModuleCache.ModuleManager.show_module("public" , "lstore")
    elseif obj == self.view.goldPanelButton then 
        ModuleCache.ModuleManager.show_module("public", "lgoldlog")
    elseif obj == self.view.playerInfoButton then
        ModuleCache.ModuleManager.show_module("public", "lplayerinfo")
    end
end


function LeagueMainModule:on_module_inited()

    self.view.LoopHorizontalScrollRect.updateChildrenCallback = function(index,obj,type)
        self:CreateMesageUI(index,obj,type)
    end

end



--显示
function LeagueMainModule:on_show(data)

    self.view.LoopHorizontalScrollRect.enabled=true

    self.data = data
    self.leagueData = data.leagueData
    self.gameType = data.gameType
    self:ClearDesk()
    -- --HelpFun.LogMain("leagueData.name="..data.leagueData.name)
    self.view:HideGameList()
    self.view:ShowGameList(self.modelData.gameList.game)
    self.view:ShowSelectIcon(self.gameType)
    self.view:ShowPlayerInfo(self.modelData.userInfo)
    self.view:ShowLeagueInfo(self.leagueData)
    self.childGameList = self.modelData.GetChildList(self.gameType)
    self.view:ShowChildGameList(self.childGameList)
    local index = self.leagueData:GetChildSelect(self.gameType)
    self.view:ShowChildGameIcon(index)
    self.childGameType = self.view.childGmaeTypeList[index]

    self.view:ShowBtnState(self.leagueData)

    self:LeagueApplyRedC2S_Request()
    self:LeagueDeskListS2C_Request(self.start)



    self:ShowCreateRoomNewer()
    ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)
    self.NoticeList = {}
    self:LeagueGetNotice()
    
    self.view:InitLeagueDropdownData(self.modelData.leagueManger.leagueList ,self.leagueData )
 
    self.isShowPaomadeng=false
    self.view:on_show()

    -- print("=====self.gameType="..tostring(self.gameType))
    if self.gameType == nil or self.gameType < 0 then
        self.gameType = 0
    end
    self:UpShowGametype(self.gameType)
end

function LeagueMainModule:on_hide()
    local paomadeng = ModuleCache.ModuleManager.get_module("public", "paomadeng")
    if paomadeng then
        paomadeng:CloseLeagueNotice()
    end
end

function LeagueMainModule:on_destroy()

    PB_Message_Manager.LeagueTableListS2C = nil

    PB_Message_Manager.LeagueTableDetailS2C = nil
    PB_Message_Manager.LeagueTableRefresh = nil

    PB_Message_Manager.CreateTableC2S = nil

    PB_Message_Manager.LeagueTableDeleteS2C = nil

    PB_Message_Manager.LeagueAdListS2C = nil
    self.modelData.leagueManger.OnLeagueBroadCast = nil

    if self.Paomadengcoroutine then
        coroutine.stop(self.Paomadengcoroutine)
    end
    if self.paomadengtxtobj~=nil then
        Manager.DestroyObject(self.paomadengtxtobj)            
    end
end

--[[
    绑定模块间的消息传递(个人推送)
]]
function LeagueMainModule:on_model_event_bind()

    PB_Message_Manager.LeagueTableListS2C = function(data)
        self:LeagueTableListS2C_Response(data)
    end

    PB_Message_Manager.LeagueTableDetailS2C = function(data)
        self:LeagueTableDetailS2C_Response(data)
    end

    PB_Message_Manager.LeagueTableRefresh = function(data)
        self:LeagueTableRefresh_Response(data)
    end

    PB_Message_Manager.CreateTableC2S = function(msg)
        self:CreateTableC2S_Response(msg)
    end

    PB_Message_Manager.LeagueTableDeleteS2C = function()
        self:GetCurNeedDeskList()
    end

    --PB_Message_Manager.LeagueAdListS2C = function(data)
    --    self:LeagueGetNoticeS2C_Response(data)
    --end

    self.modelData.leagueManger.OnLeagueBroadCast = function(_, data)
        self:LeagueRefresh_Cast(data)
    end

    
    CardMessageManager.DoLeagueOnExit = function(  )
        print("CardMessageManager.DoLeagueOnExit")
        self:GetCurNeedDeskList()
    end

end

function LeagueMainModule:on_module_event_bind()
   
    self:subscibe_package_event(
        "Event_UpdateGold",
        function(eventHead, eventData) --刷新玩家信息
            self.view:ShowPlayerInfo(self.modelData.userInfo)
        end
    )
    self:subscibe_package_event(
        "Event_UpdateUsersInfo",
        function(eventHead, eventData) --刷新玩家信息
            self.view:ShowPlayerInfo(self.modelData.userInfo)
        end
    )

    self.view.LeagueDropdown.onValueChanged:AddListener(function(idx)
        -- --HelpFun.LogMain("当前点击的下表是什么? " .. idx + 1)
        -- 组件的下标从0开始
        if self.view.isCut then
            return
        end
        local index = idx + 1
        local data = {}
            data.leagueData = self.modelData.leagueManger.leagueList[index]
            data.gameType = 0 --0代表全部
            if data.leagueData then --游戏列表没有返回的时候不能打开大联盟
                self:RefLeagueData(data)
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("您已切换大联盟".."\"".. data.leagueData.name.."\"")  
                if self.PMDsequence ~= nil then
                    self.PMDsequence:Kill()
                end
            end
    end)
    
    self:subscibe_package_event(
        "Event_UpdateDesk",
        function(eventHead, eventData) --刷新玩家信息
            self:LeagueDeskListS2C_Request(self.start)
        end
    )

    self:subscibe_package_event(
        "Event_ApplyNotice",
        function(eventHead, eventData) --刷新玩家信息
            self:ApplyNoticeState(eventData)
        end
    )

    self:subscibe_package_event(
        "Event_HideApplyNotice",
        function(eventHead, eventData) --刷新玩家信息
            if eventData.leagueid == self.leagueData.leagueid then
                self.view:ApplyNoticeState(false)
            end
        end
    )
    

end

function LeagueMainModule:ClearDesk()
    self.start = 1
    self.deskList = {}
    self.loadedList={}
    self.nulldeskList={}
    self.view.LoopHorizontalScrollRect:SetAmount(0)

end

--桌子列表返回
function LeagueMainModule:LeagueTableListS2C_Response(LeagueTableListS2C)

    local loaded=false;
    if self.loadedList[LeagueTableListS2C.start] then
        loaded=true
    end

    self.loadedList[LeagueTableListS2C.start]=true

    
        local oldcount=#self.deskList

        local count = LeagueTableListS2C.start - 1
        for i = 1, #LeagueTableListS2C.item do
            self.deskList[count + i] = LeagueTableListS2C.item[i]
        end

        --到最后一面了 把后面的数据清掉
        if #LeagueTableListS2C.item ~= LeagueTableListS2C.size then
            for i = count + #LeagueTableListS2C.item + 1, #self.deskList do
                self.deskList[i] = nil
            end
        end

        local oldsize=stringutil.numtoint((oldcount+1)/2)
        local nowsize=stringutil.numtoint((#self.deskList+1)/2)

        if self.view.isShowTabelEmptyMode then
        self:SetNullDeskList()
        else
            if oldcount==0  then
                self.view.LoopHorizontalScrollRect:SetAmount(nowsize)
            else  
                self.view.LoopHorizontalScrollRect:AddCount(nowsize-oldsize) 
            end
        end


        self.deskList_Cache = self.deskList

        if self.view.isShowTabelEmptyMode then
            self.deskList_Cache = self.nulldeskList
        end

        if loaded then
            self:UpdateDeskList()
        end

    if #LeagueTableListS2C.item > 0 then
        self.start=LeagueTableListS2C.start
    else

    end
end


function LeagueMainModule:SetNullDeskList()
    local oldcount=#self.nulldeskList
    self.nulldeskList={}  
    for i=1,#self.deskList do
        if #self.deskList[i].playerimg< self.deskList[i].maxnum then
            table.insert(self.nulldeskList,self.deskList[i])
        end
    end

    local oldsize=stringutil.numtoint((oldcount+1)/2)
    local nowsize=stringutil.numtoint((#self.nulldeskList+1)/2)

    if oldcount==0  then
        self.view.LoopHorizontalScrollRect:SetAmount(nowsize)
    else  
        self.view.LoopHorizontalScrollRect:AddCount(nowsize-oldsize) 
    end
end


--请求数据
function LeagueMainModule:LeagueDeskListS2C_Request(start)
    local nullTable = self.view.isShowTabelEmptyMode and 1 or 0
    PB_Message_Manager.LeagueTableListS2C_Request(self.leagueData.leagueid, self.gameType, self.childGameType, start, PB_Static_Data.LeagueDeskPageMaxCount, nullTable)

    self.lastUpdateBeatTime = 0 --重置时间
end

--通知创建UI
function LeagueMainModule:CreateMesageUI(index,obj,type)


    if self.view.isShowTabelEmptyMode then
        if self.nulldeskList == nil then
            return
        end

        if type==3 then
            if (index + 1)*2+1 >=#self.nulldeskList then
                self:LeagueDeskListS2C_Request(self.start + PB_Static_Data.LeagueDeskPageMaxCount)
            end
        end
    
        local num2=(index+1)*2
        local num1=num2-1
        local item1= obj.transform:GetChild(0).gameObject  
        local item2=obj.transform:GetChild(1).gameObject   
    
        self.view:ShowDeskInfo(self.nulldeskList[num1],num1,item1)
        self.view:ShowDeskInfo(self.nulldeskList[num2],num2,item2)



    else

        if self.deskList == nil then
            return
        end
        if type==3 then
        --if (index + 1)*2 == #self.deskList  then
            if (index + 1)*2+1 ==self.start + PB_Static_Data.LeagueDeskPageMaxCount then
                self:LeagueDeskListS2C_Request(self.start + PB_Static_Data.LeagueDeskPageMaxCount)
            end
        --end
        elseif type==4 then
            if (index + 1)*2+1 ==self.start-PB_Static_Data.LeagueDeskPageMaxCount and (self.start > PB_Static_Data.LeagueDeskPageMaxCount) then
                    self:LeagueDeskListS2C_Request(self.start - PB_Static_Data.LeagueDeskPageMaxCount)
            end
        end
    
        local num2=(index+1)*2
        local num1=num2-1
        local item1= obj.transform:GetChild(0).gameObject  --GetComponentWithPath(obj, "Item1", ComponentTypeName.Transform).gameObject
        local item2=obj.transform:GetChild(1).gameObject   --GetComponentWithPath(obj, "Item2", ComponentTypeName.Transform).gameObject
    
        self.view:ShowDeskInfo(self.deskList[num1],num1,item1)
        self.view:ShowDeskInfo(self.deskList[num2],num2,item2)
        

    end



end

--桌子详细情况返回
function LeagueMainModule:LeagueTableDetailS2C_Response(LeagueTableDetailS2C)
    local data = {}
    data.leagueData = self.leagueData
    data.deskInfo = LeagueTableDetailS2C

    local deskinfom = ModuleCache.ModuleManager.get_module("public", "leaguedeskinfo")
    if deskinfom ~= nil then
        deskinfom:freshinfo(data)
    end
end

--创建桌子返回 游戏类型和子游戏类型
function LeagueMainModule:CreateTableC2S_Response(msg)
    local strArray = string.split(msg, ",")
    if #strArray == 2 then
        self.gameType = tonumber(strArray[1])
        self:UpShowGametype(self.gameType)
        self.view:ShowSelectIcon(self.gameType)
        self.childGameList = self.modelData.GetChildList(self.gameType)
        local index = 1--self.view:ShowChildGameList(self.childGameList, tonumber(strArray[2]))
        self.leagueData:SetChildSelect(self.gameType, index)
        self.view:ShowChildGameIcon(index)
        self.childGameType = self.view.childGmaeTypeList[index]
        self:ClearDesk()
        self:LeagueDeskListS2C_Request(self.start)
    else
        self:LeagueDeskListS2C_Request(self.start)
    end
end





function LeagueMainModule:UpShowGametype(gameType)

    local index=self.modelData.GetGameIndex(gameType)
    if index then
        local rect=GetComponentWithPath(self.view.gameListParent, "", ComponentTypeName.RectTransform)
        rect.anchoredPosition3D=Vector3.New(0,index*100,0) 
    else
        local rect=GetComponentWithPath(self.view.gameListParent, "", ComponentTypeName.RectTransform)
        rect.anchoredPosition3D=Vector3.New(0,0,0) 
    end
end





--桌子信息
function LeagueMainModule:LeagueTableRefresh_Response(LeagueTableS2C)
    local number = self:GetDeskInfo(LeagueTableS2C)
    if number ~= nil then
        self.view:UpdateDeskInfo(LeagueTableS2C, number)
    end
end

--刷新桌子信息
function LeagueMainModule:GetDeskInfo(LeagueTableS2C)
    for i = 1, #self.deskList do
        if self.deskList[i].tableid == LeagueTableS2C.tableid then
            self.deskList[i] = LeagueTableS2C
            return i
        end
    end
end

--刷新当前显示的数据
function LeagueMainModule:UpdateDeskList()
    for i = 0, self.view.deskItemParent.transform.childCount - 1 do
        local cn=self.view.deskItemParent.transform:GetChild(i).childCount-1
        for j=0,cn do
            local item = self.view.deskItemParent.transform:GetChild(i):GetChild(j)
            local number = tonumber(item.name)
            if number then
                if self.view.isShowTabelEmptyMode then
                    self.view:UpdateDeskInfo(self.nulldeskList[number], number,item.gameObject)
                else
                    self.view:UpdateDeskInfo(self.deskList[number], number,item.gameObject)
                end
            end
        end
    end
end

--心跳检测
function LeagueMainModule:UpdateBeat()
    self.lastUpdateBeatTime = self.lastUpdateBeatTime + Time.deltaTime
    if self.lastUpdateBeatTime >= PB_Static_Data.LeagueDeskUpdateBeatTime then
        self.lastUpdateBeatTime = 0
        if self.view.deskItemParent.transform.childCount == 0 then
            self.start = 1
            self:LeagueDeskListS2C_Request(self.start)
        else
            if not self.isHide then
                self:GetCurNeedDeskList()
            end
        end
        ----HelpFun.LogMain("刷新start " .. self.start)
    end

    self.noticeUpdateBeatTime = self.noticeUpdateBeatTime + Time.deltaTime
    if self.noticeUpdateBeatTime >= PB_Static_Data.LeagueNoticeUpdateBeatTime then
        self.noticeUpdateBeatTime = 0
        self.NoticeList = {}
        self:LeagueGetNotice()
        --HelpFun.LogMain("刷新公告 ")
    end


end

--请求当前需要显示的桌子桌子列表
function LeagueMainModule:GetCurNeedDeskList()
    local item = self.view.deskItemParent.transform:GetChild(0) --拿到第一个算出在哪一页
    local startnumber = (tonumber(item.name)+1)*2
    if self.view.isShowTabelEmptyMode then
        local item=self.nulldeskList[startnumber-1]
        if item then
            local num=#self.deskList
            for i=1,num do
                if self.deskList[i]==item then
                    startnumber=i 
                    i=num
                end
            end
        end
    end
    startnumber = math.modf(startnumber/PB_Static_Data.LeagueDeskPageMaxCount) * PB_Static_Data.LeagueDeskPageMaxCount + 1

    self:LeagueDeskListS2C_Request(startnumber)

    item = self.view.deskItemParent.transform:GetChild(self.view.deskItemParent.transform.childCount-1) --拿到最后一个算出在哪一页
    local endnumber = (tonumber(item.name)+1)*2
    if self.view.isShowTabelEmptyMode then
        local item=self.nulldeskList[endnumber-1]
        if item then
            local num=#self.deskList
            for i=1,num do
                if self.deskList[num+1-i]==item then
                    endnumber=num+1-i 
                    i=num
                end
            end
        end
    end
    endnumber = math.modf(endnumber/PB_Static_Data.LeagueDeskPageMaxCount) * PB_Static_Data.LeagueDeskPageMaxCount + 1
    if startnumber~=endnumber then

        local num=(endnumber-startnumber)/PB_Static_Data.LeagueDeskPageMaxCount
        if num and num>0 then

            for i=1,num do
                self:LeagueDeskListS2C_Request(startnumber+PB_Static_Data.LeagueDeskPageMaxCount*num)
            end        

        end
    end
end



--创建桌子按钮
function LeagueMainModule:CreateDeskBt_Event()
    local data = {}
    data.leagueData = self.leagueData
    data.gameType = self.gameType
    ModuleCache.ModuleManager.show_module("public", "leagueroom", data)
end

--是否显示创建桌子的指引
function LeagueMainModule:ShowCreateRoomNewer()
    if self.leagueData.role == 2 then --盟主
        if game_player_guide.CheckHasGuide( game_player_guide.guide_functionenum.league_createroom ) then
            game_player_guide.SetHasGuide( game_player_guide.guide_functionenum.league_createroom )
            ModuleCache.ModuleManager.show_module(
                "public",
                "leagueroomnewer",
                function()
                    self:CreateDeskBt_Event()
                end
            )
        end
    end
end

function LeagueMainModule:LeagueGetNotice()
    PB_Message_Manager.LeagueGetC2S_Request(self.leagueData.leagueid)
    self.noticeUpdateBeatTime = 0
end

function LeagueMainModule:LeagueGetNoticeS2C_Response(LeagueGetNoticeS2C)
    if #LeagueGetNoticeS2C.item > 0 then
        local count = #self.NoticeList
        for i = 1, #LeagueGetNoticeS2C.item do
            if LeagueGetNoticeS2C.item[i].ad ~= "" then
                local item = json.decode(LeagueGetNoticeS2C.item[i].ad)
                self.NoticeList[count + i] = item.str 
            end
            
        end
    end
end

--大游戏选择
function LeagueMainModule:OnGameSelectClick(gameType)
    if gameType then
        if self.view.gameStateList[gameType] == 0 then
            if gameType ~= 0 then
                local packagename = ""
                if Game_Data.GamePackageName[gameType] ~= nil then
                    packagename = Game_Data.GamePackageName[gameType]
                end


                local updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info(packagename)
                if updateinfo ~= nil and #updateinfo > 0 then
                    ModuleCache.PackageManager.new_update_package_version(packagename, function()
                        self:SelectGame(gameType)
                    end)
                    return
                end
            end
            self:SelectGame(gameType)
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~近期游戏即将开放~\n还请您多多关注~")
        end
    end
end

function LeagueMainModule:SelectGame(gameType)
    self.gameType = gameType
    self.view:ShowSelectIcon(gameType)
    self.childGameList = self.modelData.GetChildList(self.gameType)
    self.view:ShowChildGameList(self.childGameList)
    local index = self.leagueData:GetChildSelect(gameType)
    self.view:ShowChildGameIcon(index)
    self.childGameType = self.view.childGmaeTypeList[index]
    self:ClearDesk()
    self:LeagueDeskListS2C_Request(self.start)
end

function LeagueMainModule:PaoMaDengMoveX(noticelist)

    if  self.isShowPaomadeng or noticelist == nil then
        return
    end

    if self.Paomadengcoroutine then
        coroutine.stop(self.Paomadengcoroutine)
        self.isShowPaomadeng=false 
    end
    local sizeDeltaParentX = ModuleCache.ComponentManager.GetComponent(self.view.paoMaDengtextTr.gameObject, ModuleCache.ComponentTypeName.RectTransform).sizeDelta.x
    ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)
    self.Paomadengcoroutine= coroutine.start(
        function()

            self.isShowPaomadeng=true
            if self.paomadengtxtobj~=nil then
                Manager.DestroyObject(self.paomadengtxtobj)            
            end
            self.paomadengtxtobj = ModuleCache.ComponentUtil.InstantiateLocal(self.view.paoMaDengText.gameObject, 
            self.view.paoMaDengText.transform.parent.gameObject)
            self.paomadengtxtobj.transform.localPosition=Vector3.zero
            ModuleCache.ComponentUtil.SafeSetActive(self.paomadengtxtobj, true)
            local txt=ModuleCache.ComponentManager.GetComponent(self.paomadengtxtobj, ModuleCache.ComponentTypeName.Text)
            local str = noticelist[1]
            table.remove(noticelist,1)
            ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, true)
            txt.text = str            
            coroutine.wait(0.1)
            local msgTxtWidth = ModuleCache.ComponentManager.GetComponent(self.paomadengtxtobj.gameObject, ModuleCache.ComponentTypeName.RectTransform).rect.size.x
            local moveDistance = msgTxtWidth + sizeDeltaParentX
            self.paomadengtxtobj.transform.localPosition=Vector3.New(-(moveDistance),0,0)
            local targetp=self.paomadengtxtobj.transform.position
            self.paomadengtxtobj.transform.localPosition=Vector3.zero

            local moveDuration = moveDistance / 50
            self.paomadengtxtobj.transform:DOMove(targetp, moveDuration)
            coroutine.wait(moveDuration)
            self.isShowPaomadeng=false 
            ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)
        end
    )
    

end

function LeagueMainModule:LeagueRefresh_Cast(data)
    self.view:ShowLeagueInfo(data)
end


function LeagueMainModule:on_update(obj, arg)
    self.view:on_update(obj, arg)
    self:UpdateBeat()
    --if #self.NoticeList>0 then
    --    self:PaoMaDengMoveX(self.NoticeList)
    --end



end


function LeagueMainModule:RefLeagueData(data)
    self.data = data
    self.leagueData = data.leagueData
    self.gameType = data.gameType

    self.view:HideGameList()
    self.view:ShowGameList(self.modelData.gameList.game)
    self.view:ShowSelectIcon(self.gameType)
    self.view:ShowPlayerInfo(self.modelData.userInfo)
    self.view:ShowLeagueInfo(self.leagueData)
    self.childGameList = self.modelData.GetChildList(self.gameType)
    self.view:ShowChildGameList(self.childGameList)
    local index = self.leagueData:GetChildSelect(self.gameType)
    self.view:ShowChildGameIcon(index)
    self.childGameType = self.view.childGmaeTypeList[index]

    self.view:ShowBtnState(self.leagueData)

    self:ClearDesk()

    self:LeagueDeskListS2C_Request(self.start)


    self:ShowCreateRoomNewer()
    ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)
    self:LeagueGetNotice()

    self.NoticeList = {}
    
    self.view:InitLeagueDropdownData(self.modelData.leagueManger.leagueList ,self.leagueData )
 
    self.view:on_show()
end

function LeagueMainModule:ApplyNoticeState(eventData)
    if tonumber(eventData.para) == tonumber(self.leagueData.leagueid) then
        if eventData.rednum == 0 then
            self.view:ApplyNoticeState(false)
        else
            self.view:ApplyNoticeState(true)
        end
    end
end

--请求数据
function LeagueMainModule:LeagueApplyRedC2S_Request()
    PB_Message_Manager.LeagueApplyRedC2S_Request(self.leagueData.leagueid)
end

function LeagueMainModule:GetDay(old_day,step) 
    local y,m,d
    if("0" ~= string.sub(old_day,6,6)) then
           m=string.sub(old_day,6,7)
    else
           m=string.sub(old_day,7,7)
    end
     
    if("0" ~= string.sub(old_day,9,9)) then
          d=string.sub(old_day,9,10)
    else
          d=string.sub(old_day,10,10)
    end
    
    y=string.sub(old_day,0,4)
       
    local old_time=os.time{year=y,month=m,day=d}
    local new_time=old_time+86400*step
    
    local new_day=os.date("*t",new_time)
    local res=""
    
    if(tonumber(new_day.day)<10 and tonumber(new_day.month)<10)then
        res=new_day.year.."-".."0"..new_day.month.."-".."0"..new_day.day
    elseif tonumber(new_day.month)<10 then
        res=new_day.year.."-".."0"..new_day.month.."-"..new_day.day
      
    elseif tonumber(new_day.day)<10 then
          res=new_day.year.."-"..new_day.month.."-".."0"..new_day.day
    else
        res=new_day.year.."-"..new_day.month.."-"..new_day.day
    end
    return res
end


return LeagueMainModule
