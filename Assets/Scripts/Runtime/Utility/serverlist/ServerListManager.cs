using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using ClientData;

public class ServerListManager
{
    private static ServerListManager _instance;
    public static ServerListManager Instance
    {
        get
        {
            if (_instance==null)
            {
                _instance = new ServerListManager();
            }
            return _instance;
        }
    }






    public System.Action OnChangeServerList = null;



    private  string _serverListRet = "";
    public  string ServerListRet
    {
        get
        {
            return _serverListRet;
        }
        set
        {
            _serverListRet = value;
            InsertServerListData();
        }
    }





    private ServerListManager()
    {
    }

    private ServerList ServerListData;

    private void InsertServerListData()
    {
        lock (ChangeDomainLocker)
        {
            DomainList.Clear();
            ServerListData = JsonUtility.FromJson<ServerList>(ServerListRet);
            List<ServerList.ServerData> list = RandomSortList<ServerList.ServerData>(ServerListData.serverlist);
            for (int i = 0; i < list.Count; i++)
            {
                for (int j = 0; j < list[i].login.Count; j++)
                {
                    DomainList.Add(list[i].login[j]);
                }
            }
            isOnChangeServerList = false;
        }
    }

    List<ServerInfo> DomainList = new List<ServerInfo>();




     List<T> RandomSortList<T>(List<T> ListT)
    {
        System.Random random = new System.Random();
        List<T> newList = new List<T>();
        foreach (T item in ListT)
        {
            newList.Insert(random.Next(newList.Count + 1), item);
        }
        return newList;
    }


    object ChangeDomainLocker = new object();


    bool isOnChangeServerList = false;

    public bool ChangeDomain()
    {
        lock (ChangeDomainLocker)
        {
            if (DomainList.Count > 0)
            {
                Const.ApiServerinfo = DomainList[0];
                DomainList.RemoveAt(0);
            }
            else
            {
                if (!isOnChangeServerList)
                {
                    isOnChangeServerList = true;
                    MonoBehaviourDispatcher.instance.AddCoroutine(StartOnChangeServerList());
                }

            }
        }
        return false;

    }

    IEnumerator StartOnChangeServerList()
    {

            if (OnChangeServerList != null)
            {
                OnChangeServerList();
            }
        yield return null;

    }




}


[SerializeField]
public class IPAndPort
{
    public string ip;
    public int port;

}