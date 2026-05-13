local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueMemberInfoModule = class("LeagueMemberInfoModule", ModuleBase)
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeagueMemberInfoModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguememberinfo_view", "leaguememberinfo_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueMemberInfoModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueMemberInfoModule:on_module_event_bind()
 
end

-- 绑定Model层事件，模块内交互
function LeagueMemberInfoModule:on_model_event_bind()

  
    
end


function LeagueMemberInfoModule:on_show(data)
    self.leagueData = data.leagueData
    self.memberInfo = data.memberInfo
    self.view:ShowMemberInfo(data, self.modelData.userInfo.id)
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end


function LeagueMemberInfoModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguememberinfo")
          end,self.view.bgobj)
    elseif obj == self.view.setParnterBtn then
        if self.memberInfo.role == 0 then
            self:SetPower(nil, 0)
            ModuleCache.ComponentManager.SafeSetActive(self.view.setParnterBtn, false)
            ModuleCache.ComponentManager.SafeSetActive(self.view.ShowepartnerInfo, true)
        elseif self.memberInfo.role == 1 then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~此选项不可更改~')
        end
    elseif obj == self.view.setManageBtn then
        self:SetPower(self.memberInfo.ismanage == 1 and 0 or 1, nil)
    elseif obj == self.view.lookAtBtn then
        local  dayList = {}
        for i = 1, 7 do
            dayList[i] = self:GetDay(os.date("%Y-%m-%d"),-(i-1))
        end
        local data = {}
        data.leagueData = self.leagueData
        data.dayList = dayList
        data.dayindex = 1
        data.uid = self.memberInfo.uid

        ModuleCache.ModuleManager.show_module("public","leagueplayerlog",data)

    elseif obj == self.view.deleteBtn then
        PB_Message_Manager.KickoutLeagueC2S_Request(self.leagueData.leagueid,self.memberInfo.uid )
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguememberinfo")
          end,self.view.bgobj)
    elseif obj == self.view.ShowepartnerInfo then
        local data = {}
        data.leagueData= self.leagueData
        local  dayList = {}
        for i = 1, 4 do
            dayList[i] = self:GetDay(os.date("%Y-%m-%d"),-(i-1))
        end
        data.dayList = dayList
        data.day_index = 1
        data.uid = self.memberInfo.uid
        ModuleCache.ModuleManager.show_module("public", "leaguepartnerinfo",data)
    end
end

function LeagueMemberInfoModule:SetPower(ismanager, role)
    local operation  = {}
    if ismanager then
        operation.ismanager = ismanager
    end
    
    if role then
        operation.role = role
    end
   
    PB_Message_Manager.SetLeagueMemberPower_Request(self.leagueData.leagueid, self.memberInfo.uid, json.encode(operation))
end

function LeagueMemberInfoModule:GetDay(old_day,step) 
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



return LeagueMemberInfoModule
