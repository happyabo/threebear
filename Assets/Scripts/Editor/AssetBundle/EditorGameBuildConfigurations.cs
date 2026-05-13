

using System;
using UnityEngine;
using System.Collections;
using System.IO;
using UnityEditor;
using Object = UnityEngine.Object;
using System.Collections.Generic;




public class EditorGameBuildConfigurations  {

    private string mAppExportPath;

    private string mBuildTime = "";

    public bool isMaster = false;

	public bool bShowLog = false;			//打印日志(影魔)
	public bool bLocalServer = false;		//内网服务器 为true则是内网 false是外网
	public bool bMustHotupdate = true;		//是否必须强更  为true则取消整包 为false则有整包功能
	public bool bOpenReport = true;			//是否打开Report
	public bool bAppStore = false;			//AppStore审核开关

    public void SetBuildTime() {
        mBuildTime = DateTime.Now.ToLocalTime().ToString("yyyy-MMdd-HHmm");
    }

    public string appbuildName {
        get { 
            string name;
            if (mBuildTime.IsNullOrEmpty()) {
                SetBuildTime();
            }
            if (EditorUserBuildSettings.activeBuildTarget == BuildTarget.iOS) {
                
                if (GameConfigProject.instance.isIosEnterprise) {
                    name = string.Format("XcodeProject_{0}_IosEnterprise_v{1}_{2}", GameEditorConfig.appBuildName, Application.version, mBuildTime);         
                } else {
                    name = string.Format("XcodeProject_{0}_v{1}_{2}", GameEditorConfig.appBuildName, Application.version, mBuildTime);         
                }

            } else {
                string extendName = "" ;
                if (EditorUserBuildSettings.activeBuildTarget == BuildTarget.Android) {
                    extendName = ".apk";
                } else if (EditorUserBuildSettings.activeBuildTarget == BuildTarget.StandaloneOSX || EditorUserBuildSettings.activeBuildTarget == BuildTarget.StandaloneOSXIntel || EditorUserBuildSettings.activeBuildTarget == BuildTarget.StandaloneOSXIntel64) {
                    extendName = ".app";
                } else if (EditorUserBuildSettings.activeBuildTarget == BuildTarget.StandaloneWindows || EditorUserBuildSettings.activeBuildTarget == BuildTarget.StandaloneWindows64) {
                    extendName = ".exe";
                }

                string channel = "";
                if (GameConfigProject.instance.channel != "" && GameConfigProject.instance.channel != Channel.Official.ToString())
                {
                    channel = "(" + GameConfigProject.instance.channel + ")";
                }
                
                name = string.Format("{0}{1}_v{2}_{3}{4}", GameEditorConfig.appBuildName,channel, Application.version, mBuildTime, extendName);
            }
            return name;
        }
    }
    

    
    public string appExportPath {
        get { return mAppExportPath; }
    }

    public GameConfigProject mConfig;

    public string resourcesUploadServerHost = GameEditorConfig.resourcesUploadServerHost;

    public bool buildAppAutoIncreaseVersion = false;

    public GameBuildPackageResTag gameBuildPackageResTag;
    public Dictionary<int, bool> gameBuildResBools = new Dictionary<int, bool>();
//    private bool[] gameBuildResBools;

    public static GameConfigNet.IPAdress resourcesIpAdress;
    
    //上传资源服务器的地址
    public string assetVersionUploadServerName = "";

    public Dictionary<GameConfigNet.IPAdress, string> resourcesIpDatas = new Dictionary<GameConfigNet.IPAdress, string>();
    

    Dictionary<string, string[]> mPlayerSettingAndroid = new Dictionary<string, string[]>();

    public void OpenAllGameBuildResBools()
    {
        gameBuildPackageResTag = 0;
        var tmp = (int[])Enum.GetValues(typeof(GameBuildPackageResTag));
        for (int i = 0; i < tmp.Length - 1; i++) {
            gameBuildResBools[tmp[i]] = true;
            gameBuildPackageResTag += tmp[i];
        }
    }

