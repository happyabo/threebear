




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local SSSTotalSummaryView = class('SSSTotalSummaryView', View)
local Manager = require("manager.function_manager")
local cardIconAtlasPath = "sss/module/table/sss_tablecard.atlas"
local cardtypechooseAtlasPaht = "sss/module/cardtypechoose/sss_cardtypechoose.atlas"

local string = string

function SSSTotalSummaryView:initialize(...)
    View.initialize(self, "sss/module/totalsummary/sss_totalsummary.prefab", "SSS_TotalSummary", 0)

    self.exitButton = GetComponentWithPath(self.root, "bg/btn_exit", ComponentTypeName.Transform).gameObject
    self.againButton = GetComponentWithPath(self.root, "bg/btn_again", ComponentTypeName.Transform).gameObject
   
    self.promptObj = GetComponentWithPath(self.root, "bg/tishi1", ComponentTypeName.Transform).gameObject

	self.playerList = {}
    self.playerParent = GetComponentWithPath(self.root, "bg/content", ComponentTypeName.Transform).gameObject
    self.playerWinItem = GetComponentWithPath(self.root, "bg/win", ComponentTypeName.Transform).gameObject
    self.playerLoseItem = GetComponentWithPath(self.root, "bg/lose", ComponentTypeName.Transform).gameObject
    
    
    ModuleCache.ComponentUtil.SafeSetActive(self.playerWinItem, false)
    ModuleCache.ComponentUtil.SafeSetActive(self.playerLoseItem, false)
end

function SSSTotalSummaryView:refresh_view(TotalSummary, roomInfo, userInfo)
    
    ModuleCache.ComponentUtil.SafeSetActive(self.againButton,  roomInfo.leagueid > 0 and roomInfo.pri == 0)
    ModuleCache.ComponentUtil.SafeSetActive(self.promptObj,  roomInfo.leagueid > 0 and roomInfo.pri == 1)
    
	for i = 1, #TotalSummary.items do
		local item = self.playerList[i]
		if item == nil then
			item = ModuleCache.ComponentUtil.InstantiateLocal(TotalSummary.items[i].s >= 0 and self.playerWinItem or self.playerLoseItem, self.playerParent)
			self.playerList[i] = item
		end

		local nameText = GetComponentWithPath(item, "nickname", ComponentTypeName.Text)
        nameText.text = TotalSummary.items[i].nn
        
        local idText = GetComponentWithPath(item, "ID", ComponentTypeName.Text)
		idText.text = TotalSummary.items[i].uid

         
        local scoreText = GetComponentWithPath(item, "allscoreTag/Text", ComponentTypeName.Text)
        scoreText.text = TotalSummary.items[i].s
        
        local winTimesText = GetComponentWithPath(item, "win/winTimes", ComponentTypeName.Text)
        winTimesText.text = "胜局 " .. TotalSummary.items[i].wt
        
        local loseTimesText = GetComponentWithPath(item, "lose/loseTimes", ComponentTypeName.Text)
        loseTimesText.text = "负局 " .. TotalSummary.items[i].lt
        
        local EqualTimesText = GetComponentWithPath(item, "Equa/EqualTimes", ComponentTypeName.Text)
		EqualTimesText.text = "平局 " .. TotalSummary.items[i].et

		local headImage =  GetComponentWithPath(item, "avatar/avatar", ComponentTypeName.Image)
		HelpFun.DownLoadAndSetImage(TotalSummary.items[i].a, headImage)

		local fanZhuObj =  GetComponentWithPath(item, "fangzhu", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(fanZhuObj, TotalSummary.items[i].irc)
        
        local allWinIconObj = GetComponentWithPath(item, "all_win", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(allWinIconObj, TotalSummary.items[i].ibw)

        local mySelfObj =  GetComponentWithPath(item, "self", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(mySelfObj, TotalSummary.items[i].uid == userInfo.id)


        local jiesanObj =  GetComponentWithPath(item, "dissolve", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(jiesanObj, TotalSummary.items[i].iee)

        

        local pochanZhuObj =  GetComponentWithPath(item, "bankruptcy", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(pochanZhuObj, TotalSummary.items[i].ibr)

        


        
        ModuleCache.ComponentUtil.SafeSetActive(item, true)

	end

end

return  SSSTotalSummaryView