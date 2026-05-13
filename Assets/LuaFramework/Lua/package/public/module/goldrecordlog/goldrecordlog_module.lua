local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local goldrecordlog_module = class('goldrecordlog_module', ModuleBase)
local DOTweenTool = require("package.public.model.DOTweenTool")
local PB_Static_Data = require('package.public.model.pb_static_data')

function goldrecordlog_module:initialize(...)
    ModuleBase.initialize(self, "goldrecordlog_view", "goldrecordlog_model", ...)
end

function goldrecordlog_module:on_module_inited()

    self.view.LoopVerticalScrollRect.onEventCreateFn = function (obj, index)
        self:CreateMesageUI(obj, index)
    end

end

function goldrecordlog_module:on_show(data)
    DOTweenTool.UIOpenShake(self.view.root.transform, function()
    end, self.view.bgobj)

    self.view.wnddata = data
    self.view.LogList = {}
	self.page = 1
	
    --self.view.LoopVerticalScrollRect.totalCount = 0
    --self.view.LoopVerticalScrollRect:RefillCells()

    self.view.LoopVerticalScrollRect:SetDataCount(0)

    self:LeagueUserTotalCommissionLogC2S_Request(self.page)

end

function goldrecordlog_module:on_model_event_bind()

end

function goldrecordlog_module:on_module_event_bind()

    PB_Message_Manager.LeagueUserCommissionListS2C = function(data)
        self:LeagueUserCommissionListS2C_Get(data)
    end

end

function goldrecordlog_module:LeagueUserTotalCommissionLogC2S_Request(start)

    PB_Message_Manager.LeagueUserTotalCommissionLogC2S_Request(self.view.wnddata.leagueid, start,
        PB_Static_Data.LeagueTotalCommissionLogPageMaxCount, self.view.wnddata.playerdata.pid, self.view.wnddata.fid, -1)

end

function goldrecordlog_module:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
    if obj == self.view.closeBtn then
        DOTweenTool.UICloseShake(self.view.root.transform, function()
            ModuleCache.ModuleManager.hide_module("public", "goldrecordlog")
        end, self.view.bgobj)
    end
end

function goldrecordlog_module:CreateMesageUI(obj, index)

	--print("---------------------------------"..index)
	if index + 1 >= #self.view.LogList then
	--	print("------------------到最后了"..#self.view.LogList)
		if (#self.view.LogList) % PB_Static_Data.LeagueTotalCommissionLogPageMaxCount == 0 then
            self:LeagueUserTotalCommissionLogC2S_Request(self.page + 1)
        end
    end
    self.view:ShowLogList(obj, index)
end

function goldrecordlog_module:LeagueUserCommissionListS2C_Get(data)

    --print("收到：" .. #data.item .. ":" .. data.TotalBigWin .. ":" .. data.TotalGameNum .. ":" .. data.TotalConsume)

    if #data.item > 0 then
        self.page = data.start
	end
	self.view:LeagueUserCommissionListS2C_Get(data)

    ModuleCache.ComponentUtil.SafeSetActive(self.view.nullobj, #self.view.LogList <= 0)

end

return goldrecordlog_module
