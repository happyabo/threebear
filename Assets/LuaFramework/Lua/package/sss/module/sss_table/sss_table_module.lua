local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName

local class = require("lib.middleclass")
local ModuleBase = require("core.mvvm.module_base")
local SSSTableModule = class("SSSTableModule", ModuleBase)
local SoundManager = ModuleCache.SoundManager
local Application = UnityEngine.Application
local CSmartTimer = ModuleCache.SmartTimer.instance
local System = UnityEngine.System
local GameSDKInterface = ModuleCache.GameSDKInterface
local CardMessageManager = require("manager.cardmessage_manager")
local json = require("cjson")
--local PlaySound =  require('package.redenvelopes.module.redenvelopes_table.redenvelopes_sound')
local PB_Message_Manager = require("package.public.model.net.pb_message_manager")


local SSSBaseModule=require("package.sssbase.module.base.sssbase_module")()
local SSSBaseView=require("package.sssbase.module.base.sssbase_view")()



function SSSTableModule:initialize(...)
    ModuleBase.initialize(self, "sss_table_view", "sss_table_model", ...)
    SSSBaseModule:Init(self,SSSBaseView,self.view)
    self:OverRideSSSBase()
end


function SSSTableModule:on_show()
	SSSBaseModule:on_show()
end




function SSSTableModule:on_model_event_bind()

	SSSBaseModule:on_model_event_bind()

end



function SSSTableModule:on_module_event_bind()
	SSSBaseModule:on_module_event_bind()

end

--重写SSSBase的方法
function SSSTableModule:OverRideSSSBase()
    
    


end












function SSSTableModule:on_hide()
	SSSBaseModule:on_hide()
end


function SSSTableModule:on_destroy()
	SSSBaseModule:on_destroy()
end



function SSSTableModule:on_click(obj, arg)	

	if obj == SSSBaseModule.view.voicebtn.gameObject then
        --语音按钮不播声音
    else
        ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    end

    print("on_click:"..obj.name)

    if obj == SSSBaseModule.view.exitButton then
        SSSBaseModule:ExitGameBT_Event()
    elseif obj == SSSBaseModule.view.readyButon then
        SSSBaseModule:CardReadyBT_Event()
    elseif obj == SSSBaseModule.view.settingButon then
        ModuleCache.ModuleManager.show_module("public", "roomsetting")
    elseif obj == SSSBaseModule.view.startGameButton then --开始游戏
        SSSBaseModule:StartGameBT_Event()
    elseif obj == SSSBaseModule.view.showtableinfobtn then
        SSSBaseModule.view:ShowTableInfo()
    elseif obj == SSSBaseModule.view.closetableinfobtn then
        SSSBaseModule.view:CloseTableInfo()
    elseif obj == SSSBaseModule.view.bqBtn then
        ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.bqPanel, true)
    elseif obj == SSSBaseModule.view.bqPanel then
        ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.bqPanel, false)
    elseif obj.transform.parent and obj.transform.parent.gameObject == SSSBaseModule.view.bqParent then ---发送表情
        if SSSBaseModule.bqDelta < SSSBaseModule.bqTime then
            local lTime = SSSBaseModule.bqTime - SSSBaseModule.bqDelta
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~  请" .. math.ceil(lTime) .. "秒后再发!")
            return
        end
        local noice = {}
        noice.pcode = SSSBaseModule.myPCode
        noice.eid = obj.name
        CardMessageManager.CardExpressNoice_Request(noice)
        SSSBaseModule.bqDelta = 0
    elseif obj.transform.parent and obj.transform.parent.gameObject == SSSBaseModule.view.yyParent then ---发送快捷文字
        if SSSBaseModule.bqDelta < SSSBaseModule.bqTime then
            local lTime = SSSBaseModule.bqTime - SSSBaseModule.bqDelta
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("亲~  请" .. math.ceil(lTime) .. "秒后再发!")
            return
        end
        local noice = {}
        noice.pcode = SSSBaseModule.myPCode
        noice.noiceid = obj.name
        CardMessageManager.CardNoice_Request(noice)
        SSSBaseModule.bqDelta = 0
    elseif obj == SSSBaseModule.view.sitdownbtn.gameObject then
        SSSBaseModule:WatchSitdown_Event()
    elseif obj.name=='avatar' then
        local playobj=obj.transform.parent.parent.parent.gameObject
        for i=1,#SSSBaseModule.view.playerList do
            if playobj==SSSBaseModule.view.playerList[i].root then
                ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.playerList[i].playerInfoBg, true) 
                break
            end
        end
    elseif obj.transform.parent and  obj.transform.parent.gameObject.name=='infoPannel' then
        local index = tonumber(obj.name)
        for i=1,#SSSBaseModule.view.playerList do
            if SSSBaseModule.view.playerList[i].root.name==obj.name then
                ModuleCache.ComponentUtil.SafeSetActive(SSSBaseModule.view.playerList[i].playerInfoBg, false) 
                break
            end
        end
    end
	

end



function SSSTableModule:on_update()
	SSSBaseModule:on_update()
end


function SSSTableModule:on_press(obj, arg)
    SSSBaseModule:on_press(obj, arg)
end


function SSSTableModule:on_press_up(obj, arg)
    SSSBaseModule:on_press_up(obj, arg)
end

function SSSTableModule:on_app_focus( state )
    SSSBaseModule:on_press_up(state)
end



return SSSTableModule
