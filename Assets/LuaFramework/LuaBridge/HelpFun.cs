using LuaInterface;
using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using UnityEngine;
using UnityEngine.Networking;
using UnityEngine.UI;
using ZXing;
using ZXing.QrCode;

public static class HelpFun
{

	public static Dictionary<string, Sprite> m_SpriteList = new Dictionary<string, Sprite>();

	//打测试时间日志
	public static void LogTime(string szTimePotint)
	{
		Debug.Log("<color=#3300ff>" + "测试时间点__" + szTimePotint + ": " + Time.realtimeSinceStartup + "</color>");
	}

	//打印主要消息
	public static void LogMain(string szMsg)
	{
		LogWithColor("DB00BAFF", szMsg);
	}

	//打印主要消息
	public static void LogErrorMain(string szMsg)
	{
		LogWithColor("FF004FFF", szMsg);
	}

	//带颜色打印日志信息  颜色为16进制字符串
	public static void LogWithColor(string szColor, string msg)
	{
		Debug.Log("<color=#" + szColor + ">" + msg + "</color>");
	}

	public static void DownLoadAndSetImage(string downloadPath, Image img)
	{
        if (string.IsNullOrEmpty(downloadPath))
        {
            return;
        }

		if( m_SpriteList.ContainsKey(downloadPath))
		{
			img.sprite = m_SpriteList[downloadPath];
		}else
		{
			MonoBehaviourDispatcher.instance.AddCoroutine(DownLoadAndSetImageCoroutine(downloadPath, img));
		}
	}

	static IEnumerator DownLoadAndSetImageCoroutine(string downloadPath, Image img)
	{
		//开始下载图片
		WWW www = new WWW(downloadPath);
        while (!www.isDone)
        {
            yield return new WaitForEndOfFrame();
        }

        if (www != null && string.IsNullOrEmpty(www.error))
        {
            //下载完成，保存图片到路径filePath
            Texture2D texture2D = www.texture;
            byte[] bytes = texture2D.EncodeToPNG();

            Sprite tempSp = Sprite.Create(texture2D, new Rect(0, 0, texture2D.width, texture2D.height), Vector2.zero);
            if (img != null)
            {
                img.sprite = tempSp;
            }
           
            //img.SetNativeSize();

            //保存到缓存
            if (!m_SpriteList.ContainsKey(downloadPath))
            {
                m_SpriteList.Add(downloadPath, tempSp);
            }

            //将图片赋给场景上的Sprite
            if (img == null)
            {
                www.Dispose();
                yield break;
            }

            www.Dispose();
        }
        else
        {
            Debug.LogWarning("下载失败: " + downloadPath);
        }
	
	}

	//清除一个Transform所有的子控件
	public static void DeleteAllChild(Transform trans)
	{
		if (trans == null)
		{
			return;
		}

		while (trans.childCount > 0)
		{
			GameObject.DestroyImmediate(trans.GetChild(0).gameObject);
		}
		return;
	}

	//设置一个物体几其所有child为Temp的层级
	public static void SetUILayer(GameObject objTar, int emLayer)
	{
		if (objTar == null)
		{
			return;
		}
		objTar.layer = (int)emLayer;

		int n = objTar.transform.childCount;
		for (int i = 0; i < n; ++i)
		{
			SetUILayer(objTar.transform.GetChild(i).gameObject, emLayer);
		}
	}

	public static void GetHttpTxt(string txtPath, LuaFunction fun)
	{
		MonoBehaviourDispatcher.instance.AddCoroutine(GetHttpTxtCoroutine(txtPath, fun));
	}


	private static IEnumerator GetHttpTxtCoroutine(string txtPath, LuaFunction fun)
	{
		UnityWebRequest webRequest = UnityWebRequest.Get(txtPath);
		webRequest.timeout = 2;

		yield return webRequest.SendWebRequest();
		while (!webRequest.isDone)
		{
			yield return null;
		}
		string line = "";
        string isSuccess = "false";
		if (webRequest.isHttpError || webRequest.isNetworkError)
		{
			line = webRequest.error;
            isSuccess = "false";
            Debug.Log(webRequest.error);
		}
		else
		{
			line = webRequest.downloadHandler.text;
            isSuccess = "true";
            Debug.Log(webRequest.downloadHandler.text);
		}
		
		if (fun != null && fun.GetReference() != 0)
		{
			fun.BeginPCall();
            fun.Push(isSuccess);
            fun.Push(line);
            fun.PCall();
			fun.EndPCall();
		}
	
		
		yield break;
	}

	public static List<string> SpliteStr(string str, char splitStr)
	{
		string[] listStr = str.Split(splitStr);
		List<string> list = new List<string>();
		for (int i = 0; i < listStr.Length; ++i)
		{
			list.Add(listStr[i]);
		}

		return list;
	}

	//判断文件是否存在
	public static bool IsFileExists(string path)
	{
		return File.Exists(path);
	}

	//删除文件
	public static void DeleteFile(string path)
	{
		if (File.Exists(path))
		{
			File.Delete(path);
		}
	}

