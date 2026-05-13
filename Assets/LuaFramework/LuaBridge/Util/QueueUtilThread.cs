using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading;
using UnityEngine;

/// <summary>
/// 统一的任务管理线程 任务是串行执行的
/// </summary>
public class QueueUtilThread<T>
{
    private const int THREAD_SLEEPTIME = 30;
    private const int THREAD_SLEEP_MINTIME = 1;
    public static readonly QueueUtilThread<T> Instance = new QueueUtilThread<T>();
    private Dictionary<String, QueueTaskUtil<T>> tasklist = new Dictionary<String, QueueTaskUtil<T>>();
    private object locklist = new object();
    

    private Thread t = new Thread(
        () =>
        {
            while (true)
            {
                int sleeptime = THREAD_SLEEPTIME;
                bool notask = true;
                try
                {
                    lock (Instance.locklist)
                    {
                       // Debug.LogWarning("Thread check ");
                        if (Instance.tasklist != null)
                        {
                            foreach (QueueTaskUtil<T> task in Instance.tasklist.Values)
                            {
                                //Debug.LogWarning("Thread task.RunTask ");
                                notask = notask & !task.RunTask();
                                //Debug.LogWarning("Thread task.RunTask after");
                            }
                        }
                    }
                }
                catch (Exception e)
                {
                    Debug.LogError(e.Message);
                }
                
                if (!notask)
                {
                    sleeptime = THREAD_SLEEP_MINTIME;
                }

                //Debug.Log("notask=====sleeptime=" + sleeptime);
                Thread.Sleep(sleeptime);
            }
        }
    );

    private QueueUtilThread()
    {
        t.Start();
    }

    /// <summary>
    /// 添加任务
    /// </summary>
    /// <param name="key"></param>
    /// <param name="task"></param>
    public void AddTask(String key, QueueTaskUtil<T> task)
    {
        Debug.LogWarning("AddTask key=" + key);
        lock (Instance.locklist)
        {
            tasklist[key] = task;
        }
    }

    /// <summary>
    /// 删除任务
    /// </summary>
    /// <param name="key"></param>
    public void RemoveTask(String key)
    {
        lock (Instance.locklist)
        {
            tasklist.Remove(key);
        }
    }

}
