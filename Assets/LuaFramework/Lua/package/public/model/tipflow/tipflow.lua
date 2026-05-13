--[[
公用的跑马灯(老版本)
调用方式： 
1,tipflow = require("package.public.model.tipflow.tipflow.lua")()
2,tipflow:Init(_textGroup)  --_textGroup 是以前C#里面的 TextGroup数组

]]


local stringutil = require('util.string_util')
return function()
    
	local ModuleCache = ModuleCache
	local ComponentTypeName = ModuleCache.ComponentTypeName
	local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
    local GetComponent = ModuleCache.ComponentManager.GetComponent
	local CSmartTimer = ModuleCache.SmartTimer.instance
	local FunctionManager = ModuleCache.FunctionManager
	local Time = Time

	local tipflow = {}
	tipflow.TextGroup = nil--TipFlowTextGroup[]
	tipflow.mTextGroud_1 = nil--RectTransform
	tipflow.mTextGroud_2 = nil--RectTransform
	tipflow.width = 0
	tipflow.speed = 85
	tipflow.gameObject = nil

	function tipflow:Init( _textGroup )
		self.TextGroup = _textGroup
		if self.mTextGroud_1 == nil then
            self.mTextGroud_1 = GetComponent(
	     		self.TextGroup[1].gameObject, 
	     		ComponentTypeName.RectTransform
	     	)
        end

        if self.mTextGroud_2 == nil then
            self.mTextGroud_2 = GetComponent(
	     		self.TextGroup[2].gameObject, 
	     		ComponentTypeName.RectTransform
	     	)
        end
	end

	function tipflow:StartFlow( ... )
		self.mTextGroud_1.anchoredPosition = FunctionManager.Vector2(0, -3.2)
        self.mTextGroud_2.anchoredPosition = FunctionManager.Vector2(0, -3.2)

        if HallBroadcastQueues:getSize() > 0 then
            self.TextGroup[1]:Init(HallBroadcastQueues:dequeue())
        end

        self.gameObject:SetActive(true)

          
	end

	function tipflow:Start( _go )
		self.gameObject = _go
		self.width = GetComponent(
     		self.gameObject, 
     		ComponentTypeName.RectTransform
     	).sizeDelta.x
	end

	function tipflow:IsFlowing( ... )
		return self.TextGroup[1].bFlowing or self.TextGroup[2].bFlowing 
	end

	function tipflow:StopFlow( ... )
        self.gameObject:SetActive(false)

          
        self.mTextGroud_1.anchoredPosition = FunctionManager.Vector2(0, -3.2)
        self.mTextGroud_2.anchoredPosition = FunctionManager.Vector2(0, -3.2)
	end

	function tipflow:FixedUpdate()
        if self.TextGroup[1].bFlowing then
            if self.mTextGroud_1.anchoredPosition.x >= -10 then
                self.TextGroup[1].gameObject:SetActive(false)
                self.TextGroup[1].gameObject:SetActive(true)
            end
            
            local x = self.mTextGroud_1.anchoredPosition.x
            x = x - self.speed * Time.deltaTime

            if math.abs(x) > (self.mTextGroud_1.sizeDelta.x + 50) then
                if HallBroadcastQueues:getSize() > 0 and self.TextGroup[2].bFlowing == false then
                    self.TextGroup[2]:Init(HallBroadcastQueues:dequeue())
                end
            end

            if x < -(self.width + self.mTextGroud_1.sizeDelta.x) then
                x = 0
                self.TextGroup[1].bFlowing = false

                if self.TextGroup[2].bFlowing == false then
                    self:StopFlow()
                end
            end

            self.mTextGroud_1.anchoredPosition = FunctionManager.Vector2(x, -3.2)
        end

        if self.TextGroup[2].bFlowing then
            if self.mTextGroud_2.anchoredPosition.x >= -10 then
                self.TextGroup[2].gameObject:SetActive(false)
                self.TextGroup[2].gameObject:SetActive(true)
            end

            local x = self.mTextGroud_2.anchoredPosition.x
            x = x - self.speed  * Time.deltaTime


            if math.abs(x) > (self.mTextGroud_2.sizeDelta.x + 50) then
                if HallBroadcastQueues:getSize() > 0 and self.TextGroup[1].bFlowing == false then
                    self.TextGroup[1]:Init(HallBroadcastQueues:dequeue())
                end
            end

            if x < -(self.width + self.mTextGroud_2.sizeDelta.x) then
                x = 0
                self.TextGroup[2].bFlowing = false

                if self.TextGroup[1].bFlowing == false then
                    self:StopFlow()
                end
            end

            self.mTextGroud_2.anchoredPosition = FunctionManager.Vector2(x, -3.2)
        end
    end
    return tipflow
end