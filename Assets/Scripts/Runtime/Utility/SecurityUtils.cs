using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Security.Cryptography;
using System.Text;
using UnityEngine;


public class SecurityUtils
{
    //private static byte[] Key;
    //private static byte[] IV;
    public static byte[] EncryptData(byte[] source, byte[] key, byte[] iv)
    {
        using (var aes = Aes.Create())
        {
            aes.Key = key;
            aes.IV = iv;

            using (var encryptor = aes.CreateEncryptor(aes.Key, aes.IV))
            using (var resultStream = new MemoryStream())
            {
                using (var aesStream = new CryptoStream(resultStream, encryptor, CryptoStreamMode.Write))
                using (var plainStream = new MemoryStream(source))
                {
                    byte[] Buffer = new byte[1024];
                    int readBytes = 0;
                    while ((readBytes = plainStream.Read(Buffer, 0, Buffer.Length)) > 0)
                    {
                        aesStream.Write(Buffer, 0, readBytes);
                    }

                    //plainStream.CopyTo(aesStream);
                }

                return resultStream.ToArray();
            }
        }
    }

    public static byte[] DecryptData(byte[] source, byte[] key, byte[] iv)
    {
        using (var aes = Aes.Create())
        {
            aes.Key = key;
            aes.IV = iv;

            using (var decryptor = aes.CreateDecryptor(aes.Key, aes.IV))
            using (var resultStream = new MemoryStream())
            {
                using (var aesStream = new MemoryStream(source))
                using (var plainStream = new CryptoStream(aesStream, decryptor, CryptoStreamMode.Read))
                {
                    byte[] Buffer = new byte[1024];
                    int readBytes = 0;
                    while ((readBytes = plainStream.Read(Buffer, 0, Buffer.Length)) > 0)
                    {
                        resultStream.Write(Buffer, 0, readBytes);
                    }
                    //plainStream.CopyTo(aesStream);
                }

                return resultStream.ToArray();
            }
        }
    }

    public static void DeConfusionKeyIV(byte[] confusionedKeyIV, out byte[] key, out byte[] iv)
    {
        //找到起始位置
        int startPos = 255 - (int)confusionedKeyIV[171];

        //byte[] key = new byte[32];
        //byte[] iv = new byte[16];

        key = new byte[32];
        iv = new byte[16];

        for (int i = 0; i < key.Length; i++)
        {
            key[i] = confusionedKeyIV[startPos + i * 2];
        }

        for (int i = 0; i < iv.Length; i++)
        {
            iv[i] = confusionedKeyIV[startPos + i * 2 + 1];
        }

        //Key = key;
        //IV = iv;

        //Console.WriteLine("解密key：" + key.Select(p => p.ToString()).Aggregate((p, n) => p + "," + n));
        //Console.WriteLine("解密iv：" + iv.Select(p => p.ToString()).Aggregate((p, n) => p + "," + n));
    }

    private static bool isIpNewVersion = false;
    private static int untryIpIndex = -1;

    private static List<int> untryIndexs = new List<int>();
    private static Dictionary<string, List<int>> untrySortedIndexs = new Dictionary<string, List<int>>();

    private static int ipCount = 0;
    public static string FindIp(string carrier)
    {
        if (true)
            return "";
    }

    private static string FindIpVersion2(string carrier, string[] arrStr)
    {
        if (string.IsNullOrEmpty(carrier))
        {
            //取BGP
            return FindBGPIp(arrStr);
        }
        else
        {
            string ca = untrySortedIndexs.Keys.Where(p => carrier.Contains(p)).FirstOrDefault();
            if (string.IsNullOrEmpty(ca))
            {
                //取BGP
                return FindBGPIp(arrStr);
            }
            else
            {
                int caIpCount = untrySortedIndexs[ca].Count;
                if (caIpCount == 0)
                {
                    //取BGP
                    return FindBGPIp(arrStr);
                }
                else
                {
                    //随机取运营商
                    System.Random random = new System.Random();
                    int randomIndex = random.Next(0, caIpCount);
                    int ipIndex = untrySortedIndexs[ca][randomIndex];
                    untrySortedIndexs[ca].RemoveAt(randomIndex);

                    string contentstr = arrStr[ipIndex + 2];

                    string kvstr = arrStr[0];
                    byte[] confusionedKeyIV = Convert.FromBase64String(kvstr.Trim());
                    byte[] key;
                    byte[] iv;
                    DeConfusionKeyIV(confusionedKeyIV, out key, out iv);
                    string ip = Encoding.UTF8.GetString(DecryptData(Convert.FromBase64String(contentstr.Trim()), key, iv));
                    Debug.Log("find ip:[" + ip + "]");
                    //Const.IpAddress = ip;
                    return ip;
                }
            }
        }
    }

