local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LeagueSetModule = class("LeagueSetModule", ModuleBase)
local PB_Static_Data = require('package.public.model.pb_static_data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")
local stringutil = require('util.string_util')

function LeagueSetModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "leagueset_view", "leagueset_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function LeagueSetModule:on_module_inited()

end

-- 绑定module层的交互事件
function LeagueSetModule:on_module_event_bind()
    PB_Message_Manager.LeagueSetS2C = function( data )
        self:LeagueSetS2C_Response(data)
    end
    

end

-- 绑定Model层事件，模块内交互
function LeagueSetModule:on_model_event_bind()
    
end


function LeagueSetModule:on_show(data)
    self.data = data
    self.icon = self.data.icon
    self.view:InitUiInfo(data)

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
   

end


function LeagueSetModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        self:SetLeague()
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "leagueset")
          end,self.view.bgobj)
    elseif obj == self.view.partnerPowerButton then
        ModuleCache.ModuleManager.show_module("public", "leaguepartnerpower",self.data)
    elseif obj == self.view.changeButton then
        ModuleCache.CustomImageManager.set_event_listener(function( bytes )
            --HelpFun.LogMain("图片回调的 bytes " .. tostring(bytes))
            self:LeagueHeadImgUrlS2C_Response( bytes )

        end, nil)
        local Json = {
            maxWidth = 1280,
            maxHeight = 720,
            compressQuality = 60
        }
        ModuleCache.SDKInterface():open_pick(ModuleCache.GameUtil.table_encode_to_json(Json))
    elseif obj == self.view.gBtn  or obj == self.view.cBtn then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~此选项不可更改~')
    end
end





--创建联盟
function LeagueSetModule:SetLeague()
    local privilege = {}
    privilege.member = self.view.partnerCanSeeToggle.isOn and 0 or 1
    privilege.adminpri = self.view.createPrivateRoomToggle.isOn and 1 or 0
    privilege.showad = self.view:GetNoticePar()

    local isSend = false
    
    local showad = tostring(json.decode(self.data.privilege.showad)) 
    if tonumber(self.data.privilege.member)  ~= tonumber(privilege.member)  then
        isSend = true
    end
    if tonumber(self.data.privilege.adminpri) ~=  tonumber(privilege.adminpri) then
        isSend = true
    end
    if showad ~= tostring(privilege.showad)  then
        isSend = true
    end
    if tostring(self.data.icon)  ~= tostring(self.icon) then
        isSend = true
    end

    if isSend then
        PB_Message_Manager.LeagueSetC2S_Request(self.data.leagueid,self.icon  ,  json.encode(privilege))
    end
 


    

end

function LeagueSetModule:LeagueSetS2C_Response(LeagueSetS2C)
    ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("修改成功")
    local leagueData = self.modelData.leagueManger:GetLeagueNode(tonumber(LeagueSetS2C.id))
    local privilege = json.decode(LeagueSetS2C.str)
    leagueData.privilege.member = privilege.member
    leagueData.privilege.adminpri = privilege.adminpri
    leagueData.privilege.showad = privilege.showad
end

function LeagueSetModule:LeagueHeadImgUrlS2C_Response(bytes)
    --HelpFun.LogMain("更换头像的一个回调" ..tostring(bytes))
    local leagueID = "lg" .. self.data.leagueid
    Const.DunWebApiDomain=Const.GetDunWebApiDomain()
    local url = string.format(Const.DunWebApiDomain .. "/upload?username=%s&functionID=%s", Const.Username,  leagueID);
    MessageUtils.UploadPic(bytes, url, 5000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("上传图片 " .. ret)

        if msg.code == 200 then
            self.icon = msg.data
            HelpFun.DownLoadAndSetImage(msg.data, self.view.headImage)
        end
    end)
end





return LeagueSetModule