    public void ResetGameBuildResBools() {
        var tmp = (int[])Enum.GetValues(typeof(GameBuildPackageResTag));
        for (int i = 0; i < tmp.Length - 1; i++) {
            gameBuildResBools[tmp[i]] = false;
        }
        
        gameBuildResBools[(int)GameBuildPackageResTag.publictable] = true;
        gameBuildResBools[(int)GameBuildPackageResTag.update] = true;
        for (int i = 0; i < GameEditorConfig.buildAppIncludePackageTag.Length; i++)
        {
            gameBuildResBools[(int)GameEditorConfig.buildAppIncludePackageTag[i]] = true;
        }
        //if(Application.identifier == "com.sincebestgames.dahuqipaiyouxi")
        //{
        //    #if UNITY_IPHONE
        //        gameBuildResBools[(int)GameBuildPackageResTag.runfast] = true;
        //    #endif
        //}
    }

    public EditorGameBuildConfigurations() {
        if (mConfig == null) {
            mConfig = Object.FindObjectOfType<GameConfigProject>();
			mConfig.luaScriptProcess = true;
		}

		//从缓存中获取配置信息
		bShowLog = EditorPrefs.GetBool("Build_ShowLog", true);
		bLocalServer = EditorPrefs.GetBool("Build_LocalServer", true);
		bMustHotupdate = EditorPrefs.GetBool("Build_MustHotupdate", true);
		bOpenReport = EditorPrefs.GetBool("Build_OpenReport", true);
		bAppStore = EditorPrefs.GetBool("Build_AppStore", false);

		resourcesIpAdress = (GameConfigNet.IPAdress)EditorPrefs.GetInt("ResourcesIpAdress", 1);
        if (resourcesIpAdress == GameConfigNet.IPAdress.Userdefined) {
            resourcesIpAdress = GameConfigNet.IPAdress.Test;
        }

        ResetGameBuildResBools();

        if (EditorPrefs.GetString("GameBuildIsMaster", "false") == "true") {
            isMaster = true;
        } 


        resourcesIpDatas.Add(GameConfigNet.IPAdress.Test, GameEditorConfig.testResourcesUploadServerHost);
        resourcesIpDatas.Add(GameConfigNet.IPAdress.Production, GameEditorConfig.productionResourcesUploadServerHost);

        string host;
        mAppExportPath = EditorPrefs.GetString("GameAppbuildPath", "");
        
        if (resourcesIpDatas.TryGetValue(resourcesIpAdress, out host)) {
            resourcesUploadServerHost = host;
        }

        foreach (var item in GameEditorConfig.androidKeyDic())
        {
            mPlayerSettingAndroid.Add(item.Key, item.Value);
        }

        PlayerSettings.SetScriptingDefineSymbolsForGroup(BuildTargetGroup.Android, "BESTHTTP_DISABLE_COOKIES;BESTHTTP_DISABLE_CACHING;BESTHTTP_DISABLE_SERVERSENT_EVENTS;BESTHTTP_DISABLE_SIGNALR;BESTHTTP_DISABLE_SOCKETIO;BESTHTTP_DISABLE_ALTERNATE_SSL;");
        PlayerSettings.SetScriptingDefineSymbolsForGroup(BuildTargetGroup.iOS, "BESTHTTP_DISABLE_COOKIES;BESTHTTP_DISABLE_CACHING;BESTHTTP_DISABLE_SERVERSENT_EVENTS;BESTHTTP_DISABLE_SIGNALR;BESTHTTP_DISABLE_SOCKETIO;BESTHTTP_DISABLE_ALTERNATE_SSL;");
        PlayerSettings.SetScriptingDefineSymbolsForGroup(BuildTargetGroup.Standalone, "BESTHTTP_DISABLE_COOKIES;BESTHTTP_DISABLE_CACHING;BESTHTTP_DISABLE_SERVERSENT_EVENTS;BESTHTTP_DISABLE_SIGNALR;BESTHTTP_DISABLE_SOCKETIO;BESTHTTP_DISABLE_ALTERNATE_SSL;");
        PlayerSettings.stripEngineCode = false;

        #if UNITY_IPHONE
        PlayerSettings.iOS.deferSystemGesturesMode = UnityEngine.iOS.SystemGestureDeferMode.BottomEdge;
        #endif
    }

    public void SetAndroidKeystore() {
		PlayerSettings.Android.keystoreName = Application.dataPath + "/../chess.keystore";
		PlayerSettings.Android.keystorePass = "chess888";
		PlayerSettings.Android.keyaliasName = "chess";
		PlayerSettings.Android.keyaliasPass = "chess888";
		Debug.Log("Set keyStore success");
	}


