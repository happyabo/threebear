using COSXML;
using COSXML.Auth;
using COSXML.Model.Object;
using COSXML.Utils;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using UnityEngine;


public class VoiceClientCOS : VoiceClient
{
    private static String secretId = "AKIDDCsInZQdNmtjJciFcidiUzGCn8E3gwjj";//云 API 密钥 SecretId
    private static String secretKey = "63lCJ8gxypc9POAdn56sNac07xaw2rPn";//云 API 密钥 SecretKey
    private static string bucket = "game1-1301518220"; //存储桶，格式：BucketName-APPID

    public VoiceClientCOS()
    {

    }

    /// <summary>
    /// 初始化参数
    /// </summary>
    /// <param name="jsonparam"></param>

    public VoiceClientCOS(string jsonparam)
    {
        Debug.Log("cos init:" + jsonparam);
        Dictionary<string, string> obj = JsonConvert.DeserializeObject<Dictionary<string, string>>(jsonparam);
        if ("cos".Equals(obj["useos"]))
        {
            secretId = obj["secretid"];
            secretKey = obj["secretkey"];
            bucket = obj["bucket"];
        }
    }

    public override void PutObject(string key, string srcPath)
    {
        Debug.Log("secretId:" + secretId);
        Debug.Log("secretKey:" + secretKey);
        Debug.Log("bucket:" + bucket);

        CosXmlConfig config = new CosXmlConfig.Builder()
                          .SetConnectionTimeoutMs(60000)  //设置连接超时时间，单位毫秒，默认45000ms
                          .SetReadWriteTimeoutMs(40000)  //设置读写超时时间，单位毫秒，默认45000ms
                          .IsHttps(true)  //设置默认 HTTPS 请求
                          .SetAppid("1250000000") //设置腾讯云账户的账户标识 APPID
                          .SetRegion("COS_REGION") //设置一个默认的存储桶地域
                          .Build();

        long durationSecond = 600;          //每次请求签名有效时长，单位为秒
        QCloudCredentialProvider qCloudCredentialProvider = new DefaultQCloudCredentialProvider(secretId,
          secretKey, durationSecond);

        CosXml cosXml = new CosXmlServer(config, qCloudCredentialProvider);

        try
        {
            if (!File.Exists(srcPath))
            {
                // 如果不存在目标文件，创建一个临时的测试文件
                File.WriteAllBytes(srcPath, new byte[1024]);
            }

            PutObjectRequest request = new PutObjectRequest(bucket, key, srcPath);
            //设置签名有效时长
            request.SetSign(TimeUtils.GetCurrentTime(TimeUnit.SECONDS), 600);
            //设置进度回调
            request.SetCosProgressCallback(delegate(long completed, long total)
            {
                Debug.Log(String.Format("progress = {0:##.##}%", completed * 100.0 / total));
            });
            //执行请求
            PutObjectResult result = cosXml.PutObject(request);
            //对象的 eTag
            string eTag = result.eTag;
            Debug.Log("etag:" + eTag);
        }
        catch (COSXML.CosException.CosClientException clientEx)
        {
            //请求失败
            Debug.Log("CosClientException: " + clientEx);
        }
        catch (COSXML.CosException.CosServerException serverEx)
        {
            //请求失败
            Debug.Log("CosServerException: " + serverEx.GetInfo());
        }
    }

    public override void Pull(string key, String localFileName)
    {
        Debug.Log("Pull key:" + key + ",localFileName:" + localFileName);
        CosXmlConfig config = new CosXmlConfig.Builder()
                          .SetConnectionTimeoutMs(60000)  //设置连接超时时间，单位毫秒，默认45000ms
                          .SetReadWriteTimeoutMs(40000)  //设置读写超时时间，单位毫秒，默认45000ms
                          .IsHttps(true)  //设置默认 HTTPS 请求
                          .SetAppid("1250000000") //设置腾讯云账户的账户标识 APPID
                          .SetRegion("COS_REGION") //设置一个默认的存储桶地域
                          .Build();

        long durationSecond = 600;          //每次请求签名有效时长，单位为秒
        QCloudCredentialProvider qCloudCredentialProvider = new DefaultQCloudCredentialProvider(secretId,
          secretKey, durationSecond);

        CosXml cosXml = new CosXmlServer(config, qCloudCredentialProvider);

        try
        {
            string localDir = localFileName.Substring(0, localFileName.Length - key.Length);
            GetObjectRequest request = new GetObjectRequest(bucket, key, localDir, key);
            //设置签名有效时长
            request.SetSign(TimeUtils.GetCurrentTime(TimeUnit.SECONDS), 600);
            //设置进度回调
            request.SetCosProgressCallback(delegate(long completed, long total)
            {
                Debug.Log(String.Format("progress = {0:##.##}%", completed * 100.0 / total));
            });
            //执行请求
            GetObjectResult result = cosXml.GetObject(request);
            //请求成功
            Debug.Log(result.GetResultInfo());
        }
        catch (COSXML.CosException.CosClientException clientEx)
        {
            //请求失败
            Debug.Log("CosClientException: " + clientEx);
        }
        catch (COSXML.CosException.CosServerException serverEx)
        {
            //请求失败
            Debug.Log("CosServerException: " + serverEx.GetInfo());
        }

        //下载返回 bytes 数据
        try
        {

            GetObjectBytesRequest request = new GetObjectBytesRequest(bucket, key);
            //设置签名有效时长
            request.SetSign(TimeUtils.GetCurrentTime(TimeUnit.SECONDS), 600);
            //设置进度回调
            request.SetCosProgressCallback(delegate(long completed, long total)
            {
                Debug.Log(String.Format("progress = {0:##.##}%", completed * 100.0 / total));
            });
            //执行请求
            GetObjectBytesResult result = cosXml.GetObject(request);
            //获取内容
            byte[] content = result.content;
            //请求成功
            Debug.Log(result.GetResultInfo());
        }
        catch (COSXML.CosException.CosClientException clientEx)
        {
            //请求失败
            Debug.Log("CosClientException: " + clientEx);
        }
        catch (COSXML.CosException.CosServerException serverEx)
        {
            //请求失败
            Debug.Log("CosServerException: " + serverEx.GetInfo());
        }
    }
}
