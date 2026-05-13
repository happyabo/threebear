

using System;
using System.Collections;
using System.IO;
using System.Threading;
using UnityEngine;
using System.Collections.Generic;
using System.Text;
using LuaInterface;

public static class FileUtility
{
    [NoToLua]
    public static byte[] text = 
    {
        0x06,   0xD6,   0x4F,   0xF0,   0x64,   0x3E,   0xE4,   0x8A,   0x26,   0xA9,   0x05,   0xBF,   0x81,   0xA4,   0x94,   0x40,
        0x3D,   0xF5,   0x3F,   0xC6,   0x85,   0x14,   0xCB,   0x4C,   0x63,   0xD4,   0xCD,   0x9F,   0x90,   0xC9,   0x98,   0xB9,
        0x9C,   0x6E,   0xE6,   0x45,   0x12,   0xE9,   0x46,   0xE3,   0x08,   0xD3,   0x4D,   0xD7,   0x79,   0xDE,   0x11,   0x5C,
        0xCE,   0xE2,   0x24,   0xDB,   0xBE,   0x4B,   0xC8,   0xF4,   0x0B,   0x02,   0x88,   0x8B,   0x6F,   0x42,   0xFA,   0x5A,
        0x10,   0x49,   0x21,   0x13,   0xB8,   0x51,   0x2E,   0x59,   0xAC,   0x5F,   0xB7,   0xAE,   0xC2,   0xF7,   0xCA,   0x7E,
        0xBB,   0x6D,   0xCF,   0xA6,   0x9D,   0xB4,   0xF8,   0x4E,   0x99,   0xF1,   0x35,   0x0E,   0x58,   0xAF,   0x70,   0xBC,
        0xDC,   0xEF,   0xBD,   0x2C,   0xB1,   0x01,   0x91,   0x78,   0xA8,   0xCC,   0x29,   0x65,   0x84,   0x1C,   0x2A,   0x18,
        0x32,   0x0A,   0xC7,   0x03,   0x72,   0x48,   0xB0,   0x54,   0x56,   0xD2,   0x6B,   0xD0,   0x17,   0x20,   0xFD,   0xF9,
        0xEA,   0xFC,   0xD5,   0xC5,   0x2F,   0x8F,   0xB3,   0xAD,   0xC4,   0x47,   0xF6,   0xD1,   0x7F,   0x7C,   0xA7,   0x76,
        0xB2,   0x23,   0xDA,   0x44,   0xE8,   0x66,   0x41,   0x82,   0x33,   0x69,   0xDF,   0xED,   0x86,   0xBA,   0x62,   0x87,
        0xC1,   0x2D,   0x73,   0x83,   0x38,   0x50,   0xE7,   0x89,   0x36,   0x0C,   0x27,   0x1F,   0x52,   0xE1,   0xA5,   0xAB,
        0x0D,   0xEB,   0x07,   0xEC,   0x3A,   0x96,   0x0F,   0x6C,   0x97,   0x3B,   0x8D,   0xA1,   0xA2,   0xD8,   0x25,   0x00,
        0xDD,   0x5B,   0xFF,   0x55,   0x15,   0x28,   0x39,   0x68,   0x37,   0x43,   0x16,   0xD9,   0x3C,   0x22,   0x53,   0x61,
        0x9E,   0x1A,   0xE5,   0x9A,   0xB5,   0x7B,   0x5E,   0x2B,   0x30,   0x09,   0xF2,   0x04,   0xA3,   0x4A,   0xC3,   0x77,
        0xE0,   0x34,   0x67,   0xFB,   0xC0,   0x75,   0x9B,   0xEE,   0x8E,   0x80,   0x92,   0x19,   0x8C,   0x31,   0x5D,   0x7A,
        0x1B,   0x6A,   0x1D,   0xA0,   0xFE,   0x7D,   0x60,   0x74,   0x1E,   0xB6,   0x71,   0x57,   0x95,   0x93,   0xF3,   0xAA,
    };

