local Class = require("lib.middleclass")
local View = require('core.mvvm.view_base')
local Util = require("util.game_util")
local json = require("cjson")
-- ==========================================================================
local Room_Request_Data = require('package.public.model.Room_Request_Data')
local RoomTypeConfig = require('package.public.config.roomTypeConfig')

local LeagueSetView = Class('LeagueSetView', View)
local PlayerPrefsManager = ModuleCache.PlayerPrefsManager

local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath


function LeagueSetView:initialize(...)
    -- 初始View
    View.initialize(self, "public/module/leagueset/public_leagueset.prefab", "Public_LeagueSet", 1)

    self.closeButton = GetComponentWithPath(self.root, "BG/back/ImageBack", ComponentTypeName.Transform).gameObject
    

    self.LeagueNameText = GetComponentWithPath(self.root, "BG/touxiang/code", ComponentTypeName.Text)
    self.partnerCanSeeToggle = GetComponentWithPath(self.root, "BG/lookPower/Toggle_1", ComponentTypeName.Toggle)
    self.playerCanSeeToggle = GetComponentWithPath(self.root, "BG/lookPower/Toggle_2", ComponentTypeName.Toggle)
    self.createRoomToggle = GetComponentWithPath(self.root, "BG/managerPower/Toggle_1", ComponentTypeName.Toggle)
    self.createPrivateRoomToggle = GetComponentWithPath(self.root, "BG/managerPower/Toggle_2", ComponentTypeName.Toggle)
    self.gameNoticeToggle = GetComponentWithPath(self.root, "BG/noticeOption/Toggle_1", ComponentTypeName.Toggle)
    self.partnerNoticeToggle = GetComponentWithPath(self.root, "BG/noticeOption/Toggle_2", ComponentTypeName.Toggle)

    self.partnerPowerButton = GetComponentWithPath(self.root, "BG/addPower/setBtn", ComponentTypeName.Transform).gameObject
    self.changeButton = GetComponentWithPath(self.root, "BG/touxiang/changeBtn", ComponentTypeName.Transform).gameObject
    
    self.headImage = GetComponentWithPath(self.root, "BG/touxiang/touxiang/icon", ComponentTypeName.Image)
    self.cBtn = GetComponentWithPath(self.root, "BG/noticeOption/Toggle_1/Background", ComponentTypeName.Transform).gameObject
    self.gBtn = GetComponentWithPath(self.root, "BG/managerPower/Toggle_1/Background", ComponentTypeName.Transform).gameObject
    self.bgobj=GetComponentWithPath(self.root, "MaskBG", ComponentTypeName.Transform).gameObject        

end

function LeagueSetView:InitUiInfo(data)

    self.LeagueNameText.text = data.name
    HelpFun.DownLoadAndSetImage(data.icon, self.headImage)
    local showad = tostring(json.decode(data.privilege.showad)) 
    local showadList = {}
    for i=1,#showad do
        table.insert( showadList, string.sub(showad,i,i) )
    end

    if data.privilege.member == 0 then
        self.partnerCanSeeToggle.isOn = true
    else
        self.playerCanSeeToggle.isOn =true
    end

    if data.privilege.adminpri == 1 then
        self.createPrivateRoomToggle.isOn = true
    else
        self.createPrivateRoomToggle.isOn = false
    end
    


    self.partnerNoticeToggle.isOn = tonumber(showadList[2]) == 1 and true  or false


end

function LeagueSetView:GetNoticePar()
    local str = ""
    str = str .. (self.gameNoticeToggle.isOn and "1" or "0")
    str = str .. (self.partnerNoticeToggle.isOn and "1" or "0")

    return tonumber(str)
end

return LeagueSetView
