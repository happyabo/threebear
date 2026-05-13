using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using System.Threading;
using LuaInterface;
using System;

public class CardVoiceMng  {

    private static CardVoiceMng _instance;


    public static CardVoiceMng instance
    {
        get
        {
            if (_instance == null)
            {
                _instance = new CardVoiceMng();

            }

            return _instance;
        }
    }

    public void Init(string jsonparam)
    {
        VoiceUtil.instance.InitClient(jsonparam);
    }


    public LuaFunction DownloadCallback;


    object downloadLocker = new object();
    public void DownloadVoice(string key)
    {

        new Thread(() =>
        {

            lock (downloadLocker)
            {
                string path = VoiceUtil.instance.Pull(key);

                Debug.Log("DownloadVoice path=" + path + ",threadid=" + Thread.CurrentThread.ManagedThreadId);
                MonoBehaviourDispatcher.instance.AddCoroutine(
                    DownloadCallbackDo(path)
                );
            }
        }).Start();
    }

    IEnumerator DownloadCallbackDo(string path)
    {
        try
        {
            Debug.Log("DownloadCallbackDo path=" + path + ",threadid=" + Thread.CurrentThread.ManagedThreadId);
            if (DownloadCallback != null)
            {
                Debug.Log("DownloadCallbackDo DownloadCallback.Call path=" + path);
                DownloadCallback.Call(path);
            }
        }
        catch (Exception e)
        {
            Debug.Log("DownloadCallbackDo fail path=" + path + ",e=" + e.Message);
        }

        yield return null;
    }


    public LuaFunction UploadCallback;

    public void UploadVoice(string keyid)
    {
        VoiceUtil.instance.Push(keyid, (string path) =>
        {
            Debug.Log("UploadVoice path=" + path + ",threadid=" + Thread.CurrentThread.ManagedThreadId);
            MonoBehaviourDispatcher.instance.AddCoroutine(
                UploadCallbackDo(path)
            );
        }
        );
    }

    IEnumerator UploadCallbackDo(string path)
    {
        try
        {
            Debug.Log("UploadCallbackDo path=" + path + ",threadid=" + Thread.CurrentThread.ManagedThreadId);
            if (UploadCallback != null)
            {
                Debug.Log("UploadCallbackDo UploadCallbackDo.Call path=" + path);
                UploadCallback.Call(path);
            }
        }
        catch (Exception e)
        {
            Debug.Log("UploadCallbackDo fail path=" + path + ",e=" + e.Message);
        }

        yield return null;
    }





}