    //解密秘钥
    public static byte[] textDecode =
    {
        0xBF,   0x65,   0x39,   0x73,   0xDB,   0x0A,   0x00,   0xB2,   0x28,   0xD9,   0x71,   0x38,   0xA9,   0xB0,   0x5B,   0xB6,
        0x40,   0x2E,   0x24,   0x43,   0x15,   0xC4,   0xCA,   0x7C,   0x6F,   0xEB,   0xD1,   0xF0,   0x6D,   0xF2,   0xF8,   0xAB,
        0x7D,   0x42,   0xCD,   0x91,   0x32,   0xBE,   0x08,   0xAA,   0xC5,   0x6A,   0x6E,   0xD7,   0x63,   0xA1,   0x46,   0x84,
        0xD8,   0xED,   0x70,   0x98,   0xE1,   0x5A,   0xA8,   0xC8,   0xA4,   0xC6,   0xB4,   0xB9,   0xCC,   0x10,   0x05,   0x12,
        0x0F,   0x96,   0x3D,   0xC9,   0x93,   0x23,   0x26,   0x89,   0x75,   0x41,   0xDD,   0x35,   0x17,   0x2A,   0x57,   0x02,
        0xA5,   0x45,   0xAC,   0xCE,   0x77,   0xC3,   0x78,   0xFB,   0x5C,   0x47,   0x3F,   0xC1,   0x2F,   0xEE,   0xD6,   0x49,
        0xF6,   0xCF,   0x9E,   0x18,   0x04,   0x6B,   0x95,   0xE2,   0xC7,   0x99,   0xF1,   0x7A,   0xB7,   0x51,   0x21,   0x3C,
        0x5E,   0xFA,   0x74,   0xA2,   0xF7,   0xE5,   0x8F,   0xDF,   0x67,   0x2C,   0xEF,   0xD5,   0x8D,   0xF5,   0x4F,   0x8C,
        0xE9,   0x0C,   0x97,   0xA3,   0x6C,   0x14,   0x9C,   0x9F,   0x3A,   0xA7,   0x07,   0x3B,   0xEC,   0xBA,   0xE8,   0x85,
        0x1C,   0x66,   0xEA,   0xFD,   0x0E,   0xFC,   0xB5,   0xB8,   0x1E,   0x58,   0xD3,   0xE6,   0x20,   0x54,   0xD0,   0x1B,
        0xF3,   0xBB,   0xBC,   0xDC,   0x0D,   0xAE,   0x53,   0x8E,   0x68,   0x09,   0xFF,   0xAF,   0x48,   0x87,   0x4B,   0x5D,
        0x76,   0x64,   0x90,   0x86,   0x55,   0xD4,   0xF9,   0x4A,   0x44,   0x1F,   0x9D,   0x50,   0x5F,   0x62,   0x34,   0x0B,
        0xE4,   0xA0,   0x4C,   0xDE,   0x88,   0x83,   0x13,   0x72,   0x36,   0x1D,   0x4E,   0x16,   0x69,   0x1A,   0x30,   0x52,
        0x7B,   0x8B,   0x79,   0x29,   0x19,   0x82,   0x01,   0x2B,   0xBD,   0xCB,   0x92,   0x33,   0x60,   0xC0,   0x2D,   0x9A,
        0xE0,   0xAD,   0x31,   0x27,   0x06,   0xD2,   0x22,   0xA6,   0x94,   0x25,   0x80,   0xB1,   0xB3,   0x9B,   0xE7,   0x61,
        0x03,   0x59,   0xDA,   0xFE,   0x37,   0x11,   0x8A,   0x4D,   0x56,   0x7F,   0x3E,   0xE3,   0x81,   0x7E,   0xF4,   0xC2,
    };

    /// <summary>
    /// www获取各平台的StreamingAssets。末尾不带"/"符号。
    /// </summary>
    public static string streamingAssetsPathInWWW
    {
        get
        {
#if UNITY_EDITOR
            return "file:///" + Application.streamingAssetsPath;
#elif UNITY_ANDROID
            return Application.streamingAssetsPath;
#elif UNITY_IPHONE
            return "file:///" + Application.streamingAssetsPath;
#elif UNITY_STANDALONE
            return Application.streamingAssetsPath;
#endif
        }
    }


