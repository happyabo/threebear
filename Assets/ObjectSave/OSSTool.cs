using System;
using System.IO;
using System.Collections.Generic;
using UnityEngine;
using Aliyun.OSS;
using Newtonsoft.Json;
using System.Collections;


public class OSSTool : VoiceClient{

    #region instance
    private static readonly object obj = new object();
    private static OSSTool m_instance;
    public static OSSTool Instance
    {
        get
        {
            if (m_instance == null)
            {
                if (m_instance == null)
                    m_instance = new OSSTool();
            }
            return m_instance;
        }
    }
    #endregion

    public OSSTool()
    {
        queuetask.SetMaxQueueNum(1);
    }


    private bool IsInit = false;

    private  string ENDPOINT = "oss-cn-hangzhou.aliyuncs.com";
    private  string ACCESS_KEY_ID = "LTAI4Fzw1ejtfV1EorNG3LS7";
    private  string ACCESS_KEY_SECRET = "qgayibA1bc9h8LDVGweWAK0V8qlTUC";
    private  string BUCKET_NAME = "jzlm-hz-voice";

    private OssClient client;




    private QueueTaskUtil<LogPutData> queuetask = new QueueTaskUtil<LogPutData>(
    "OSSTool",
    (LogPutData objKey) =>
    {
        if (objKey == null || objKey.Equals(default(LogPutData)))
        {
            return;
        }
        if (Instance.client == null)
        {
            return;
        }

        Debug.Log("PutObject  start  :" + objKey.key);
        try
        {
            Instance.client.PutObject(Instance.BUCKET_NAME, objKey.key, objKey.fileToUpload);
        }
        catch (Exception e)
        {
            Debug.LogError("PutObject e:" + e.Message);
        }
        Debug.Log("PutObject  end");

        if (objKey.callback!= null)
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


    public System.Action<string> OnUploadFinish;

    public System.Action<string> OnUploadError;











    public void Init(string jsonparam)
    {
        if (IsInit)
            return;
        Dictionary<string, string> obj = JsonConvert.DeserializeObject<Dictionary<string, string>>(jsonparam);
        if ("oss".Equals(obj["useos"]))
        {
            ENDPOINT = obj["endpoint"];
            ACCESS_KEY_ID = obj["secretid"];
            ACCESS_KEY_SECRET = obj["secretkey"];
            BUCKET_NAME = obj["bucket"];
        }
        client = new OssClient(ENDPOINT, ACCESS_KEY_ID, ACCESS_KEY_SECRET);
        IsInit = true;
    }





    public override void PutObject(string key, string fileToUpload)
    {
        try
        {
            LogPutData data = new LogPutData(key, fileToUpload,(string re)=>
            {
                MonoBehaviourDispatcher.instance.AddCoroutine(UploadFinishIEnumerator(re));
            });
           queuetask.Enqueue(data);
        }
        catch (Exception ex)
        {
            Debug.Log(ex.Message);
            if (OnUploadError != null)
            {
                OnUploadError(key);
            }
        }

    }

    /// <summary>
    /// 下载key并且存储到path中
    /// </summary>
    /// <param name="key"></param>
    /// <param name="path"></param>
    /// <returns></returns>
    public override void Pull(string key, String path)
    {
        Debug.Log("start play GetObject key=" + key + ",path=" + path);
        try
        {
            var obj = client.GetObject(BUCKET_NAME, key);

            Debug.Log("start play GetObject over key=" + key + ",path=" + path);
            //将从OSS读取到的文件写到本地
            using (var requestStream = obj.Content)
            {
                byte[] buf = new byte[1024];
                using (var fs = File.Open(path, FileMode.OpenOrCreate))
                {
                    var len = 0;
                    while ((len = requestStream.Read(buf, 0, 1024)) != 0)
                    {
                        fs.Write(buf, 0, len);
                    }
                }
            }
            Debug.Log("start play Write over key=" + key + ",path=" + path);
        }
        catch (Exception es)
        {
            Debug.Log("Pull:" + es.Message);
        }
    }





    IEnumerator UploadFinishIEnumerator(string re)
    {

        if (OnUploadFinish != null)
        {
            OnUploadFinish(re);
        }
        yield return null;

    }



}


public class LogPutData
{
    public string key;
    public string fileToUpload;
    public UploadCallBack callback;

    public LogPutData(string _key, string _fileToUpload, UploadCallBack _callback)
    {
        key = _key;
        callback = _callback;
        fileToUpload = _fileToUpload;
    }
}