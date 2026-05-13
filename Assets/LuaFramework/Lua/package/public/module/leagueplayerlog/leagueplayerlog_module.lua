local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeaguePlayerLogModule = class("LeaguePlayerLogModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeaguePlayerLogModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leagueplayerlog_view", "leagueplayerlog_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeaguePlayerLogModule:on_module_inited()
    self.view.PratnerdayDropdown.onValueChanged:AddListener(function(idx)
        if self.view.isCut then
            return
        end
        self.dayindex = idx + 1
        self.page = 1
        self.playerlogList = {}
        self.requestFlag = true
        self.view:SetDay(idx)

        local str = self.view.findInput.text
        if str ~= "" then
            str = tonumber(str)
        else
            str = self.uid
        end
        self.sendID = str

        self:LeaguePartnerRecordListC2S_Request(self.page)
    end)
    
    self.view.PratnerGameDropdown.onValueChanged:AddListener(function(idx)
        if self.view.isgameCut then
            return
        end
        self.page = 1
        self.playerlogList = {}
        self.requestFlag = true
        if idx == 0  then
            self.gametype = -1
        else
            self.gametype = tonumber(self.modelData.GetGameId(self.gameList[idx + 1])) 
        end
        --HelpFun.LogMain(" gametype  "  .. self.gametype)

        local str = self.view.findInput.text
        if str ~= "" then
            str = tonumber(str)
        else
            str = self.uid
        end
        self.sendID = str

        self:LeaguePartnerRecordListC2S_Request(self.page)
	end)




end

-- 绑定module层的交互事件
function LeaguePlayerLogModule:on_module_event_bind()
    PB_Message_Manager.LeaguePartnerRecordListS2C = function( data )
        self:LeaguePartnerRecordListS2C_Response(data)
    end


    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj, index )
		return self:CreateMesageUI(obj, index)		
	end
end

-- 绑定Model层事件，模块内交互
function LeaguePlayerLogModule:on_model_event_bind()
    
end

function LeaguePlayerLogModule:on_show(data)
    self.view:IconShowState(false)
    self.leagueData = data.leagueData
    self.dayList = data.dayList
    self.dayindex = data.dayindex
    self.uid = data.uid

    self.gametype = -1

    self.page = 1
    self.playerlogList = {}
    self.requestFlag = true
    self.view.LoopVerticalScrollRect:SetDataCount(0)

    local str = self.view.findInput.text
    if str ~= "" then
        str = tonumber(str)
    else
        str = self.uid
    end
    self.sendID = str
    -- --HelpFun.LogMain(" 游戏列表 :  " .. stringutil.vardump(self.modelData.gameList.game) )
    self.gameList = {}
    self.gameList[1] = "游戏类型"
    local count = #self.gameList
    for i=1,#self.modelData.gameList.game do
        if self.modelData.gameList.game[i].status  == 0 then
            self.gameList[#self.gameList + 1] = self.modelData.gameList.game[i].name
        end
    end
    self.view:initDayDropdownData(self.dayList,self.dayindex - 1)
    self.view:initGameDropdownData(self.gameList , self.gametype , self.modelData.gameList.game)

    self:LeaguePartnerRecordListC2S_Request(self.page)

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
   
    
end



function LeaguePlayerLogModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        self.view.findInput.text = ""
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leagueplayerlog")
          end,self.view.bgobj)  
    elseif obj == self.view.findButton then
        self.page = 1
        self.playerlogList = {}
        self.requestFlag = true
        self.gametype = -1 
        local str = self.view.findInput.text
        if str ~= "" then
            str = tonumber(str)
        else
            str = self.uid
        end
        self.sendID = str
        self:LeaguePartnerRecordListC2S_Request(self.page)
    end
end


--合伙人列表返回
function LeaguePlayerLogModule:LeaguePartnerRecordListS2C_Response(LeaguePartnerRecordListS2C)
    -- --HelpFun.LogMain(tostring(LeaguePartnerRecordListS2C))
    if #LeaguePartnerRecordListS2C.item > 0 then
        self.page =  LeaguePartnerRecordListS2C.start
        local count = #self.playerlogList
        for i = 1, #LeaguePartnerRecordListS2C.item do
            self.playerlogList[(self.page-1)*PB_Static_Data.LeagueplayerlogMaxCount + i] = LeaguePartnerRecordListS2C.item[i]
        end

        --到最后一面了
        if #LeaguePartnerRecordListS2C.item ~= PB_Static_Data.LeagueplayerlogMaxCount then
            self.requestFlag = false
        end

        self.view.LoopVerticalScrollRect:SetDataCount(#self.playerlogList)
    else
        self.requestFlag = false
    end

    if #self.playerlogList > 0 then
        self.view:IconShowState(false)
    else
        self.view:IconShowState(true)
    end
    local playerInfo = {}
    playerInfo.playerimg = LeaguePartnerRecordListS2C.headurl
    playerInfo.name = LeaguePartnerRecordListS2C.nickname
    playerInfo.uid = LeaguePartnerRecordListS2C.puid

    self.view:ShowInfo(playerInfo,LeaguePartnerRecordListS2C.t_bigwin,LeaguePartnerRecordListS2C.t_gamenum,LeaguePartnerRecordListS2C.t_consume,LeaguePartnerRecordListS2C.t_commission)
end


--请求数据
function LeaguePlayerLogModule:LeaguePartnerRecordListC2S_Request(page)
    if self.requestFlag then
        PB_Message_Manager.LeaguePartnerRecordListC2S_Request(self.leagueData.leagueid, page,PB_Static_Data.LeagueplayerlogMaxCount, self.sendID ,self.dayList[self.dayindex],self.gametype)
    end
        
end

--通知创建UI
function LeaguePlayerLogModule:CreateMesageUI(obj, index)
	if index + 1 == self.page*PB_Static_Data.LeagueplayerlogMaxCount then --到最后了
        self:LeaguePartnerRecordListC2S_Request(self.page+1)
	end
	return self.view:ShowPratnerRecordItemInfo(obj, self.playerlogList[index + 1 ], index + 1)
end

--请求数据
function LeaguePlayerLogModule:LeaguePartnerDetailC2S_Request(id)

    PB_Message_Manager.LeaguePartnerDetailC2S_Request(self.leagueData.leagueid, id)

    
end


return LeaguePlayerLogModule