    /// <summary>
    /// 保存文件，如果文件的目录不存会自动创建
    /// </summary>
    /// <param name="fullPath"> 文件的详细路径，一般需要带扩展名结尾 </param>
    /// <param name="fileContent"> 文件内容 </param>
    /// <param name="append"> 是添加内容还是替换 </param>
    public static bool SaveFile(string fullPath, byte[] fileContent, bool append = false)
    {

        try
        {
            string dir = Path.GetDirectoryName(fullPath);
            if (dir != null && !Directory.Exists(dir))
            {
                Directory.CreateDirectory(dir);
            }

            FileStream stream = null;

            if (append)
            {
                stream = new FileStream(fullPath, FileMode.Append);
                stream.Write(fileContent, 0, fileContent.Length);
            }
            else
            {
                stream = new FileStream(fullPath, FileMode.Create);
                stream.Write(fileContent, 0, fileContent.Length);
            }

            stream.Flush();
            stream.Close();
            stream.Dispose();
            return true;
        }
        catch (Exception e)
        {
            Debug.LogException(e);
            return false;
        }

    }

    public static bool SaveFile(string fullPath, string text)
    {
        byte[] bytes = System.Text.Encoding.UTF8.GetBytes(text);
        return SaveFile(fullPath, bytes);
    }
    

    /// <summary> 保存至PersistenDataPath </summary>
    public static void SaveToPersistenDataPath(string relativePath, byte[] data)
    {
        string fullPath = Path.Combine(Application.persistentDataPath, relativePath);
        //SaveFile(fullPath, data);
    }

    /*
    * 获得指定路径下所有文件名
    * StreamWriter sw  文件写入流
    * string path      文件路径
    * int indent       输出时的缩进量
    */
    public static bool GetFileName(string path, List<string> files)
    {
        try
        {
            if (files != null)
            {
                foreach (var f in Directory.GetFiles(path))
                {
                    if (!string.IsNullOrEmpty(f)) {
                        files.Add(f);
                    }
                }
            }
            return true;
        }
        catch (System.Exception)
        {
            Debug.LogError("GetFileName文件失败：" + path);
            return false;
        }
    }


    //获得指定路径下所有子目录名
    public static List<string> GetDirectoryFiles(string directoryPath, List<string> files)
    {
        if (files == null)
        {
            files = new List<string>();
        }
        GetFileName(directoryPath, files);
        if (Directory.Exists(directoryPath)) {
            try
            {
                foreach (var d in Directory.GetDirectories(directoryPath))
                {
                    GetDirectoryFiles(d, files);
                }
            }
            catch (System.Exception ex)
            {
                Debug.LogException(ex);
            }
        }
        return files;
    }

    public static long GetDirectorFilesSize(string directoryPath)
    {
        try
        {
            //获取指定路径下面的所有资源文件  
            if (Directory.Exists(directoryPath)){  
                DirectoryInfo direction = new DirectoryInfo(directoryPath);  
                FileInfo[] files = direction.GetFiles("*",SearchOption.AllDirectories);
                long size = 0;
  
                for(int i=0;i<files.Length;i++)
                {
                    size += files[i].Length;
                    Debug.Log( "Name:" + files[i].Name );  
                    //Debug.Log( "FullName:" + files[i].FullName );  
                    //Debug.Log( "DirectoryName:" + files[i].DirectoryName );  
                }
                return size;
            }
        }
        catch (Exception e)
        {
            Debug.LogException(e);
        }
        return 0;
    }
    
    public static long GetFilesSize(string filePath)
    {
        try
        {
            //获取指定路径下面的所有资源文件  
            if (File.Exists(filePath)){  
                FileInfo fileInfo = new FileInfo(filePath);
                return fileInfo.Length;
            }
            return 0;
        }
        catch (Exception e)
        {
            Debug.LogException(e);
        }
        return -1;
    }

    public static string[] GetDirectories(string directoryPath)
    {
        return Directory.GetDirectories(directoryPath);
    }