    public bool OnGUI() {
        if (GameConfigProject.instance == null) {
            return true;
        }
        GUILayout.BeginVertical();
        GUILayout.Width(200);
        if (GameEditorTools.DrawHeader("游戏设置", true)) {
            GameEditorTools.BeginContents();
            GUI.color = Color.yellow;
			EditorGUILayout.BeginHorizontal();
			GameConfigProject.instance.assetBundleFilePathEncrypt = GUILayout.Toggle(GameConfigProject.instance.assetBundleFilePathEncrypt, "资源路径加密", GUILayout.Width(145));
            GameConfigProject.instance.luaScriptProcess = GUILayout.Toggle(GameConfigProject.instance.luaScriptProcess, "lua代码加密", GUILayout.Width(145));
			EditorGUILayout.EndHorizontal();
			EditorGUILayout.BeginHorizontal();
			bShowLog = GUILayout.Toggle(bShowLog, "打印日志(影魔)", GUILayout.Width(145));
			bLocalServer = GUILayout.Toggle(bLocalServer, "内网服务器", GUILayout.Width(145));
			bAppStore = GUILayout.Toggle(bAppStore, "AppStore审核", GUILayout.Width(145));
			EditorGUILayout.EndHorizontal();
			EditorGUILayout.BeginHorizontal();
			bMustHotupdate = GUILayout.Toggle(bMustHotupdate, "取消整包     ", GUILayout.Width(145));
			bOpenReport = GUILayout.Toggle(bOpenReport, "开启ReportLog", GUILayout.Width(145));
			EditorGUILayout.EndHorizontal();
			//GameConfigProject.instance.developmentMode = GUILayout.Toggle(GameConfigProject.instance.developmentMode, "开启开发者模式");
			GUI.color = Color.cyan;
            EditorGUILayout.BeginHorizontal();
            PlayerSettings.bundleVersion = EditorGUILayout.TextField("游戏版本号：", Application.version);
            if (EditorUserBuildSettings.activeBuildTarget == BuildTarget.iOS) {
                PlayerSettings.iOS.buildNumber = EditorGUILayout.TextField("BuildNumber", PlayerSettings.iOS.buildNumber);
            } else {
                PlayerSettings.Android.bundleVersionCode = EditorGUILayout.IntField("BuildNumber", PlayerSettings.Android.bundleVersionCode);
            }
           
            EditorGUILayout.EndHorizontal();
            buildAppAutoIncreaseVersion = EditorGUILayout.Toggle("Build自增App版本号：", buildAppAutoIncreaseVersion);
#if  UNITY_ANDROID
            GUI.color = Color.yellow;
            ScriptingImplementation scriptingImplementation = PlayerSettings.GetScriptingBackend(BuildTargetGroup.Android);
            scriptingImplementation = (ScriptingImplementation)EditorGUILayout.EnumPopup("StripEngineCode", scriptingImplementation);
            PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, scriptingImplementation);
#endif
            GUI.color = Color.cyan;
            //PlayerSettings.stripEngineCode = EditorGUILayout.Toggle("StripEngineCode", PlayerSettings.stripEngineCode);
            //EditorGUILayout.TextField("AndroidDll生成时间：", File.GetLastWriteTime(Application.dataPath + "/Scripts/External/Runtime/Android/GameDll.dll.bytes").ToString("yy-MM-dd HH:mm:ss"));
            GUI.enabled = true;
            GUI.color = Color.white;
            GUILayout.BeginHorizontal();
            GUILayout.Label("服务器地址");
            mConfig.net.ipAdressType = (GameConfigNet.IPAdress)EditorGUILayout.Popup((int)mConfig.net.ipAdressType, mConfig.net.ipAdressTypeName);
            GUILayout.EndHorizontal();
            GameEditorTools.EndContents();
        }

