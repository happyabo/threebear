using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Net;
using System.IO;
using System.Net.Security;
using System.Security.Cryptography.X509Certificates;
using System.Security.Cryptography;
using UnityEngine;
using Random = System.Random;

public class RequestTool
{
    private static Random random = new Random(Guid.NewGuid().GetHashCode());
    //加密秘钥
    public static byte[] MSG_ENCODE_MAP =
    {
        0x6D,   0x48,   0xCE,   0x70,   0x09,   0xF1,   0x51,   0x0B,   0xF5,   0x86,   0xFE,   0x6F,   0xE2,   0x4F,   0x95,   0x6A,
        0xFA,   0x03,   0xB2,   0x60,   0xEE,   0x34,   0xF3,   0x04,   0x94,   0x7E,   0x24,   0x47,   0xB6,   0x49,   0xF9,   0x3E,
        0x63,   0xC3,   0x06,   0xAF,   0x7D,   0x18,   0x75,   0xF7,   0x55,   0xB7,   0xD9,   0x0D,   0x0A,   0x99,   0x45,   0x2F,
        0xE1,   0xCB,   0x1B,   0xB3,   0x36,   0x30,   0x3B,   0x39,   0x59,   0xC9,   0xD8,   0x8E,   0xCA,   0x0C,   0x58,   0xA9,
        0x8D,   0xBE,   0x10,   0x22,   0x50,   0xE3,   0xEC,   0xE0,   0x92,   0xB8,   0x12,   0x3C,   0x5F,   0xE8,   0xFC,   0xFB,
        0x37,   0xEF,   0x68,   0xDE,   0x31,   0x4A,   0x0E,   0x35,   0x8C,   0xC7,   0x64,   0xAC,   0x40,   0xDF,   0x2A,   0x54,
        0x6C,   0x2E,   0x84,   0x4E,   0x91,   0x27,   0xDB,   0x00,   0xD6,   0x38,   0x23,   0x82,   0x21,   0x01,   0xD5,   0x76,
        0xC6,   0xD7,   0x5E,   0xD0,   0xA3,   0x77,   0x81,   0x4C,   0xB0,   0xD1,   0x9A,   0x85,   0x8B,   0x42,   0xA8,   0xA7,
        0x93,   0xBD,   0xD2,   0x26,   0x72,   0xB1,   0x74,   0x14,   0x16,   0x69,   0x0F,   0xFD,   0x25,   0x98,   0x19,   0x96,
        0xEB,   0xF0,   0xDD,   0x62,   0x9B,   0x5B,   0xAA,   0xF4,   0xB5,   0x3F,   0x9C,   0xB4,   0x90,   0x67,   0x7B,   0xA1,
        0x88,   0x7A,   0xE9,   0x5D,   0x29,   0xBA,   0xF8,   0x1C,   0x6E,   0x44,   0xC2,   0x41,   0x65,   0x80,   0x1E,   0x20,
        0xC4,   0x08,   0x9D,   0x9F,   0x5A,   0x52,   0x17,   0x3D,   0x1A,   0xDC,   0x7C,   0x33,   0x28,   0xC1,   0x89,   0xB9,
        0xE7,   0x73,   0x83,   0xAE,   0xA6,   0xBC,   0x61,   0x3A,   0xF6,   0xCD,   0xEA,   0x4D,   0x9E,   0x6B,   0xA2,   0x32,
        0x13,   0x79,   0xED,   0x97,   0xD3,   0xE4,   0x46,   0x2D,   0x66,   0xBF,   0x53,   0x56,   0x43,   0xCC,   0xFF,   0xAD,
        0xC8,   0x07,   0x5C,   0xF2,   0x02,   0x87,   0x8F,   0x11,   0xAB,   0x57,   0xA5,   0xA0,   0x71,   0xD4,   0xBB,   0xC0,
        0x2B,   0x1D,   0x15,   0xC5,   0xDA,   0xE6,   0xCF,   0x05,   0x2C,   0x4B,   0x78,   0xE5,   0x7F,   0x1F,   0xA4,   0x8A,
    };