    /// <summary>
    /// 删除目录下的所有东西。如果直接使用Directory.Delete()在目录下有文件的情况下会失败就会造成后续的文件删除失败
    /// </summary>
    /// <param name="directoryPath"> 目录地址 </param>
    /// <param name="includeSelfDirectory"> 是否包括本身的目录 </param>
    public static bool DeleteDirectory(string directoryPath, bool includeSelfDirectory = true)
    {
        HelpFun.LogMain("DeleteDirectory :" + directoryPath);
        try
        {
            bool delete = true;
            if (!Directory.Exists(directoryPath))
            {
                return true;
            }
            string[] dirs = Directory.GetDirectories(directoryPath);
            for (int i = 0, count = dirs.Length; i < count; ++i)
            {
                List<string> tmpfiles = GetDirectoryFiles(dirs[i], null);
                foreach (var f in tmpfiles)
                {
                    try
                    {
                        if (!string.IsNullOrEmpty(f)) {
                            File.Delete(f);
                        }
                    }
                    catch (System.Exception e)
                    {
                        delete = false;
                        Debug.LogException(e);
                    }
                }
            }
            for (int i = 0, count = dirs.Length; i < count; ++i)
            {
                try
                {
                    Directory.Delete(dirs[i], true);
                }
                catch (System.Exception e)
                {
                    delete = false;
                    Debug.LogException(e);
                }
            }
            return delete;
        }
        catch (Exception e)
        {
            Debug.LogException(e);
            return false;
        }

    }

    public static void DownloadFile(string serverUrl, string saveFile, Action<string> onDownload, Action<float> onProgress = null)
    {
        WWWUtil.Get(serverUrl).SubscribeWithProgress(x =>
        {
            bool sucess = SaveFile(saveFile, x.www.bytes);
            if (sucess)
            {
                if (onDownload != null)
                {
                    onDownload("download sucess");
                }
            }
            else
            {
                if (onDownload != null)
                {
                    onDownload("save file error");
                }
            }

        }, error =>
        {
            if (onDownload != null)
            {
                onDownload(error.error);
            }
        }, progress =>
        {
            if (onProgress != null)
            {
                onProgress(progress.www.progress);
            }
        });
    }
    /// <summary>
    /// 下载大文件优势更大
    /// </summary>
    public static void DownloadFileWithWebRequest(string serverUrl, string saveFile, Action<string> onDownload, Action<float> onProgress = null)
    {
        WWWUtil.GetFromWebRequest(serverUrl).SubscribeWithProgress(x =>
        {
            byte[] arr = x.webRequest.downloadHandler.data;//如果是www.bytes，文件太大的情况下会卡几秒
            bool sucess = SaveFile(saveFile, arr);
            if (sucess)
            {
                if (onDownload != null)
                {
                    onDownload("download sucess");
                }
            }
            else
            {
                if (onDownload != null)
                {
                    onDownload("save file error");
                }
            }
        }
        , error =>
        {
            if (onDownload != null)
            {
                onDownload(error.error);
            }
        }, progress =>
        {
            if (onProgress != null)
            {
                onProgress(progress.webRequest.downloadProgress);
            }
        });
    }

    public static bool DirectoryMove(string path, string newPath)
    {
        try
        {
            if (Directory.Exists(path))
            {
                Directory.Move(path, newPath);
            }
            return true;
        }
        catch (Exception e)
        {
            Debug.LogException(e);
        }
        return false;
    }


    public static bool DirectoryExists(string path)
    {
        return Directory.Exists(path);
    }

    //调用系统的文件夹删除，在Androlid上有可能失败的
    public static bool DirectoryDelete(string path, bool recursive)
    {
        try
        {
            if (Directory.Exists(path))
            {
                Directory.Delete(path, recursive);
            }
            return true;
        }
        catch (Exception e)
        {
            Debug.LogException(e);
            return false;
        }
    }

    public static void DirectoryCreate(string path)
    {
        try
        {
            Directory.CreateDirectory(path);
        }
        catch (Exception e)
        {
            Debug.LogException(e);
        }

    }

    public static bool Exists(string path)
    {
        return File.Exists(path);
    }

