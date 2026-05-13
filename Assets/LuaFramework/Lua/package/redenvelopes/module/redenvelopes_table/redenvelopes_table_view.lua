




local ModuleCache = ModuleCache
local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local CSmartTimer = ModuleCache.SmartTimer.instance
local class = require("lib.middleclass")
local View = require("core.mvvm.view_base")
local RedEnvelopesTableView = class('redEnvelopesTableView', View)
local Manager = require("manager.function_manager")
local iconAtlasPath = "redenvelopes/module/table/redenvelopes_tableexpression.atlas"
local redEnvelopesAtlasPaht = "redenvelopes/module/table/redenvelopes_table.atlas"
local RedEnvelopes_Static_Data = require('package.RedEnvelopes.model.redenvelopes_static_data')
local string = string

function RedEnvelopesTableView:initialize(...)
    View.initialize(self, "redenvelopes/module/table/redenvelopes_table.prefab", "RedEnvelopes_Table", 0)
    self.titleText = GetComponentWithPath(self.root, "top_bg/title", ComponentTypeName.Text)
    self.topTipText = GetComponentWithPath(self.root, "top_bg/recharge_bg/opt_tip", ComponentTypeName.Text)
    self.rechargeText = GetComponentWithPath(self.root, "top_bg/recharge_bg/recharge", ComponentTypeName.Text)

    self.MainPanel =  GetComponentWithPath(self.root, "main_bg", ComponentTypeName.RectTransform)
    self.backButton = GetComponentWithPath(self.root, "top_bg/btn_back", ComponentTypeName.Transform).gameObject
    self.moreButton = GetComponentWithPath(self.root, "top_bg/recharge_bg/ver_layout/btn_more", ComponentTypeName.Transform).gameObject
    self.rechargeButton = GetComponentWithPath(self.root, "top_bg/recharge_bg/ver_layout/btn_recharge", ComponentTypeName.Transform).gameObject
    self.boxButton = GetComponentWithPath(self.root, "top_bg/recharge_bg/ver_layout/btn_box", ComponentTypeName.Transform).gameObject
    self.recodeButton = GetComponentWithPath(self.root, "top_bg/recharge_bg/ver_layout/btn_recode", ComponentTypeName.Transform).gameObject
    self.shareButton = GetComponentWithPath(self.root, "top_bg/recharge_bg/ver_layout/btn_share", ComponentTypeName.Transform).gameObject
    self.newMsgTipButton = GetComponentWithPath(self.root, "main_bg/BtnNewMsgTip", ComponentTypeName.Transform).gameObject

    self.BottomPanel = GetComponentWithPath(self.root, "bottom_bg", ComponentTypeName.RectTransform)
    self.touButton =  GetComponentWithPath(self.root, "bottom_bg/btn_tou", ComponentTypeName.Button)
    self.jingButton =  GetComponentWithPath(self.root, "bottom_bg/btn_jing", ComponentTypeName.Button)
    self.xiaButton =  GetComponentWithPath(self.root, "bottom_bg/btn_xia", ComponentTypeName.Button)
    self.redButton =  GetComponentWithPath(self.root, "bottom_bg/btn_red", ComponentTypeName.Button)
    self.messageEditRT = GetComponentWithPath(self.root, "bottom_bg/edit", ComponentTypeName.RectTransform)
    self.messageEditText =  GetComponentWithPath(self.root, "bottom_bg/edit/Text", ComponentTypeName.Text)
    self.expressionToggle =  GetComponentWithPath(self.root, "bottom_bg/edit/Toggle", ComponentTypeName.Toggle)
    self.expressionSendButton =  GetComponentWithPath(self.root, "bottom_bg/btn_send", ComponentTypeName.Transform).gameObject
    self.expressionParent = GetComponentWithPath(self.root, "bottom_bg/expression_bg", ComponentTypeName.Transform).gameObject

    self.morePartObj = GetComponentWithPath(self.root, "more_bottom_bg", ComponentTypeName.Transform).gameObject
    self.playerNumberButton = GetComponentWithPath(self.root, "more_bottom_bg/btn_room_member", ComponentTypeName.Transform).gameObject
    self.ruleButton = GetComponentWithPath(self.root, "more_bottom_bg/btn_game_info", ComponentTypeName.Transform).gameObject
    self.morePanelCloseButton = GetComponentWithPath(self.root, "more_bottom_bg/btn_close", ComponentTypeName.Transform).gameObject

    self.LoopVerticalScrollRect = GetComponentWithPath(self.root, "main_bg/ScrollView", ComponentTypeName.LoopVerticalScrollRect)
    self.REMessageContentParent = GetComponentWithPath(self.root, "main_bg/ScrollView/Viewport/Content", ComponentTypeName.Transform).gameObject
    self.RESystemMessagePrefab = GetComponentWithPath(self.root, "main_bg/pre/RESystemMessagePrefab", ComponentTypeName.Transform).gameObject
    self.RENormalMessageMePrefab = GetComponentWithPath(self.root, "main_bg/pre/RENormalMessageMePrefab", ComponentTypeName.Transform).gameObject
    self.RENormalMessagePrefab =  GetComponentWithPath(self.root, "main_bg/pre/RENormalMessagePrefab", ComponentTypeName.Transform).gameObject
    self.RERedTipMessagePrefab =  GetComponentWithPath(self.root, "main_bg/pre/RERedTipMessagePrefab", ComponentTypeName.Transform).gameObject
    self.RERedMessagePrefab =  GetComponentWithPath(self.root, "main_bg/pre/RERedMessagePrefab", ComponentTypeName.Transform).gameObject
    self.RERedMessageMePrefab =  GetComponentWithPath(self.root, "main_bg/pre/RERedMessageMePrefab", ComponentTypeName.Transform).gameObject

    self.messageList = {}

    self.messageEditStr = ""

    self:ShowEditPos()
    self:ShowMsgButton(false)
    self:InitPrefabWidth()
    self:InitEvent()
    self:ShowMorePart(false)
