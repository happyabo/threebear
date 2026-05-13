local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeaguePartnerAdjustModule = class("LeaguePartnerAdjustModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")

function LeaguePartnerAdjustModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leaguepartneradjust_view", "leaguepartneradjust_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeaguePartnerAdjustModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeaguePartnerAdjustModule:on_module_event_bind()
    
end

-- 绑定Model层事件，模块内交互
function LeaguePartnerAdjustModule:on_model_event_bind()
    
end


function LeaguePartnerAdjustModule:on_show(data)
    -- --HelpFun.LogMain(tostring(data))
    self.leagueData = data.leagueData
    self.uid = data.uid
    self.point = data.point
    self.view:ShowInfo(self.point)
    self.view:RomovePoint()
    self.view:ShowPoint()
    
    
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
end


function LeaguePartnerAdjustModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leaguepartneradjust")
          end,self.view.bgobj)
    elseif obj == self.view.sendButton then
        if self.point ~= "" then
            local operation = {}
            operation.point = self.point
            PB_Message_Manager.SetLeaguePartnerUpdata_Request(self.leagueData.leagueid,self.uid,json.encode(operation))
        else
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入有效数值")
        end
    elseif obj.name == "delete" then  --删除
        local point = self.view:DelPoint()
        self.view:ShowPoint()
        if point ~= "" then
            point = string.sub(point, 1, -2)
            self.point = point
        else
            self.point = point
        end
      
	elseif obj.name == "remove" then  --重输
        self.point = self.view:RomovePoint()
		self.view:ShowPoint()
	else   --数字
        local point = self.view:AddPoint(obj.name)
        self.point = point
        self.view:ShowPoint()
        if point ~= "" then
            point = string.sub(point, 1, -2)
            self.point = point
        end
    end
end

return LeaguePartnerAdjustModule
