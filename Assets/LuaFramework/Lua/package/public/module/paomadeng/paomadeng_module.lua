local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local paomadeng_module = class('paomadeng_module', ModuleBase)
local Manager = require("manager.function_manager")

local PB_Message_Manager = require("package.public.model.net.pb_message_manager")
local json = require "cjson"
local stringutil = require("util.string_util")


function paomadeng_module:initialize(...)
    ModuleBase.initialize(self, "paomadeng_view", "paomadeng_model", ...)
    self.LeagueNotice = {}
    self.PublicNotice = {}
    self.ispause = false
end

function paomadeng_module:on_show()
	PB_Message_Manager.SystemAdS2C_Request()
end

function paomadeng_module:on_model_event_bind()

end

function paomadeng_module:on_module_event_bind()
	PB_Message_Manager.LeagueAdListS2C = function(data)
		--UnityLogError("工会公告:"..tostring(data))
		self.LeagueNotice={}
		if #data.item > 0 then
			for i = 1, #data.item do
				if data.item[i].ad ~= "" then
					local item = json.decode(data.item[i].ad)
					self.LeagueNotice[i]={}
					self.LeagueNotice[i].data = item
					self.LeagueNotice[i].LastSendtime=0
				end
			end
		end
	end
	
	PB_Message_Manager.SystemAdS2C = function(data)
		--UnityLogError("公告：："..tostring(data))
		self.PublicNotice={}
		if #data.item>0 then
			if data.item[1].ad ~= "" then
				self.PublicNotice={}
				self.PublicNotice.data = data.item[1]
				self.PublicNotice.LastSendtime=0
				self.PublicNotice.starttime=stringutil.str2timestamp(data.item[1].starttime)
				self.PublicNotice.endtime=stringutil.str2timestamp(data.item[1].endtime)
				self.PublicNotice.intervaltime=tonumber(data.item[1].intervaltime)
			end
		end

	end
	



end

function paomadeng_module:ShowPaomadeng()

	if PB_Message_Manager.GameType~=nil then
	   return
	end

    if self.isShowPaomadeng then
        return
    end

    local des = ""

    local nowtime = tonumber(os.time())

    if self.PublicNotice and self.PublicNotice.data then
        if nowtime >= self.PublicNotice.starttime and nowtime < self.PublicNotice.endtime then
            if self.PublicNotice.LastSendtime then
                if nowtime - self.PublicNotice.LastSendtime >=  self.PublicNotice.intervaltime then
                    des = self.PublicNotice.data.ad
                    self.PublicNotice.LastSendtime = nowtime
                end
            else
                des = self.PublicNotice.data.ad
                self.PublicNotice.LastSendtime = nowtime
            end
        end
    end

    if des == "" then
        if self.LeagueNotice and #self.LeagueNotice > 0 then
            local count = #self.LeagueNotice
            for i = 1, count do
                if self.LeagueNotice[i].data then
                    if self.LeagueNotice[i].LastSendtime then
                        if nowtime - self.LeagueNotice[i].LastSendtime >= 300 then
                            des = self.LeagueNotice[i].data.str
                            self.LeagueNotice[i].LastSendtime = nowtime
							i = count
							self.ishowLeagueNotice=true
                        end
                    else
                        des = self.LeagueNotice[i].data.str
                        self.LeagueNotice[i].LastSendtime = nowtime
						i = count
						self.ishowLeagueNotice=true
                    end
                end
            end
        end
    end

    if des == "" then
        return
    end

    local sizeDeltaParentX = ModuleCache.ComponentManager.GetComponent(self.view.paoMaDengtextTr.gameObject,
                                 ModuleCache.ComponentTypeName.RectTransform).sizeDelta.x
    ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)
    self.Paomadengcoroutine = coroutine.start(function()

        self.isShowPaomadeng = true
        if self.paomadengtxtobj ~= nil then
            Manager.DestroyObject(self.paomadengtxtobj)
        end
        self.paomadengtxtobj = ModuleCache.ComponentUtil.InstantiateLocal(self.view.paoMaDengText.gameObject, self.view
                                   .paoMaDengText.transform.parent.gameObject)
        self.paomadengtxtobj.transform.localPosition = Vector3.zero
        ModuleCache.ComponentUtil.SafeSetActive(self.paomadengtxtobj, true)
        local txt = ModuleCache.ComponentManager.GetComponent(self.paomadengtxtobj, ModuleCache.ComponentTypeName.Text)
        local str = des
        ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, true)
        txt.text = str
        coroutine.wait(0.1)
        local msgTxtWidth = ModuleCache.ComponentManager.GetComponent(self.paomadengtxtobj.gameObject,
                                ModuleCache.ComponentTypeName.RectTransform).rect.size.x
        local moveDistance = msgTxtWidth + sizeDeltaParentX
        self.paomadengtxtobj.transform.localPosition = Vector3.New(-(moveDistance), 0, 0)
        local targetp = self.paomadengtxtobj.transform.position
        self.paomadengtxtobj.transform.localPosition = Vector3.zero

        local moveDuration = moveDistance / 50
        local tween = self.paomadengtxtobj.transform:DOMove(targetp, moveDuration)
        tween:SetEase(DG.Tweening.Ease.Linear)
        coroutine.wait(moveDuration)
		self.isShowPaomadeng = false
		self.ishowLeagueNotice=false
        ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)
    end)

end

function paomadeng_module:on_update()
    if not self.ishide then
        self:ShowPaomadeng()
    end
end



function paomadeng_module:CloseLeagueNotice()
	self.LeagueNotice={}
	 if self.isShowPaomadeng and self.ishowLeagueNotice then
		if self.Paomadengcoroutine then
			coroutine.stop(self.Paomadengcoroutine)
			self.isShowPaomadeng = false
            self.ishowLeagueNotice=false
            if self.view.paoMaDengParent then
                ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)            
            end
		end
	 end

end


function paomadeng_module:CloseAllNotice()
	if self.Paomadengcoroutine then
		coroutine.stop(self.Paomadengcoroutine)
		self.isShowPaomadeng = false
        self.ishowLeagueNotice=false
        if self.view then
            ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)        
        end
	end

end

--[[
隐藏马灯的播放
]]
function paomadeng_module:hideorshow(ishide)
    self.ishide = ishide
    if ishide then
        ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)
    end
end



function paomadeng_module:on_destroy()
	PB_Message_Manager.LeagueAdListS2C=nil
    PB_Message_Manager.SystemAdS2C=nil
    self:CloseAllNotice()
end

function paomadeng_module:on_click(obj, arg)
		if self.Paomadengcoroutine then
			coroutine.stop(self.Paomadengcoroutine)
			self.isShowPaomadeng = false
			self.ishowLeagueNotice=false
			ModuleCache.ComponentUtil.SafeSetActive(self.view.paoMaDengParent, false)
		end
end

return paomadeng_module
