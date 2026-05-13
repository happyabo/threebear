local class = require("lib.middleclass")
local Module = require("core.mvvm.module_base")

---@class LGoldLogModule:ModuleBase
---@field model LoginModel
---@field loginModel LoginModel
---@field view LoginView
---@field loginView LoginView

local LGoldLogModule = class("LGoldLogModule", Module)

-- 常用模块引用
local ModuleCache = ModuleCache
local UnityEngine = UnityEngine

local HelpFun = HelpFun
local stringutil = require('util.string_util')
local DOTweenTool = require("package.public.model.DOTweenTool")
local PB_Static_Data = require("package.public.model.pb_static_data")
local json = require("cjson")

function LGoldLogModule:initialize(...)

    -- 开始初始化                view        loginModel           模块数据
    Module.initialize(self, 'lgoldlog_view', 'lgoldlog_model', ...)


end

-- 模块初始化完成回调，包含了view，loginModel初始化完成
function LGoldLogModule:on_module_inited()
    self.view.AllRcordDayDropdown.onValueChanged:AddListener(function(idx)
        self.view.LoopVerticalScrollRect:SetDataCount(0)
        self.day_index = idx + 1
        self.page = 0
        self.requestFlag = true
        self.goldList = {}
        self.view:SetDay(idx)
        self:GetGoldRecord()
	end)
  
end

-- 绑定module层的交互事件
function LGoldLogModule:on_module_event_bind()
    self.view.LoopVerticalScrollRect.onEventCreateFn = function(obj, index)
		return self:CreateMesageUI(obj, index)		
	end
end

-- 绑定loginModel层事件，模块内交互
function LGoldLogModule:on_model_event_bind()

end

function LGoldLogModule:on_show()

    DOTweenTool.UIOpenShake(self.view.root.transform,function()
    end,self.view.bgobj)
    self.view.LoopVerticalScrollRect:SetDataCount(0)
    self.page = 0
    self.goldList = {}
    self.requestFlag = true
    self.day_index = 1
    self.dayList = {}
    for i = 1, 7 do
        self.dayList[i] = self:GetDay(os.date("%Y-%m-%d"),-(i-1))
    end
    self.view:initDayDropdownData(self.dayList)
    self.view:SetPlayerInfo(self.modelData.userInfo)
    self:GetGoldRecord()
end


function LGoldLogModule:on_click(obj, arg)
    ModuleCache.SoundManager.play_sound('public', 'public/sound/button.bytes', 'button')
    local _cmd = obj.name
    print(_cmd)
    if obj == self.view.closeButton   then --
        DOTweenTool.UICloseShake(self.view.root.transform,function()
            ModuleCache.ModuleManager.hide_module("public", "lgoldlog")
        end,self.view.bgobj)
    end
end

function LGoldLogModule:GetGoldRecord()
    if self.requestFlag then
        self.requestFlag = false
        local urlParams = string.format("pageindex=%s&pagesize=%s&timedate=%s", self.page + 1, PB_Static_Data.GoldRecordMaxCount,self.dayList[self.day_index])
        Util.GetRestResult("goldscoredetailrecord",nil,urlParams,"",function(ret)
            self.requestFlag = true
            local msg = ModuleCache.Json.decode(ret)
            if msg.error_info == nil then
                if #msg.items > 0 then
                    self.page = self.page + 1
                    local count = #self.goldList
                    for i = 1, #msg.items do
                        self.goldList[count + i] = msg.items[i]
                    end
            
                    --到最后一面了
                    if #msg.items ~= PB_Static_Data.GoldRecordMaxCount then
                        self.requestFlag = false
                    end
            
                    self.view.LoopVerticalScrollRect:SetDataCount(#self.goldList)
                else
                    self.requestFlag = false
                end


                
            else
                ModuleCache.ModuleManager.show_public_module_alertdialog():show_center_button(msg.error_info.message, nil, nil, nil, "确 定")
            end
            if #self.goldList > 0 then
                self.view:IconShowState(false)
            else
                self.view:IconShowState(true)
            end
        end)
    end
    
end

--通知创建UI
function LGoldLogModule:CreateMesageUI(obj, index)
	if index + 1 == #self.goldList then --到最后了
        self:GetGoldRecord()
	end
	return self.view:ShowGoldItemInfo(obj, self.goldList[index + 1 ], index + 1)
end


function LGoldLogModule:GetDay(old_day,step) 
    local y,m,d
    if("0" ~= string.sub(old_day,6,6)) then
           m=string.sub(old_day,6,7)
    else
           m=string.sub(old_day,7,7)
    end
     
    if("0" ~= string.sub(old_day,9,9)) then
          d=string.sub(old_day,9,10)
    else
          d=string.sub(old_day,10,10)
    end
    
    y=string.sub(old_day,0,4)
       
    local old_time=os.time{year=y,month=m,day=d}
    local new_time=old_time+86400*step
    
    local new_day=os.date("*t",new_time)
    local res=""
    
    if(tonumber(new_day.day)<10 and tonumber(new_day.month)<10)then
        res=new_day.year.."-".."0"..new_day.month.."-".."0"..new_day.day
    elseif tonumber(new_day.month)<10 then
        res=new_day.year.."-".."0"..new_day.month.."-"..new_day.day
      
    elseif tonumber(new_day.day)<10 then
          res=new_day.year.."-"..new_day.month.."-".."0"..new_day.day
    else
        res=new_day.year.."-"..new_day.month.."-"..new_day.day
    end
    return res
end


return LGoldLogModule
