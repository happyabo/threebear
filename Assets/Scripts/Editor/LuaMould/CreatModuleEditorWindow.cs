

using System;
using UnityEngine;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using UnityEditor.SceneManagement;
using UnityEngine.SceneManagement;
using System.Threading;
using System.Collections;
using System.Text;
#if UNITY_EDITOR
using UnityEditor;
#endif
using Debug = UnityEngine.Debug;
using UnityEngine.UI;

public class CreatModuleEditorWindow : EditorWindow
{
    public static CreatModuleEditorWindow instance;


    [MenuItem("Lua/快捷生成Module")]
    public static void Init()
    {
        instance = GetWindow<CreatModuleEditorWindow>("CreatModuleEditorWindow");
        instance.minSize = instance.maxSize = new Vector2(500, 500);
        instance.Show();
        instance.Focus();
        ABEditor.ABVersionTools.Refresh();
    }


    string PackageName="";
    string ModuleName = "";
    string PrefabAssetBundlePath = "";
    string PrefabName = "";
    void OnGUI()
    {
        PackageName=EditorGUILayout.TextField("PackageName：", PackageName);
        ModuleName=EditorGUILayout.TextField("ModuleName：", ModuleName);
        PrefabAssetBundlePath = EditorGUILayout.TextField("PrefabAssetBundlePath：", PrefabAssetBundlePath);
        PrefabName = EditorGUILayout.TextField("PrefabName：", PrefabName);
        if (GUILayout.Button("生成Module", GUILayout.Width(80), GUILayout.Height(35)))
        {
            if (string.IsNullOrEmpty(PackageName) || string.IsNullOrEmpty(ModuleName) || string.IsNullOrEmpty(PrefabAssetBundlePath) || string.IsNullOrEmpty(PrefabName))
            {
                Debug.Log("创建参数无效");
            }
            else
            {
                CreatModuleForLua(PackageName, ModuleName, PrefabAssetBundlePath, PrefabName);
            }
        }
    }




     void CreatModuleForLua(string _packagename, string _modulename, string _prefababpath, string _prefabname)
    {
        if (string.IsNullOrEmpty(_packagename) || string.IsNullOrEmpty(_modulename))
        {
            return;

        }

        string modulepath = Application.dataPath + "/LuaFramework/Lua/package/" + _packagename.ToLower() + "/module/" + _modulename.ToLower();
        string luamodulepath = Application.dataPath + "/Scripts/Editor/LuaMould/";
        DirectoryInfo d = new DirectoryInfo(@modulepath);
        if (!d.Exists)
        {
            d.Create();
        }

        _modulename = _modulename.ToLower();

        try
        {

        FileStream fs = new FileStream(luamodulepath + "model.lua", FileMode.Open, FileAccess.Read);
        byte[] byts = new byte[fs.Length];
        int r = fs.Read(byts, 0, byts.Length);
        string codestr = Encoding.UTF8.GetString(byts).Replace("ClassName", _modulename + "_model");
        byts = Encoding.UTF8.GetBytes(codestr);
        fs = new FileStream(modulepath + "/" + _modulename + "_model.lua", FileMode.CreateNew);
        fs.Write(byts, 0, byts.Length);
        fs.Dispose();
        fs.Close();
        fs = null;
        fs = new FileStream(luamodulepath + "module.lua", FileMode.Open, FileAccess.Read);
        byts = new byte[fs.Length];
        fs.Read(byts, 0, byts.Length);
        codestr = Encoding.UTF8.GetString(byts).Replace("ClassName", _modulename + "_module").Replace("ModuleName", _modulename);
        byts = Encoding.UTF8.GetBytes(codestr);
        fs = new FileStream(modulepath + "/" + _modulename + "_module.lua", FileMode.CreateNew);
        fs.Write(byts, 0, byts.Length);
        fs.Dispose();
        fs.Close();
        fs = null;
        fs = new FileStream(luamodulepath + "view.lua", FileMode.Open, FileAccess.Read);
        byts = new byte[fs.Length];
        fs.Read(byts, 0, byts.Length);
        codestr = Encoding.UTF8.GetString(byts).Replace("ClassName", _modulename + "_view").Replace("prefababpath", _prefababpath).Replace("prefabname", _prefabname);
        byts = Encoding.UTF8.GetBytes(codestr);
        fs = new FileStream(modulepath + "/" + _modulename + "_view.lua", FileMode.CreateNew);
        fs.Write(byts, 0, byts.Length);
        fs.Dispose();
        fs.Close();
        fs = null;
        }
        catch (Exception exp)
        {
            Debug.LogError("生成失败:"+exp.Message);
            return;
            throw;
        }


        AssetDatabase.SaveAssets();
        AssetDatabase.Refresh();
        Debug.LogError("生成成功" );
    }


}