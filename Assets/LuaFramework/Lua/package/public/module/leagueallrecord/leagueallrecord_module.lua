local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueAllRecordModule = class("LeagueAllRecordModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeagueAllRecordModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leagueallrecord_view", "leagueallrecord_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueAllRecordModule:on_module_inited()
    self.view.AllRcordDayDropdown.onValueChanged:AddListener(function(idx)
        self.day_index = idx + 1
        self:CleanPageData()
        self.view:SetDay(idx)
        local str = self.view.findInput.text
        if str ~= "" then
            str = tonumber(str)
        else
            str = 0
        end
        self.input = str
        self:LeagueAllRecordListC2S_Request()
	end)
    
end

-- 绑定module层的交互事件
function LeagueAllRecordModule:on_module_event_bind()
    PB_Message_Manager.LeagueAllRecordListS2C = function( data )
        self:LeagueAllRecordListS2C_Response(data)
    end

    -- PB_Message_Manager.LeaguePartnerDetailS2C = function( data )
    --     self:LeaguePartnerDetailS2C_Response(data)
    -- end


    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj, index )
		return self:CreateMesageUI(obj, index)		
	end
end

-- 绑定Model层事件，模块内交互
function LeagueAllRecordModule:on_model_event_bind()
    
end

function LeagueAllRecordModule:on_show(leagueData)
    self.view:IconShowState(false)
    self.leagueData = leagueData
    self.page = 0
    self.allrecordList = {}
    self.requestFlag = true
    self.view.LoopVerticalScrollRect:SetDataCount(0)
    
    self.day_index = 1
    self.dayList = {}
    for i = 1, 7 do
        self.dayList[i] = self:GetDay(os.date("%Y-%m-%d"),-(i-1))
    end

    local str = self.view.findInput.text
    if str ~= "" then
        str = tonumber(str)
    else
        str = 0
    end
    self.input = str



    self:LeagueAllRecordListC2S_Request()

    self.pratnerData = {}

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)

   
    
end

function LeagueAllRecordModule:CleanPageData()
    self.page = 0
    self.allrecordList = {}
    self.requestFlag = true
    self.view.LoopVerticalScrollRect:SetDataCount(0)
end



function LeagueAllRecordModule:GetDay(old_day,step) 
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



function LeagueAllRecordModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
            
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leagueallrecord")
          end,self.view.bgobj)
    elseif obj == self.view.findButton then
        self.page = 0
        self.allrecordList = {}
        self.requestFlag = true
        local str = self.view.findInput.text
        if str ~= "" then
            str = tonumber(str)
        else
            str = 0
        end
        self.input = str
        self:LeagueAllRecordListC2S_Request()   
        self.view.findInput.text = ""   
    end
    
end


--合伙人列表返回
function LeagueAllRecordModule:LeagueAllRecordListS2C_Response(LeagueAllRecordListS2C)
    --UnityLogError(tostring(LeagueAllRecordListS2C))

    if #LeagueAllRecordListS2C.item > 0 then
        self.page =  LeagueAllRecordListS2C.start
        local count = #self.allrecordList
        for i = 1, #LeagueAllRecordListS2C.item do
            self.allrecordList[(self.page-1)*PB_Static_Data.LeagueAllRecordMaxCount + i] = LeagueAllRecordListS2C.item[i]
        end

        --到最后一面了
        if #LeagueAllRecordListS2C.item ~= PB_Static_Data.LeagueAllRecordMaxCount then
            self.requestFlag = false
        end

        self.view.LoopVerticalScrollRect:SetDataCount(#self.allrecordList)
        --HelpFun.LogMain(stringutil.vardump(self.allrecordList))
    else
        self.requestFlag = false
    end

    if #self.allrecordList > 0 then
        self.view:IconShowState(false)
    else
        self.view:IconShowState(true)
    end


    local leaguedata = self.modelData.leagueManger:GetLeagueNode(tonumber(self.leagueData.leagueid))


    self.view:ShowInfo(LeagueAllRecordListS2C.t_gamenum,LeagueAllRecordListS2C.t_consume,LeagueAllRecordListS2C.t_commission,leaguedata.point)
end


--请求数据
function LeagueAllRecordModule:LeagueAllRecordListC2S_Request()
    if self.requestFlag then
        PB_Message_Manager.LeagueAllRecordListC2S_Request(self.leagueData.leagueid, self.page + 1, PB_Static_Data.LeagueAllRecordMaxCount,  self.modelData.userInfo.id,self.dayList[self.day_index],self.dayList[self.day_index] ,self.input)
    end
        
end

--通知创建UI
function LeagueAllRecordModule:CreateMesageUI(obj, index)
	if index + 1 == #self.allrecordList then --到最后了
        self:LeagueAllRecordListC2S_Request()
    end
    
	return self.view:ShowAllRecordItemInfo(obj, self.allrecordList[index + 1 ], index + 1)
end

--请求数据
function LeagueAllRecordModule:LeaguePartnerDetailC2S_Request(id)

    PB_Message_Manager.LeaguePartnerDetailC2S_Request(self.leagueData.leagueid, id)

    
end

--合伙人详细信息返回
function LeagueAllRecordModule:LeaguePartnerDetailS2C_Response(LeaguePartnerDetailS2C)
    --HelpFun.LogMain(tostring(LeaguePartnerDetailS2C))
    
    self.pratnerData.leagueData= self.leagueData
    self.pratnerData.pratnerInfo = LeaguePartnerDetailS2C

    ModuleCache.ModuleManager.show_module("public", "leaguepartnerinfo",self.pratnerData)
    
    
end


return LeagueAllRecordModule
