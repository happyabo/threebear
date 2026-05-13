
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

public class VoiceData
{
    public string key;
    public UploadCallBack callback;

    public VoiceData(string _key, UploadCallBack _callback)
    {
        key = _key;
        callback = _callback;
    }
}
