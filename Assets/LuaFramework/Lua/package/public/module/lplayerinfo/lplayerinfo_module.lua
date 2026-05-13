local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local LPlayerInfoModule = class("LPlayerInfoModule", ModuleBase)
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local DOTweenTool = require("package.public.model.DOTweenTool")
local stringutil = require('util.string_util')
function LPlayerInfoModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "lplayerinfo_view", "lplayerinfo_model", ...)
end

-- 模块初始化完成回调，包含了view，Model初始化完成
function LPlayerInfoModule:on_module_inited()
end

-- 绑定module层的交互事件
function LPlayerInfoModule:on_module_event_bind()

    self:subscibe_package_event("Event_UpdatePlayer", function(eventHead, eventData)--刷新玩家信息
        self.view:SetPlayerInfo(self.modelData.userInfo)
    end)

end

-- 绑定Model层事件，模块内交互
function LPlayerInfoModule:on_model_event_bind()
     self:subscibe_package_event(
        "Event_UpdateUsersInfo",
        function(eventHead, eventData) --刷新玩家信息
            self.view:SetPlayerInfo(self.modelData.userInfo)
        end
    )
end

function LPlayerInfoModule:on_show()
    self.view:SetPlayerInfo(self.modelData.userInfo)
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)


end

function LPlayerInfoModule:on_click(obj)
    print(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "lplayerinfo")
          end,self.view.bgobj)
    elseif obj == self.view.changeHeadButton then
        ModuleCache.CustomImageManager.set_event_listener(
            function(bytes)
                --HelpFun.LogMain("图片回调的 bytes " .. tostring(bytes))
                self:HeadImgUrlS2C_Response(bytes)
            end,
            nil
        )
        local Json = {
            maxWidth = 1280,
            maxHeight = 720,
            compressQuality = 60
        }
        ModuleCache.SDKInterface():open_pick(ModuleCache.GameUtil.table_encode_to_json(Json))
    elseif obj == self.view.changenameButton then
        ModuleCache.ModuleManager.show_module('public', 'changeusername')
    elseif obj == self.view.bindingphoneButton or obj == self.view.bindingphoneSprite then
        -- ModuleCache.ModuleManager.show_module('public', 'accountup', 3)
        ModuleCache.ModuleManager.show_module('public', 'tiephone')
    elseif obj == self.view.changePasswordButton then
        ModuleCache.ModuleManager.show_module('public', 'accountup', 2)
    elseif obj == self.view.switchaccounButton then
        ModuleCache.GameManager.logout()
    elseif obj == self.view.sexImage.gameObject then
        if AppData.isAppStore then
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_confirm_cancel("您确认修改性别吗?", function()
                self:SetSexREST()
            end,nil)
        end
    elseif obj == self.view.location_kaiguan then
        if self.modelData.userInfo.showLocation == 1  then
            self.modelData.userInfo.showLocation = 0
        else
            self.modelData.userInfo.showLocation = 1
        end
        self:ChangeLocation_Request(self.modelData.userInfo.showLocation)
    end
end

function LPlayerInfoModule:ChangeLocation_Request(showLocation)
    local urlParams = "showlocation=".. showLocation
    Util.PutRestResult("alteruser/setshowlocation",urlParams,function(ret)
            --刷新玩家信息
            self.view:SetPlayerInfo(self.modelData.userInfo) 
        end
    )
end

function LPlayerInfoModule:HeadImgUrlS2C_Response(bytes)
    --HelpFun.LogMain("更换头像的一个回调" .. tostring(bytes))
    Const.DunWebApiDomain=Const.GetDunWebApiDomain()
    local url = string.format(Const.DunWebApiDomain .. "/upload?username=%s&functionID=%s", Const.Username,  "UserHead");
    MessageUtils.UploadPic(
        bytes,
        url,
        3000,
        function(ret)
            local msg = ModuleCache.Json.decode(ret)
            --HelpFun.LogMain("上传图片 " .. ret)

            if msg.code == 200 then
                
                self:SetHeadREST(msg.data)
            end
        end
    )
end

function LPlayerInfoModule:SetHeadREST(headurl)
    local urlParams = string.format("headurl=%s", headurl)
    Util.PutRestResult("alteruser/sethead",urlParams,function(ret)
            local head = ModuleCache.Json.decode(ret)
            if head.error_info == nil then
                self.modelData.userInfo.customface = headurl
                HelpFun.DownLoadAndSetImage(headurl, self.view.headImg)
                self.view:SetPlayerInfo(self.modelData.userInfo)
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("头像修改完成")
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(head.error_info.message, nil, nil, nil, "确 定")
            end
        end
    )
end

function LPlayerInfoModule:SetSexREST()
    local SedSex = 0
    if self.modelData.userInfo.gender == 2 then
        SedSex = 1
    else
        SedSex = 2
    end 
    local urlParams = string.format("sex=%s", SedSex)
    Util.PutRestResult("alteruser/setsex",urlParams,function(ret)
            local msg = ModuleCache.Json.decode(ret)
            if msg.error_info == nil then
                self.modelData.userInfo.gender = SedSex
                self.view:SetPlayerInfo(self.modelData.userInfo)
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(msg.message)
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            end
        end
    )
end



return LPlayerInfoModule
