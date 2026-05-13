using UnityEngine;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Reflection;
using System.IO;
using System.Security.Policy;
using System.Net;
using System.Threading;
using DNet;

public class GlobalClient  : MonoBehaviour
{
	private static MonoBehaviour m_MonoBehaviour;
	public static MonoBehaviour MonoBehaviour { get { return m_MonoBehaviour; } }

	private static List<IEnumerator> listIEnum = new List<IEnumerator>();
	private static Thread mThreadSocketReceive;

	public static bool bStartConnect = false; //主线程中调用
	
	public static Dictionary<string, NetworkClient> mSocketClients = new Dictionary<string, NetworkClient>();		//客户端连接线程

    public static ClientSocket mCardClientSocket;

	void Awake()
	{
		Input.multiTouchEnabled = false;
		var mono = MonoBehaviourDispatcher.instance;
		if (m_MonoBehaviour == null)
		{
			m_MonoBehaviour = this;
		}
		
	}

	private void FixedUpdate()
	{
		if (listIEnum.Count > 0)
		{
			IEnumerator fun = listIEnum[0];
			listIEnum.RemoveAt(0);
			StartProjectCoroutine(fun);
		}

		SocketUpdate();
	}

	public static void AddSocketClient(NetworkClient client)
	{
		if (client == null)
		{
			return;
		}
		string clientNmae = client.clientName;
        lock (mSocketClients)
        {
            if (mSocketClients.ContainsKey(clientNmae))
            {
                Debug.Log("DisconnectDisconnectDisconnectDisconnect");
                mSocketClients[clientNmae].Disconnect();
            }
            mSocketClients[clientNmae] = client;
        }
		
	}

	public static void RemoveSocketClient()
	{

	}

	private void SocketUpdate()
	{
		foreach (var item in mSocketClients)
		{
			if (item.Value != null)
			{
				item.Value.Update();
			}
		}

        if (mCardClientSocket != null)
        {
            mCardClientSocket.Update();
        }

    }

	public static void AddCoroutine(IEnumerator fun)
	{
		listIEnum.Add(fun);
	}

	public static void StartProjectCoroutine(IEnumerator fun)
	{
        MonoBehaviourDispatcher.instance.AddCoroutine(fun);
	}



}