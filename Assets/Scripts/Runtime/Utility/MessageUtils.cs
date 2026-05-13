using LuaInterface;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
using UnityEngine;
using UnityEngine.SceneManagement;
using Random = System.Random;

public class MessageCodeAttribute : Attribute
{
	public MessageCodeAttribute(string code)
	{
		this.code = code;
	}

	public string code { get; set; }
}

public abstract class MessageBase
{
	public int sleepInMilliSec { get; set; }

	//[JsonFx.Json.JsonIgnore]
	public string rawJson { get; set; }

	//[JsonFx.Json.JsonName("nci")]
	public bool needCutIn { get; set; }

	public virtual void Do()
	{
		//SocketHelper.GetInstance().SendMessage("{mb}");
	}

	public virtual void WHDo()
	{

	}
}

public class MessageContainer
{
	public int id { get; set; }

	public string guid { get; set; }

	public string code { get; set; }

	public string message { get; set; }
}


public class MessageUtils
{

     const  int defaulttimeoutMilliseconds = 5000;

    private static Random random = new Random(Guid.NewGuid().GetHashCode());
	public static void GetRestResult(string method, string value, string urlParams, string aParams = null, LuaFunction action = null, int RetryTimes = 5)
	{
        Const.DunWebApiDomain = Const.GetDunWebApiDomain();

        new Thread(new ThreadStart(delegate ()
		{
			string json = string.Empty;
			bool success = false;
			int tryTimes = 0;

			string result = null;

			while (!success)
			{
				try
				{
					string timeStamp = (DateTime.UtcNow - new DateTime(1970, 1, 1, 0, 0, 0, 0)).TotalMilliseconds.ToString();

					RequestTool.appkey = Const.WebApiAppKey;
					string authParams = "";
					if (!string.IsNullOrEmpty(aParams))
						authParams = aParams;
					else
                        authParams = string.Format("access_token={0}&username={1}&rtkey={2}&client_id={3}&timestamp={4}&rt={5}"
                                , Const.Access_Token
                                , Const.Username
                                , Convert.ToBase64String(Encoding.UTF8.GetBytes(ToMD5(1000000 + "key_sign_" + random.Next(1, 1000000))))
                                , Const.WebApiClientId
                                , timeStamp
                                , ToMD5((1000000 + random.Next(1, 1000000)) + "")
                            );
                    json = RequestTool.Get(Const.DunWebApiDomain + "/web/" + method + (string.IsNullOrEmpty(value) ? "" : ("/" + value)) + "?a=" + DateTime.Now.Millisecond, urlParams, authParams);
					json = GetDecodeData(json);
					result = json;
					Debug.Log("json:" + json);
					success = true;
				}
				catch (Exception ex)
				{
					Debug.Log("GetRestResult connect api error. " + Const.DunWebApiDomain + " Exception:" + ex.Message);
					success = false;
                    FindDomain();
				}
                finally
                {
                    tryTimes++;
                }

                if (tryTimes > RetryTimes)
                {
                    result = "{\"error_info\":{\"message\":\"网络异常\",\"code\":\"404\"}}";
                    break;
                }
            }
			MonoBehaviourDispatcher.instance.AddAction(delegate()
			{
				if (action != null)
				{
					action.BeginPCall();
					action.Push(result);
					action.PCall();
					action.EndPCall();
				}
			});
		})).Start();
	}

	public static bool FindDomain()
	{
        return ServerListManager.Instance.ChangeDomain();

    }

