local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local roomatlasPath = "public/module/leagueroom/public_leagueroom.atlas"
local atlasPath = "public/module/recordpart/public_recordpart.atlas"
local Manager = require("manager.function_manager")
local stringutil = require('util.string_util')
local class = require('lib.middleclass')
local recodepart_majiang = class("recodepart_majiang")

recodepart_majiang.mjType = {}
recodepart_majiang.mjType[Game_Data.GameID.WZMJ] = "WZMJ"   --温州麻将
recodepart_majiang.mjType[Game_Data.GameID.YQMJ] = "YQMJ"

--创建item 并初始化
function recodepart_majiang:initialize(list, index, gametype)
    self.info = list
    self.index = index
    self.gametype = gametype
    self.root = ModuleCache.FunctionManager.InitGameObject("public/module/recordpart/playeritem_pdk.prefab", "playerItem_PDK", self.view.gamerecordParent)
    self.view:InitItemNormal(self.root, list, index)
    self:InitDetail()
    self.root.name = tostring(index)
end



--初始化具体的
function recodepart_majiang:InitDetail()
    self.btnDetail = GetComponentWithPath(self.root, "btnDetail", ComponentTypeName.Button)
    self.btnNormal = GetComponentWithPath(self.root, "btnNormal", ComponentTypeName.Button)
    self.objNormal = GetComponentWithPath(self.root, "normal", ComponentTypeName.Transform).gameObject
    self.objDetail = GetComponentWithPath(self.root, "detail", ComponentTypeName.Transform).gameObject

    --详细按钮
    self.btnDetail.onClick:RemoveAllListeners()
    self.btnDetail.onClick:AddListener(function()
        ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
        self:OnClickBtnDetail()
    end)

    --收回详细按钮
    self.btnNormal.onClick:RemoveAllListeners()
    self.btnNormal.onClick:AddListener(function()
        ModuleCache.SoundManager.play_sound("public", "public/sound/button.bytes", "button")
        self:OnClickBtnNormal()
    end)
end

--点击详细按钮事件
function recodepart_majiang:OnClickBtnDetail( )
    --Http请求获取详细信息
    local param = string.format("%s_%d",self.view.module.roomid, self.index)

    if self.isloadingdata then
        ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("数据加载中，请稍后再试")
        --return
    end

    self.isloadingdata=true

    --获取回放的文件
    Util.GetRestResult("gameroom.playlog/" .. param, nil, nil,"",function(ret)
        if ret == nil or ret == "" then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("请求过快，请稍后再试")
            return
        end
        local data = ModuleCache.Json.decode(ret)
        self.isloadingdata=false
        if data.error_info ~= nil then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips(data.error_info.message)
        else
            local msg = {}
            local path = BasicSettings.playlog_server .. data.logpath
            self.PlaybackParam = ModuleCache.Json.decode(data.controllorSettings)
            self:ShowPlayBack(path)
        end
    end)
end

--回放
function recodepart_majiang:ShowPlayBack(logPath)
    HelpFun.GetHttpTxt(logPath, function(issuccess, strRet)
        local isok = false
        if stringutil.IsNullOrEmpty(issuccess) or issuccess == "false" or stringutil.IsNullOrEmpty(strRet) then
            isok = false
        else
            if string.find(strRet, "error") or string.find(strRet, "Error") or string.find(strRet, "Exception") then
                isok = false
            else
                isok = true
            end
        end

        if not isok then
            ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("获取回放信息失败")
            return
        else
            local msgList = string.split(strRet, "|@_@|")
            if msgList == nil then
                ModuleCache.ModuleManager.show_public_module_textprompt():show_center_tips("解析回放信息失败")
                return
            else
                self:SetMjType()
                ModuleCache.FunctionManager.unpackLuaScript("package.majiang.module.table.table_module")

                --可能需要更新游戏
                local packagename = Game_Data.GamePackageName[self.gametype]
                local updateinfo = ModuleCache.PackageManager.new_get_app_package_update_info(packagename)
                if updateinfo ~= nil and #updateinfo > 0 then
                    ModuleCache.PackageManager.new_update_package_version(packagename, function()
                        local mjTable = ModuleCache.ModuleManager.show_module("majiang", "table")
                        local data = {}
                        data.msgList = msgList
                        data.PlaybackParam = self.PlaybackParam
                        mjTable:StartPlayback(data)
                    end)
                else
                    local mjTable = ModuleCache.ModuleManager.show_module("majiang", "table")
                    local data = {}
                    data.msgList = msgList
                    data.PlaybackParam = self.PlaybackParam
                    mjTable:StartPlayback(data)
                end
            end
        end
    end)
end

--设置麻将玩法
function recodepart_majiang:SetMjType()
    if self.mjType[self.gametype] then
        AppData.Game_Name = self.mjType[self.gametype]
    else
        UnityLogError("找不到对应的麻将玩法")
        AppData.Game_Name = "WZMJ"
    end
end

--收回详细按钮事件
function recodepart_majiang:OnClickBtnNormal( )
    self.btnDetail.gameObject:SetActive(true)
    self.btnNormal.gameObject:SetActive(false)
    self.objNormal.gameObject:SetActive(true)
    self.objDetail.gameObject:SetActive(false)

    --设置背景图尺寸 并重置列表
    self:SetSize(190)
end

--设置item尺寸
function recodepart_majiang:SetSize(value)
    local rTran = GetComponentWithPath(self.root, "", ComponentTypeName.RectTransform)
    local v2 = rTran.sizeDelta
    rTran.sizeDelta = UnityEngine.Vector2(v2.x, value)

    self.root.transform.parent.gameObject:SetActive(false)
    self.root.transform.parent.gameObject:SetActive(true)

end

function recodepart_majiang:GetRuleDec(jsonOp)
    local createRoom
    if self.gametype == Game_Data.GameID.WZMJ then  --温州麻将
        createRoom =require("package.public.module.leagueroom.leagueroom_wzmj")
    elseif self.gametype == Game_Data.GameID.YQMJ then  --乐清麻将
        createRoom =require("package.public.module.leagueroom.leagueroom_yqmj")
    end

    local data = ModuleCache.Json.decode(jsonOp)
    local str = createRoom.ChangeRuleDescForRecord(data)
    
    return str
end

return recodepart_majiang