/*************************************************************************************************************
 * Author			:荆竹
 * Description		:加密、解密相关功能类
*************************************************************************************************************/




using System;
using System.Text;
using System.Security;
using System.Security.Cryptography;
using System.IO;

public class JTSecurity
{
	/// <summary>
	/// 唯一密匙
	/// </summary>
    private static string _sStrKey = "leshigame!~!@#!$#@#asdf^7heipi";


    #region 亦或加密
    //发送映射
    public static byte[] g_SendByteMap = null;

    //接收映射
    public static byte[] g_RecvByteMap = null;

	public static void EncodeData(byte[] data)
	{
		if (data == null)
		{
			return;
		}
		int nLength = data.Length;
		for (int i = 0; i < nLength; i++)
		{
			data[i] = g_SendByteMap[data[i]];
		}
	}

	public static void DecodeData(byte[] data)
	{
		if (data == null)
		{
			return;
		}
		int nLength = data.Length;
		for (int i = 0; i < nLength; i++)
		{
			data[i] = g_RecvByteMap[data[i]];
		}
	}

	#endregion

	#region 3DES加密
	/// <summary>
	/// 3des加密字符串
	/// </summary>
	/// <param name="sSource">要加密的字符串</param>
	/// <remarks>静态方法，采用默认ascii编码</remarks>
	public static string Encrypt3DES(string sSource)
	{
		return Encrypt3DES(sSource, _sStrKey, Encoding.Default);
	}
		
	/// /// <summary>
	/// 3des加密字符串
	/// </summary>
	/// <param name="sSource">要加密的字符串</param>
	/// <param name="sKey">密钥</param>
	/// <returns>加密后并经base64编码的字符串</returns>
	/// <remarks>静态方法，采用默认ascii编码</remarks>
	public static string Encrypt3DES(string sSource, string sKey) 
	{
		//return Encrypt3DES(sSource, _sStrKey, Encoding.Default);
		return Encrypt3DES(sSource, sKey, Encoding.Default);
	}

	/// <summary>
	/// 3des加密字符串
	/// </summary>
	/// <param name="sSource">要加密的字符串</param>
	/// <param name="sKey">密钥</param>
	/// <param name="eEncoding">编码方式</param>
	/// <returns>加密后并经base64编码的字符串</returns>
	/// <remarks>重载，指定编码方式</remarks>
	public static string Encrypt3DES(string sSource, string sKey, Encoding eEncoding)
	{
		TripleDESCryptoServiceProvider DES = new TripleDESCryptoServiceProvider();
		MD5CryptoServiceProvider hashMD5 = new MD5CryptoServiceProvider();

		DES.Key = hashMD5.ComputeHash(eEncoding.GetBytes(sKey));
		DES.Mode = CipherMode.ECB;

		ICryptoTransform DESEncrypt = DES.CreateEncryptor();

		byte[] Buffer = eEncoding.GetBytes(sSource);
		return Convert.ToBase64String(DESEncrypt.TransformFinalBlock(Buffer, 0, Buffer.Length));
	}
	#endregion


	#region  3DES解密
	/// <summary>
	/// 3des解密字符串（直接使用当前默认的加密钥匙）
	/// </summary>
	/// <param name="sSource">要解密的字符串</param>
	/// <remarks>静态方法，采用默认ascii编码</remarks>
	public static string Decrypt3DES(string sSource)
	{
		return Decrypt3DES(sSource, _sStrKey,Encoding.Default);
	}


	/// <summary>
	/// 3des解密字符串
	/// </summary>
	/// <param name="sSource">要解密的字符串</param>
	/// <param name="sKey">密钥</param>
	/// <returns>解密后的字符串</returns>
	/// <exception cref="">密钥错误</exception>
	/// <remarks>静态方法，采用默认ascii编码</remarks>
	public static string Decrypt3DES(string sSource, string sKey)
	{
		//return Decrypt3DES(sSource, _sStrKey, Encoding.Default);
		return Decrypt3DES(sSource, sKey, Encoding.Default);
	}

