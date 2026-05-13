using ABEditor;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using UnityEditor;
using UnityEngine;

public class BuildHelpFun : Editor
{
	[MenuItem("AutoBuild/Test")] 
	static void Test()
	{
		EditorAssetBundleVersion version = new EditorAssetBundleVersion(null);
		ABVersionData data = version.GetNewestVersion();
		ABVersionTools.CommitMainFiles(version.OriginalVersions[0], data.name);
	}

	public static void CallBat(string path, string batFile, string param)
	{
		Process proc = new Process();
		proc.StartInfo.WorkingDirectory = path;
		proc.StartInfo.FileName = path + "/" + batFile;
		proc.StartInfo.Arguments = param;
		proc.StartInfo.UseShellExecute = false;
		proc.StartInfo.RedirectStandardOutput = true;
		proc.StartInfo.RedirectStandardInput = true;
		proc.StartInfo.RedirectStandardError = true;
		proc.Start();
		proc.WaitForExit();
		var str = proc.StandardOutput.ReadToEnd();
		UnityEngine.Debug.Log(str);
		proc.Close();
		EditorUtility.DisplayDialog("提示", "bat脚本执行完毕\n" + str, "确定");
	}

	public static void CallShell(string cmd)
	{
		Process proc = new Process();
		proc.StartInfo.FileName = "/bin/bash";
		proc.StartInfo.Arguments = cmd;
		proc.StartInfo.UseShellExecute = false;
		proc.StartInfo.RedirectStandardOutput = true;
		proc.StartInfo.RedirectStandardInput = true;
		proc.StartInfo.RedirectStandardError = true;
		proc.Start();
		proc.WaitForExit();
		var str = proc.StandardOutput.ReadToEnd();
		UnityEngine.Debug.Log(str);
		proc.Close();
		EditorUtility.DisplayDialog("提示", "shell脚本执行完毕\n" + str, "确定");
	}
}