    //解密秘钥
    public static byte[] MSG_DECODE_MAP =
    {
        0x67,   0x6D,   0xE4,   0x11,   0x17,   0xF7,   0x22,   0xE1,   0xB1,   0x04,   0x2C,   0x07,   0x3D,   0x2B,   0x56,   0x8A,
        0x42,   0xE7,   0x4A,   0xD0,   0x87,   0xF2,   0x88,   0xB6,   0x25,   0x8E,   0xB8,   0x32,   0xA7,   0xF1,   0xAE,   0xFD,
        0xAF,   0x6C,   0x43,   0x6A,   0x1A,   0x8C,   0x83,   0x65,   0xBC,   0xA4,   0x5E,   0xF0,   0xF8,   0xD7,   0x61,   0x2F,
        0x35,   0x54,   0xCF,   0xBB,   0x15,   0x57,   0x34,   0x50,   0x69,   0x37,   0xC7,   0x36,   0x4B,   0xB7,   0x1F,   0x99,
        0x5C,   0xAB,   0x7D,   0xDC,   0xA9,   0x2E,   0xD6,   0x1B,   0x01,   0x1D,   0x55,   0xF9,   0x77,   0xCB,   0x63,   0x0D,
        0x44,   0x06,   0xB5,   0xDA,   0x5F,   0x28,   0xDB,   0xE9,   0x3E,   0x38,   0xB4,   0x95,   0xE2,   0xA3,   0x72,   0x4C,
        0x13,   0xC6,   0x93,   0x20,   0x5A,   0xAC,   0xD8,   0x9D,   0x52,   0x89,   0x0F,   0xCD,   0x60,   0x00,   0xA8,   0x0B,
        0x03,   0xEC,   0x84,   0xC1,   0x86,   0x26,   0x6F,   0x75,   0xFA,   0xD1,   0xA1,   0x9E,   0xBA,   0x24,   0x19,   0xFC,
        0xAD,   0x76,   0x6B,   0xC2,   0x62,   0x7B,   0x09,   0xE5,   0xA0,   0xBE,   0xFF,   0x7C,   0x58,   0x40,   0x3B,   0xE6,
        0x9C,   0x64,   0x48,   0x80,   0x18,   0x0E,   0x8F,   0xD3,   0x8D,   0x2D,   0x7A,   0x94,   0x9A,   0xB2,   0xCC,   0xB3,
        0xEB,   0x9F,   0xCE,   0x74,   0xFE,   0xEA,   0xC4,   0x7F,   0x7E,   0x3F,   0x96,   0xE8,   0x5B,   0xDF,   0xC3,   0x23,
        0x78,   0x85,   0x12,   0x33,   0x9B,   0x98,   0x1C,   0x29,   0x49,   0xBF,   0xA5,   0xEE,   0xC5,   0x81,   0x41,   0xD9,
        0xEF,   0xBD,   0xAA,   0x21,   0xB0,   0xF3,   0x70,   0x59,   0xE0,   0x39,   0x3C,   0x31,   0xDD,   0xC9,   0x02,   0xF6,
        0x73,   0x79,   0x82,   0xD4,   0xED,   0x6E,   0x68,   0x71,   0x3A,   0x2A,   0xF4,   0x66,   0xB9,   0x92,   0x53,   0x5D,
        0x47,   0x30,   0x0C,   0x45,   0xD5,   0xFB,   0xF5,   0xC0,   0x4D,   0xA2,   0xCA,   0x90,   0x46,   0xD2,   0x14,   0x51,
        0x91,   0x05,   0xE3,   0x16,   0x97,   0x08,   0xC8,   0x27,   0xA6,   0x1E,   0x10,   0x4F,   0x4E,   0x8B,   0x0A,   0xDE,
    };

