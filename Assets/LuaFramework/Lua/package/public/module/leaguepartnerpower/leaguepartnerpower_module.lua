local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeaguePartnerPowerModule = class("LeaguePartnerPowerModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")


function LeaguePartnerPowerModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguepartnerpower_view", "leaguepartnerpower_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeaguePartnerPowerModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeaguePartnerPowerModule:on_module_event_bind()
    PB_Message_Manager.LeaguePartberPriListS2C = function( data )
        self:LeaguePartnerPowerC2C_Request(data)
    end

    PB_Message_Manager.LeaguePartnerUpdateS2C = function( data )
        self:LeaguePartnerUpdateS2C_Response(data)
    end


    self.view.LoopVerticalScrollRect.onEventCreateFn = function( index )
		return self:CreateMesageUI(index)		
	end
end

-- 绑定Model层事件，模块内交互
function LeaguePartnerPowerModule:on_model_event_bind()
    
end


function LeaguePartnerPowerModule:on_show(data)
    self.view:IconShowState(false)
    self.data = data
    self.page = 0
    self.pratnerPowerList = {}
    self.requestFlag = true

    self:LeaguePartnerPowerC2S_Request()
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)

end


function LeaguePartnerPowerModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguepartnerpower")
          end,self.view.bgobj)
    elseif obj.transform.parent.parent.parent.gameObject == self.view.memberListParent then
        local index = tonumber(obj.transform.parent.parent.name)
        if index ~= nil then
            if obj.name  == "guanbi" then
                local operation = {}
                operation.iaddmember = 0
                PB_Message_Manager.SetLeaguePartnerUpdata_Request(self.data.leagueid,self.pratnerPowerList[index].uid,json.encode(operation))
            elseif obj.name == "kaiqi" then
                local operation = {}
                operation.iaddmember = 1
                PB_Message_Manager.SetLeaguePartnerUpdata_Request(self.data.leagueid,self.pratnerPowerList[index].uid,json.encode(operation))
            end
        end
    end
end

--请求数据
function LeaguePartnerPowerModule:LeaguePartnerPowerC2S_Request()
    if self.requestFlag then
        PB_Message_Manager.LeaguePartberPriListS2S_Request(self.data.leagueid, self.page + 1, PB_Static_Data.LeaguePartnerPowerPageMaxCount)
    end
        
end

--返回数据
function LeaguePartnerPowerModule:LeaguePartnerPowerC2C_Request(LeaguePartnerPowerC2C)
    --HelpFun.LogMain(tostring(LeaguePartnerPowerC2C))
    if #LeaguePartnerPowerC2C.item > 0 then
        self.page =  LeaguePartnerPowerC2C.page

        local count = #self.pratnerPowerList
        for i = 1, #LeaguePartnerPowerC2C.item do
            self.pratnerPowerList[count + i] = LeaguePartnerPowerC2C.item[i]
        end

        --到最后一面了
        if #LeaguePartnerPowerC2C.item ~= PB_Static_Data.LeaguePartnerPowerPageMaxCount then
            self.requestFlag = false
        end

        self.view.LoopVerticalScrollRect.totalCount = #self.pratnerPowerList
        if self.page == 1 then
            self.view.LoopVerticalScrollRect:RefillCells()
        end

    else
        self.requestFlag = false
    end

    if #self.pratnerPowerList > 0 then
        self.view:IconShowState(false)
    else
        self.view:IconShowState(true)
    end
        
end

--通知创建UI
function LeaguePartnerPowerModule:CreateMesageUI(index)
	if index + 1 == #self.pratnerPowerList then --到最后了
        self:LeaguePartnerPowerC2S_Request()
	end
	return self.view:ShowMemberInfo(self.pratnerPowerList[index + 1 ], index + 1)
end

function LeaguePartnerPowerModule:LeaguePartnerUpdateS2C_Response(LeaguePartnerUpdateS2C)
    --HelpFun.LogMain(tostring(LeaguePartnerUpdateS2C))
    local pos = 0
    for i = 1 , #self.pratnerPowerList do
        if self.pratnerPowerList[i].uid == LeaguePartnerUpdateS2C.userid then
            local operation = json.decode(LeaguePartnerUpdateS2C.operation)
            self.pratnerPowerList[i].iaddmember =  tonumber(operation.iaddmember)
            pos = i
        end

    end

    if pos > 0 then
        self.view:UpdatePratnerInfo(self.pratnerPowerList[pos].iaddmember, pos)
    end


end

return LeaguePartnerPowerModule
