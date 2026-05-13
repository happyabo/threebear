
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using System;
using System.IO;
using Aliyun.OSS;
using Aliyun.OSS.Common;
using Aliyun.OSS.Util;
using BestHTTP;
using System.Security.Cryptography;
using System.Text;

namespace ABEditor
{
	
	public class AbUpLoadMessage
	{
		public List<AbUpLoadInfo> infos = new List<AbUpLoadInfo>();
	}

	public class AbUpLoadInfo{
		public string fileName;
		public string filePath;
		public string errormsg;
		public bool isSuccess;
		public int size;
	}

	public class UploadFileInfo
	{
		public string fileNmae;
		public string filePath;
		public UploadFileInfo(string fileNmae, string filePath){
			this.fileNmae = fileNmae;
			this.filePath = filePath;
		}
	}

	[InitializeOnLoad]
	public class AseetBundleUpload {

		static string accessKeyId = GameEditorConfig.ossAccessKeyId;//"LTAIPNuEYMC30imR";
		static string accessKeySecret = GameEditorConfig.ossAccessKeySecret;//"jxkDnZDCUYZ4G0Fz7J1VDp6bOqOuk7";

		static string host = GameEditorConfig.ossHost;

		private static int curUpLoadIndex = 0;
		private static List<UploadFileInfo> fileInfos = new List<UploadFileInfo>();
		private static AbUpLoadMessage finishMessage = new AbUpLoadMessage();

		/// <summary> 上传完成回调 </summary>
		private static OnUploadFinishDelegate finishCallBack;

		public delegate void OnUploadFinishDelegate(bool isSuccess, AbUpLoadMessage msg); 

		static bool waitingForUpLoad = false;
		static bool isLock = false;

		static AseetBundleUpload ()  
		{  
			EditorApplication.update += Update;  
		}  
  
		static void Update ()  
		{  
			if(!isLock && EditorApplication.isCompiling && waitingForUpLoad)
			{
				isLock = true;
				EditorApplication.LockReloadAssemblies();
				Debug.Log("Lock Assets");
			}
		}

		public static string getCdnUrl()
		{
			return "http://" + host + "/";
		}
	 
	

		/// <summary> 
		/// 全部上传成功回调 
		/// fileList : key -> filename  value -> filepath
		/// callback : 上传完成后回调
		/// </summary>
		public static void UpLoadFiles(string appVersion, string assetVersion,OnUploadFinishDelegate callback = null)
		{
			try
			{
				FTPCraeteFolder(appVersion);
				string dirPath = Application.dataPath + "/../AssetBundles/" + DataConfigProject.platform + "/" + DataConfigProject.platform + "Version/" + appVersion + "/";
				string ftpPath = FTPClient.ftpServerIP + DataConfigProject.platform + "/" + appVersion + "/";
				string dirName = assetVersion;
				FTPClient.UploadDirectory(dirPath, ftpPath, dirName);
				//上传package.txt文件
				string filePath = dirPath + assetVersion + "/package.txt";
				FTPClient.UpLoadFile(filePath, ftpPath + "package.txt");
				if (callback != null)
				{
					callback(true, null);
				}
			}
			catch (Exception)
			{
				HelpFun.LogMain("上传资源失败");
				if (callback != null)
				{
					callback(false, null);
				}
			}
		}

		//ftp目录创建文件
		private static void FTPCraeteFolder(string appVersion)
		{
			//CheckAndCreateFtpFolder(FTPClient.ftpServerIP,"hotUpdate");
			CheckAndCreateFtpFolder(FTPClient.ftpServerIP + "", DataConfigProject.platform);
			CheckAndCreateFtpFolder(FTPClient.ftpServerIP + "" + DataConfigProject.platform + "/", appVersion);
		}

		private static void CheckAndCreateFtpFolder(string ftpPath, string dirName)
		{
			//检测FTP的目录路径是否存在  
			if (!FTPClient.CheckDirectoryExist(ftpPath, dirName))
			{
				FTPClient.MakeDir(ftpPath, dirName);//不存在，则创建此文件夹  
			}
		}

		private static string GetAuthorization(
			string method, string contentMD5, string contentType,
			string utcGMT, string canonicalizedOSSHeaders, string canonicalizedResource)
		{
			string data = method + "\n"
				+ contentMD5 + "\n"
				+ contentType + "\n"
				+ utcGMT + "\n"
				+ canonicalizedOSSHeaders
				+ canonicalizedResource;

			string signature = ToHMACSHA1_Base64(accessKeySecret, data);
			string authorization = "OSS " + accessKeyId + ":" + signature;

			return authorization;
		}
		private static string ToHMACSHA1_Base64(string key, string data)
		{
			HMACSHA1 hmacsha1 = new HMACSHA1();
			hmacsha1.Key = Encoding.UTF8.GetBytes(key);
			byte[] dataBuffer = Encoding.UTF8.GetBytes(data);
			byte[] hashBytes = hmacsha1.ComputeHash(dataBuffer);
			string result = Convert.ToBase64String(hashBytes);

			return result;
		}

		private static string GetFileMD5(string filePath)
		{
			FileStream file = new FileStream(filePath, FileMode.Open);
			MD5 md5 = new MD5CryptoServiceProvider();
			byte[] hashBytes = md5.ComputeHash(file);
			file.Close();
			string result = Convert.ToBase64String(hashBytes);

			return result;
		}

		private static void DoAction()
		{
			if(finishCallBack != null)
			{
				bool isFinish = true;
				for(int i = 0; i < finishMessage.infos.Count; i ++)
				{
					if(!finishMessage.infos[i].isSuccess)
					{
						isFinish = false;
						break;
					}
				}
				finishCallBack(isFinish,finishMessage);
			}
			Clear();
		}

		private static void Clear()
		{
			fileInfos = new List<UploadFileInfo>();
			curUpLoadIndex = 0;
			finishCallBack = null;
			finishMessage = new AbUpLoadMessage();
		
		}

		/// <summary> 
		/// UnlockReloadAssemblies 
		/// 在使用此类上传完成后请务必调用Dispose方法解锁资源，不然会一直卡编译
		/// </summary>
		public static void Dispose()
		{
			isLock = false;
			waitingForUpLoad = false;
			EditorApplication.UnlockReloadAssemblies();
			AssetDatabase.SaveAssets();
			AssetDatabase.Refresh();
			Debug.Log("unLock Assets");
			Debug.Log("EditorApplication.isPaused = " + EditorApplication.isPaused);
		}
	}
}