end


function RedEnvelopesTableView:InitEvent()
    self.expressionToggle.onValueChanged:AddListener(
        function(state)
            self:OnExpressionToggle(state)
        end)
    
    
end

function RedEnvelopesTableView:ShowMorePart(isShow )
    ModuleCache.ComponentUtil.SafeSetActive(self.morePartObj, isShow)
end

function RedEnvelopesTableView:OnExpressionToggle(state)
    if state == true then
        self.BottomPanel.anchoredPosition = Vector2.New(0, 0)
    else
        self.BottomPanel.anchoredPosition = Vector2.New(0, -305)
    end
    self:ShowMainPos(state)
end

function RedEnvelopesTableView:ShowMainPos(move)
    self.MainPanel.offsetMin = Vector2.New(0, move and 380 or 94)
    self:RefillCellsFromEnd()
    self:ShowMsgButton(false)
end

function RedEnvelopesTableView:ShowEditPos( )
    if self.messageEditText.text == nil or self.messageEditText.text == "" then
        self.messageEditRT.offsetMax = Vector2.New(-9, self.messageEditRT.offsetMax.y)
        ModuleCache.ComponentUtil.SafeSetActive(self.expressionSendButton, false)
    else
        self.messageEditRT.offsetMax = Vector2.New(-100, self.messageEditRT.offsetMax.y)
        ModuleCache.ComponentUtil.SafeSetActive(self.expressionSendButton, true)
    end
end

function RedEnvelopesTableView:ShowMsgButton( isShow)
    ModuleCache.ComponentUtil.SafeSetActive(self.newMsgTipButton, isShow)
end


function RedEnvelopesTableView:ShowExpressionText(str)
    self.messageEditText.text =  self.messageEditText.text .. RedEnvelopes_Static_Data.REExpression[str] 
    self.messageEditStr =  self.messageEditStr .. RedEnvelopes_Static_Data.REExpression[str] .. "|"
   