    public static bool Delete(string path)
    {
        try
        {
            File.Delete(path);
            return true;
        }
        catch (Exception e)
        {
            Debug.LogException(e);
            return false;
        }
    }

    public static void WriteAllText(string path, string content)
    {
        File.WriteAllText(path, content, Encoding.UTF8);
    }

    public static string ReadAllText(string path)
    {
        return File.ReadAllText(path);
    }

    public static byte[] ReadAllBytes(string path)
    {
        return File.ReadAllBytes(path);
    }

    public static bool Copy(string sourcePath, string targetPath)
    {
        try
        {
            if (File.Exists(targetPath))
                File.Delete(targetPath);
            File.Copy(sourcePath, targetPath);
            return true;
        }
        catch (System.Exception e)
        {
            Debug.LogError(e.Message);
            return false;
        }
    }

    //同步解压缩
    public static int Decompress7Zip(string sourceFile, string extractFileDirectory, bool largeFiles, bool fullPaths)
    {
        if (!Directory.Exists(extractFileDirectory))
        {
            Directory.CreateDirectory(extractFileDirectory);
        }
        int[] progress = new int[1];
        int ret = lzip.decompress_File(sourceFile, extractFileDirectory, progress);
        return ret;
    }
    
    //同步压缩
    public static void CompressFir(int levelOfCompression, string zipArchive, string inFilePath,bool append=false, string fileName="", string comment="")
    {
        if (!File.Exists(inFilePath))
        {
            return;
        }
        lzip.compress_File(levelOfCompression, zipArchive, inFilePath, append, fileName, comment);
    }
    
    //同步压缩
    public static void CompressFirAsync(int levelOfCompression, string zipArchive, string inFilePath,bool append=false, string fileName="", string comment="")
    {
        if (!File.Exists(inFilePath))
        {
            return;
        }
        MonoBehaviourDispatcher.instance.StartCoroutine(CompressFirAsyncCoroutine(levelOfCompression, zipArchive, inFilePath, append, fileName, comment));
    }
    
    static IEnumerator CompressFirAsyncCoroutine(int levelOfCompression, string zipArchive, string inFilePath,bool append=false, string fileName="", string comment="", Action<int> onResult = null)
    {
        int result = 0;
        var thread = new Thread(() =>
        {     //需要创建目录
            lzip.compress_File(levelOfCompression, zipArchive, inFilePath, append, fileName, comment);
            result = 0;
        });
        thread.Start();
        while (thread.IsAlive)
        {   //多线程解压完成才进行下一步
            yield return 0;
        }
        if (onResult != null)
        {
            onResult(result);
        }
    }
    
    //同步压缩
    public static void CompressDir(string sourceDir, int levelOfCompression, string zipArchive, bool includeRoot = false)
    {
        if (!Directory.Exists(sourceDir))
        {
            return;
        }
        lzip.compressDir(sourceDir, levelOfCompression, zipArchive, includeRoot);
    }  
    
    //同步压缩
    public static void CompressDirAsync(string sourceDir, int levelOfCompression, string zipArchive, bool includeRoot = false, Action<int> onResult = null)
    {
        if (!Directory.Exists(sourceDir))
        {
            return;
        }
        MonoBehaviourDispatcher.instance.StartCoroutine(CompressDirAsyncCoroutine(sourceDir, levelOfCompression, zipArchive, includeRoot, onResult));
    }  
    
    static IEnumerator CompressDirAsyncCoroutine(string sourceDir, int levelOfCompression, string zipArchive, bool includeRoot = false, Action<int> onResult = null)
    {
        int result = 0;
        var thread = new Thread(() =>
        {     //需要创建目录
            lzip.compressDir(sourceDir, levelOfCompression, zipArchive, includeRoot);
            result = 0;
        });
        thread.Start();
        while (thread.IsAlive)
        {   //多线程解压完成才进行下一步
            yield return 0;
        }
        if (onResult != null)
        {
            onResult(result);
        }
    }
    