    public static string acceptstring = "application/json";
    public static string appkey = "";
    public static string Get(string ServerPath, string Params, string authParams)
    {
		Debug.Log("Get ServerPath:" + ServerPath);
        Debug.Log("Get Params:" + Params);
        Debug.Log("Get authParams:" + authParams);
        Debug.Log("AppKey:" + appkey);
        HttpWebRequest request = (HttpWebRequest)WebRequest.Create(ServerPath + "&" + Params);
        if (ServerPath.StartsWith("https", StringComparison.OrdinalIgnoreCase))
        {
            ServicePointManager.ServerCertificateValidationCallback = new RemoteCertificateValidationCallback(CheckValidationResult);
            request.ProtocolVersion = HttpVersion.Version10;
        }
        request.Method = "GET";
        request.ContentType = "text/html;charset=UTF-8";
        request.Accept = acceptstring;
        string signparams = String.Empty;
        //request.Headers["host"] = Const.GetWebApiHost();
        request.Headers["sign"] = GetEncodeString(authParams.Replace("&", ",") + ",signature=" + GS(ServerPath + "&" + Params, authParams, ref signparams));
        request.Headers["signp"] = "";
        request.CachePolicy = null;

        request.Timeout = 3 * 1000;

        HttpWebResponse response = (HttpWebResponse)request.GetResponse();
        Stream myResponseStream = response.GetResponseStream();
        StreamReader myStreamReader = new StreamReader(myResponseStream, Encoding.GetEncoding("utf-8"));
        string retString = myStreamReader.ReadToEnd();
        myStreamReader.Close();
        myResponseStream.Close();
        return retString;
    }


    public static string Delete(string ServerPath, string Params, string authParams)
    {
        HttpWebRequest request = (HttpWebRequest)WebRequest.Create(ServerPath + "&" + Params);
        if (ServerPath.StartsWith("https", StringComparison.OrdinalIgnoreCase))
        {
            ServicePointManager.ServerCertificateValidationCallback = new RemoteCertificateValidationCallback(CheckValidationResult);
            request.ProtocolVersion = HttpVersion.Version10;
        }
        request.Method = "DELETE";
        request.ContentType = "text/html;charset=UTF-8";
        request.Accept = acceptstring;
        string signparams = String.Empty;
        //request.Headers["host"] = Const.GetWebApiHost();
        request.Headers["sign"] = GetEncodeString(authParams.Replace("&", ",") + ",signature=" + GS(ServerPath + "&" + Params, authParams, ref signparams));
        request.Headers["signp"] = "";
        request.CachePolicy = null;

        request.Timeout = 3 * 1000;

        HttpWebResponse response = (HttpWebResponse)request.GetResponse();
        Stream myResponseStream = response.GetResponseStream();
        StreamReader myStreamReader = new StreamReader(myResponseStream, Encoding.GetEncoding("utf-8"));
        string retString = myStreamReader.ReadToEnd();
        myStreamReader.Close();
        myResponseStream.Close();
        return retString;
    }

    private static string GS(string fullPath, string authParams, ref string signparams, string formParams = "")
    {
        //fullPath = fullPath.Replace("http://", "");


        //      fullPath = Const.WebFullPath + fullPath.Substring(fullPath.IndexOf('/'));

        fullPath = fullPath.Replace(Const.DunWebApiDomain, Const.ApiServerinfo.uri);


        string[] authparambuffer = authParams.Split('&');
        List<KeyValuePair<string, string>> authp = new List<KeyValuePair<string, string>>();
        List<KeyValuePair<string, string>> fromp = new List<KeyValuePair<string, string>>();
        for (int i = 0; i < authparambuffer.Length; i++)
        {
            try
            {
                authp.Add(new KeyValuePair<string, string>(authparambuffer[i].Split('=')[0], authparambuffer[i].Split('=')[1]));
            }
            catch
            {

            }
        }
        if (!string.IsNullOrEmpty(formParams))
        {
            string[] formparambuffer = formParams.Split('&');
            for (int i = 0; i < formparambuffer.Length; i++)
            {
                try
                {
                    fromp.Add(new KeyValuePair<string, string>(formparambuffer[i].Split('=')[0], formparambuffer[i].Split('=')[1]));
                }
                catch
                {

                }
            }
        }

        fromp = fromp.OrderBy(p => p.Key).ToList();
        string formsort = string.Empty;
        foreach (var x in fromp)
        {
            formsort += x.Key + "=" + ToMD5(x.Value) + "&";
        }
        formsort = formsort.TrimEnd('&');
        signparams = formsort;
        string tmsp = authp.FirstOrDefault(p => p.Key == "timestamp").Value;
        string clientid = authp.FirstOrDefault(p => p.Key == "client_id").Value;
        string access_token = authp.FirstOrDefault(p => p.Key == "access_token").Value;
        string username = authp.FirstOrDefault(p => p.Key == "username").Value;
        //string bmd5 = ToMD5(tmsp + fullPath + formsort);
        //string amd5 = ToMD5(clientid + tmsp + appkey + access_token + username);
        String bmd5 = ToMD5(tmsp + access_token + username + username + fullPath + formsort);
        String amd5 = ToMD5(clientid + appkey + tmsp + tmsp + fullPath + access_token
            + username);
        return ToMD5(amd5.Substring(0, 9) + bmd5.Substring(2, 10) + amd5.Substring(19));
    }