	/// <summary>
	/// 3des解密字符串
	/// </summary>
	/// <param name="sSource">要解密的字符串</param>
	/// <param name="sKey">密钥</param>
	/// <param name="eEncoding">编码方式</param>
	/// <returns>解密后的字符串</returns>
	/// <exception cref="">密钥错误</exception>
	/// <remarks>静态方法，指定编码方式</remarks>
	public static string Decrypt3DES(string sSource, string sKey, Encoding eEncoding)
	{
		TripleDESCryptoServiceProvider DES = new TripleDESCryptoServiceProvider();
		MD5CryptoServiceProvider hashMD5 = new MD5CryptoServiceProvider();

		DES.Key = hashMD5.ComputeHash(eEncoding.GetBytes(sKey));
		DES.Mode = CipherMode.ECB;

		ICryptoTransform DESDecrypt = DES.CreateDecryptor();

		string result = "";
		try
		{
			byte[] Buffer = Convert.FromBase64String(sSource);
			result = eEncoding.GetString(DESDecrypt.TransformFinalBlock(Buffer, 0, Buffer.Length));
		}
		catch(Exception ex)
		{
            throw new Exception(ex.Message);
		}
		return result;
	}
	#endregion


	#region MD5加密方式
        
    #endregion
    #region MD5加密
    /// <summary>   
    /// MD5加密   
    /// </summary>   
    /// <param name="strSource">需要加密的字符串</param>   
    /// <returns>MD5加密后的字符串</returns>   
    public static string Md5Encrypt(string strSource)
    {
            
        //把字符串放到byte数组中   
        byte[] bytIn = System.Text.Encoding.Default.GetBytes(strSource);
        //建立加密对象的密钥和偏移量           
        byte[] iv = { 102, 16, 93, 156, 78, 4, 218, 32 };//定义偏移量   
        byte[] key = { 55, 103, 246, 79, 36, 99, 167, 3 };//定义密钥   
        //实例DES加密类   
        DESCryptoServiceProvider mobjCryptoService = new DESCryptoServiceProvider();
        mobjCryptoService.Key = iv;
        mobjCryptoService.IV = key;
        ICryptoTransform encrypto = mobjCryptoService.CreateEncryptor();
        //实例MemoryStream流加密密文件   
        System.IO.MemoryStream ms = new System.IO.MemoryStream();
        CryptoStream cs = new CryptoStream(ms, encrypto, CryptoStreamMode.Write);
        cs.Write(bytIn, 0, bytIn.Length);
        cs.FlushFinalBlock();
        return System.Convert.ToBase64String(ms.ToArray());
    }
    #endregion  
    #region MD5解密
    /// <summary>   
    /// MD5解密   
    /// </summary>   
    /// <param name="Source">需要解密的字符串</param>   
    /// <returns>MD5解密后的字符串</returns>   
    public static string Md5Decrypt(string Source)
    {
        //将解密字符串转换成字节数组   
        byte[] bytIn = System.Convert.FromBase64String(Source);
        //给出解密的密钥和偏移量，密钥和偏移量必须与加密时的密钥和偏移量相同   
        byte[] iv = { 102, 16, 93, 156, 78, 4, 218, 32 };//定义偏移量   
        byte[] key = { 55, 103, 246, 79, 36, 99, 167, 3 };//定义密钥   
        DESCryptoServiceProvider mobjCryptoService = new DESCryptoServiceProvider();
        mobjCryptoService.Key = iv;
        mobjCryptoService.IV = key;
        //实例流进行解密   
        System.IO.MemoryStream ms = new System.IO.MemoryStream(bytIn, 0, bytIn.Length);
        ICryptoTransform encrypto = mobjCryptoService.CreateDecryptor();
        CryptoStream cs = new CryptoStream(ms, encrypto, CryptoStreamMode.Read);
        StreamReader strd = new StreamReader(cs, Encoding.Default);
        return strd.ReadToEnd();
    }
        
    #endregion
}