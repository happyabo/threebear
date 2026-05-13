local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeaguePlayerLogListModule = class("LeaguePlayerLogListModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")



function LeaguePlayerLogListModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leagueplayerloglist_view", "leagueplayerloglist_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeaguePlayerLogListModule:on_module_inited()
    self.view.PratnerdayDropdown.onValueChanged:AddListener(function(idx)
        if self.view.isCut then
            return
        end
        self.daylistindex = idx + 1
        self.page = 0
        self.playerlogList = {}
        self.requestFlag = true
        self.view:SetDay(idx)
        self:LeaguePartnerPuisneC2S_Request()
	end)

end

-- 绑定module层的交互事件
function LeaguePlayerLogListModule:on_module_event_bind()
    PB_Message_Manager.LeaguePartnerPuisneS2C = function( data )
        self:LeaguePartnerPuisneS2C_Response(data)
    end


    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj, index )
		return self:CreateMesageUI(obj, index)		
	end
end

-- 绑定Model层事件，模块内交互
function LeaguePlayerLogListModule:on_model_event_bind()
    
end

function LeaguePlayerLogListModule:on_show(data)
    self.view:IconShowState(false)
    self.dayList = data.daylist
    self.daylistindex = data.daylistindex
    self.leagueData = data.leagueData
    self.size = data.size
    self.sendId = data.sendId
    self.downuid = data.downuid


    self.page = 0
    self.playerlogList = {}
    self.requestFlag = true
    self.view.LoopVerticalScrollRect:SetDataCount(0)

    self.view:initDayDropdownData(self.dayList,self.daylistindex - 1)

    self:LeaguePartnerPuisneC2S_Request()

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
   
    
end



function LeaguePlayerLogListModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leagueplayerloglist")  
          end,self.view.bgobj)    
    elseif obj.transform.parent.parent.gameObject == self.view.LoopVerticalScrollRect.gameObject then
        local index = tonumber(obj.name)
        local data = {}
        data.leagueData = self.leagueData
        data.dayList = self.dayList
        data.dayindex = self.daylistindex
        data.uid = self.playerlogList[index].pid

        ModuleCache.ModuleManager.show_module("public","leagueplayerlog",data)
    end
end




function LeaguePlayerLogListModule:LeaguePartnerPuisneS2C_Response(LeaguePartnerPuisneS2C)

    if #LeaguePartnerPuisneS2C.item > 0 then
        self.page =  LeaguePartnerPuisneS2C.start
        local count = #self.playerlogList
        for i = 1, #LeaguePartnerPuisneS2C.item do
            self.playerlogList[(self.page-1)*self.size + i] = LeaguePartnerPuisneS2C.item[i]
        end

        --到最后一面了
        if #LeaguePartnerPuisneS2C.item ~= self.size then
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

    self.view:ShowInfo(LeaguePartnerPuisneS2C.t_bigwin,LeaguePartnerPuisneS2C.t_gamenum,LeaguePartnerPuisneS2C.t_consume,LeaguePartnerPuisneS2C.t_commission)
end

function LeaguePlayerLogListModule:LeaguePartnerPuisneC2S_Request()
    PB_Message_Manager.LeaguePartnerPuisneC2S_Request(self.leagueData.leagueid, self.page + 1, self.size, self.sendId,self.dayList[self.daylistindex],self.dayList[self.daylistindex],self.downuid)
end

--通知创建UI
function LeaguePlayerLogListModule:CreateMesageUI(obj, index)
	if index + 1 == #self.playerlogList then --到最后了
        self:LeaguePartnerPuisneC2S_Request()
	end
	return self.view:ShowPratnerRecordItemInfo(obj, self.playerlogList[index + 1 ], index + 1)
end


return LeaguePlayerLogListModule
