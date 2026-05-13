using UnityEngine;
using System;
using DNet;
using System.Diagnostics;

public class IMLogHandler : ILogHandler
{

    public IMLogHandler(Action<string> _action)
    {
        ShowLog = _action;
        Application.logMessageReceivedThreaded += Application_logMessageReceivedThreaded;
    }

    public Action<string> ShowLog;


    public void SetHandler(ILogHandler _Handler)
    {
        Handler = _Handler;
    }

    ILogHandler Handler;

    public void LogException(Exception exception, UnityEngine.Object context)
    {
        if (Handler != null)
        {
            Handler.LogException(exception, context);

        }
        else
        {
            string content = string.Format("time:{0}   logType:{1}   logString:{2}\n\n",
DateTime.Now.ToString("HH:mm:ss"), "Exception", exception.Message);
            if (ShowLog != null)
            {
                ShowLog(content);
            }
        }
    }

    public void LogFormat(LogType logType, UnityEngine.Object context, string format, params object[] args)
    {

        if (Handler != null)
        {
            Handler.LogFormat(logType, context, format, args);
        }
        else
        {
            string content = string.Format("time:{0}   logType:{1}   logString:{2}\n\n",
            DateTime.Now.ToString("HH:mm:ss"), logType, string.Format(format, args));
            if (ShowLog != null)
            {
                ShowLog(content);
            }
        }

    }




    private void Application_logMessageReceivedThreaded(string logString, string stackTrace, LogType type)
    {
        if (type != LogType.Warning)
        {
            StackTrace stack = new StackTrace(true); //捕获所有帧
            string stackStr = string.Empty;

            //如果堆栈帧数大于2 就获取最后两帧 反之全部输出
            for (int i = 0; i < stack.FrameCount; i++)
            {
                StackFrame sf = stack.GetFrame(i); //堆栈爸爸
                stackStr += "at [" + sf.GetMethod().DeclaringType.FullName +
                "." + sf.GetMethod().Name +
                ".Line:" + sf.GetFileLineNumber() + "]\n ";

            }

            //或者 stackStr = stack.ToString();
            string content = string.Format("ReceivedThreaded    time:{0} logType:{1} logString:{2} \nstackTrace:{3}{4}",
            DateTime.Now.ToString("HH:mm:ss"), type, logString, stackStr, "\r\n");
            if (ShowLog != null)
            {
                ShowLog(content);
            }

        }
    }


}