	public static void DeleteDirectory(string path)
	{
		if (Directory.Exists(path))
		{
			Directory.Delete(path, true);
		}
	}

	public static void CreateDirectory(string path)
	{
		if (!Directory.Exists(path))
		{
			Directory.CreateDirectory(path);
		}
	}

	public static List<string> SplitString(string str, string c)
	{
		List<string> list = new List<string>();
        char[] strSplit = new char[c.Length];
        for (int i = 0; i < c.Length; ++i)
        {
            strSplit[i] = c[i];
        }
		string[] sArr = str.Split(strSplit);
		
		for (int i = 0; i < sArr.Length; ++i)
		{
			list.Add(sArr[i]);
		}

		return list;
	}

	public static void HttpGetMessage(string url, LuaFunction fun)
	{
		HttpWebRequest httpRequest = (HttpWebRequest)WebRequest.Create(url);
		httpRequest.Timeout = 2000;
		httpRequest.Method = "GET";
		HttpWebResponse httpResponse = (HttpWebResponse)httpRequest.GetResponse();
		StreamReader sr = null;
		try
		{
			sr = new StreamReader(httpResponse.GetResponseStream(), System.Text.Encoding.UTF8);
			string result = sr.ReadToEnd();
			int status = (int)httpResponse.StatusCode;
			if (fun != null)
			{
				fun.BeginPCall();
				fun.Push(status);
				fun.Push(result);
				fun.PCall();
				fun.EndPCall();
			}
		}
		catch (Exception e)
		{
			if (sr != null)
			{
				sr.Close();
			}
			LogMain("HttpGetMessage error " + e);
		}
	}

	public static byte[] StreamToByte(Stream stream)
	{
		byte[] buffer = new byte[stream.Length];
		stream.Read(buffer, 0, buffer.Length);

		//读完后跳到开始流的开始位置  
		stream.Seek(0, SeekOrigin.Begin);
		return buffer;
	}

	public static void HttpGetFileMsg(string url, LuaFunction fun)
	{
		HttpWebRequest httpRequest = (HttpWebRequest)WebRequest.Create(url);
		httpRequest.Timeout = 2000;
		httpRequest.Method = "GET";
		HttpWebResponse httpResponse = (HttpWebResponse)httpRequest.GetResponse();
		BinaryReader sr = null;
		try
		{
			int status = (int)httpResponse.StatusCode;
			Stream responseStream = httpResponse.GetResponseStream();
			MemoryStream stmMemory = new MemoryStream();
			byte[] buffer = new byte[64 * 1024];
			int i;
			while ((i = responseStream.Read(buffer, 0, buffer.Length)) > 0)
			{
				stmMemory.Write(buffer, 0, i);
			}
			byte[] arraryByte = stmMemory.ToArray();
			stmMemory.Close();
			HelpFun.LogMain(arraryByte.Length + "");
			if (fun != null)
			{
				fun.BeginPCall();
				fun.Push(status);
				fun.PushByteBuffer(arraryByte);
				fun.PCall();
				fun.EndPCall();
			}
		}
		catch (Exception e)
		{
			if (sr != null)
			{
				sr.Close();
			}
			LogMain("HttpGetMessage error " + e);
		}
	}

	public static string HttpOnlyGetMessage(string url)
	{
		HttpWebRequest httpRequest = (HttpWebRequest)WebRequest.Create(url);
		httpRequest.Timeout = 2000;
		httpRequest.Method = "GET";
		HttpWebResponse httpResponse = (HttpWebResponse)httpRequest.GetResponse();
		StreamReader sr = null;
		try
		{
			sr = new StreamReader(httpResponse.GetResponseStream(), System.Text.Encoding.UTF8);
			string result = sr.ReadToEnd();
			return result;
		}
		catch (Exception e)
		{
			if (sr != null)
			{
				sr.Close();
			}
			LogMain("HttpGetMessage error " + e);
		}
		return "";
	}

	//获取文本内容
	public static string GetTxtMessage(string path, string defaul, float outTime)
	{
		string url = path;

		float fTime = Time.realtimeSinceStartup;
		WWW www = new WWW(url);
		while (!www.isDone)
		{
			if (!String.IsNullOrEmpty(www.error))
			{
				Debug.LogError("GetTxtMessage error " + www.error);
				return defaul;
			}
			if (Time.realtimeSinceStartup - fTime > outTime)
			{
				Debug.LogError("GetTxtMessage out time");
				return defaul;
			}
		}

        if (!String.IsNullOrEmpty(www.error))
        {
            Debug.LogError("GetTxtMessage error " + www.error);
            return defaul;
        }
        return www.text;
		//return File.ReadAllText(url);
	}

	//比较版本
	public enum VERSION_STATE
	{
		ERROR = -1,
		EQUAL = 0,
		NEW = 1,
		OLD = 2,
	}