    private static string FindBGPIp(string[] arrStr)
    {
        if (!untrySortedIndexs.ContainsKey("BGP"))
            return "";

        int bgpCount = untrySortedIndexs["BGP"].Count;
        //随机取BGP
        System.Random random = new System.Random();
        int randomIndex = random.Next(0, bgpCount);
        int ipIndex = untrySortedIndexs["BGP"][randomIndex];
        untrySortedIndexs["BGP"].RemoveAt(randomIndex);

        string contentstr = arrStr[ipIndex + 2];

        string kvstr = arrStr[0];
        byte[] confusionedKeyIV = Convert.FromBase64String(kvstr.Trim());
        byte[] key;
        byte[] iv;
        DeConfusionKeyIV(confusionedKeyIV, out key, out iv);
        string ip = Encoding.UTF8.GetString(DecryptData(Convert.FromBase64String(contentstr.Trim()), key, iv));
        Debug.Log("find ip:[" + ip + "]");
        //Const.IpAddress = ip;
        return ip;
    }

    private static string FindIpVersion1(string[] arrStr)
    {
        //int ipCount = arrStr.Length - 1;

        //记录ip index列表
        //if (untryIndexs.Count == 0)
        //    for (int i = 0; i < ipCount; i++)
        //    {
        //        untryIndexs.Add(i);
        //    }

        //if (ipIndex + 1 >= arrStr.Length)
        if (untryIndexs.Count == 0)
        {
            return "";
        }

        //随机取ip
        System.Random random = new System.Random();
        untryIpIndex = random.Next(0, untryIndexs.Count);
        int ipIndex = untryIndexs[untryIpIndex];
        untryIndexs.RemoveAt(untryIpIndex);
        //currentIpIndex = (currentIpIndex + 1) % ipCount;

        string contentstr = arrStr[ipIndex + 1];

        string kvstr = arrStr[0];
        byte[] confusionedKeyIV = Convert.FromBase64String(kvstr.Trim());
        byte[] key;
        byte[] iv;
        DeConfusionKeyIV(confusionedKeyIV, out key, out iv);
        string ip = Encoding.UTF8.GetString(DecryptData(Convert.FromBase64String(contentstr.Trim()), key, iv));
        //string ip = Encoding.UTF8.GetString(DecryptData(Convert.FromBase64String(contentstr.Trim())));
        Debug.Log("find ip:[" + ip + "]");
        //Const.IpAddress = ip;
        return ip;
    }

    public static void DownloadSam()
    {
       
    }

    private static bool isDomainNewVersion = false;
    private static int untryDomainIndex = -1;

    private static List<int> untryDomainIndexs = new List<int>();
    private static Dictionary<string, List<int>> untryDomainSortedIndexs = new Dictionary<string, List<int>>();
    private static int domainCount = 0;
    public static string FindDomain(string carrier)
    {
        if (true)
            return "";
    }

    private static string FindDomainVersion2(string carrier, string[] arrStr)
    {
        if (string.IsNullOrEmpty(carrier))
        {
            //取BGP
            return FindBGPDomain(arrStr);
        }
        else
        {
            string ca = untryDomainSortedIndexs.Keys.Where(p => carrier.Contains(p)).FirstOrDefault();
            if (string.IsNullOrEmpty(ca))
            {
                //取BGP
                return FindBGPDomain(arrStr);
            }
            else
            {
                int caIpCount = untryDomainSortedIndexs[ca].Count;
                if (caIpCount == 0)
                {
                    //取BGP
                    return FindBGPDomain(arrStr);
                }
                else
                {
                    //随机取运营商
                    System.Random random = new System.Random();
                    int randomIndex = random.Next(0, caIpCount);
                    int ipIndex = untryDomainSortedIndexs[ca][randomIndex];
                    untryDomainSortedIndexs[ca].RemoveAt(randomIndex);

                    string contentstr = arrStr[ipIndex + 2];

                    string kvstr = arrStr[0];
                    byte[] confusionedKeyIV = Convert.FromBase64String(kvstr.Trim());
                    byte[] key;
                    byte[] iv;
                    DeConfusionKeyIV(confusionedKeyIV, out key, out iv);
                    string ip = Encoding.UTF8.GetString(DecryptData(Convert.FromBase64String(contentstr.Trim()), key, iv));
                    Debug.Log("find ip:[" + ip + "]");
                    //Const.IpAddress = ip;
                    return ip;
                }
            }
        }
    }

