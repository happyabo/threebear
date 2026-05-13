using System;
using UnityEngine;
using System.Collections;
using GameAsset;
using UnityEngine.UI;
using Object = UnityEngine.Object;
using DG.Tweening;

public static class ViewUtil
{

    public static TextAsset GetTextFromeAssetBundle(string assetBundlePath, string assetName)
    {
        var loadedAssetBundle = AssetBundleManager.instance.LoadAssetBundle(assetBundlePath);

        if (loadedAssetBundle == null)
        {

            return null;
        }
        TextAsset txt = null;

        try
        {

            txt = loadedAssetBundle.GetAsset<TextAsset>(assetName, false);

        }
        catch (System.Exception ex)
        {

            Debug.LogException(ex);
        }

        return txt;
    }

    public static Texture2D GetTexture2DFromeAssetBundle(string assetBundlePath, string assetName)
    {
        var loadedAssetBundle = AssetBundleManager.instance.LoadAssetBundle(assetBundlePath);
        if (loadedAssetBundle == null)
        {
            return null;
        }
        Texture2D sprite = null;
        try
        {
            sprite = loadedAssetBundle.GetAsset<Texture2D>(assetName, false);
        }
        catch (System.Exception ex)
        {
            Debug.LogException(ex);
        }
        return sprite;
    }

    public static Sprite GetSpriteFromeAssetBundle(string assetBundlePath, string assetName)
    {
        var loadedAssetBundle = AssetBundleManager.instance.LoadAssetBundle(assetBundlePath);
        if (loadedAssetBundle == null)
        {
            return null;
        }
        Sprite sprite = null;
        try
        {
            sprite = loadedAssetBundle.GetAsset<Sprite>(assetName, false);
        }
        catch (System.Exception ex)
        {
            Debug.LogException(ex);
        }
        return sprite;
    }

   public static Font GetFontFromAssetBundle(string assetBundlePath, string assetName)
   {
        var loadedAssetBundle = AssetBundleManager.instance.LoadAssetBundle(assetBundlePath);
        if (loadedAssetBundle == null)
        {
            return null;
        }
        Font font = null;
        try
        {
            font = loadedAssetBundle.GetAsset<Font>(assetName, false);
        }
        catch (System.Exception ex)
        {
            Debug.LogException(ex);
        }
        return font;
   }

    public static GameObject InitViewGameObject(string assetBundlePath, string assetName, int showLayer)
    {
        var loadedAssetBundle = AssetBundleManager.instance.LoadAssetBundle(assetBundlePath);
        GameObject go = Object.Instantiate(loadedAssetBundle.GetAsset<GameObject>(assetName, false));

        InitCanvas(go, showLayer);
    #if UNITY_EDITOR
         //UnityEditor.Selection.activeGameObject = go;
    #endif
        return go;
    }
    
    public static void InitViewGameObjectAsync(string assetBundlePath, string assetName, int showLayer, Action<GameObject> initedCallback)
    {   
        AssetBundleManager.instance.LoadAssetBundleAsync(assetBundlePath, assetName, x =>
        {
            x.GetAssetAsync<GameObject>(assetName, false, y =>
            {
                GameObject go = Object.Instantiate(y);
                InitCanvas(go, showLayer);
#if UNITY_EDITOR
                //UnityEditor.Selection.activeGameObject = go;
#endif
                if (initedCallback != null){
                    initedCallback(go);
                }
            });

        });
    }
    
    
    public static GameObject InitGameObject(string assetBundlePath, string assetName, GameObject parent)
    {
        var loadedAssetBundle = AssetBundleManager.instance.LoadAssetBundle(assetBundlePath);
        GameObject go = Object.Instantiate(loadedAssetBundle.GetAsset<GameObject>(assetName, false));

        if (!go)
        {
            Debug.LogError("实例化的物体为空");
            return null;
        }
        go.transform.SetParent(parent.transform, false);
        go.transform.localPosition = Vector3.zero;
#if UNITY_EDITOR
        //UnityEditor.Selection.activeGameObject = go;
#endif
        //go.transform.localScale = Vector3.one;
        //go.transform.localEulerAngles = Vector3.zero;

        return go;
    }

    //初始化牌桌
    public static GameObject InitTable(string assetBundlePath, string assetName)
    {
        var loadedAssetBundle = AssetBundleManager.instance.LoadAssetBundle(assetBundlePath);
        GameObject go = Object.Instantiate(loadedAssetBundle.GetAsset<GameObject>(assetName, false));
#if UNITY_EDITOR
        //UnityEditor.Selection.activeGameObject = go;
#endif
        return go;
    }

