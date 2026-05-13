local ComponentTypeName = ModuleCache.ComponentTypeName
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local cuocardpath = "publictable/module/cuocard/cuo_card.prefab"

local cuocard = {}
cuocard.isinit = false

function cuocard:init( ... )
	if cuocard.isinit then
		return
	end
	cuocard.isinit = true
	cuocard.otherCamera = 
          GetComponentWithPath(UnityEngine.GameObject.Find("GameRoot"), "Game/UIRoot/OtherCamera", "UnityEngine.Camera")
     
    local asset = ModuleCache.ViewUtil.InitGameObject(cuocardpath, "cuo_card", cuocard.otherCamera.gameObject)
    asset.name = 'cuo_card'
    asset.transform.localPosition = Vector3.New(-5, -2.7, 11.5)
    asset.transform.localScale = Vector3.New(1, 1, 1)
    -- asset.transform.rotation = Vector3.New(0, 0, 0)
    ModuleCache.ComponentUtil.SafeSetActive(asset, false)
    cuocard.CreatCard = 
            ModuleCache.ComponentManager.GetComponent(asset, ComponentTypeName.CreatCard)
end

function cuocard:show( card_back, card_sp, finishcallback, isautojump)
	self.CreatCard.t = card_back
	self.CreatCard:Init()
	self.CreatCard:Begin(card_sp, function( ... )
        --翻牌结束
        cuocard:hide() 
        if finishcallback ~= nil then
        	finishcallback()
        end
	end, isautojump)
	self.CreatCard.gameObject:SetActive(true)
end

function cuocard:hide( ... )
	self.CreatCard.gameObject:SetActive(false)
    -- self.CreatCard:InitValue()
end


cuocard:init()
return cuocard