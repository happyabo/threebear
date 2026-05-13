local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueApplyLogModule = class("BullFight.LeagueApplyLogModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeagueApplyLogModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leagueapplylog_view", "leagueapplylog_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueApplyLogModule:on_module_inited()
    self.view.LoopVerticalScrollRect:SetDataCount(0)

end

-- 绑定module层的交互事件
function LeagueApplyLogModule:on_module_event_bind()
    PB_Message_Manager.LeagueApplyListS2C = function( data )
        self:LeagueApplyLogListS2C_Response(data)
    end

    PB_Message_Manager.LeagueApplyHandleS2C = function ( data )
        self:LeagueApplyHandleS2C_Response(data)
    end

    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj,index )
		return self:CreateMesageUI(obj,index)		
	end
end

-- 绑定Model层事件，模块内交互
function LeagueApplyLogModule:on_model_event_bind()
    
end


function LeagueApplyLogModule:on_show(LeagueData)
    self.view.LoopVerticalScrollRect:SetDataCount(0)

    self.view:IconShowState(false)
    self.leagueData = LeagueData
    
    self:InitList()
    self:LeagueApplyLogListS2C_Request()
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end

function LeagueApplyLogModule:InitList( )
    self.page = 0
    self.applyLogList = {}
    self.requestFlag = true
end

function LeagueApplyLogModule:on_click(obj, arg)
  
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leagueapplylog")
          end,self.view.bgobj)
    elseif obj.transform.parent.parent.parent.gameObject == self.view.applyLogListParent then
        local number = tonumber(obj.transform.parent.name)
        if number ~= nil then
            local str = {}
            str.id = self.applyLogList[number].dataid
            str.optype = 0
            if obj.name == "shanchuBtn" then  --删除
                str.choose = 3
            elseif obj.name == "jujueBtn" then --拒绝
                str.choose = 2
            elseif obj.name == "tongyiBtn" then --同意
                str.choose = 1
            end
            local data = {}
            data.leagueid = self.leagueData.leagueid
            self:dispatch_package_event("Event_HideApplyNotice", data)
            PB_Message_Manager.LeagueApplyHandleS2C_Request(self.leagueData.leagueid, json.encode(str))
        end
    elseif obj == self.view.clearBtn then --清除
        local str = {}
        str.optype = 2
        PB_Message_Manager.LeagueApplyHandleS2C_Request(self.leagueData.leagueid, json.encode(str))
        local data = {}
        data.leagueid = self.leagueData.leagueid
        self:dispatch_package_event("Event_HideApplyNotice", data)
    elseif obj == self.view.allAgreenBtn then --全部同意
        local str = {}
        str.optype = 1
        str.choose = 1
        PB_Message_Manager.LeagueApplyHandleS2C_Request(self.leagueData.leagueid, json.encode(str))
        local data = {}
        data.leagueid = self.leagueData.leagueid
        self:dispatch_package_event("Event_HideApplyNotice", data)
    end
end


--操作返回
function LeagueApplyLogModule:LeagueApplyHandleS2C_Response( msg)
    local str = json.decode(msg)
    if str.optype == 1 or str.optype == 2 then --重刷
        self:InitList()
        self:LeagueApplyLogListS2C_Request()
    else
        if str.choose == 1 or str.choose == 2 then --同意或者拒绝
            self:ChangeList(str.id, str.choose)
        else  --删除单个
            local pos = self:GetTempIndex(str.id)
            if pos then
                self:DeleteList(pos)
               -- self:UpdateMemeberList()
            end
           
        end
    end
    if str.optype == 1 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~申请已全部同意")
    elseif str.optype == 2 then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~记录已清空")
    end
end


--申请列表返回
function LeagueApplyLogModule:LeagueApplyLogListS2C_Response(LeagueApplyLogListS2C)
    if #LeagueApplyLogListS2C.item > 0 then
        self.page =  LeagueApplyLogListS2C.page
        local isShow = #self.applyLogList == 0

        local start = (self.page - 1)*PB_Static_Data.LeagueApplyPageMaxCount
        for i = 1, #LeagueApplyLogListS2C.item do
            self.applyLogList[start + i] = LeagueApplyLogListS2C.item[i]
        end

        --到最后一面了
        if #LeagueApplyLogListS2C.item ~= PB_Static_Data.LeagueApplyPageMaxCount then
            for i = start + #LeagueApplyLogListS2C.item + 1, #self.applyLogList do
                self.applyLogList[i] = nil
            end
            self.requestFlag = false
        end

        --self.view.LoopVerticalScrollRect.totalCount = #self.applyLogList

        --local count = self.view.applyLogListParent.transform.childCount
        --第一次或者不够一页时
        --if isShow or (count < PB_Static_Data.LeagueApplyPageMaxCount and count ~= #self.applyLogList) then
        --    self.view.LoopVerticalScrollRect:RefillCells()
        --else
        --    self:UpdateMemeberList()
        --end

        --self:UpdateMemeberList()
        self.view.LoopVerticalScrollRect:SetDataCount(#self.applyLogList)

    else
        self.requestFlag = false
        if LeagueApplyLogListS2C.page == 1 then
            --self.view.LoopVerticalScrollRect:ClearCells()
            self.view.LoopVerticalScrollRect:SetDataCount(0)

        end
    end

    if #self.applyLogList > 0 then
        self.view:IconShowState(false)
    else
        self.view:IconShowState(true)
    end


end


--修改列表
function LeagueApplyLogModule:ChangeList(id, choose)
    for i = 1, #self.applyLogList do
        if self.applyLogList[i].dataid == id then
            self.applyLogList[i].status = choose
            self.view:UpdateMemeberInfo(self.applyLogList[i], i)
        end
    end
end

--找到当前位置
function LeagueApplyLogModule:GetTempIndex(id )
    for i = 1, #self.applyLogList do
        if self.applyLogList[i].dataid == id then
            return i
        end
    end
    return nil
end

--删除例表
function LeagueApplyLogModule:DeleteList(pos)
    for i = pos, #self.applyLogList - 1 do
        self.applyLogList[i] = self.applyLogList[i + 1]
    end
    self.applyLogList[#self.applyLogList] = nil
    self.view.LoopVerticalScrollRect:SetDataCount (#self.applyLogList)

end

--请求数据
function LeagueApplyLogModule:LeagueApplyLogListS2C_Request()
    if self.requestFlag then
        PB_Message_Manager.LeagueApplyListS2C_Request(self.leagueData.leagueid, self.page + 1, PB_Static_Data.LeagueApplyPageMaxCount)
    end
end


--通知创建UI
function LeagueApplyLogModule:CreateMesageUI(obj,index)
	if index + 1 == #self.applyLogList then --到最后了
        self:LeagueApplyLogListS2C_Request()
	end
    if #self.applyLogList == 0 then
        return nil
    end
	return self.view:ShowMemberInfo(obj, self.applyLogList[index + 1 ], index + 1, self.modelData.userInfo.id)
end

--刷新当前显示的数据
function LeagueApplyLogModule:UpdateMemeberList()
    for i = 0, self.view.applyLogListParent.transform.childCount - 1 do
         local item = self.view.applyLogListParent.transform:GetChild(i)
         local number = tonumber(item.name)
         if number then
             self.view:UpdateMemeberInfo(self.applyLogList[number], number)
         end
         
    end
 end

return LeagueApplyLogModule
