local class = require('lib.middleclass')
local ModuleBase = require('core.mvvm.module_base')

---@class MessageCenterModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView
local MessageCenterModule = require('lib.middleclass')('BullFight.MessageCenterModule', ModuleBase)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun



function MessageCenterModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    ModuleBase.initialize(self, 'messagecenter_view', 'messagecenter_model', ...)
    self.msgList = {}

end

function MessageCenterModule:on_show()
  
   self.view:on_view_init()
   self:RequestFAQ()
   self:GetMsgList()
  
   if self.modelData.soundFlag.IsPlayKF == false then
    ModuleCache.SoundManager.play_sound("public", "public/sound/kefu_enter.bytes", "kefu_enter")
    self.modelData.soundFlag.IsPlayKF = true
   end

end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function MessageCenterModule:on_module_inited()
    self.view.LoopVerticalScrollRect.onEventCreateFn = function(index)
        return self:CreateMesageUI(index)
    end
        
end

-- 绑定module层的交互事件
function MessageCenterModule:on_module_event_bind()


end

-- 绑定loginModel层事件，模块内交互
function MessageCenterModule:on_model_event_bind()

    self.view.faqToggle.onValueChanged:AddListener(
        function(state)
            ModuleCache.ComponentUtil.SafeSetActive(self.view.faqPart, state)
            ModuleCache.ComponentUtil.SafeSetActive(self.view.chatPart, not state)
    end)
end


function MessageCenterModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton  then --
       self:CloseUI()
    elseif obj == self.view.sendMsgButton then
        self:SendMsg()
    end
    

end

function MessageCenterModule:CloseUI(  )
    ModuleCache.ModuleManager.hide_module('public', 'messagecenter')
    self:dispatch_package_event("Event_HallState", "")
end


function MessageCenterModule:RequestFAQ(  )
    Util.GetRestResult("faq", nil, "", "", function(ret)
        local FAQDataList = ModuleCache.Json.decode(ret)
        if FAQDataList.error_info == nil then
            local info  = ""
            for i = 1, #FAQDataList.list do 
                info = info .. "<color=#154c82ff>" .. i .. FAQDataList.list[1].question .. "</color>\n"
                info = info .. "<color=#d05226ff>"  .. FAQDataList.list[1].answer .. "</color>\n\n"
            end
            self.view.faqText.text = info
        end
       
    end)
end

--通知创建UI
function MessageCenterModule:CreateMesageUI(index)

	return self.view:ShowMessage(self.msgList[index + 1 ], index + 1)
end

function MessageCenterModule:GetMsgList()

    local id = 0
    
    if #self.msgList > 0 then
        id = self.msgList[#self.msgList].msgId
    end
    local param = string.format("lastid=%s", id);
    Util.GetRestResult("chat", nil, param, "", function(ret)
        local ChatDataList = ModuleCache.Json.decode(ret)
        if ChatDataList.error_info == nil then
            self:AddMsg(ChatDataList)
            self.view.LoopVerticalScrollRect:RefillCellsFromEnd(0)
        end
       
    end) 
end

function MessageCenterModule:AddMsg(ChatDataList)
    local startIndex = #self.msgList
    for i = startIndex + 1, startIndex + #ChatDataList.list do
        self.msgList[i] = ChatDataList.list[i - startIndex]
    end
    self.view.LoopVerticalScrollRect.totalCount = #self.msgList
end


function MessageCenterModule:SendMsg(  )

    if self.view.msgInputField.text == "" then
        return
    end

    local authParams = string.format("content=%s", self.view.msgInputField.text)
    Util.PostRestResult("chat", authParams, 3000, function(ret)
        local msg = ModuleCache.Json.decode(ret)
        if msg.error_info == nil then
            self:GetMsgList()
            self.view.msgInputField.text = ""
        else
            ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
        end
    end)
end

return MessageCenterModule