end

function RedEnvelopesTableView:DeleteExpression( )
    if self.messageEditText.text ~= nil or self.messageEditText.text ~= "" then
        local strArr = string.split(self.messageEditStr, "|")
        self.messageEditText.text = ""
        self.messageEditStr  = ""
        for i = 1, #strArr - 2  do
            self.messageEditText.text =  self.messageEditText.text .. strArr[i]
            self.messageEditStr =  self.messageEditStr .. strArr[i] .. "|"
        end
    end
end

function RedEnvelopesTableView:ClearExpression( )
    self.messageEditText.text = ""
    self.messageEditStr = ""
    self:ShowEditPos()
    self.expressionToggle.isOn = false
end

function RedEnvelopesTableView:InitPrefabWidth( )
    local rootRectTransform = ModuleCache.ComponentManager.GetComponent(self.root, ComponentTypeName.RectTransform)
    self:SetLayElemnt(self.RESystemMessagePrefab, rootRectTransform.sizeDelta.x)
    self:SetLayElemnt(self.RENormalMessageMePrefab, rootRectTransform.sizeDelta.x)
    self:SetLayElemnt(self.RENormalMessagePrefab, rootRectTransform.sizeDelta.x)
    self:SetLayElemnt(self.RERedMessagePrefab, rootRectTransform.sizeDelta.x)
    self:SetLayElemnt(self.RERedMessageMePrefab, rootRectTransform.sizeDelta.x)
    self:SetLayElemnt(self.RERedTipMessagePrefab, rootRectTransform.sizeDelta.x)
end

function RedEnvelopesTableView:SetLayElemnt(obj, width)
    local layoutElement = ModuleCache.ComponentManager.GetComponent(obj, ComponentTypeName.LayoutElement)
    if layoutElement ~= nil then
        layoutElement.minWidth = width
    end
end

function RedEnvelopesTableView:RefillCellsFromEnd()
    table.clear(self.messageList)
	self.LoopVerticalScrollRect:RefillCellsFromEnd(0)
end

function RedEnvelopesTableView:ShowTitle(info)
    self.titleText.text = info
end

function RedEnvelopesTableView:ShowTip(info)
    self.topTipText.text = info
end

function RedEnvelopesTableView:ShowRechar(info )
    self.rechargeText.text = info
end


function RedEnvelopesTableView:ShowMessage(data, pos)
    local RectTransform = nil
    if data.msgType == RedEnvelopes_Static_Data.ShowMessage_Type.SystemText then
        RectTransform = self:ShowSystemMessage(data.msg, pos)
    elseif data.msgType == RedEnvelopes_Static_Data.ShowMessage_Type.HBTextMessage then
        --本人
        if data.msg.uid == Const.Username then
            RectTransform = self:ShowHBTextMessageMe(data.msg, pos)
        else
            RectTransform = self:ShowHBTextMessage(data.msg, pos)
        end
    elseif data.msgType == RedEnvelopes_Static_Data.ShowMessage_Type.HBTake then
        RectTransform = self:ShowHBTakeMessage(data.msg, pos)
    elseif data.msgType == RedEnvelopes_Static_Data.ShowMessage_Type.HBHongBao then
        RectTransform = self:ShowHBHongBaoMeaasge(data.msg, pos, false)
    elseif data.msgType == RedEnvelopes_Static_Data.ShowMessage_Type.CLHongBao then
        --本人
        if data.msg.ud == Const.Username then
            RectTransform = self:ShowHBHongBaoMeMeaasge(data.msg, pos)
        else
            RectTransform = self:ShowHBHongBaoMeaasge(data.msg, pos, true)
        end
    end

    return RectTransform
end


