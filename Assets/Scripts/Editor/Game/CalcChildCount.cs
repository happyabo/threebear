using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;

public class CalcChildCount : Editor {

    [MenuItem(@"Selction/CalcChildCount &3")]
    public static void PrintChildCount()
    {
        Debug.Log(Selection.activeTransform.name);
        if (Selection.activeGameObject == null)
        {
            Debug.Log("未选中物体");
            return;
        }

        
        int nCount = RecuCalcChildCount(Selection.activeTransform);
        Debug.Log("子节点总计数量为: " + nCount);
    }

    private static int RecuCalcChildCount(Transform tran)
    {
        if (tran == null)
        {
            return 0;
        }
        int nCount = 0;
        for (int i = 0; i < tran.childCount; ++i)
        {
            nCount += RecuCalcChildCount(tran.GetChild(i));
            nCount++;
        }
        return nCount;
    }
}