    //同步解压缩
    public static int DecompressZip(string sourceFile, string extractFileDirectory, bool largeFiles, bool fullPaths)
    {
        if (!Directory.Exists(extractFileDirectory))
        {
            Directory.CreateDirectory(extractFileDirectory);
        }
        int[] progress = new int[1];
        return lzip.decompress_File(sourceFile, extractFileDirectory, progress);
    }

    //异步解压缩
    public static void Decompress7ZipAsync(string sourceFile, string extractFileDirectory, bool largeFiles, bool fullPaths, Action<int> onResult = null, Action<int> onProgress = null)
    {
        if (!Directory.Exists(extractFileDirectory))
        {
            Directory.CreateDirectory(extractFileDirectory);
        }
        MonoBehaviourDispatcher.instance.StartCoroutine(Decompress7ZipAsyncCoroutine(sourceFile, extractFileDirectory, largeFiles, fullPaths, onResult, onProgress));
    }

    static IEnumerator Decompress7ZipAsyncCoroutine(string sourceFile, string extractFileDirectory, bool largeFiles, bool fullPaths, Action<int> onResult = null, Action<int> onProgress = null)
    {
        int[] progress = new int[1];
        int result = 0;
        var thread = new Thread(() =>
        {     //需要创建目录
            result = lzip.decompress_File(sourceFile, extractFileDirectory, progress);
        });
        thread.Start();
        while (thread.IsAlive)
        {   //多线程解压完成才进行下一步
            if (onProgress != null)
            {
                onProgress(progress[0]);
            }
            yield return 0;
        }
        yield return 0;
        if (onResult != null)
        {
            onResult(result);
        }
    }

    public static string EncryptFilePath(string path)
    {
        if (!GameConfigProject.instance.assetBundleFilePathEncrypt)
        {
            return path;
        }
        string newPath = "";
        

        #if UNITY_ANDROID
            var fileName = path.Split('.')[0];
            var fileExtension = Path.GetExtension(path);
            string[] tempPaths = fileName.Split('/');
        #else
            string[] tempPaths = path.Split('/');
        #endif

        for (int i = 0; i < tempPaths.Length; i++)
        {
            newPath += GameInit.encryptFilePathHeadStr + SecurityUtil.EncryptBase64(tempPaths[i]).Replace('/', '_'); //因为默认加密的会出现"/"的问题
            if (i < tempPaths.Length - 1)
            {
                newPath += "/";
            }
        }

        #if UNITY_ANDROID
            if (!string.IsNullOrEmpty(fileExtension)) {
                newPath += fileExtension; //因为默认加密的会出现"/"的问题
            }
        #endif
        return newPath;
    }

    public static string DecryptFilePath(string path)
    {
        string newPath = "";
        int length = GameInit.encryptFilePathHeadStr.Length;

        #if UNITY_ANDROID
            var fileName = path.Split('.')[0];;
            var fileExtension = Path.GetExtension(path);
            string[] tempPaths = fileName.Split('/');
        #else
            string[] tempPaths = path.Split('/');
        #endif
        for (int i = 0; i < tempPaths.Length; i++)
        {
            string realPath = tempPaths[i].Substring(length, tempPaths[i].Length - length).Replace('_', '/');
            newPath += SecurityUtil.DecryptBase64(realPath);

            if (i < tempPaths.Length - 1)
            {
                newPath += "/";
            }

            #if UNITY_ANDROID

            #endif
        }
        #if UNITY_ANDROID
            if (!string.IsNullOrEmpty(fileExtension)) {
                newPath += fileExtension; //因为默认加密的会出现"/"的问题
            }
        #endif
        return newPath;
    }
    
    [NoToLua]
    public static void TextProcess(byte[] data, byte[] str)
    {
        int length = data.Length;
        for (int i = 0; i < length; i++)
        {
            data[i] = text[data[i]];
        }
    }

    [NoToLua]
    public static void TextDecode(byte[] data)
    {
        int length = data.Length;

        for (int i = 0; i < length; i++)
        {
            data[i] = textDecode[data[i]];
        }
    }

    public static void Test()
    {
        byte[] byTest = new byte[] { 13, 66, 88 };
        TextProcess(byTest, null);
        TextDecode(byTest);
        int n = 3;
    }

}
