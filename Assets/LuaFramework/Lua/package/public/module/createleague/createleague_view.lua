local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local CreateLeagueView = Class('CreateLeagueView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function CreateLeagueView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/createleague/public_createleague.prefab", "Public_CreateLeague", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/Botton/ImageBack", ComponentTypeName.Transform).gameObject
    self.createBtn = GetComponentWithPath(self.root, "BG/Botton/CreatBtn", ComponentTypeName.Transform).gameObject
    self.changeIconButton = GetComponentWithPath(self.root, "BG/Botton/changeIconBtn", ComponentTypeName.Transform).gameObject
    self.nameInputField = GetComponentWithPath(self.root, "BG/name/input", ComponentTypeName.InputField)
    self.IconImage = GetComponentWithPath(self.root, "BG/bg/icon", ComponentTypeName.Image)

    self.partnerCanSeeToggle = GetComponentWithPath(self.root, "BG/lookPower/Toggle_1", ComponentTypeName.Toggle)
    self.createRoomToggle = GetComponentWithPath(self.root, "BG/managerPower/Toggle_1", ComponentTypeName.Toggle)
    self.createPrivateRoomToggle = GetComponentWithPath(self.root, "BG/managerPower/Toggle_2", ComponentTypeName.Toggle)
    self.gameNoticeToggle = GetComponentWithPath(self.root, "BG/noticeOption/Toggle_1", ComponentTypeName.Toggle)
    self.partnerNoticeToggle = GetComponentWithPath(self.root, "BG/noticeOption/Toggle_2", ComponentTypeName.Toggle)
    -- self.leagueNoticeToggle = GetComponentWithPath(self.root, "BG/noticeOption/Toggle_3", ComponentTypeName.Toggle)
    
    self.createRoomObj = GetComponentWithPath(self.root, "BG/managerPower/Toggle_1/Background", ComponentTypeName.Transform).gameObject
    self.gameNoticeObj = GetComponentWithPath(self.root, "BG/noticeOption/Toggle_1/Background", ComponentTypeName.Transform).gameObject

    self.bgobj= GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject 

    self.IconImagebg = GetComponentWithPath(self.root, "BG/bg", ComponentTypeName.Transform).gameObject 

    --手机号 微信号
    self.objPhone = GetComponentWithPath(self.root, "BG/DataPanel/phone", ComponentTypeName.Transform).gameObject
    self.txtInputWeChat = GetComponentWithPath(self.root, "BG/DataPanel/wechat", ComponentTypeName.InputField)
    self.objTiePhone = GetComponentWithPath(self.root, "BG/DataPanel/tiePhone", ComponentTypeName.Transform).gameObject
end

function CreateLeagueView:GetNoticePar()
    local str = ""
    str = str .. (self.gameNoticeToggle.isOn and "1" or "0")
    str = str .. (self.partnerNoticeToggle.isOn and "1" or "0")
    -- str = str .. (self.leagueNoticeToggle.isOn and "1" or "0")

    return tonumber(str)
end

function CreateLeagueView:SetLeagueHead(headurl)
    HelpFun.DownLoadAndSetImage(headurl, self.IconImage)
end

--初始化
function CreateLeagueView:CheckPhone()
    if self.modelData.userInfo.mobile == "" then
        self.objPhone.gameObject:SetActive(false)
        self.objTiePhone:SetActive(true)
        self.txtInputWeChat.gameObject:SetActive(false)
    else
        self.objPhone.gameObject:SetActive(true)
        self.txtInputWeChat.gameObject:SetActive(true)
        local txt = GetComponentWithPath(self.objPhone, "Text", ComponentTypeName.Text)
        txt.text = tostring(self.modelData.userInfo.mobile)
        self.objTiePhone:SetActive(false)
    end
end

return CreateLeagueView
