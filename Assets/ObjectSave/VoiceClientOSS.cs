using Aliyun.OSS;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using UnityEngine;


public class VoiceClientOSS : VoiceClient
{
    private static string ENDPOINT = "oss-cn-hangzhou.aliyuncs.com";
    private static string ACCESS_KEY_ID = "LTAI4Fzw1ejtfV1EorNG3LS7";
    private static string ACCESS_KEY_SECRET = "qgayibA1bc9h8LDVGweWAK0V8qlTUC";
    private static string BUCKET_NAME = "jzlm-hz-voice";

    private OssClient client;

    public VoiceClientOSS()
	{
        client = new OssClient(ENDPOINT, ACCESS_KEY_ID, ACCESS_KEY_SECRET);
	}


    /// <summary>
    /// 初始化参数
    /// </summary>
    /// <param name="jsonparam"></param>

    public VoiceClientOSS(string jsonparam)
    {
        Debug.Log("oss init:" + jsonparam);
        Dictionary<string, string> obj = JsonConvert.DeserializeObject<Dictionary<string, string>>(jsonparam);
        if ("oss".Equals(obj["useos"]))
        {
            ENDPOINT = obj["endpoint"];
            ACCESS_KEY_ID = obj["secretid"];
            ACCESS_KEY_SECRET = obj["secretkey"];
            BUCKET_NAME = obj["bucket"];
        }
        client = new OssClient(ENDPOINT, ACCESS_KEY_ID, ACCESS_KEY_SECRET);
    }

    public override void PutObject(string key, string fileToUpload)
    {
        Debug.Log("PutObject  start");
        try
        {
            client.PutObject(BUCKET_NAME, key, fileToUpload);
        }
        catch(Exception e)
        {
            Debug.LogError("PutObject e:" + e.Message);
        }
        Debug.Log("PutObject  end");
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


}
