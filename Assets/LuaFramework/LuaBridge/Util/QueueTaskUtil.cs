using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using UnityEngine;

public delegate void QueueTask<T>(T t);

/// <summary>
/// 任务队列工具
/// </summary>
/// <typeparam name="T"></typeparam>
public class QueueTaskUtil<T>
{
    private Queue<T> queue = new Queue<T>();
    private QueueTask<T> task = null;
    private object lockobj   = new object();
    private String key;//任务的key
    private int maxqueuenum = -1;


    public QueueTaskUtil(String _key, QueueTask<T> _task)
    {
        this.task = _task;
        this.key = _key;
        QueueUtilThread<T>.Instance.AddTask(this.key, this);
    }

    /// <summary>
    /// 设置队列最大长度
    /// </summary>
    /// <param name="num"></param>
    public void SetMaxQueueNum(int num)
    {
        maxqueuenum = num;
    }

    /// <summary>
    /// 到达最大长度后不让继续操作了
    /// </summary>
    /// <param name="t"></param>
    /// <returns></returns>
    public bool Enqueue(T t)
    {
        lock (lockobj)
        {
            if (Count() >= maxqueuenum)
            {
                return false;
            }
            queue.Enqueue(t);
        }
        return true;
    }


    public T Dequeue()
    {
        lock (lockobj)
        {
            if (Count() > 0)
            {
                return queue.Dequeue();
            }
            return default(T);
        }
    }

    public int Count()
    {
        return queue.Count();
    }

    /// <summary>
    /// 执行任务 
    /// </summary>
    /// <returns> true表示有任务在执行</returns>
    public bool RunTask()
    {
        lock (lockobj)
        {
           T t = Dequeue();
           if (t != null)
           {
               try
               {
                   Debug.LogWarning("Invoke key=" + t);
                   this.task.Invoke(t);
                   Debug.LogWarning("Invoke after key=" + t);
               }
               catch (Exception e)
               {
                   Debug.LogError(e.Message);
               }
               return true;
           }
        }
        return false;
    }
}