    public static void UploadPic( byte[] bytes, string url,int timeoutMilliseconds = defaulttimeoutMilliseconds, LuaFunction action = null, int RetryTimes = 5)
    {
        Const.DunWebApiDomain = Const.GetDunWebApiDomain();

        Debug.Log("UploadPic bytes=" + (bytes == null ? "null" : bytes.Length+""));
        new Thread(new ThreadStart(delegate ()
        {
            string json = string.Empty;

            bool success = false;
            int tryTimes = 0;

            string result = null;

            while (!success)
            {
                try
                {
                    Stream stream = new MemoryStream(bytes);
                    Dictionary<string, Stream> dic = new Dictionary<string, Stream>();
                    dic.Add("pic.jpg", stream);

                    json = RequestTool.Post(url, "", dic, "");
					json = GetDecodeData(json);
					result = json;
                    success = true;
                    Debug.Log("json:" + json);
                }
                catch (Exception ex)
                {
                    Debug.LogError("UploadPic connect api error. " + Const.DunWebApiDomain + " Exception:" + ex.Message);
                    success = false;
                    FindDomain();
                }
                finally
                {
                    tryTimes++;
                }

                if (!success && tryTimes > RetryTimes)
                {
                    result = "{\"error_info\":{\"message\":\"网络异常\",\"code\":\"404\"}}";
                    break;
                }
            }

            MonoBehaviourDispatcher.instance.AddAction(delegate ()
            {
                if (action != null)
                {
                    action.BeginPCall();
                    action.Push(result);
                    action.PCall();
                    action.EndPCall();
                }
            });
        })).Start();
    }

    public static void PostRestResult(string method, string urlParams, int timeoutMilliseconds = defaulttimeoutMilliseconds, LuaFunction action = null, int RetryTimes = 5)
    {
        Const.DunWebApiDomain = Const.GetDunWebApiDomain();


        new Thread(new ThreadStart(delegate ()
		{
            Debug.Log("RetryTimes=" + RetryTimes);
			string json = string.Empty;

			bool success = false;
			int tryTimes = 0;

			string result = null;

			while (!success)
			{
				try
				{
					string timeStamp = (DateTime.UtcNow - new DateTime(1970, 1, 1, 0, 0, 0, 0)).TotalMilliseconds.ToString();
					RequestTool.appkey = Const.WebApiAppKey;
                    string authParams = string.Format("access_token={0}&username={1}&rtkey={2}&client_id={3}&timestamp={4}&rt={5}"
                            , Const.Access_Token
                            , Const.Username
                            , Convert.ToBase64String(Encoding.UTF8.GetBytes(ToMD5(1000000 + "key_sign_" + random.Next(1, 1000000))))
                            , Const.WebApiClientId
                            , timeStamp
                            , ToMD5((1000000 + random.Next(1, 1000000)) + "")
                        );
                    json = RequestTool.Post(Const.DunWebApiDomain + "/web/" + method, urlParams, new Dictionary<string, System.IO.Stream>(), authParams, timeoutMilliseconds);
					json = GetDecodeData(json);
					result = json;
					success = true;
                    Debug.Log("json:" + json);
                }
				catch (Exception ex)
				{
					Debug.LogError(DateTime.Now + " PostRestResult connect api error. " + Const.DunWebApiDomain + " Exception:" + ex.Message);
					success = false;
                    FindDomain();
				}
                finally
                {
                    tryTimes++;
                }

                if (!success && tryTimes > RetryTimes)
                {
                    result = "{\"error_info\":{\"message\":\"网络异常\",\"code\":\"404\"}}";
                    break;
                }
            }

			MonoBehaviourDispatcher.instance.AddAction(delegate ()
			{
				if (action != null)
				{
					action.BeginPCall();
					action.Push(result);
					action.PCall();
					action.EndPCall();
				}
			});
		})).Start();
		
	}