	public static void PostWebRequest(string postUrl, string paramData, LuaFunction action)
	{
		new Thread(()=>
		{
			string ret = string.Empty;
			byte[] byteArray = (Encoding.UTF8).GetBytes(paramData);//转化
			HttpWebRequest webReq = (HttpWebRequest)WebRequest.Create(new Uri(postUrl));

			webReq.Method = "POST";
			webReq.Accept = "application/text";//返回类型
			webReq.ContentType = "application/x-www-form-urlencoded";//调用类型
			webReq.ContentLength = byteArray.Length;
			using (Stream newStream = webReq.GetRequestStream())
			{
				newStream.Write(byteArray, 0, byteArray.Length);//写入参数
				using (HttpWebResponse response = (HttpWebResponse)webReq.GetResponse())
				{
				using (StreamReader sr = new StreamReader(response.GetResponseStream(), Encoding.UTF8)) ret = sr.ReadToEnd();
				}
			}
			MonoBehaviourDispatcher.instance.AddCoroutine(LuaHttpCorou(action, ret));
		}).Start();
	}

    private static IEnumerator LuaHttpCorou(LuaFunction action, string data)
    {
        if (action != null)
        {
            action.BeginPCall();
            action.Push(data);
            action.PCall();
            action.EndPCall();
        }
        yield break;
    }

	public static double Get1970TimeStamp()
	{
        TimeSpan ts = DateTime.UtcNow - new DateTime(1970, 1, 1, 0, 0, 0, 0);
        return ts.TotalSeconds;
    }

     /// <summary>
        /// 获取字符串中的数字 
        /// </summary>
        /// <param name="str">字符串</param>
        /// <returns>数字</returns>
    public static float GetNumberByString(string str)
	{
        float result = 0;

        if (!string.IsNullOrEmpty(str))
        {
            // 正则表达式剔除非数字字符（不包含小数点.）
            str = Regex.Replace(str, @"[^\d.\d]", "");
            // 如果是数字，则转换为decimal类型
            if (Regex.IsMatch(str, @"^[+-]?\d*[.]?\d*$"))
            {
               result = float.Parse(str);
            }
        }

        return result;
    }

	public static bool GameObjectIsNull(GameObject obj)
	{
		return obj == null;
    }

    /// <summary>
    /// 要所网站链接生成QRCode
    /// </summary>
    /// <param name="url"></param>
    /// <param name="width"></param>
    /// <param name="height"></param>
    /// <returns></returns>
    public static Sprite GetQRCodeForUrl(string url, int width, int height)
    {
        var writer = new BarcodeWriter
        {
            Format = BarcodeFormat.QR_CODE,
            Options = new QrCodeEncodingOptions
            {
                Margin = 0,
                Height = height,
                Width = width
            }
        };
        Color32[] colors = writer.Write(url);

        Texture2D tex2D = new Texture2D(width, height);
        tex2D.SetPixels32(colors);
        tex2D.Apply();

        return Sprite.Create(tex2D, new Rect(0, 0, width, height), new Vector2(0.5f, 0.5f));
    }

    public static float GetAngle(Vector3 from_, Vector3 to_)
    {
        //两点的x、y值
        float x = from_.x - to_.x;
        float y = from_.y - to_.y;

        //斜边长度
        float hypotenuse = Mathf.Sqrt(Mathf.Pow(x, 2f) + Mathf.Pow(y, 2f));

        //求出弧度
        float cos = x / hypotenuse;
        float radian = Mathf.Acos(cos);

        //用弧度算出角度    
        float angle = 180 / (Mathf.PI / radian);

        if (y < 0)
        {
            angle = -angle;
        }
        else if ((y == 0) && (x < 0))
        {
            angle = 180;
        }
        return angle;
    }

	public static void DownLoadImage(string downloadPath, LuaFunction fun)
	{
        if (string.IsNullOrEmpty(downloadPath))
        {
            return;
        }

		if( m_SpriteList.ContainsKey(downloadPath))
		{
			Sprite sprite = m_SpriteList[downloadPath];
			if (fun != null) 
			{
				fun.BeginPCall();
				fun.Push(sprite);
				fun.PCall();
				fun.EndPCall();
			}
		}else
		{
			MonoBehaviourDispatcher.instance.AddCoroutine(DownLoadImageCoroutine(downloadPath, fun));
		}
	}

	static IEnumerator DownLoadImageCoroutine(string downloadPath, LuaFunction fun)
	{
		//开始下载图片
		WWW www = new WWW(downloadPath);
        while (!www.isDone)
        {
            yield return new WaitForEndOfFrame();
        }

        if (www != null && string.IsNullOrEmpty(www.error))
        {
            //下载完成，保存图片到路径filePath
            Texture2D texture2D = www.texture;
            byte[] bytes = texture2D.EncodeToPNG();

            Sprite tempSp = Sprite.Create(texture2D, new Rect(0, 0, texture2D.width, texture2D.height), Vector2.zero);
            if (fun != null)
            {
                fun.BeginPCall();
				fun.Push(tempSp);
				fun.PCall();
				fun.EndPCall();
            }
           
            //img.SetNativeSize();

            //保存到缓存
            if (!m_SpriteList.ContainsKey(downloadPath))
            {
                m_SpriteList.Add(downloadPath, tempSp);
            }

            www.Dispose();
        }
        else
        {
            Debug.LogWarning("下载失败: " + downloadPath);
        }
	
	}

}
