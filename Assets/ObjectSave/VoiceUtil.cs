using UnityEngine;
using System.Collections;
using Aliyun.OSS;
using System;
using System.IO;
using System.Text;
using System.Runtime.InteropServices;
using System.Collections.Generic;
using Newtonsoft.Json;


public delegate void UploadCallBack(string path);

public class VoiceUtil
{
	private static string FILE_PATH = Application.persistentDataPath + "/voice";
    private static string datapath = Application.persistentDataPath;
    //private static string FILE_PATH = "/sdcard/voice";
    private VoiceClient client = null;

    Animator anr;

	public static readonly VoiceUtil instance = new VoiceUtil();
    private bool isiniting = false;//是否正在进行初始化

    private QueueTaskUtil<VoiceData> queuetask = new QueueTaskUtil<VoiceData>(
        "voiceutil",
        (VoiceData objKey) =>
        {
            if (objKey == null || objKey.Equals(default(VoiceData)))
            {
                return;
            }
            if (VoiceUtil.instance.client == null)
            {
                return;
            }
            Debug.LogWarning("objKey=" + objKey.key);
#if UNITY_ANDROID
            VoiceUtil.instance.client.PutObject(objKey.key, string.Format("{0}.3gp", FILE_PATH));
#endif

#if UNITY_IPHONE
            VoiceUtil.instance.client.PutObject(objKey.key, string.Format("{0}.mp3", FILE_PATH));
#endif

            if (objKey.callback != null)
            {
                try
                {
                    objKey.callback.Invoke(objKey.key);
                }
                catch (Exception e)
                {
                    Debug.LogError(e.Message);
                }
            }
        }
    );

#if UNITY_IPHONE
    //导入定义到.m文件中的C函数  
    [DllImport("__Internal")]
    public static extern bool _StartRecord(string filePath);

    [DllImport("__Internal")]
    public static extern long _StopRecord();

    [DllImport("__Internal")]
    public static extern void _StartPlay(string filePath, long size);
#endif

	private VoiceUtil()
	{
        //client = new OssClient(ENDPOINT, ACCESS_KEY_ID, ACCESS_KEY_SECRET);
        queuetask.SetMaxQueueNum(1);
	}

	/// <summary>
	/// 返回值为false表示失败
	/// </summary>
	/// <returns><c>true</c>, if record was started, <c>false</c> otherwise.</returns>
	public bool StartRecord()
	{
		Debug.Log("start record");

#if UNITY_ANDROID
        AndroidJavaClass jc = new AndroidJavaClass("com.unity3d.player.UnityPlayer");
        AndroidJavaObject jo = jc.GetStatic<AndroidJavaObject>("currentActivity");
        return jo.Call<Boolean>("startRecord", string.Format("{0}.3gp", FILE_PATH));
#endif

#if UNITY_IPHONE
        return _StartRecord(string.Format("{0}.mp3", FILE_PATH));
#endif

		return false;
	}

	/// <summary>
	/// 通知其它人的key需要根据平台加上相应的文件扩展名
	/// </summary>
	/// <returns>The record.</returns>
	/// <param name="key">Key.</param>
	public long StopRecord(string key)
	{
		Debug.Log("stop record");
		long size = 0;

#if UNITY_ANDROID
        AndroidJavaClass jc = new AndroidJavaClass("com.unity3d.player.UnityPlayer");
        AndroidJavaObject jo = jc.GetStatic<AndroidJavaObject>("currentActivity");
        size = jo.Call<long>("stopRecord");
#endif

#if UNITY_IPHONE
        size = _StopRecord();
#endif

		return size;
	}

	/// <summary>
    /// 返回上传到OSS的key，这个Key是带文件扩展名的，为""表示失败
	/// </summary>
	/// <param name="key"></param>
    /// <param name="_callback"></param>
	/// <returns></returns>
	public string Push(string key, UploadCallBack _callback)
	{
        Debug.LogWarning("Push key=" + key);
		string objKey = "";
#if UNITY_ANDROID
        objKey = string.Format("{0}.3gp", key);
#endif

#if UNITY_IPHONE
        objKey = string.Format("{0}.mp3", key);
#endif

		if (!objKey.Equals(""))
		{
			try
			{
                VoiceData data = new VoiceData(objKey, _callback);
                bool isok = queuetask.Enqueue(data);
                if (isok)
                {
                    return objKey;
                }
                else
                {
                    _callback.Invoke("");
                    return "";
                }
			}
			catch (Exception ex)
			{
				Debug.Log(ex.Message);
			}
		}
        _callback.Invoke("");
		return "";
	}

	/// <summary>
	/// 返回文件下载到本地后的路径，为""表示失败
	/// </summary>
	/// <param name="key">Key.这里的key是带扩展名的,.3gp为Android，.mp3为IOS</param>
	public string Pull(string key)
	{
        if (client == null)
        {
            return "";
        }
        Debug.LogWarning("Pull key=" + key);
		Debug.Log("start play");
        string path = string.Format("{0}/{1}", datapath, key);
		try
		{
            client.Pull(key, path);
		}
		catch (Exception es)
		{
			Debug.Log("Pull:" + es.Message);
		}
        Debug.Log("Pull over key=" + key + ",path=" + path);
		return path;
	}

	/// <summary>
	/// 
	/// </summary>
	/// <param name="path">path. Pull下来后的文件路径 </param>
	public void StartPlay(string path, long size)
	{
        Debug.Log("start play " + path);
        try
        {

#if UNITY_ANDROID
            AndroidJavaClass jc = new AndroidJavaClass("com.unity3d.player.UnityPlayer");
            AndroidJavaObject jo = jc.GetStatic<AndroidJavaObject>("currentActivity");
            jo.Call("startPlay", path, size);
#endif

#if UNITY_IPHONE
        _StartPlay(path, size);
#endif
        }
        catch (Exception e)
        {
            Debug.LogError(e.Message);
        }
        Debug.Log("start play over " + path);
	}

	/// <summary>
	/// 本地播放
	/// </summary>
	/// 
	public string getLocalPath()
	{
		string path = "";
#if UNITY_ANDROID
        path =  string.Format("{0}.3gp", FILE_PATH);
#endif

#if UNITY_IPHONE
        path = string.Format("{0}.mp3", FILE_PATH);
#endif
		return path;
	}

    internal void InitClient(string jsonparam)
    {
        Debug.Log("VoiceUtil InitClient jsonparam:" + jsonparam + ",isiniting:" + isiniting);
        if (isiniting)
        {
            return;
        }
        isiniting = true;
        try
        {
            Dictionary<string, string> obj = JsonConvert.DeserializeObject<Dictionary<string, string>>(jsonparam);
            if ("oss".Equals(obj["useos"]))
            {
                client = new VoiceClientOSS(jsonparam);
            }
            else
            {
                client = new VoiceClientCOS(jsonparam);
            }
        }
        catch (Exception e)
        {
            Debug.LogError(e.Message);
        }
        finally
        {
            isiniting = false;
            Debug.Log("VoiceUtil InitClient over jsonparam:" + jsonparam + ",isiniting:" + isiniting);
        }
    }
}