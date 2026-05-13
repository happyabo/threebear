using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;


public abstract class VoiceClient
{

    /// <summary>
    /// 上传key
    /// </summary>
    /// <param name="key"></param>
    /// <param name="fileToUpload"></param>
    public abstract void PutObject(string key, string fileToUpload);

    /// <summary>
    /// 下载key并且存储到path中
    /// </summary>
    /// <param name="key"></param>
    /// <param name="path"></param>
    /// <returns></returns>
    public abstract void Pull(string key, String path);

}
