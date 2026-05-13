local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeaguePartnerModule = class("LeaguePartnerModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")
local stringutil = require('util.string_util')

function LeaguePartnerModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguepartner_view", "leaguepartner_model", ...)
    self.view.module = self

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeaguePartnerModule:on_module_inited()
    self.view.PratnerdayDropdown.onValueChanged:AddListener(function(idx)
        if self.view.isCut then
            return
        end
        self.day_index = idx + 1
        self.page = 0
        self.requestFlag = true
        self.view:SetDay(idx)
        local str = self.view.findInput.text
        if str ~= "" then
            str = str
        else
            str = 0
        end
        self.input = tonumber(str) 

        self:LeaguePartnerListC2S_Request()
	end)

end

-- 绑定module层的交互事件
function LeaguePartnerModule:on_module_event_bind()
    PB_Message_Manager.LeaguePartnerListS2C = function( data )
        self:LeaguePartnerListS2C_Response(data)
    end

   

    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj, index )
		return self:CreateMesageUI(obj, index)		
	end
end

-- 绑定Model层事件，模块内交互
function LeaguePartnerModule:on_model_event_bind()
    
end

function LeaguePartnerModule:on_show(leagueData)
    self.view:IconShowState(false)
    self.leagueData = leagueData
    self.page = 0
    self.findFlag = 0
    self.requestFlag = true
    self.lastSendID = {}
    self.sendID = self.modelData.userInfo.id

    self.pratnerList = {}
    self.view.LoopVerticalScrollRect:SetDataCount(0)
    --返回按钮是否显示
    self.view:ChangeBackStatus()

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
    self.input = tonumber(str) 
    self.level = 0
    self.leveldata = {}
    self.leveldata_summary = {}
    self.view:initDayDropdownData(self.dayList)

    self:LeaguePartnerListC2S_Request()


    
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
    
end

function LeaguePartnerModule:GetDay(old_day,step) 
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



function LeaguePartnerModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        self.view.findInput.text = ""
            DOTweenTool.UICloseShake(self.view.root.transform,function()
                ModuleCache.ModuleManager.hide_module("public", "leaguepartner")
              end,self.view.bgobj)
        -- end     
    elseif obj == self.view.btnBack then
        self:BackUp()
    elseif obj.transform.parent.parent.gameObject == self.view.LoopVerticalScrollRect.gameObject then
        local index = tonumber(obj.name)
        local data = {}
        data.leagueData= self.leagueData
        data.dayList = self.dayList
        data.day_index = self.day_index
        data.uid = self.pratnerList[index].pid
        ModuleCache.ModuleManager.show_module("public", "leaguepartnerinfo",data)
    elseif obj.transform.parent.parent.parent.gameObject == self.view.LoopVerticalScrollRect.gameObject then
        local index = tonumber(obj.transform.parent.name)
        if index ~=nil then
            if obj.name  == "partnerBtn" then
                self.level = self.level + 1
                self.leveldata[self.level] = self.pratnerList[index]
                self.leveldata_summary[self.level] = self.summarydata
                self.lastSendID[#self.lastSendID + 1] = self.sendID
                self.sendID = self.pratnerList[index].pid
                self.findFlag = 0
                self.page = 0
                self.requestFlag = true
                local str = self.view.findInput.text
                if str ~= "" then
                    str = tonumber(str)
                else
                    str = 0
                end
                self.input = tonumber(str)
                self:LeaguePartnerListC2S_Request()
            elseif obj.name == "playerBtn" then 
                local data = {}
                data.daylist = self.dayList
                data.daylistindex = self.day_index
                data.leagueData = self.leagueData
                data.size = PB_Static_Data.LeaguePartnerPageMaxCount
                -- data.sendId = self.sendID
                data.sendId = self.pratnerList[index].pid
                data.downuid = 0
                ModuleCache.ModuleManager.show_module("public", "leagueplayerloglist",data)
            end
            
        end
    elseif obj == self.view.findButton then
        --self.sendID = self.modelData.userInfo.id
        self.page = 0
        self.requestFlag = true
        self.findFlag = self.findFlag + 1
        local str = self.view.findInput.text
        if str ~= "" then
            str = tonumber(str)
        else
            str = 0
        end
        self.input = tonumber(str) 
        self:LeaguePartnerListC2S_Request() 
        self.view.findInput.text=""
    elseif obj == self.view.myplayerButton then
        local data = {}
        data.daylist = self.dayList
        data.daylistindex = self.day_index
        data.leagueData = self.leagueData
        data.size = PB_Static_Data.LeaguePartnerPageMaxCount
        data.sendId = self.sendID
        data.downuid = 0
        ModuleCache.ModuleManager.show_module("public", "leagueplayerloglist",data)    
    elseif obj == self.view.addpartnerButton then
        ModuleCache.ModuleManager.show_module("public", "leaguepartneradd",self.leagueData)  
    end
end



--合伙人列表返回
function LeaguePartnerModule:LeaguePartnerListS2C_Response(LeagueMPartnerListS2C)

    -- --HelpFun.LogMain(tostring(LeagueMPartnerListS2C))
    self.pratnerList = {}
    self.requestFlag = true
    if self.level > 0 then
        ModuleCache.ComponentManager.SafeSetActive(self.view.topFlagObj,false)
        self.view.playerText.text =  self.leveldata[self.level].name
        self.view.playerlevelText.text = string.format( "x(%sj)",self.level+1 )

        ModuleCache.ComponentManager.SafeSetActive(self.view.topFlag_moreObj,true)
    else
        ModuleCache.ComponentManager.SafeSetActive(self.view.topFlagObj,true)
        ModuleCache.ComponentManager.SafeSetActive(self.view.topFlag_moreObj,false)
    end
    if #LeagueMPartnerListS2C.item > 0 then
        self.page =  LeagueMPartnerListS2C.start
        local count = #self.pratnerList
        for i = 1, #LeagueMPartnerListS2C.item do
            self.pratnerList[(self.page-1)*PB_Static_Data.LeaguePartnerPageMaxCount + i] = LeagueMPartnerListS2C.item[i]
        end

        --到最后一面了
        if #LeagueMPartnerListS2C.item ~= PB_Static_Data.LeaguePartnerPageMaxCount then
            self.requestFlag = false
        end

        local nCount = 0
        if self.pratnerList then
            nCount =  #self.pratnerList
        end
        self.view:IconShowState(nCount == 0)
        self.view.LoopVerticalScrollRect:SetDataCount(nCount)
        
    else
        self.requestFlag = false
        local nCount = 0
        if self.pratnerList then
            nCount =  #self.pratnerList
        end
        self.view:IconShowState(nCount == 0)
        self.view.LoopVerticalScrollRect:SetDataCount(nCount)
    end

    -- print("set level self.level="..self.level)
    self.leveldata_summary[self.level] = {}
    self.summarydata = self.leveldata_summary[self.level]  
    self.leveldata_summary[self.level].gamenum = LeagueMPartnerListS2C.t_gamenum
    self.leveldata_summary[self.level].consume = LeagueMPartnerListS2C.t_consume
    self.leveldata_summary[self.level].commission = LeagueMPartnerListS2C.t_commission
    self.leveldata_summary[self.level].ponit = self.leagueData.point
    
    self.view:ShowInfo(LeagueMPartnerListS2C.t_gamenum,LeagueMPartnerListS2C.t_consume,LeagueMPartnerListS2C.t_commission,self.leagueData.point)

    --返回按钮是否显示
    self.view:ChangeBackStatus()
end


--请求数据
function LeaguePartnerModule:LeaguePartnerListC2S_Request()
    if self.requestFlag then
        PB_Message_Manager.LeaguePartnerListC2S_Request(self.leagueData.leagueid, self.page + 1, PB_Static_Data.LeaguePartnerPageMaxCount, self.sendID,self.dayList[self.day_index],self.dayList[self.day_index],self.input)
    end
        
end

--通知创建UI
function LeaguePartnerModule:CreateMesageUI(obj, index)
	if index + 1 == #self.pratnerList then --到最后了
        self:LeaguePartnerListC2S_Request()
	end
	return self.view:ShowPratnerItemInfo(obj, self.pratnerList[index + 1], index + 1, self.sendID)
end

function LeaguePartnerModule:BackUp()
    --返回sendID
    if #self.lastSendID > 0 then
        self.sendID = self.lastSendID[#self.lastSendID]
        self.lastSendID[#self.lastSendID] = nil
    else
        self.sendID = self.modelData.userInfo.id
    end

    if true  then
        if self.findFlag > 0 then
            self.findFlag = self.findFlag - 1
        else
            self.level = self.level - 1
        end
        
        if self.level > 0 then
            ModuleCache.ComponentManager.SafeSetActive(self.view.topFlagObj,false)
            self.view.playerText.text =  self.leveldata[self.level].name
            self.view.playerlevelText.text = string.format( "x(%sj)",self.level + 1 )

            ModuleCache.ComponentManager.SafeSetActive(self.view.topFlag_moreObj,true)
        else
            ModuleCache.ComponentManager.SafeSetActive(self.view.topFlagObj,true)
            ModuleCache.ComponentManager.SafeSetActive(self.view.topFlag_moreObj,false)
        end

        -- print("get level self.level="..self.level)
        self.summarydata = self.leveldata_summary[self.level]
        if self.summarydata then
            self.view:ShowInfo(
                self.leveldata_summary[self.level].gamenum,
                self.leveldata_summary[self.level].consume,
                self.leveldata_summary[self.level].commission,
                self.leveldata_summary[self.level].ponit
            )
        end
        

        local nCount = 0
        if self.pratnerList then
           nCount =  #self.pratnerList
        end
        self.view.LoopVerticalScrollRect:SetDataCount(nCount)
        if #self.pratnerList > 0 then
            self.view:IconShowState(false)
        else
            self.view:IconShowState(true)
        end
    end     
    self.requestFlag = true
    self.page = 0
    self.input = 0
    self:LeaguePartnerListC2S_Request()
    --返回按钮是否显示
    self.view:ChangeBackStatus()
end





return LeaguePartnerModule