	public static void PutRestResult(string method, string urlParams, LuaFunction action = null, int RetryTimes = 5)
	{

        Const.DunWebApiDomain = Const.GetDunWebApiDomain();

        new Thread(new ThreadStart(delegate ()
		{
			string json = string.Empty;

			bool success = false;
			int tryTimes = 0;

			string result = null;

			while (!success)
			{
				try
				{
					string timeStamp = (DateTime.UtcNow - new DateTime(1970, 1, 1, 0, 0, 0, 0)).TotalMilliseconds.ToString();
					RequestTool.appkey = Const.WebApiAppKey;
                    string authParams = string.Format("access_token={0}&username={1}&rtkey={2}&client_id={3}&timestamp={4}&rt={5}"
                            , Const.Access_Token
                            , Const.Username
                            , Convert.ToBase64String(Encoding.UTF8.GetBytes(ToMD5(1000000 + "key_sign_" + random.Next(1, 1000000))))
                            , Const.WebApiClientId
                            , timeStamp
                            , ToMD5((1000000 + random.Next(1, 1000000)) + "")
                        );
                    json = RequestTool.Put(Const.DunWebApiDomain + "/web/" + method, urlParams, new Dictionary<string, System.IO.Stream>(), authParams);
					json = GetDecodeData(json);
                    result = json;
                    success = true;
                    Debug.Log("json:" + json);
                }
				catch (Exception ex)
				{
					Debug.LogError("PutRestResult connect api error. " + Const.DunWebApiDomain + " Exception:" + ex.Message);
					success = false;
                    FindDomain();
				}
                finally
                {
                    tryTimes++;
                }

                if (!success && tryTimes > RetryTimes)
                {
                    result = "{\"error_info\":{\"message\":\"网络异常\",\"code\":\"404\"}}";
                    break;
                }
            }

			MonoBehaviourDispatcher.instance.AddAction(delegate ()
			{
				if (action != null)
				{
					action.BeginPCall();
					action.Push(result);
					action.PCall();
					action.EndPCall();
				}
			});
		})).Start();
		

	}

	public static string DeleteRestResult(string method, string urlParams, int RetryTimes = 5)
	{
        //string json = RequestTool.Delete(Const.WebApiDomain + "/web/" + method, urlParams, authParams);
        Const.DunWebApiDomain = Const.GetDunWebApiDomain();


        string json = string.Empty;

		bool success = false;
		int tryTimes = 0;

		while (!success)
		{
			try
			{
				string timeStamp = (DateTime.UtcNow - new DateTime(1970, 1, 1, 0, 0, 0, 0)).TotalMilliseconds.ToString();
				RequestTool.appkey = Const.WebApiAppKey;
				string authParams = string.Format("access_token={0}&username={1}&rtkey={2}&client_id={3}&timestamp={4}&rt={5}"
                            , Const.Access_Token
                            , Const.Username
                            , Convert.ToBase64String(Encoding.UTF8.GetBytes(ToMD5(1000000 + "key_sign_" + random.Next(1, 1000000))))
                            , Const.WebApiClientId
                            , timeStamp
                            , ToMD5((1000000 + random.Next(1, 1000000))+"")
                        );
                json = RequestTool.Delete(Const.DunWebApiDomain + "/web/" + method, urlParams, authParams);
				json = GetDecodeData(json);
				success = true;
			}
			catch (System.Net.WebException ex)
			{
				Debug.LogError("connect api timeout. " + Const.DunWebApiDomain + ",err:"+ex.Message);
				success = false;
                FindDomain();
			}
            finally
            {
                tryTimes++;
            }

            if (!success && tryTimes > RetryTimes)
            {
                json = "{\"error_info\":{\"message\":\"网络异常\",\"code\":\"404\"}}";
                break;
            }
        }

		return json;
	}

	public static string GetDecodeData(string json)
	{
		JObject jo = (JObject)JsonConvert.DeserializeObject(json);
		if (jo["returnbody"] != null)
		{
			bool bIsOri = (bool)jo["isori"];
			if (bIsOri)
			{
				var value = jo["returnbody"];
				
				string ret = RequestTool.GetDecodeString((string)(value));
				return ret;
			}
		}
		return json;
	}


    private static string ToMD5(string sourcestring)
    {
        byte[] result = Encoding.UTF8.GetBytes(sourcestring);    //tbPass为输入密码的文本框
        MD5 md5 = new MD5CryptoServiceProvider();
        byte[] output = md5.ComputeHash(result);
        return BitConverter.ToString(output).Replace("-", "").ToLower();
    }

}