--显示自己发的红包
function RedEnvelopesTableView:ShowHBHongBaoMeMeaasge(msg, pos )
    local temp = ModuleCache.ComponentUtil.InstantiateLocal(self.RERedMessageMePrefab, self.REMessageContentParent)
    if temp ~= nil then
        temp.name = tostring(pos)
        self.messageList[pos] = temp
        local nameText = GetComponentWithPath(temp, "top_layout/nickname", ComponentTypeName.Text)
        nameText.text = msg.un

        local idText = GetComponentWithPath(temp, "btn_red/id", ComponentTypeName.Text)
        idText.text = msg.ri
        
        --头像
        if msg.a ~= nil and msg.a ~= ''  then
          local headImage = GetComponentWithPath(temp, "head", ComponentTypeName.Image)
          HelpFun.DownLoadAndSetImage(msg.a, headImage)
        end

        local bkImage = GetComponentWithPath(temp, "btn_red", ComponentTypeName.Image)
        if msg.alreadyClick then
            bkImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(redEnvelopesAtlasPaht, "red_packet_bg_opened")
        end
        --
        if msg.d ~= nil and msg.d ~= '' then
            local descText = GetComponentWithPath(temp, "btn_red/desc", ComponentTypeName.Text)
            descText.text = msg.d
        end

        ModuleCache.ComponentUtil.SafeSetActive(temp, true)
        return ModuleCache.ComponentManager.GetComponent(temp, ComponentTypeName.RectTransform)
    end
end

--显示红包
function RedEnvelopesTableView:ShowHBHongBaoMeaasge(msg, pos, isPlayer )
    local temp = ModuleCache.ComponentUtil.InstantiateLocal(self.RERedMessagePrefab, self.REMessageContentParent)
    if temp ~= nil then
        temp.name = tostring(pos)
        self.messageList[pos] = temp
        local nameText = GetComponentWithPath(temp, "top_layout/nickname", ComponentTypeName.Text)
        nameText.text = msg.un

        local idText = GetComponentWithPath(temp, "btn_red/id", ComponentTypeName.Text)
        idText.text = msg.ri

        --头像
       
        if type(msg.a) ~= "userdata" and msg.a ~= "" and msg.a then
          local headImage = GetComponentWithPath(temp, "head", ComponentTypeName.Image)
          HelpFun.DownLoadAndSetImage(msg.a, headImage)
        end

        --
        if type(msg.d) ~= "userdata" and msg.d ~= nil and msg.d ~= '' then
            local descText = GetComponentWithPath(temp, "btn_red/desc", ComponentTypeName.Text)
            descText.text = msg.d
        end

        --是否是官方
        if msg.io ~= nil  then
            local IsOfficer = GetComponentWithPath(temp, "top_layout/offcial", ComponentTypeName.Transform).gameObject

            ModuleCache.ComponentUtil.SafeSetActive(IsOfficer, msg.io)
            local nameRect =  GetComponentWithPath(temp, "top_layout/nickname", ComponentTypeName.RectTransform)
            if msg.io == true then
                nameRect.anchoredPosition =  Vector2.New(66, -5)
            else
                nameRect.anchoredPosition =  Vector2.New(6, -5)
            end
        end

        local bkImage = GetComponentWithPath(temp, "btn_red", ComponentTypeName.Image)
        if (Const.gameType == 1401 and isPlayer == true) or msg.alreadyClick then
            local info = GetComponentWithPath(temp, "btn_red/info", ComponentTypeName.Text)
            info.text = "查看详情"
            bkImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(redEnvelopesAtlasPaht, "red_packet_bg_opened")
        else
            bkImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(redEnvelopesAtlasPaht, "red_packet_bg_1")
        end
        
        ModuleCache.ComponentUtil.SafeSetActive(temp, true)
        return ModuleCache.ComponentManager.GetComponent(temp, ComponentTypeName.RectTransform)
    end
end



