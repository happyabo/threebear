local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeaguePartnerInfoModule = class("LeaguePartnerInfoModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeaguePartnerInfoModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguepartnerinfo_view", "leaguepartnerinfo_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeaguePartnerInfoModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeaguePartnerInfoModule:on_module_event_bind()

    PB_Message_Manager.LeaguePartnerDetailS2C = function( data )
        self:LeaguePartnerDetailS2C_Response(data)
    end

    PB_Message_Manager.LeaguePartnerUpdateS2C = function( data )
        self:LeaguePartnerUpdateS2C_Response(data)
    end

end

-- 绑定Model层事件，模块内交互
function LeaguePartnerInfoModule:on_model_event_bind()
    
end


function LeaguePartnerInfoModule:on_show(data)
    self.leagueData = data.leagueData
    self.dayList = data.dayList
    self.dayindex = data.day_index
    self.uid = data.uid
    self.point = 0
    if self.dayList == nil then
        self.dayindex  = 1
        for i = 1, 7 do
            self.dayList[i] = self:GetDay(os.date("%Y-%m-%d"),-(i-1))
        end
    end


    self:LeaguePartnerDetailC2S_Request(self.uid)
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end


function LeaguePartnerInfoModule:GetDay(old_day,step) 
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


function LeaguePartnerInfoModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguepartnerinfo")
          end,self.view.bgobj)
    elseif obj == self.view.dianweiButton then
        local data ={}
        data.leagueData = self.leagueData
        data.uid = self.uid
        data.point = self.point
        ModuleCache.ModuleManager.show_module("public","leaguepartneradjust",data)
    elseif obj == self.view.jiluButton then
        local data = {}
        data.leagueData = self.leagueData
        data.dayList = self.dayList
        data.dayindex = self.dayindex
        data.uid = self.uid
        ModuleCache.ModuleManager.show_module("public","leagueplayerlog",data)
    end
end

function LeaguePartnerInfoModule:LeaguePartnerUpdateS2C_Response(LeaguePartnerUpdateS2C)
    --HelpFun.LogMain(tostring(LeaguePartnerUpdateS2C))
    ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("修改成功!")
    ModuleCache.ModuleManager.hide_module("public", "leaguepartneradjust")
    local operation = json.decode(LeaguePartnerUpdateS2C.operation)
    self.point = tonumber(operation.point) 
    self.view:UpdataPratnerInfo(operation.point)
end

--请求数据
function LeaguePartnerInfoModule:LeaguePartnerDetailC2S_Request(id)

    PB_Message_Manager.LeaguePartnerDetailC2S_Request(self.leagueData.leagueid, id)

    
end

--合伙人详细信息返回
function LeaguePartnerInfoModule:LeaguePartnerDetailS2C_Response(LeaguePartnerDetailS2C)
    --HelpFun.LogMain(  "   合伙人详细信息".. tostring(LeaguePartnerDetailS2C))
    self.point = LeaguePartnerDetailS2C.point
    self.view:ShowPratnerInfo(LeaguePartnerDetailS2C)
    
    
end





return LeaguePartnerInfoModule