    public static string Post(string ServerPath, string Params, Dictionary<string, Stream> files, string authParams, int timeoutMilliseconds = 3000)
    {
		Debug.Log(DateTime.Now + " timeoutMilliseconds="+ timeoutMilliseconds + " Post ServerPath:" + ServerPath);
		Debug.Log("Post Params:" + Params);
		Debug.Log("Post authParams:" + authParams);
		HttpWebRequest request = (HttpWebRequest)WebRequest.Create(ServerPath);
        if (ServerPath.StartsWith("https", StringComparison.OrdinalIgnoreCase))
        {
            ServicePointManager.ServerCertificateValidationCallback = new RemoteCertificateValidationCallback(CheckValidationResult);
            request.ProtocolVersion = HttpVersion.Version10;
        }
        if (!string.IsNullOrEmpty(Params))
        {
            if (!Params.EndsWith("&"))
            {
                Params = Params + "&";
            }
            Params += 
                "headsignkey=" + Convert.ToBase64String(Encoding.UTF8.GetBytes("key_sign_" + (100000000 + random.Next(1, 100000000))));
            Params += "&";
            Params += 
                "headsign=" + Convert.ToBase64String(Encoding.UTF8.GetBytes((100000000 + random.Next(1, 100000000)) + ""));
        }
        
        request.Method = "POST";
        request.Accept = acceptstring;
        string signparams = String.Empty;
        //request.Headers["host"] = Const.GetWebApiHost();
        request.Headers["sign"] = GetEncodeString(authParams.Replace("&", ",") + ",signature=" + GS(ServerPath, authParams, ref signparams, Params));
        request.Headers["signp"] = signparams;
        string BOUNDARY = Guid.NewGuid().ToString();
        string PREFIX = "--";
        string LINEND = "\r\n";
        request.ContentType = "multipart/form-data;;boundary=" + BOUNDARY;
        request.KeepAlive = true;
        //request.TransferEncoding = "UTF-8";
        request.Timeout = timeoutMilliseconds;// 3 * 1000;
        request.CachePolicy = null;

        string inputParam = Params.Trim();
        string[] paramBufffer = Params.Split('&');
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < paramBufffer.Length; i++)
        {
            if (!string.IsNullOrEmpty(paramBufffer[i]) && paramBufffer[i].IndexOf("=") > 0)
            {
                string[] currenParam = paramBufffer[i].Split('=');
                sb.Append(PREFIX);

                sb.Append(BOUNDARY);

                sb.Append(LINEND);

                sb.Append("Content-Disposition: form-data; name=\"" + currenParam[0].Trim() + "\"" + LINEND);

                sb.Append("Content-Type: text/plain; charset=UTF-8" + LINEND);

                sb.Append("Content-Transfer-Encoding: 8bit" + LINEND);

                sb.Append(LINEND);

                sb.Append(currenParam[1]);

                sb.Append(LINEND);
            }

        }
        Stream myRequestStream = request.GetRequestStream();
        StreamWriter myStreamWriter = new StreamWriter(myRequestStream, new UTF8Encoding(false));
        byte[] parmbuffer = System.Text.Encoding.UTF8.GetBytes(sb.ToString());
        myStreamWriter.BaseStream.Write(parmbuffer, 0, parmbuffer.Length);
        myStreamWriter.BaseStream.Flush();
        for (var j = 0; j < files.Count; j++)
        {

            StringBuilder sb1 = new StringBuilder();
            sb1.Append(PREFIX);

            sb1.Append(BOUNDARY);

            sb1.Append(LINEND);

            sb1.Append("Content-Disposition: form-data; name=\"file" + (j) + "\"; filename=\"" + files.Skip(j).First().Key + "\"" + LINEND);
            sb1.Append("Content-Type: application/octet-stream" + LINEND);
            sb1.Append(LINEND);
            myStreamWriter.BaseStream.Write(System.Text.Encoding.UTF8.GetBytes(sb1.ToString()), 0, System.Text.Encoding.UTF8.GetBytes(sb1.ToString()).Length);
            byte[] buffer = new byte[102400];
            long len = files.Skip(j).First().Value.Length;
            files.Skip(j).First().Value.Position = 0;
            while (len > 0)
            {
                int readlen = files.Skip(j).First().Value.Read(buffer, 0, buffer.Length);
                len = len - readlen;
                myStreamWriter.BaseStream.Write(buffer, 0, readlen);
                myStreamWriter.BaseStream.Flush();
            }

            files.Skip(j).First().Value.Close();
            myStreamWriter.BaseStream.Write(System.Text.Encoding.UTF8.GetBytes(LINEND), 0, System.Text.Encoding.UTF8.GetBytes(LINEND).Length);
            myStreamWriter.BaseStream.Flush();
        }

