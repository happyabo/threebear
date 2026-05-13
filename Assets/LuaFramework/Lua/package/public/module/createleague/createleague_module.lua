local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local CreateLeagueModule = class("BullFight.CreateLeagueModule", ModuleBase)
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local json = require("cjson")
-- 常用模块引用
local ModuleCache = ModuleCache
local NetClientManager = ModuleCache.net.NetClientManager
local PB_Message_Manager =  require("package.public.model.net.pb_message_manager")

local HelpFun = HelpFun
local CardMessageManager = require("manager.cardmessage_manager")
local DOTweenTool = require("package.public.model.DOTweenTool")


function CreateLeagueModule:initialize(...)
    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, "createleague_view", "createleague_model", ...)

end



-- 模块初始化完成回调，包含了view，Model初始化完成
function CreateLeagueModule:on_module_inited()

end

-- 绑定module层的交互事件
function CreateLeagueModule:on_module_event_bind()
    
end

-- 绑定Model层事件，模块内交互
function CreateLeagueModule:on_model_event_bind()
    
   

end



function CreateLeagueModule:on_show()

    self.icon = BasicSettings.leaguehead_url
    if self.icon == nil or self.icon == 0 or self.icon == "" then
        self.icon = ""
    end
    self.view:SetLeagueHead(self.icon)
    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
    self.view:CheckPhone()
end

--创建联盟
function CreateLeagueModule:CreateLeague()
    if self.view.nameInputField.text == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~请您填写联盟名称~")
        return
    end

    local phone = self.modelData.userInfo.mobile
    if phone == nil or phone == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~必须先关联手机才可创建联盟喔~")
        return
    end
    
    local isPhone = string.match(phone,"[1][3,4,5,6,7,8]%d%d%d%d%d%d%d%d%d") == phone
    if not isPhone then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请输入正确的手机号")
        return
    end

    if self.view.txtInputWeChat.text == "" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~请您填写微信号~")
        return
    end

    local privilege = {}
    privilege.member = self.view.partnerCanSeeToggle.isOn and 0 or 1
    privilege.adminpri = self.view.createPrivateRoomToggle.isOn and 1 or 0
    privilege.showad = self.view:GetNoticePar()


    PB_Message_Manager.LeagueCreateC2S_Request(self.view.nameInputField.text, json.encode(privilege),self.icon, self.view.txtInputWeChat.text)

end

function CreateLeagueModule:on_click(obj, arg)
    print_debug(obj.name)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeButton then
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "createleague")
          end,self.view.bgobj)
    elseif obj == self.view.createBtn then
        self:CreateLeague()
    elseif obj == self.view.changeIconButton or obj == self.view.IconImagebg then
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
    elseif obj == self.view.createRoomObj  or obj == self.view.gameNoticeObj then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~此选项不可更改~')
    elseif obj.name == "btnTiePhone" then
        ModuleCache.ModuleManager.show_module("public", "tiephone", 1)
    elseif obj.name == "phoneTips" then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips('亲~您已关联手机号')
    end
end

function CreateLeagueModule:LeagueHeadImgUrlS2C_Response(bytes)
    --HelpFun.LogMain("更换头像的一个回调" ..tostring(bytes))
    Const.DunWebApiDomain=Const.GetDunWebApiDomain()
    local url = string.format(Const.DunWebApiDomain .. "/upload?username=%s&functionID=%s", Const.Username,  "lgcreate");
    MessageUtils.UploadPic(bytes, url, 5000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        --HelpFun.LogMain("上传图片 " .. ret)

        if msg.code == 200 then
            self.icon = msg.data
            HelpFun.DownLoadAndSetImage(msg.data, self.view.IconImage)
        end
    end)
end



return CreateLeagueModule
