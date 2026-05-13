local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")

--- @class MailModule : Module
--- @field view HallView
--- @field hallView HallView
--- @field hallModel HallModel
--- @field model HallModel
local MailModule = class("mailModule", Module)

---@type JumpManager
local ModuleCache = ModuleCache
local CSmartTimer = ModuleCache.SmartTimer.instance
local onAppFocusCallback
local PlayerPrefs = UnityEngine.PlayerPrefs
local audioMusic = ModuleCache.SoundManager.audioMusic
local bgMusic1 = "bgmhall"
local PlayModeUtil = ModuleCache.PlayModeUtil
local CardMessageManager = require("manager.cardmessage_manager")
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local stringutil = require('util.string_util')
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")
local DOTweenTool = require("package.public.model.DOTweenTool")

function MailModule:initialize(...)
    -- 开始初始化
    Module.initialize(self, "mail_view", "mail_model", ...)
end

--[[
    绑定模块间的消息传递(个人推送)
]]
function MailModule:on_model_event_bind()
end

function MailModule:on_module_event_bind()

    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj, index )
		return self:CreateMesageUI(obj, index)		
	end


end

--显示
function MailModule:on_show()
    self.view.LoopVerticalScrollRect:SetDataCount(0)
    self.page = 0
    self.mailList = {}
    self.requestFlag = true
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
    self:GetMailREST()
end

-- 点击事件 因为效率的问题不能用C#中绑定Button的方式，
function MailModule:on_click(obj, arg)
    local _cmd = obj.name
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")

    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "mail")
        end,self.view.bgobj)
    elseif obj.transform.parent.parent.parent.gameObject == self.view.mailListParent then 
        local index = tonumber(obj.transform.parent.name)
        if index ~=nil then
            if obj.name  == "shanchuBtn" then
                self:DelMailREST(index)
            elseif obj.name == "tongyiBtn" then 
                self:GetMailAwardREST(index)
            end
        end
    elseif obj == self.view.goleagueButton then
        --没有联盟
        if self.modelData.leagueManger == nil or #self.modelData.leagueManger.leagueList == 0 then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips( "您还没有联盟,请先加入联盟!")
            return
        else
            local data = {}
            data.leagueData = self.modelData.leagueManger:GetDefaultLeague()
            data.gameType = 0 
            if data.leagueData ~= nil then
                ModuleCache.ModuleManager.hide_module("public", "mail")
                ModuleCache.ModuleManager.show_module('public', 'leaguemain', data)
            end
        end

    end
end

--请求玩家信息
function MailModule:GetMailREST()
    if self.requestFlag then
        local urlParams = string.format("pageindex=%s&pagesize=%s", self.page + 1, PB_Static_Data.MailMaxCount)
        Util.GetRestResult("mail",nil,urlParams,"",function(ret)
                local mail = ModuleCache.Json.decode(ret)
                if mail.error_info == nil then
                    -- --HelpFun.LogMain(" 邮件返回啊 :   " .. stringutil.table2string(mail))
                    -- msgId 领取发送的ID   addTime 显示时间   content 文本内容 title标题 
                    --value奖励金币的数值 received 0=未领取 1=已领取 msgType 0文本邮件 1奖励邮件
                    if #mail.items > 0 then
                        
                        self.page = self.page + 1
                        local count = #self.mailList
                        for i = 1, #mail.items do
                            self.mailList[count + i] = mail.items[i]
                        end
                
                        --到最后一面了
                        if #mail.items ~= PB_Static_Data.MailMaxCount then
                            self.requestFlag = false
                        end
                        self.view.LoopVerticalScrollRect:SetDataCount(#self.mailList)
                    else
                        self.requestFlag = false
                    end
                    if #self.mailList > 0 then
                        self.view:NoneImageState(false)
                    else
                        self.view:NoneImageState(true)
                    end
                else
                    ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(mail.error_info.message, nil, nil, nil, "确 定")
                end
            end
        )
    end
end

--通知创建UI
function MailModule:CreateMesageUI(obj,index)
    if index + 1 == #self.mailList then --到最后了
        self.requestFlag = true
        self:GetMailREST()
    end
    
	return self.view:ShowMailItemInfo(obj,self.mailList[index + 1 ], index + 1)
end

--删除邮件
function MailModule:DelMailREST(idnex)
    local urlParams = string.format("msgid=%s", self.mailList[idnex].msgId)
    Util.GetRestResult("mail/delmsg",nil,urlParams,"",function(ret)
        local mail = ModuleCache.Json.decode(ret)
        if mail.error_info == nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(mail.message)
            table.remove(self.mailList,idnex)
            self.view.LoopVerticalScrollRect:SetDataCount(#self.mailList)
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(mail.error_info.message, nil, nil, nil, "确 定")
        end
     end)
end

-- 领取邮件奖励
function MailModule:GetMailAwardREST(idnex)
    local urlParams = string.format("msgid=%s", self.mailList[idnex].msgId)
    Util.GetRestResult("mail/fetch",nil,urlParams,"",function(ret)
        local mail = ModuleCache.Json.decode(ret)
        if mail.error_info == nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(mail.message)
            self.mailList[idnex].received = 1
            self.view.LoopVerticalScrollRect:SetDataCount(#self.mailList)
            self:dispatch_package_event("Event_UpdatePlayer", "")
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(mail.error_info.message, nil, nil, nil, "确 定")
        end
    end)
end






return MailModule
