local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueNoticeModule = class("LeagueNoticeModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")


function LeagueNoticeModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguenotice_view", "leaguenotice_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueNoticeModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueNoticeModule:on_module_event_bind()
    
end

-- 绑定Model层事件，模块内交互
function LeagueNoticeModule:on_model_event_bind()
    
end


function LeagueNoticeModule:on_show(leagueData)
    self.leagueData = leagueData
    PB_Message_Manager.LeagueGetMyAdS2C = function(data)
        self:LeagueGetMyAdC2S_Response(data)
    end

    -- print("LeagueNoticeModule on_show="..tostring(self.leagueData.leagueid).."|"..self.modelData.userInfo.id)
    local str  = UnityEngine.PlayerPrefs.GetString(tostring(self.leagueData.leagueid).."|"..self.modelData.userInfo.id)
    if str ~= nil  and str ~= "" then
        self.view.noticeInputField.text = str
    else
        self.view.noticeInputField.text = '正在获取公告...'
        self.view.noticeInputField.enabled = false
        --如果没有 就找服务器要 
        self:LeagueGetMyAdC2S_Request()
    end

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end



function LeagueNoticeModule:on_click(obj, arg)
    -- print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguenotice")
          end,self.view.bgobj)
    elseif obj == self.view.SureButton then
        -- print("self.view.noticeInputField.enabled="..tostring(self.view.noticeInputField.enabled))
        if self.view.noticeInputField.enabled == false then
            DOTweenTool.UICloseShake(self.view.root.transform,function()
                ModuleCache.ModuleManager.hide_module("public", "leaguenotice")
            end,self.view.bgobj)
        else
            self:SetNoticeStr()
            coroutine.start(function ()
                coroutine.wait(0.5)
                PB_Message_Manager.LeagueGetC2S_Request(self.leagueData.leagueid)
            end)
        end
        
    end
end

function LeagueNoticeModule:SetNoticeStr()
    if self.view.noticeInputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输有效内容")
        return
    end

    local noticeStr = {}
    noticeStr.str = self.view.noticeInputField.text
    PB_Message_Manager.LeagueNoticeC2S_Request(self.leagueData.leagueid,json.encode(noticeStr))
end

function LeagueNoticeModule:on_destroy()
    PB_Message_Manager.LeagueGetMyAdS2C = nil
end

--请求数据
function LeagueNoticeModule:LeagueGetMyAdC2S_Request()
    PB_Message_Manager.LeagueGetMyAdC2S_Request(self.leagueData.leagueid)
end

--获取数据
function LeagueNoticeModule:LeagueGetMyAdC2S_Response(LeagueGetNoticeS2C)
    self.view.noticeInputField.enabled = true
    HelpFun.LogMain("LeagueGetMyAdC2S_Response " .. tostring(LeagueGetNoticeS2C))
    local notice = ""
    if LeagueGetNoticeS2C.ad == "" then
        notice = ""
    else
        notice = json.decode(LeagueGetNoticeS2C.ad).str
    end
    
    self.view.noticeInputField.text = notice
end

return LeagueNoticeModule
