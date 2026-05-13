

using UnityEngine;
using System.Collections;
using System.IO;
using System;
using System.Security.Cryptography;
using System.Text;
using RSATest;

public static class SecurityUtil  {

    public static string GetMd5HashFromFile(string fileName) {
        System.IO.FileStream fileStream = new System.IO.FileStream(fileName, System.IO.FileMode.Open);
        return GetMd5FromStream(fileStream);
    }

    public static string GetMd5HashFromStr(string text) {
        return GetMd5HashFromBytes(System.Text.Encoding.UTF8.GetBytes(text));
    }

    public static string GetMd5HashFromBytes(byte[] data) {
        System.IO.MemoryStream stream = new System.IO.MemoryStream(data);
        return GetMd5FromStream(stream);
    }

    static string GetMd5FromStream(System.IO.Stream stream) {
        MD5 md5 = new MD5CryptoServiceProvider();
        byte[] retVal = md5.ComputeHash(stream);
        stream.Close();

        System.Text.StringBuilder sb = new System.Text.StringBuilder();
        for (int i = 0; i < retVal.Length; i++) {
            sb.Append(retVal[i].ToString("x2"));
        }
        return sb.ToString();
    }

    public static string Getmd5JiaMi(string TimeChuo, string UserID, string salt_a, string salt_b)
    {
        MD5 md5 = new MD5CryptoServiceProvider();
        string s1 = TimeChuo, st2 = UserID;
        byte[] output = md5.ComputeHash(Encoding.UTF8.GetBytes(salt_a + st2));
        string s3 = System.BitConverter.ToString(output).Replace("-", "").ToLower();
        byte[] output2 = md5.ComputeHash(Encoding.UTF8.GetBytes(s1 + s3 + salt_b));
        string s4 = System.BitConverter.ToString(output2).Replace("-", "").ToLower();
        return s4;
	}

    ///<summary><字符串DES加密函数></summary>  
    ///<param name="str"><被加密字符串></param>  
    ///<param name="key"><密钥></param>   
    ///<returns><加密后字符串></returns>     
    public static string DESEncode(string str, string key)
    {
        try
        {
            DESCryptoServiceProvider provider = new DESCryptoServiceProvider();
            provider.Key = Encoding.UTF8.GetBytes(key.Substring(0, 8));
            provider.IV = Encoding.UTF8.GetBytes(key.Substring(0, 8));
            byte[] bytes = Encoding.UTF8.GetBytes(str);
            MemoryStream stream = new MemoryStream();
            CryptoStream stream2 = new CryptoStream(stream, provider.CreateEncryptor(), CryptoStreamMode.Write);
            stream2.Write(bytes, 0, bytes.Length);
            stream2.FlushFinalBlock();
            StringBuilder builder = new StringBuilder();
            foreach (byte num in stream.ToArray()) {
                builder.AppendFormat("{0:X2}", num);
            }
            stream.Close();
            return builder.ToString();
        }
        catch (Exception) { return "xxxx"; }
    }
    ///<summary>字符串DES解密函数></summary>  
    ///<param name="str">被解密字符串</param>  
    ///<param name="key">CDATA[密钥></param>   
    ///<returns><解密后字符串></returns>     
    public static string DESDecode(string str, string key)
    {
        try
        {
            DESCryptoServiceProvider provider = new DESCryptoServiceProvider();
            provider.Key = Encoding.UTF8.GetBytes(key.Substring(0, 8));
            provider.IV = Encoding.UTF8.GetBytes(key.Substring(0, 8));
            byte[] buffer = new byte[str.Length / 2];
            for (int i = 0; i < (str.Length / 2); i++) {
                int num2 = Convert.ToInt32(str.Substring(i * 2, 2), 0x10);
                buffer[i] = (byte)num2;
            }
            // buffer = Convert.FromBase64String(str);
            MemoryStream stream = new MemoryStream();
            CryptoStream stream2 = new CryptoStream(stream, provider.CreateDecryptor(), CryptoStreamMode.Write);
            stream2.Write(buffer, 0, buffer.Length);
            stream2.FlushFinalBlock();
            stream.Close();
            return Encoding.UTF8.GetString(stream.ToArray());
        }
        catch (Exception) { return ""; }
    }
    
    /// <summary>
    /// base64加密
    /// </summary>
    /// <param name="input"></param>
    /// <returns></returns>
    public static string EncryptBase64(string input)
    {
        byte[] inputBytes = Encoding.UTF8.GetBytes(input);
        return Convert.ToBase64String(inputBytes);
    }

    /// <summary>
    /// base64解密
    /// </summary>
    /// <param name="input"></param>
    /// <returns></returns>
    public static string DecryptBase64(string input)
    {
        try
        {
            byte[] inputBytes = Convert.FromBase64String(input);
            return Encoding.UTF8.GetString(inputBytes);
        }
        catch (Exception e)
        {
            return null;

        }
    }


    #region  RSA

    /// <summary>
    /// 解析密匙
    /// </summary>
    /// <param name="key">密匙</param>
    /// <param name="b1">RSA的相应参数1</param>
    /// <param name="b2">RSA的相应参数2</param>
    private static void ResolveKey(string key, out byte[] b1, out byte[] b2)
    {
        //从base64字符串 解析成原来的字节数组
        byte[] b = Convert.FromBase64String(key);
        //初始化参数的数组长度
        b1 = new byte[b[0]];
        b2 = new byte[b.Length - b[0] - 1];
        //将相应位置是值放进相应的数组
        for (int n = 1, i = 0, j = 0; n < b.Length; n++)
        {
            if (n <= b[0])
            {
                b1[i++] = b[n];
            }
            else
            {
                b2[j++] = b[n];
            }
        }
    }


    public static string DecryptString(string encryptString, string key)
    {
        string source = string.Empty;
        byte[] e;
        byte[] n;
        try
        {
            //解析这个密钥
            ResolveKey(key, out e, out n);
            BigInteger biE = new BigInteger(e);
            BigInteger biN = new BigInteger(n);
            source = DecryptString(encryptString, biE, biN);
        }
        catch
        {
            source = encryptString;
        }
        return source;
    }

    private static string DecryptString(string encryptString, BigInteger e, BigInteger n)
    {
        string[] strarr1 = encryptString.Split(new char[] { '@' }, StringSplitOptions.RemoveEmptyEntries);

        byte[] allbyte = new byte[encryptString.Length];
        int nIndex = 0;

        for (int i = 0; i < strarr1.Length; i++)
        {
            string block = strarr1[i];
            BigInteger biText = new BigInteger(block, 16);
            BigInteger biEnText = biText.modPow(e, n);

            Array.Copy(biEnText.getBytes(), 0, allbyte, nIndex, biEnText.getBytes().Length);

            nIndex += biEnText.getBytes().Length;
        }

        //重新按实际大小定义一下byte数组，不然返回的字符串有中文的话后面会有好多空格
        byte[] newbyte = new byte[nIndex];
        Array.Copy(allbyte, 0, newbyte, 0, nIndex);

        return Encoding.Default.GetString(newbyte);
    }


    #endregion

}