--显示领取红包信息
function RedEnvelopesTableView:ShowHBTakeMessage(msg, pos)
    local temp = ModuleCache.ComponentUtil.InstantiateLocal(self.RERedTipMessagePrefab, self.REMessageContentParent)
    if temp ~= nil then
        temp.name = tostring(pos)
        self.messageList[pos] = temp
        local showText = GetComponentWithPath(temp, "bg/text", ComponentTypeName.Text)
        showText.text = msg.t
        local redFlag = GetComponentWithPath(temp, "Image", ComponentTypeName.RectTransform)
        redFlag.anchoredPosition = Vector2.New(-(showText.preferredWidth / 2 + 17),  0)
        ModuleCache.ComponentUtil.SafeSetActive(temp, true)
        return ModuleCache.ComponentManager.GetComponent(temp, ComponentTypeName.RectTransform)
    end
end

--显示系统消息
function RedEnvelopesTableView:ShowSystemMessage(msg, pos)
    local temp = ModuleCache.ComponentUtil.InstantiateLocal(self.RESystemMessagePrefab, self.REMessageContentParent)
    if temp ~= nil then
        temp.name = tostring(pos)
        self.messageList[pos] = temp
        local showText = GetComponentWithPath(temp, "bg/text", ComponentTypeName.Text)
        showText.text = msg.t
        ModuleCache.ComponentUtil.SafeSetActive(temp, true)
        return ModuleCache.ComponentManager.GetComponent(temp, ComponentTypeName.RectTransform)
    end

    return nil
end

