local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueMemberListModule = class("BullFight.LeagueMemberListModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")
local stringutil = require("util.string_util")


function LeagueMemberListModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguememberlist_view", "leaguememberlist_model", ...)
end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueMemberListModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueMemberListModule:on_module_event_bind()
    PB_Message_Manager.LeagueMemberListS2C = function( data )
        self:LeagueMemberListS2C_Response(data)
    end

    PB_Message_Manager.LeagueMemberS2C = function(data)
        self:LeagueMemberS2C_Response(data)
    end

    PB_Message_Manager.LeagueMemberRefresh = function(data )
        self:LeagueMemberRefresh_Response(data)
    end

    PB_Message_Manager.LeagueAddMember = function ( )
        self:LeagueAddMember_Response()
    end
    
    PB_Message_Manager.KickoutLeagueS2C = function ( data )
        self:KickoutLeagueS2C_Response(data)
    end
    
end

-- 绑定Model层事件，模块内交互
function LeagueMemberListModule:on_model_event_bind()
    
end


function LeagueMemberListModule:on_show(LeagueData)
    self.view:IconShowState(false)
    self.leagueData = LeagueData
    self.page = 0
    self.memberList = {}
    self.requestFlag = true
    self.view:ShowState(LeagueData)
    self.memberData = {}
    self.findData = {}

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj, index )
		return self:CreateMesageUI(obj, index)		
    end

    self.view.LoopVerticalScrollRect:SetDataCount(0)
    self:LeagueMemberListS2C_Request()
    
    -- print("self.leagueData.iaddmember="..self.leagueData.iaddmember)
    if self.leagueData.iaddmember == 1 then
        self.view.addBtn:SetActive(false)
    else
        self.view.addBtn:SetActive(true)
    end
end


function LeagueMemberListModule:on_click(obj, arg)
  
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguememberlist")
            self.view.LoopVerticalScrollRect:SetDataCount(0)
          end,self.view.bgobj)
    elseif obj.transform.parent.parent.parent.gameObject == self.view.LoopVerticalScrollRect.gameObject then
        local index = tonumber(obj.name)
        if index and self.leagueData.role == 1 or self.leagueData.role == 2 then
            self.memberData.leagueData = self.leagueData
            self.memberData.memberInfo = self.memberList[index]
            ModuleCache.ModuleManager.show_module("public", "leaguememberinfo", self.memberData)
        end
    elseif obj == self.view.lookAtBtn then
        self:LookAt_Event()
    elseif obj == self.view.addBtn then
        self.findData.leagueData = self.leagueData
        self.findData.memberInfo = nil
        ModuleCache.ModuleManager.show_module("public", "leaguefindplayer", self.findData)
    end
end


--查询盟内玩家返回
function LeagueMemberListModule:LeagueMemberS2C_Response(LeagueMemberS2C)
    self.memberData.leagueData = self.leagueData
    self.memberData.memberInfo = LeagueMemberS2C
    ModuleCache.ModuleManager.show_module("public", "leaguememberinfo", self.memberData)
end

--成员数据同步
function LeagueMemberListModule:LeagueMemberRefresh_Response(LeagueMemberS2C )
    local pos = 0
    for i = 1, #self.memberList do
        if self.memberList[i].uid == LeagueMemberS2C.uid then
            self.memberList[i] = LeagueMemberS2C
            pos = i
        end
    end

    if self.memberData.memberInfo and self.memberData.memberInfo.uid == LeagueMemberS2C.uid 
      and ModuleCache.ModuleManager.module_is_active("public", "leaguememberinfo") then
        self.memberData.memberInfo = LeagueMemberS2C
        ModuleCache.ModuleManager.show_module("public", "leaguememberinfo", self.memberData)
    end

    -- print("pos="..pos)
    --刷新成员列表
    if pos > 0 then
        self.memberList[pos] = LeagueMemberS2C
        local curindex = math.floor((pos - 1)/4 + 1)
        -- print("curindex="..curindex)
        self.view:UpdateMemeberInfo(self.memberList, curindex, self.modelData.userInfo.id)
    end

end

--添加成员成功返回
function LeagueMemberListModule:LeagueAddMember_Response()
    self.requestFlag = true
    self.memberList = {}
    self.page = 0
    self:LeagueMemberListS2C_Request()
    ModuleCache.ModuleManager.hide_module("public", "leaguefindplayer")
end

--成员列表返回
function LeagueMemberListModule:LeagueMemberListS2C_Response(LeagueMemberListS2C)
    self.view.root:SetActive(true)
    if #LeagueMemberListS2C.item > 0 then
        self.page =  LeagueMemberListS2C.page

        local count = #self.memberList
        for i = 1, #LeagueMemberListS2C.item do
            self.memberList[(self.page-1)*PB_Static_Data.LeagueMemberPageMaxCount + i] = LeagueMemberListS2C.item[i]
        end

        --到最后一面了
        if #LeagueMemberListS2C.item ~= PB_Static_Data.LeagueMemberPageMaxCount then
            self.requestFlag = false
        end

        local nCount = math.ceil(#self.memberList/4)
        self.view.LoopVerticalScrollRect:SetDataCount(nCount)

    else
        self.requestFlag = false
    end

    if #self.memberList > 0 then
        self.view:IconShowState(false)
    else
        self.view:IconShowState(true)
    end

    
end

--请求数据
function LeagueMemberListModule:LeagueMemberListS2C_Request()
    if self.requestFlag then
        PB_Message_Manager.LeagueMemberListS2C_Request(self.leagueData.leagueid, self.page + 1, PB_Static_Data.LeagueMemberPageMaxCount)
    end
end


--通知创建UI
function LeagueMemberListModule:CreateMesageUI(obj, index)
	if index + 1 == #self.memberList then --到最后了
        self:LeagueMemberListS2C_Request()
	end
	return self.view:ShowMemberInfo(obj, self.memberList, index + 1, self.modelData.userInfo.id)
end

--查询盟内玩家
function LeagueMemberListModule:LookAt_Event()
    if self.view.idInputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入6位数的玩家ID!")
        --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请输入6位数的玩家ID", nil, nil, nil, "确定")
        return
    end

    local id = tonumber(self.view.idInputField.text)
    if id and id > 0 and #self.view.idInputField.text == 6 then
        local memeber = self:FindMember(id)
        if memeber then
            self:LeagueMemberS2C_Response(memeber)
        else
            PB_Message_Manager.LookAtLeagueMember_Reuqest(self.leagueData.leagueid, self.modelData.userInfo.id, id)
        end
        
    else
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入6位数的玩家ID!")
        --ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button("请输入6位数的玩家ID", nil, nil, nil, "确定")
    end
end

--先在缓存内找玩家
function LeagueMemberListModule:FindMember(id)
    for i = 1, #self.memberList do
        if self.memberList[i].uid == id then
            return self.memberList[i]
        end
    end
    return nil
end

function LeagueMemberListModule:KickoutLeagueS2C_Response(KickoutLeagueS2C)
    ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("操作成功")
    for i = 1, #self.memberList do
        if self.memberList[i].uid == KickoutLeagueS2C.id2 then
            table.remove(self.memberList,i)
            local nCount = math.ceil(#self.memberList/4)
            self.view.LoopVerticalScrollRect:SetDataCount(nCount)
            return
        end
    end
end



return LeagueMemberListModule
