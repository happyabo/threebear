using System;
using UnityEngine;
using System.Collections;
using System.Collections.Generic;

public  class LogMng {
    #region instance
    private static readonly object obj = new object();
    private static LogMng m_instance;
    public static LogMng Instance
    {
        get
        {
            if (m_instance == null)
            {
                    if (m_instance == null)
                        m_instance = new LogMng();
            }
            return m_instance;
        }
    }
    #endregion

    public LogMng()
    {
        UnityLogHandler = Debug.unityLogger.logHandler;
    }


    public Action<string> ToLuaSaveLog;


    bool isStartSaveLog = false;

    ILogHandler UnityLogHandler = null;
    IMLogHandler SaveLogHandler = null;
    public void StartSaveLog()
    {
        if (isStartSaveLog)
        {
            return;
        }
        if (SaveLogHandler == null)
            SaveLogHandler = new IMLogHandler(SaveLog);

        Debug.unityLogger.logHandler = SaveLogHandler;
        isStartSaveLog = true;
    }


    public void StopSaveLog()
    {

        if (!isStartSaveLog)
        {
            return;
        }
        if (UnityLogHandler != null)
        {
            Debug.unityLogger.logHandler = UnityLogHandler;
        }
        isStartSaveLog = false;
    }


    public void SetLogShow(bool _show)
    {
        if (_show)
        {
            SaveLogHandler.SetHandler(UnityLogHandler);
        }
        else
        {
            SaveLogHandler.SetHandler(null);
        }

    }



    void SaveLog(string _log)
    {
        lock (obj)
        {
            MonoBehaviourDispatcher.instance.AddCoroutine(AddSaveLog(_log));
        }

    }


    IEnumerator AddSaveLog(string _log)
    {

        if (ToLuaSaveLog != null)
        {
            ToLuaSaveLog(_log);
        }
        yield return null;

    }




    }