        if (GameEditorTools.DrawHeader("Build设置", true)) {
            GUILayout.BeginHorizontal();

            GUILayout.EndHorizontal();
            GUILayout.BeginHorizontal();
            EditorGUILayout.TextField("App导出路径", Path.Combine(appExportPath, appbuildName));
            if (GUILayout.Button("选择")) {
                string buildPath = EditorUtility.SaveFolderPanel("Build路径", mAppExportPath, "");
                if (buildPath.Length != 0) {
                    mAppExportPath = buildPath;
                    EditorPrefs.SetString("GameAppbuildPath", buildPath);
                }
            }
            GUILayout.EndHorizontal();

			EditorUserBuildSettings.development = GUILayout.Toggle(EditorUserBuildSettings.development, "Development Build");
            if (EditorUserBuildSettings.development) {
                EditorUserBuildSettings.connectProfiler = EditorGUILayout.Toggle("OpenProfiler", EditorUserBuildSettings.connectProfiler);
                EditorUserBuildSettings.allowDebugging = EditorGUILayout.Toggle("ScriptDebug", EditorUserBuildSettings.allowDebugging);
            }
        }
        if (GameEditorTools.DrawHeader("上传设置")) {
            GUI.color = Color.yellow;
            bool isMasterTmp = EditorGUILayout.Toggle("Master分支", isMaster);
            if (isMasterTmp != isMaster) {
                isMaster = isMasterTmp;
                EditorPrefs.SetString("GameBuildIsMaster", isMaster ? "true" : "false");
            }
            GUI.color = Color.white;
            GUILayout.BeginHorizontal();
            GUILayout.Label("上传资源服务器地址");
            resourcesIpAdress = (GameConfigNet.IPAdress)EditorGUILayout.Popup((int)resourcesIpAdress, mConfig.net.ipAdressTypeName);
            assetVersionUploadServerName = mConfig.net.ipAdressTypeName[(int)resourcesIpAdress];
            GUILayout.EndHorizontal();
            if (GUI.changed) {
                string host;
                if (resourcesIpDatas.TryGetValue(resourcesIpAdress, out host)) {
                    resourcesUploadServerHost = host;
                    EditorPrefs.SetInt("ResourcesIpAdress", (int)resourcesIpAdress);
                }
            }
            
            if (resourcesIpAdress == GameConfigNet.IPAdress.Userdefined) {
                resourcesUploadServerHost = EditorGUILayout.TextField("服务器Host", resourcesUploadServerHost);
            } else {
                GUI.enabled = false;
                EditorGUILayout.TextField("服务器Host", resourcesUploadServerHost);
                GUI.enabled = true;
            }
        }

		GameEditorTools.DrawHeader("资源打包设置");
        gameBuildPackageResTag = 0;
        EditorGUILayout.BeginHorizontal();
        int allNum = Enum.GetNames(typeof(GameBuildPackageResTag)).ToDynList().Count;
        int tagNum = 0;
        int curNum = 0;
        foreach (GameBuildPackageResTag tag in Enum.GetValues(typeof(GameBuildPackageResTag))) {
            if(tagNum == 0) EditorGUILayout.BeginVertical();
            if (tag != GameBuildPackageResTag.end) {
                ToggleGameBuildResTag(tag.ToString(), tag);
            }
            tagNum++;
            if(tagNum == 4) EditorGUILayout.EndVertical();
            curNum++;
            if(curNum == allNum && tagNum != 4)  EditorGUILayout.EndVertical();
            if(tagNum == 4) tagNum = 0;
        }
        EditorGUILayout.EndHorizontal();
        GUI.backgroundColor = Color.gray;
        if (GUILayout.Button("Player Settings")) {
            EditorApplication.ExecuteMenuItem("Edit/Project Settings/Player");
        }
        GUI.backgroundColor = Color.white;
        GUILayout.EndVertical();
        return true;
    }

    private void ToggleGameBuildResTag(string title, GameBuildPackageResTag tag) {
        GUILayout.BeginHorizontal();
        EditorGUILayout.LabelField(title, GUILayout.Width(70));
        gameBuildResBools[(int)tag] = EditorGUILayout.Toggle(gameBuildResBools[(int)tag], GUILayout.Width(50));
        if(gameBuildResBools[(int)tag])
        {
            gameBuildPackageResTag |= tag;
        }
//        gameBuildPackageResTag |= GameBuildPackageResTag.publictable;
        GUILayout.EndHorizontal();
    } 

    public void ResetKeystore() {
        PlayerSettings.Android.keystoreName = "";
        PlayerSettings.Android.keystorePass = "";
        PlayerSettings.Android.keyaliasName = "";
        PlayerSettings.Android.keyaliasPass = "";
    }
}
