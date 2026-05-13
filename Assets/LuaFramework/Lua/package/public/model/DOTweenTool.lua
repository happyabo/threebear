DOTweenTool = {}

local DOTween = DG.Tweening.DOTween
local Sequence = DOTween.Sequence()
local Manager = require("manager.function_manager")
local GameObject=UnityEngine.GameObject
local ModuleCache = ModuleCache
local GetComponentWithPath = ModuleCache.ComponentManager.GetComponentWithPath
local ViewUtil = ModuleCache.ViewUtil

local ComponentUtil = ModuleCache.ComponentUtil


 function DOTweenTool.UIOpenShake(tsf,onfinish,bg)
    if tsf then
        if DOTweenTool.bgobj==nil then
            DOTweenTool.bgobj=ViewUtil.InitGameObject("public/module/public/animationbg.prefab", "AnimationBG", tsf.transform.parent.gameObject);
            ModuleCache.ComponentUtil.SafeSetActive(DOTweenTool.bgobj, false)
        end
         local rects= ComponentUtil.GetComponentsInChildren(tsf.gameObject, typeof(UnityEngine.UI.ScrollRect))

         for i=0,rects.Length - 1 do
            rects[i].enabled=false
         end


        if bg then
            DOTweenTool.bgobj.transform:SetParent(tsf.parent)
            local canvas=GetComponentWithPath(tsf.gameObject, "",
            "UnityEngine.Canvas")
            local bgcanvas=GetComponentWithPath(DOTweenTool.bgobj, "",
            "UnityEngine.Canvas")
            bgcanvas.sortingLayerName=canvas.sortingLayerName
            bgcanvas.sortingOrder=canvas.sortingOrder-1
            ModuleCache.ComponentUtil.SafeSetActive(bg, false)
            ModuleCache.ComponentUtil.SafeSetActive(DOTweenTool.bgobj, true)

        end


        tsf.localScale = Vector3.New(0, 0, 0)
        Sequence = DOTween.Sequence()
       -- Sequence:Append(tsf:DOScale(Vector3.New(1.04, 1.04, 1.04), 0.15))
       -- Sequence:Append(tsf:DOScale(Vector3.New(0.97, 0.97, 0.97), 0.08))
        Sequence:Append(tsf:DOScale(Vector3.New(1.02, 1.02, 1.02), 0.09))
        Sequence:Append(tsf:DOScale(Vector3.New(0.99, 0.99, 0.99), 0.1))
        Sequence:Append(tsf:DOScale(Vector3.New(1, 1, 1), 0.1))
        Sequence:OnComplete(
            function()
                if bg then
                    ModuleCache.ComponentUtil.SafeSetActive(DOTweenTool.bgobj, false)
                    ModuleCache.ComponentUtil.SafeSetActive(bg, true)
                 end

                 for i=0,rects.Length - 1 do
                    rects[i].enabled=true
                 end


                if onfinish then
                    onfinish()
                end
            end
        )
        

    end
end

function DOTweenTool.UICloseShake(tsf, onfinish,bg)
    if tsf then

        if DOTweenTool.bgobj==nil then
            DOTweenTool.bgobj=ViewUtil.InitGameObject("public/module/public/animationbg.prefab", "AnimationBG", tsf.transform.parent.gameObject);
            ModuleCache.ComponentUtil.SafeSetActive(DOTweenTool.bgobj, false)
        end

        if bg then
            DOTweenTool.bgobj.transform:SetParent(tsf.parent)
            local canvas=GetComponentWithPath(tsf.gameObject, "",
            "UnityEngine.Canvas")
            local bgcanvas=GetComponentWithPath(DOTweenTool.bgobj, "",
            "UnityEngine.Canvas")
            bgcanvas.sortingLayerName=canvas.sortingLayerName
            bgcanvas.sortingOrder=canvas.sortingOrder-1
            ModuleCache.ComponentUtil.SafeSetActive(bg, false)
            ModuleCache.ComponentUtil.SafeSetActive(DOTweenTool.bgobj, true)

        end

        tsf.localScale = Vector3.New(1, 1, 1)
        Sequence = DOTween.Sequence()
        Sequence:Append(tsf:DOScale(Vector3.New(0.98, 0.98, 0.98), 0.08))
        Sequence:Append(tsf:DOScale(Vector3.New(1.03, 1.03, 1.03), 0.1))
        Sequence:Append(tsf:DOScale(Vector3.New(0, 0, 0), 0.15))
        Sequence:OnComplete(
            function()
                if bg then
                    ModuleCache.ComponentUtil.SafeSetActive(DOTweenTool.bgobj, false)
                    ModuleCache.ComponentUtil.SafeSetActive(bg, true)
                 end
                if onfinish then
                    onfinish()
                end
            end
        )
    end
end

return DOTweenTool