    private static string FindBGPDomain(string[] arrStr)
    {
        if (!untryDomainSortedIndexs.ContainsKey("BGP"))
            return "";

        int bgpCount = untryDomainSortedIndexs["BGP"].Count;
        //随机取BGP
        System.Random random = new System.Random();
        int randomIndex = random.Next(0, bgpCount);
        int ipIndex = untryDomainSortedIndexs["BGP"][randomIndex];
        untryDomainSortedIndexs["BGP"].RemoveAt(randomIndex);

        string contentstr = arrStr[ipIndex + 2];

        string kvstr = arrStr[0];
        byte[] confusionedKeyIV = Convert.FromBase64String(kvstr.Trim());
        byte[] key;
        byte[] iv;
        DeConfusionKeyIV(confusionedKeyIV, out key, out iv);
        string ip = Encoding.UTF8.GetString(DecryptData(Convert.FromBase64String(contentstr.Trim()), key, iv));
        Debug.Log("find domain:[" + ip + "]");
        //Const.IpAddress = ip;
        return ip;
    }

    private static string FindDomainVersion1(string[] arrStr)
    {
        if (untryDomainIndexs.Count == 0)
            return "";

        //随机取domain
        System.Random random = new System.Random();
        untryDomainIndex = random.Next(0, untryDomainIndexs.Count);
        int ipIndex = untryDomainIndexs[untryDomainIndex];
        untryDomainIndexs.RemoveAt(untryDomainIndex);
        //currentIpIndex = (currentIpIndex + 1) % ipCount;

        string contentstr = arrStr[ipIndex + 1];

        string kvstr = arrStr[0];
        byte[] confusionedKeyIV = Convert.FromBase64String(kvstr.Trim());
        byte[] key;
        byte[] iv;
        DeConfusionKeyIV(confusionedKeyIV, out key, out iv);
        string domain = Encoding.UTF8.GetString(DecryptData(Convert.FromBase64String(contentstr.Trim()), key, iv));
        Debug.Log("find domain:[" + domain + "]");
        //Const.IpAddress = ip;
        return domain;
    }

    public static void DownloadTom()
    {
        
    }

    /// <summary>
    /// 从ip138获取ip和运营商信息
    /// </summary>
    public static string GetIpAndCarrier(string ip = null)
    {
        //if (string.IsNullOrEmpty(ip))
        //    ip = HttpContext.Current.Request.UserHostAddress;
        if (string.IsNullOrEmpty(Const.Ip138Token))
            return "";

        string result = "";
        try
        {
            string url = string.Format("http://api.ip138.com/query/?ip={0}&datatype={1}&token={2}", ip, "txt", Const.Ip138Token);
            using (WebClient client = new WebClientto(2000))
            {
                byte[] data = client.DownloadData(url);
                result = System.Text.Encoding.UTF8.GetString(data);
            }
        }
        catch (Exception ex)
        {
            Debug.Log(ex.ToString());
        }

        return result;
    }

	/// <summary>
	/// 从服务器获取ip和运营商信息
	/// </summary>
	public static string GetIpAndCarrierFromServer()
	{
		string result = "";
		try
		{
			string url = string.Format("http://47.88.88.48:8080/tt.jsp");
			using (WebClient client = new WebClientto(10000))
			{
				byte[] data = client.DownloadData(url);
				result = System.Text.Encoding.UTF8.GetString(data);
			}
		}
		catch (Exception ex)
		{
			Debug.Log(ex.ToString());
		}

		return result;
	}

	/// <summary>
	/// MD5加密字符串
	/// </summary>
	/// <param name="str"></param>
	/// <returns></returns>
	public static string Md5(string str)
	{
		byte[] result = Encoding.UTF8.GetBytes(str);    //tbPass为输入密码的文本框
		MD5 md5 = new MD5CryptoServiceProvider();
		byte[] output = md5.ComputeHash(result);
		return BitConverter.ToString(output).Replace("-", "").ToLower();
	}

}