        byte[] end_data = System.Text.Encoding.UTF8.GetBytes(PREFIX + BOUNDARY + PREFIX + LINEND);
        myStreamWriter.BaseStream.Write(end_data, 0, end_data.Length);
        myStreamWriter.BaseStream.Flush();

        myStreamWriter.Close();

        long ctl = request.ContentLength;// = myStreamWriter.BaseStream.Length;
        HttpWebResponse response = (HttpWebResponse)request.GetResponse();
        Stream myResponseStream = response.GetResponseStream();
        StreamReader myStreamReader = new StreamReader(myResponseStream, Encoding.GetEncoding("utf-8"));
        string retString = myStreamReader.ReadToEnd();
        myStreamReader.Close();
        myResponseStream.Close();
        return retString;
    }

    private static bool CheckValidationResult(object sender, X509Certificate certificate, X509Chain chain, SslPolicyErrors errors)
    {
        return true; //总是接受  
    }

    public static string Put(string ServerPath, string Params, Dictionary<string, Stream> files, string authParams)
    {
		Debug.Log("serverPath:" + ServerPath);
        Debug.Log("Params:" + Params);
        Debug.Log("authParams:" + authParams);

        HttpWebRequest request = (HttpWebRequest)WebRequest.Create(ServerPath);
        if (ServerPath.StartsWith("https", StringComparison.OrdinalIgnoreCase))
        {
            ServicePointManager.ServerCertificateValidationCallback = new RemoteCertificateValidationCallback(CheckValidationResult);
            request.ProtocolVersion = HttpVersion.Version10;
        }
        if (!string.IsNullOrEmpty(Params))
        {
            if (!Params.EndsWith("&"))
            {
                Params = Params + "&";
            }
            Params +=
                "headsignkey=" + Convert.ToBase64String(Encoding.UTF8.GetBytes("key_sign_" + (100000000 + random.Next(1, 100000000))));
            Params += "&";
            Params +=
                "headsign=" + Convert.ToBase64String(Encoding.UTF8.GetBytes((100000000 + random.Next(1, 100000000)) + ""));
        }
        request.Method = "PUT";
        request.Accept = acceptstring;
        string signparams = String.Empty;
        //request.Headers["host"] = Const.GetWebApiHost();
        request.Headers["sign"] = GetEncodeString(authParams.Replace("&", ",") + ",signature=" + GS(ServerPath, authParams, ref signparams, Params));
        request.Headers["signp"] = signparams;
        string BOUNDARY = Guid.NewGuid().ToString();
        string PREFIX = "--";
        string LINEND = "\r\n";
        request.ContentType = "multipart/form-data;;boundary=" + BOUNDARY;
        request.KeepAlive = true;
        //request.TransferEncoding = "UTF-8";
        request.Timeout = 3 * 1000;
        request.CachePolicy = null;

        string inputParam = Params.Trim();
        string[] paramBufffer = Params.Split('&');
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < paramBufffer.Length; i++)
        {
            if (!string.IsNullOrEmpty(paramBufffer[i]) && paramBufffer[i].IndexOf("=") > 0)
            {
                string[] currenParam = paramBufffer[i].Split('=');
                sb.Append(PREFIX);

                sb.Append(BOUNDARY);

                sb.Append(LINEND);

                sb.Append("Content-Disposition: form-data; name=\"" + currenParam[0].Trim() + "\"" + LINEND);

                sb.Append("Content-Type: text/plain; charset=UTF-8" + LINEND);

                sb.Append("Content-Transfer-Encoding: 8bit" + LINEND);

                sb.Append(LINEND);

                sb.Append(currenParam[1]);

                sb.Append(LINEND);
            }

        }
        Stream myRequestStream = request.GetRequestStream();
        StreamWriter myStreamWriter = new StreamWriter(myRequestStream, new UTF8Encoding(false));
        byte[] parmbuffer = System.Text.Encoding.UTF8.GetBytes(sb.ToString());
        myStreamWriter.BaseStream.Write(parmbuffer, 0, parmbuffer.Length);
        myStreamWriter.BaseStream.Flush();
        for (var j = 0; j < files.Count; j++)
        {

            StringBuilder sb1 = new StringBuilder();
            sb1.Append(PREFIX);

            sb1.Append(BOUNDARY);

            sb1.Append(LINEND);

            sb1.Append("Content-Disposition: form-data; name=\"file" + (j) + "\"; filename=\"" + files.Skip(j).First().Key + "\"" + LINEND);
            sb1.Append("Content-Type: application/octet-stream" + LINEND);
            sb1.Append(LINEND);
            myStreamWriter.BaseStream.Write(System.Text.Encoding.UTF8.GetBytes(sb1.ToString()), 0, System.Text.Encoding.UTF8.GetBytes(sb1.ToString()).Length);
            byte[] buffer = new byte[102400];
            long len = files.Skip(j).First().Value.Length;
            files.Skip(j).First().Value.Position = 0;
            while (len > 0)
            {
                int readlen = files.Skip(j).First().Value.Read(buffer, 0, buffer.Length);
                len = len - readlen;
                myStreamWriter.BaseStream.Write(buffer, 0, readlen);
                myStreamWriter.BaseStream.Flush();
            }

            files.Skip(j).First().Value.Close();
            myStreamWriter.BaseStream.Write(System.Text.Encoding.UTF8.GetBytes(LINEND), 0, System.Text.Encoding.UTF8.GetBytes(LINEND).Length);
            myStreamWriter.BaseStream.Flush();
        }

        byte[] end_data = System.Text.Encoding.UTF8.GetBytes(PREFIX + BOUNDARY + PREFIX + LINEND);
        myStreamWriter.BaseStream.Write(end_data, 0, end_data.Length);
        myStreamWriter.BaseStream.Flush();

        myStreamWriter.Close();

        long ctl = request.ContentLength;// = myStreamWriter.BaseStream.Length;
        HttpWebResponse response = (HttpWebResponse)request.GetResponse();
        Stream myResponseStream = response.GetResponseStream();
        StreamReader myStreamReader = new StreamReader(myResponseStream, Encoding.GetEncoding("utf-8"));
        string retString = myStreamReader.ReadToEnd();
        myStreamReader.Close();
        myResponseStream.Close();
        return retString;
    }

    private static string ToMD5(string sourcestring)
    {
        byte[] result = Encoding.UTF8.GetBytes(sourcestring);    //tbPass为输入密码的文本框
        MD5 md5 = new MD5CryptoServiceProvider();
        byte[] output = md5.ComputeHash(result);
        return BitConverter.ToString(output).Replace("-", "").ToLower();
    }

    public static string GetEncodeString(string szTemp)
    {
        byte[] sourceData = Encoding.UTF8.GetBytes(szTemp);
        byte[] retData = new byte[sourceData.Length];
        for (int i = 0; i < sourceData.Length; i++)
        {
            retData[i] = MSG_ENCODE_MAP[(byte)sourceData[i]];
        }
        string szRet = Convert.ToBase64String(retData);
        return szRet;
    }

    public static string GetDecodeString(string szTemp)
    {
        byte[] sourceData = Convert.FromBase64String(szTemp);
        byte[] retData = new byte[sourceData.Length];
        for (int i = 0; i < sourceData.Length; i++)
        {
            retData[i] = MSG_DECODE_MAP[(byte)sourceData[i]];
        }
        string szRet = Encoding.UTF8.GetString(retData);
        return szRet;

    }

}