--显示其他玩家和系统的正常通知
function RedEnvelopesTableView:ShowHBTextMessage(msg, pos)
    
    local temp = ModuleCache.ComponentUtil.InstantiateLocal(self.RENormalMessagePrefab, self.REMessageContentParent)
    if temp ~= nil then
        ModuleCache.ComponentUtil.SafeSetActive(temp, true)
        self.messageList[pos] = temp
        temp.name = tostring(pos)
        --名字
        local nameText = GetComponentWithPath(temp, "nickname", ComponentTypeName.Text)
        nameText.text = msg.un

        --头像
        local headImage = GetComponentWithPath(temp, "head", ComponentTypeName.Image)
        if msg.a ~= nil and msg.a ~= '' and msg.io == false then
            HelpFun.DownLoadAndSetImage(msg.a, headImage)
        end

        --官方标志
        local IsOfficer = GetComponentWithPath(temp, "offcial", ComponentTypeName.Transform).gameObject
        ModuleCache.ComponentUtil.SafeSetActive(IsOfficer, msg.io)
        local nameRect =  GetComponentWithPath(temp, "nickname", ComponentTypeName.RectTransform)
        if msg.io == true then
            nameRect.anchoredPosition =  Vector2.New(210, -19)
        else
            nameRect.anchoredPosition =  Vector2.New(148, -19)
        end

        local textParent =  GetComponentWithPath(temp, "content", ComponentTypeName.Transform).gameObject
        local rectSet =  GetComponentWithPath(temp, "content", ComponentTypeName.RectTransform)
        local expressionParent = GetComponentWithPath(temp, "content_expression", ComponentTypeName.Transform).gameObject
        local layoutElement = ModuleCache.ComponentManager.GetComponent(temp, ComponentTypeName.LayoutElement)

        if string.find(msg.t, '|#_&111|') then
            ModuleCache.ComponentUtil.SafeSetActive(textParent, true)
            ModuleCache.ComponentUtil.SafeSetActive(expressionParent, false)
            local msgText = GetComponentWithPath(textParent, "text", ComponentTypeName.Text)
            local touText = GetComponentWithPath(temp, "content_tou/text", ComponentTypeName.Text)
            local showText = string.gsub( msg.t, "|#_&111|", "\n" )
            showText = string.gsub( showText, "|#_&112|", "\t" )
           
            msgText.text = showText
            
            rectSet.sizeDelta = Vector2.New(485, msgText.preferredHeight +30)
            local msgRect = ModuleCache.ComponentManager.GetComponent(textParent, ComponentTypeName.RectTransform)

            layoutElement.minHeight =  msgText.preferredHeight + 120


            local strArr = string.split(msg.t, "|#_&111|")
            touText.text = strArr[1]

            local content_list = GetComponentWithPath(temp, "content_list", ComponentTypeName.RectTransform)
            content_list.anchoredPosition = content_list.anchoredPosition - Vector2.New(0, touText.preferredHeight)

            local item =  GetComponentWithPath(temp, "content_list/item", ComponentTypeName.Transform).gameObject
            local itemParent = GetComponentWithPath(temp, "content_list/list_parent", ComponentTypeName.Transform).gameObject
            local moreBtn = GetComponentWithPath(temp, "content_list/moreBtn", ComponentTypeName.Transform).gameObject
            for i = 2, #strArr - 1 do
                 if strArr[i] == "morebutton" then
                    local moreObj =  ModuleCache.ComponentUtil.InstantiateLocal(moreBtn, itemParent)
                    moreObj.name = "moreBtn"
                    ModuleCache.ComponentUtil.SafeSetActive(moreObj, true)
                else
                    local itemObj =  ModuleCache.ComponentUtil.InstantiateLocal(item, itemParent)
                    ModuleCache.ComponentUtil.SafeSetActive(itemObj, true)
 
                    local scoreArr = string.split(strArr[i], "|#_&112|")

                    local isAuto = false
                    if #scoreArr >= 2 then
                        if scoreArr[1] == "-" and scoreArr[2] == "-" then
                            isAuto = true
                        end
                    end

                    if isAuto == false then
                        local playerNameText = GetComponentWithPath(itemObj, "nickname", ComponentTypeName.Text)
                        playerNameText.text = scoreArr[1]

                        local textItem = GetComponentWithPath(itemObj, "score", ComponentTypeName.Transform).gameObject
                        local textItemParent = GetComponentWithPath(itemObj, "score_parent", ComponentTypeName.Transform).gameObject

                        local scoreCount = 0
                        for j = 2, #scoreArr do
                            if scoreArr[j] ~= nil and scoreArr[j] ~= "" then
                                local scoreObj = ModuleCache.ComponentUtil.InstantiateLocal(textItem, textItemParent)
                                local tempSocreText = ModuleCache.ComponentManager.GetComponent(scoreObj, ComponentTypeName.Text)
                                tempSocreText.text = scoreArr[j]
                                scoreCount = scoreCount + 1
                            end
                        end

                        local group = ModuleCache.ComponentManager.GetComponent(textItemParent, ComponentTypeName.GridLayoutGroup)
                        local ItemParentRect = ModuleCache.ComponentManager.GetComponent(textItemParent, ComponentTypeName.RectTransform)
                        group.cellSize = Vector2.New(ItemParentRect.sizeDelta.x / scoreCount, group.cellSize.y)
                    else
                        local playerNameText = GetComponentWithPath(itemObj, "Text", ComponentTypeName.Text)
                        playerNameText.text = "-----------------------------------------------"
                    end
            
                end
            end


          elseif string.find(msg.t, '|') then
            local strArr = string.split(msg.t, '|')
            strArr[#strArr] = nil
            ModuleCache.ComponentUtil.SafeSetActive(textParent, false)
            ModuleCache.ComponentUtil.SafeSetActive(expressionParent, true)
            local GridLayoutGroup = ModuleCache.ComponentManager.GetComponent(expressionParent, ComponentTypeName.GridLayoutGroup)
            GridLayoutGroup.constraintCount = #strArr > 12 and 12 or #strArr
            local expressionImage = GetComponentWithPath(temp, "content_expression/Image", ComponentTypeName.Transform).gameObject
            for i = 1, #strArr do
                if i <= 12 and strArr[i] then
                    local currentImageObj = expressionImage
                    if i > 1 then
                        currentImageObj = ModuleCache.ComponentUtil.InstantiateLocal(expressionImage, expressionParent)
                    end
                    local expression = ModuleCache.ComponentManager.GetComponent(currentImageObj, ComponentTypeName.Image)
                    expression.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(iconAtlasPath, "ee_" .. self:GetExpressionKey(strArr[i]))
                end
            end

            local count =  math.ceil(#strArr / 12)
            --HelpFun.LogMain("count " .. count)
            layoutElement.minHeight = count * 35 + 100
        else
            ModuleCache.ComponentUtil.SafeSetActive(textParent, true)
            ModuleCache.ComponentUtil.SafeSetActive(expressionParent, false)
            local msgText = GetComponentWithPath(textParent, "text", ComponentTypeName.Text)
            msgText.text = msg.t
           
            local rectSet =  GetComponentWithPath(temp, "content", ComponentTypeName.RectTransform)
            rectSet.sizeDelta = Vector2.New(msgText.preferredWidth + 50, msgText.preferredHeight +30)
            local msgRect = ModuleCache.ComponentManager.GetComponent(textParent, ComponentTypeName.RectTransform)
            layoutElement.minHeight =  msgText.preferredHeight + 100

        end
        return ModuleCache.ComponentManager.GetComponent(temp, ComponentTypeName.RectTransform)
    end
end

--显示个人正常信息
function RedEnvelopesTableView:ShowHBTextMessageMe(msg, pos)
    local temp = ModuleCache.ComponentUtil.InstantiateLocal(self.RENormalMessageMePrefab, self.REMessageContentParent)
    if temp ~= nil then
        temp.name = tostring(pos)
        self.messageList[pos] = temp
        local nameText = GetComponentWithPath(temp, "nickname", ComponentTypeName.Text)
        nameText.text = msg.un

        local headImage = GetComponentWithPath(temp, "head", ComponentTypeName.Image)

        if msg.a and msg.a ~= '' then
            HelpFun.DownLoadAndSetImage(msg.a, headImage)
        end

        local textParent =  GetComponentWithPath(temp, "content", ComponentTypeName.Transform).gameObject
        local expressionParent = GetComponentWithPath(temp, "content_expression", ComponentTypeName.Transform).gameObject
        local layoutElement = ModuleCache.ComponentManager.GetComponent(temp, ComponentTypeName.LayoutElement)
        local strArr = string.split(msg.t, '|')
        if #strArr > 1 then --表情
            strArr[#strArr] = nil
            ModuleCache.ComponentUtil.SafeSetActive(textParent, false)
            ModuleCache.ComponentUtil.SafeSetActive(expressionParent, true)
            local GridLayoutGroup = ModuleCache.ComponentManager.GetComponent(expressionParent, ComponentTypeName.GridLayoutGroup)
            GridLayoutGroup.constraintCount = #strArr > 12 and 12 or #strArr
            local expressionImage = GetComponentWithPath(temp, "content_expression/Image", ComponentTypeName.Transform).gameObject
            for i = 1, #strArr  do
                if i <= 12 and strArr[i] then
                    local currentImageObj = expressionImage
                    if i > 1 then
                        currentImageObj = ModuleCache.ComponentUtil.InstantiateLocal(expressionImage, expressionParent)
                    end
                    local expression = ModuleCache.ComponentManager.GetComponent(currentImageObj, ComponentTypeName.Image)
                    expression.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(iconAtlasPath, "ee_" .. self:GetExpressionKey(strArr[i]))
                end
            end
            local count =  math.ceil(#strArr / 12)
            --HelpFun.LogMain("count " .. count)
            layoutElement.minHeight = count * 35 + 100
        else
            ModuleCache.ComponentUtil.SafeSetActive(textParent, true)
            ModuleCache.ComponentUtil.SafeSetActive(expressionParent, false)
            local msgText = GetComponentWithPath(textParent, "content", ComponentTypeName.Text)
            msgText.text = msg.t

            local rectSet =  GetComponentWithPath(temp, "content", ComponentTypeName.RectTransform)
            rectSet.sizeDelta = Vector2.New(msgText.preferredWidth + 50, msgText.preferredHeight +30)
            local msgRect = ModuleCache.ComponentManager.GetComponent(textParent, ComponentTypeName.RectTransform)
            layoutElement.minHeight =  msgText.preferredHeight + 100
        end
            
        ModuleCache.ComponentUtil.SafeSetActive(temp, true)
        return ModuleCache.ComponentManager.GetComponent(temp, ComponentTypeName.RectTransform)
    end
end

--显示红包状态
function RedEnvelopesTableView:ShowRedState(pos)
    local temp = self.messageList[pos]
    if temp ~= nil then
        local bkImage = GetComponentWithPath(temp, "btn_red", ComponentTypeName.Image)
        if bkImage then
            bkImage.sprite = ModuleCache.ViewUtil.GetSpriteFromeAssetBundle(redEnvelopesAtlasPaht, "red_packet_bg_opened")
        end
    end
end

--
function RedEnvelopesTableView:GetExpressionKey(expression)
    for k, v in pairs(RedEnvelopes_Static_Data.REExpression) do
        if v == expression then
            return k
        end
    end
    return '1'
end


--显示按钮状态
function RedEnvelopesTableView:ShowButoonStates(HBShowButtons)
    local count = 0

    --投注按钮
    if HBShowButtons.sb == -1 then
        ModuleCache.ComponentUtil.SafeSetActive(self.touButton.gameObject, false)
    elseif HBShowButtons.sb == 0 then
        count = count + 1
        self.touButton.interactable = false
        ModuleCache.ComponentUtil.SafeSetActive(self.touButton.gameObject, true)
    elseif HBShowButtons.sb == 1 then
        count = count + 1
        self.touButton.interactable = true
        ModuleCache.ComponentUtil.SafeSetActive(self.touButton.gameObject, true)
    end
        
    --竟庄按钮
    if HBShowButtons.sa == -1 then
        ModuleCache.ComponentUtil.SafeSetActive(self.jingButton.gameObject, false)
    elseif HBShowButtons.sa == 0 then
        count = count + 1
        self.jingButton.interactable = false
        ModuleCache.ComponentUtil.SafeSetActive(self.jingButton.gameObject, true)
    elseif HBShowButtons.sa == 1 then
        count = count + 1
        self.jingButton.interactable = true
        ModuleCache.ComponentUtil.SafeSetActive(self.jingButton.gameObject, true)
    end

            
    --下注按钮
    if HBShowButtons.slb == -1 then
        ModuleCache.ComponentUtil.SafeSetActive(self.xiaButton.gameObject, false)
    elseif HBShowButtons.slb == 0 then
        count = count + 1
        self.xiaButton.interactable = false
        ModuleCache.ComponentUtil.SafeSetActive(self.xiaButton.gameObject, true)
    elseif HBShowButtons.slb == 1 then
        count = count + 1
        self.xiaButton.interactable = true
        ModuleCache.ComponentUtil.SafeSetActive(self.xiaButton.gameObject, true)
    end

    --红包按钮
    if HBShowButtons.sshb == -1 then
        ModuleCache.ComponentUtil.SafeSetActive(self.redButton.gameObject, false)
    elseif HBShowButtons.sshb == 0 then
        count = count + 1
        self.redButton.interactable = false
        ModuleCache.ComponentUtil.SafeSetActive(self.redButton.gameObject, true)
    elseif HBShowButtons.sshb == 1 then
        count = count + 1
        self.redButton.interactable = true
        ModuleCache.ComponentUtil.SafeSetActive(self.redButton.gameObject, true)
    end



    if count == 0 then
        self.messageEditRT.offsetMin = Vector2.New(10, self.messageEditRT.offsetMin.y)
    elseif count == 1 then
        self.messageEditRT.offsetMin = Vector2.New(110, self.messageEditRT.offsetMin.y)
    else
        self.messageEditRT.offsetMin = Vector2.New(200, self.messageEditRT.offsetMin.y)
    end
    
end

return  RedEnvelopesTableView