    public static void InitCanvas(GameObject viewGameObject, int showLayer)
    {
        string sortingLayerName = "";
        Transform parent = null;
        if (showLayer == 0)
        {
            sortingLayerName = "UILow";
            parent = GameRoot.instance.ui.canvasLow;
        }
        else if (showLayer == 1)
        {
            sortingLayerName = "UIMiddle";
            parent = GameRoot.instance.ui.canvasMiddle;
        }
        else if (showLayer == 2)
        {
            sortingLayerName = "UIHigh";
            parent = GameRoot.instance.ui.canvasHigh;
        }
        else if (showLayer == 3)
        {
            sortingLayerName = "UIHighest";
            parent = GameRoot.instance.ui.canvasHighest;
        }
        //DeviceManager.instance.ScreenSmartScaleWidth();
        RectTransform rectTransform = viewGameObject.GetComponent<RectTransform>();
        rectTransform.SetParentAndNormalize(parent);
        var canvas = viewGameObject.AddUniqueComponent<Canvas>();   //需要添加Canvas
        SetCanvasData(viewGameObject.transform, canvas);
        canvas.sortingLayerName = sortingLayerName;
        canvas.renderMode = RenderMode.WorldSpace;
        canvas.worldCamera = GameRoot.instance.ui.uiCamera;
        canvas.additionalShaderChannels = AdditionalCanvasShaderChannels.TexCoord1;//为了显示emoji表情,这里不能为none
        ParticleSystem[] ptc = viewGameObject.GetComponentsInChildren<ParticleSystem>(true);
        for (int i = 0; i < ptc.Length; i++)
        {
           Renderer rd = ptc[i].GetComponent<Renderer>();
            rd.sortingLayerName = canvas.sortingLayerName;
            rd.sortingOrder = canvas.sortingOrder + rd.sortingOrder;
        }

        rectTransform.sizeDelta = GameRoot.instance.ui.canvasSizeDelta;
        viewGameObject.AddUniqueComponent<GraphicRaycaster>();
    }

    public static void SetCanvasData(Transform viewTransform, Canvas canvas)
    {
        int index = viewTransform.GetSiblingIndex();

        while (index > 0)
        {
            //不直接使用SiblingIndex是因为前面的View有可能会销毁，打乱了Canvas的排序
            var canvasTmp = viewTransform.parent.GetChild(--index).GetComponent<Canvas>();
            if (canvasTmp != null && canvasTmp.gameObject.activeSelf)
            {
                canvas.sortingOrder = canvasTmp.sortingOrder + 10;
                viewTransform.GetComponent<RectTransform>().transform.SetZ(canvas.sortingOrder * 20);
                return;
            }
        }
        canvas.sortingOrder = 0;
    }

    public static void ShowTop(GameObject viewGameObject)
    {
        viewGameObject.transform.SetAsLastSibling();
        SetCanvasData(viewGameObject.transform, viewGameObject.GetComponent<Canvas>());
        if (!viewGameObject.activeSelf) {
            viewGameObject.SetActive(true);
        }
    }

    public static void DestroyChilds(GameObject obj)
    {
        for (int i = obj.transform.childCount - 1; i >= 0; --i)
        {
            if (Application.isPlaying)
                GameObject.Destroy(obj.transform.GetChild(i).gameObject);
            else
                GameObject.DestroyImmediate(obj.transform.GetChild(i).gameObject);
        }
    }

    public static GameObject AddChild(GameObject parent, GameObject perfab, string name = "")
    {
        GameObject go = UnityEngine.Object.Instantiate(perfab) as GameObject;
        if (go != null && parent != null)
        {
            if (!string.IsNullOrEmpty(name)) go.name = name;
            Transform t = go.transform;
            t.parent = parent.transform;
            t.localPosition = Vector3.zero;
            t.localRotation = Quaternion.identity;
            t.localScale = Vector3.one;
            go.layer = parent.layer;
        }
        return go;
    }

    public static Tweener DOAnchorPos(RectTransform target, Vector2 endValue, float duration, bool snapping = false)
    {
        return target.DOAnchorPos(endValue, duration, snapping);
    }

    //重新设置Canvas的排序和粒子效果的排序
    static void BaseOverrideSortingCanvas()
    {

    }


}
