local Class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
-- ==========================================================================

local leaguetea_view = Class("leaguetea_view", View)

local ModuleCache = ModuleCache

local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponent = ModuleCache.ComponentManager.GetComponent
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath

local HelpFun = HelpFun

local Manager = require("manager/function_manager")

function leaguetea_view:initialize(data)
    -- 初始View
    View.initialize(self, "public/module/leaguetea/public_leaguetea.prefab", "Public_LeagueTea", 1)
    self.keybtnparent=GetComponentWithPath(self.root, "Center/RoomNumInputPanel/KeyBoard/Keys", ComponentTypeName.Transform)

    self.numkeybtn = {}
    for i = 1, 10 do
        self.numkeybtn[i] = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/KeyBoard/Keys/" .. (i - 1), ComponentTypeName.Button).gameObject
    end
    self.closebtn = GetComponentWithPath(self.root, "BaseBackground/bg/ImageBack", ComponentTypeName.Button).gameObject
    self.chaShuiPrompt = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/RoomNum/Text", ComponentTypeName.Text)
    self.deletebtn = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/KeyBoard/Keys/delete", ComponentTypeName.Button).gameObject
    self.removebtn = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/KeyBoard/Keys/remove", ComponentTypeName.Button).gameObject
    self.confirmbtn = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/RoomNum/Btn", ComponentTypeName.Button).gameObject
    self.teaNumTxt = GetComponentWithPath(self.root, "Center/RoomNumInputPanel/RoomNum/InputedNums/dianwei2", ComponentTypeName.Text)
    self.teaNum = ""
    self.bgobj = GetComponentWithPath(self.root, "BaseBackground/mask", ComponentTypeName.Transform).gameObject
end

function leaguetea_view:on_view_init(data)
    self.data=data
    self.chaShuiPrompt.text = "茶水费需设定在" .. data.minteafee .. "%~" .. data.maxteafee .. "%之间"
    self:ShowTeaNum()
end

function leaguetea_view:ShowTeaNum()
    if self.teaNum == "" then
        self.teaNum = ModuleCache.PlayerPrefsManager.GetString("TeaNum", "5")
    end
    self.teaNumTxt.text = self.teaNum .. "%"
end

function leaguetea_view:ClickNumKeyBtn(obj)
    if string.len(self.teaNum) >= 2 or (obj.name=="0"and string.len(self.teaNum)==0 )then
        return
    end
    self.teaNum = self.teaNum .. obj.name
    self:ShowTeaNum()
end

function leaguetea_view:Delete()
    self.teaNum = ""
    self.teaNumTxt.text = ""
end

function leaguetea_view:Remove()
    self.teaNum = ""
    self.teaNumTxt.text = ""
end


function leaguetea_view:Confirm()
    local n=tonumber(self.teaNum)
    if not n or  n>self.data.maxteafee or n<self.data.minteafee then
        ModuleCache.ModuleManager.show_public_module("textprompt"):show_center_tips(self.chaShuiPrompt.text)
        return
    end
    ModuleCache.PlayerPrefsManager.SetString("TeaNum", self.teaNum)
    if self.data and self.data.onfinish then
        self.data.onfinish()
    end
    DOTweenTool.UICloseShake(self.root.transform,function()
        ModuleCache.ModuleManager.hide_module("public", "leaguetea")
      end,self.bgobj)
end


return leaguetea_view
