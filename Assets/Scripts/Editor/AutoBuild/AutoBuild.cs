using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using BestHTTP;
using System.Threading;
using ABEditor;

public class AutoBuild : Editor
{

	static EditorGameBuildConfigurations mEditorGameBuildConfigurations;
	static EditorAssetBundleVersion mEditorAssetBundleVersion;
	static bool m_bSendToDingDing = true;

	public static bool AutoBuildTag = false;
	public static bool AutoBuildUpLoadOver = false;
	public static EditorWWW editowWWW = null;

	//检查上次打包结果
	static void CheckLastBuild()
	{
		EditorAssetBundleVersion version = new EditorAssetBundleVersion(null);
		ABVersionData data = version.GetNewestVersion();
		ABBuildData build = ABVersionTools.GetBuildData(version.OriginalVersions[0], data.name);
		//上次没成功 则删除上次打包
		if (build != null && build.auto && build.state != (int)AutoBuildState.Finished)
		{
			ABVersionTools.DelAssetBunldeVersion(version.OriginalVersions[0], data.name);
		}
	}

	[MenuItem("AutoBuild/Build  &#T")]
	static void Test()
	{
		AssetDatabase.Refresh();
		CheckLastBuild();
		mEditorGameBuildConfigurations = new EditorGameBuildConfigurations();
		mEditorAssetBundleVersion = new EditorAssetBundleVersion(mEditorGameBuildConfigurations);
		if (!EditorApplication.isCompiling)
		{
			if (AssetBundleBuildScript.BuildAssetBundles(true))
			{
                ABVersionData newVersion = mEditorAssetBundleVersion.GetNewestVersion();
                ABVersionTools.SaveBuildData(mEditorAssetBundleVersion.OriginalVersions[0], newVersion.name, (int)AutoBuildState.Start);
                mEditorGameBuildConfigurations.OpenAllGameBuildResBools();
				var version = mEditorAssetBundleVersion.GenerationIterativeVersion();
				if (version != null)
				{
					AutoBuildTag = true;
					AutoBuildUpLoadOver = false;
					editowWWW = null;
					mEditorAssetBundleVersion.UploadFileToServer(true);
					while (!AutoBuildUpLoadOver)
					{
						HTTPManager.OnUpdate();
						if (editowWWW != null)
						{
							editowWWW.Tick();
						}
						Thread.Sleep(1);
					}
					string appVersion = "";
					if (mEditorAssetBundleVersion.OriginalVersions[0].Contains("_"))
					{
						appVersion = mEditorAssetBundleVersion.OriginalVersions[0].Split('_')[0];
					}
					ABVersionData data = mEditorAssetBundleVersion.GetNewestVersion();
					AssetVersionUploadToServerHint(mEditorGameBuildConfigurations.assetVersionUploadServerName, appVersion + "_" + data.name);
					AutoBuildTag = false;
				}

				mEditorGameBuildConfigurations.ResetGameBuildResBools();
			}
			else
			{
				Debug.LogError("打包错误，停止迭代版本");
			}
		}
		else
		{
			Debug.LogError("正在编译不能打包！");
		}
	}

	private static bool JudgeUpLoadOver()
	{
		return AutoBuildUpLoadOver;
	}

	public static void AssetVersionUploadToServerHint(string serverAddress, string version)
	{
		string str_md = "\n###### ";
		string textMsg = "{ \"msgtype\": \"markdown\", \"markdown\": {\"title\": \"{0}\",\"text\": \"{1}\"}}";

		string title = string.Format("{0} {1} {2}分支 热更新补丁", Application.productName, DataConfigProject.platform,
			mEditorGameBuildConfigurations.isMaster ? "Master" : "Develop");
		string updateServerAddress = str_md + "更新地址：" + serverAddress;
		string versionName = str_md + "版本号：" + version;
		string tFirLog = "";

		string tStr = title + updateServerAddress + versionName + tFirLog;

		if (AutoBuild.AutoBuildTag)
		{
			tStr += (str_md + "打包方式:自动打包热更新");
		}
		textMsg = textMsg.Replace("{0}", title);
		textMsg = textMsg.Replace("{1}", tStr);
		byte[] post_data = System.Text.UTF8Encoding.UTF8.GetBytes(textMsg);
		Dictionary<string, string> JsonDic = new Dictionary<string, string>();
		JsonDic.Add("Content-Type", "application/json");
		new EditorWWW().WWW(GameEditorConfig.url_dingding, GetPost_data(post_data), JsonDic, (x, y) =>
		{
			Debug.Log(x);
			ABEditor.AseetBundleUpload.Dispose();
		});
	}

	private static byte[] GetPost_data(byte[] post_data)
	{
		return post_data;
	}
}
