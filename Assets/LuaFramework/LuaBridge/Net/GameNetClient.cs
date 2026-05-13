using System;
using System.IO;
using UnityEngine;
using System.Collections;
using System.Collections.Generic;
using System.Net;
using System.Threading;
using System.Runtime.InteropServices;
using System.Net.Sockets;
using LuaInterface;

namespace DNet
{
	public class SendData
	{
		public byte[] data;
		public ulong uMsgId;
	}
	public class ReceiveData
	{
		public short nMsgID;
		public string messageName;

		[LuaByteBuffer]
		public byte[] dataBuffer;

		//allData 数据格式 1-2位 nMsgID  3-4数据长度 后面的位数据
		public void SetData(byte[] allData)
		{
			if (allData == null)
			{
				HelpFun.LogErrorMain("ReceiveData::SetData allData = null");
				return ;
			}
			//if (allData.Length < 6)
			//{
			//	HelpFun.LogErrorMain("ReceiveData::SetData allData.Length = " + allData.Length);
			//	return;
			//}
            
            //nMsgID = ByteConvert.BytesToInt16(allData, 0);
            //int size = ByteConvert.BytesToInt32(allData, 2);
			messageName = nMsgID.ToString();
            dataBuffer = allData;

            //Array.Copy(allData, 6, dataBuffer, 0, allData.Length - 6);
            return ;
		}

        public override string ToString()
        {
            string str = "";
            for (int i = 0; i < dataBuffer.Length; ++i)
            {
                str += dataBuffer[i].ToString() + " ";
            }

            return str;
        }
    }

	public class NetworkClient
	{
        //加密秘钥
        public static readonly byte[] MSG_ENCODE_MAP =
        {
            0x23,   0xF4,   0xC1,   0x3F,   0x13,   0x97,   0x4B,   0x84,   0x8B,   0x80,   0x9D,   0xFC,   0x61,   0x2A,   0xB8,   0x4C,
            0xF2,   0x68,   0x37,   0xCD,   0x5F,   0x04,   0x70,   0xF7,   0x38,   0xF1,   0xDE,   0x8A,   0x31,   0x41,   0x1E,   0xA9,
            0xBF,   0x7D,   0x6D,   0x5C,   0x87,   0x21,   0x22,   0x91,   0x76,   0x01,   0x6C,   0xEF,   0x1A,   0x7A,   0xD9,   0x9B,
            0x43,   0xD0,   0x59,   0x14,   0x27,   0xA5,   0x96,   0x1C,   0x8C,   0xCC,   0x06,   0x1F,   0xBA,   0xC4,   0x53,   0x4E,
            0x64,   0xF3,   0x3D,   0xE4,   0xC0,   0x5B,   0xC9,   0xD3,   0x46,   0xAE,   0x58,   0x63,   0xA0,   0x7F,   0xDD,   0xC5,
            0x17,   0x4A,   0x48,   0x69,   0xE7,   0x09,   0x86,   0x20,   0xEC,   0x51,   0xD8,   0xBB,   0x1B,   0x05,   0xD7,   0xB5,
            0xB0,   0x24,   0x98,   0x2C,   0x3C,   0xF8,   0xDB,   0xE8,   0x0A,   0x8F,   0xD1,   0x7E,   0x49,   0x33,   0x89,   0x0B,
            0xEE,   0x47,   0x02,   0x73,   0x7C,   0xED,   0x6B,   0x5D,   0x78,   0x19,   0xFA,   0x75,   0x90,   0x0D,   0xB4,   0x42,
            0xD4,   0xA8,   0xB2,   0x82,   0xE9,   0xB3,   0x92,   0x29,   0x74,   0x62,   0x5A,   0x60,   0x36,   0x07,   0xDC,   0xBE,
            0xCB,   0xCF,   0xCA,   0xDF,   0x00,   0x6F,   0x3B,   0xC2,   0xB9,   0x3A,   0xB1,   0x25,   0xFF,   0x71,   0x67,   0xFE,
            0xD6,   0x9A,   0xA6,   0xA4,   0x88,   0x0E,   0x26,   0x3E,   0xBD,   0xE2,   0xF9,   0x15,   0x99,   0x0C,   0x28,   0x72,
            0x45,   0x40,   0xA7,   0xB6,   0x44,   0xE0,   0x39,   0x6E,   0x66,   0xEB,   0xC3,   0xAB,   0xFD,   0x65,   0x2D,   0x08,
            0xF6,   0x57,   0x93,   0xA3,   0x56,   0x32,   0x34,   0xC7,   0xAD,   0x95,   0x16,   0x2B,   0x83,   0x2E,   0x35,   0xBC,
            0x18,   0x55,   0xE3,   0xCE,   0xD2,   0xAC,   0xC6,   0xFB,   0x5E,   0x4F,   0x50,   0x9E,   0x54,   0x85,   0x4D,   0x79,
            0xB7,   0xF0,   0x11,   0x30,   0x9C,   0x8E,   0x0F,   0x10,   0x03,   0xE6,   0x12,   0xC8,   0xD5,   0x2F,   0xF5,   0x77,
            0xAF,   0x1D,   0xA1,   0xDA,   0x9F,   0x8D,   0x7B,   0x81,   0xAA,   0xA2,   0x6A,   0x52,   0xEA,   0xE1,   0x94,   0xE5,
        };

        //解密秘钥
        public static readonly byte[] MSG_DECODE_MAP =
        {
            0x94,   0x29,   0x72,   0xE8,   0x15,   0x5D,   0x3A,   0x8D,   0xBF,   0x55,   0x68,   0x6F,   0xAD,   0x7D,   0xA5,   0xE6,
            0xE7,   0xE2,   0xEA,   0x04,   0x33,   0xAB,   0xCA,   0x50,   0xD0,   0x79,   0x2C,   0x5C,   0x37,   0xF1,   0x1E,   0x3B,
            0x57,   0x25,   0x26,   0x00,   0x61,   0x9B,   0xA6,   0x34,   0xAE,   0x87,   0x0D,   0xCB,   0x63,   0xBE,   0xCD,   0xED,
            0xE3,   0x1C,   0xC5,   0x6D,   0xC6,   0xCE,   0x8C,   0x12,   0x18,   0xB6,   0x99,   0x96,   0x64,   0x42,   0xA7,   0x03,
            0xB1,   0x1D,   0x7F,   0x30,   0xB4,   0xB0,   0x48,   0x71,   0x52,   0x6C,   0x51,   0x06,   0x0F,   0xDE,   0x3F,   0xD9,
            0xDA,   0x59,   0xFB,   0x3E,   0xDC,   0xD1,   0xC4,   0xC1,   0x4A,   0x32,   0x8A,   0x45,   0x23,   0x77,   0xD8,   0x14,
            0x8B,   0x0C,   0x89,   0x4B,   0x40,   0xBD,   0xB8,   0x9E,   0x11,   0x53,   0xFA,   0x76,   0x2A,   0x22,   0xB7,   0x95,
            0x16,   0x9D,   0xAF,   0x73,   0x88,   0x7B,   0x28,   0xEF,   0x78,   0xDF,   0x2D,   0xF6,   0x74,   0x21,   0x6B,   0x4D,
            0x09,   0xF7,   0x83,   0xCC,   0x07,   0xDD,   0x56,   0x24,   0xA4,   0x6E,   0x1B,   0x08,   0x38,   0xF5,   0xE5,   0x69,
            0x7C,   0x27,   0x86,   0xC2,   0xFE,   0xC9,   0x36,   0x05,   0x62,   0xAC,   0xA1,   0x2F,   0xE4,   0x0A,   0xDB,   0xF4,
            0x4C,   0xF2,   0xF9,   0xC3,   0xA3,   0x35,   0xA2,   0xB2,   0x81,   0x1F,   0xF8,   0xBB,   0xD5,   0xC8,   0x49,   0xF0,
            0x60,   0x9A,   0x82,   0x85,   0x7E,   0x5F,   0xB3,   0xE0,   0x0E,   0x98,   0x3C,   0x5B,   0xCF,   0xA8,   0x8F,   0x20,
            0x44,   0x02,   0x97,   0xBA,   0x3D,   0x4F,   0xD6,   0xC7,   0xEB,   0x46,   0x92,   0x90,   0x39,   0x13,   0xD3,   0x91,
            0x31,   0x6A,   0xD4,   0x47,   0x80,   0xEC,   0xA0,   0x5E,   0x5A,   0x2E,   0xF3,   0x66,   0x8E,   0x4E,   0x1A,   0x93,
            0xB5,   0xFD,   0xA9,   0xD2,   0x43,   0xFF,   0xE9,   0x54,   0x67,   0x84,   0xFC,   0xB9,   0x58,   0x75,   0x70,   0x2B,
            0xE1,   0x19,   0x10,   0x41,   0x01,   0xEE,   0xC0,   0x17,   0x65,   0xAA,   0x7A,   0xD7,   0x0B,   0xBC,   0x9F,   0x9C,
        };

        public LuaFunction onEventChangeFn;
		public LuaFunction onReceiveMessageFn;
		public LuaFunction onReceiveTextMessageFn;

		public string clientName;

		private TcpClient mTcpClient;
		private ReceiverThread mReceiver;
		private SenderThread mSender;
		private String mIp = "";
		private int mPort = 0;

		public const int HEAD_MSG_LENGTH = 8;

		public ManualResetEvent connectDone = new ManualResetEvent(false);

        public bool isconnecting = false;
        public object lockobj = new object();

        public NetworkClient(string name)
		{
			clientName = name;
			mTcpClient = null;
			GlobalClient.AddSocketClient(this);
		}

		void Init()
		{

		}

		/// <summary>
		/// 异步连接
		/// </summary>
		public bool Connect(string ip, int port)
		{
            TcpClient mTcpClient = this.mTcpClient;

            if ((mTcpClient == null) || (!mTcpClient.Connected))
			{

                //lock (lockobj)
                //{
                //    Debug.Log("isconnecting=" + isconnecting);
                //    if (isconnecting)
                //    {
                //        return true;
                //    }
                //    isconnecting = true;
                //}
				try
				{

                    //先关闭连接
                    Disconnect();

                    mTcpClient = new TcpClient();
					//清除事件
					connectDone.Reset();

                    Debug.Log("开始连接： ip：" + ip + " port " + port + "  Tick:" + Time.realtimeSinceStartup + ",mTcpClient=" + mTcpClient.GetHashCode());

                    this.mTcpClient = mTcpClient;
                    //开始异步连接
                    mTcpClient.BeginConnect(ip, port, new AsyncCallback(ConnectCallback), mTcpClient);
                    

                }
				catch (Exception se)
				{
					Debug.LogError(se.Message + "  Conn......." + ip + " " + port);
                    lock (lockobj)
                    {
                        isconnecting = false;
                    }
                }
			}

			return true;
		}

		/**//// <summary>
			/// 异步连接的回调函数
			/// </summary>
			/// <param name="ar"></param>
		private void ConnectCallback(IAsyncResult ar)
		{
            lock (lockobj)
            {
                isconnecting = false;
            }
            
            connectDone.Set();
            try
            {
                GlobalClient.AddCoroutine(CorouConnectCallBack(ar));
            }
            catch (Exception e)
            {
                Debug.LogError(e.Message + "  ConnectCallback......." + clientName);
            }
		}

		public IEnumerator CorouConnectCallBack(IAsyncResult ar)
		{
            try
            {
                TcpClient t = (TcpClient)ar.AsyncState;
                try
                {
                    if (t.Connected)
                    {
                        StartSendThread();
                        StartReceiverThread();
                        Debug.Log("ConnectCallback 连接成功 " + t.GetHashCode());

                        if (onEventChangeFn != null)
                        {
                            onEventChangeFn.Call(NetWorkState.Connected.ToString());
                        }
                    }
                    else
                    {
                        Debug.Log("ConnectCallback 连接失败");
                    }
                }
                catch (SocketException se)
                {
                    Debug.LogError("连接发生错误ConnCallBack.......:" + se.Message);
                }
                finally
                {
                    t.EndConnect(ar);       //终止连接
                }
            }
            catch (Exception e)
            {
                Debug.LogError(e.Message + "  CorouConnectCallBack......." + clientName);
            }

            if (GameConfigProject.instance.netClientStateLogShow)
            {
                Debug.Log(string.Format("<color=#CC99CC>WebSocket【{0}】 Open! </color>", clientName));
            }
            try
            {
                LuaFunction onEventChangeFn = this.onEventChangeFn;

                if (onEventChangeFn != null)
                {
                //    onEventChangeFn.Call(NetWorkState.Connected.ToString());
                }
            }
            catch (System.Exception ex)
            {
                Debug.LogException(ex);
            }
            
			yield break;
		}

		//设置线程锁
		public void SetTerminateFlag()
		{
            ReceiverThread mReceiver = this.mReceiver;
            SenderThread mSender = this.mSender;
            if (mSender != null)
            {
                mSender.SetTerminateFlag();
            }
            if (mReceiver != null)
            {
                mReceiver.SetTerminateFlag();
            }
        }

		//等待终止线程
		public void WaitTermination()
		{
            ReceiverThread mReceiver = this.mReceiver;
            SenderThread mSender = this.mSender;
            if (mSender != null)
            {
                mSender.WaitTermination();
            }
            if (mReceiver != null)
            {
                mReceiver.WaitTermination();
            }
		}

        public void Disconnect()
        {
            TcpClient mTcpClient = this.mTcpClient;
            if (mTcpClient == null)
            {
                Debug.Log("已经与服务器断开连接");
            }
            else
            {
                Debug.Log("断开与服务器的连接 " + mTcpClient.GetHashCode());

                //connectDone.WaitOne();
                //mTcpClient.Client.Shutdown(SocketShutdown.Both);
               

                ReceiverThread mReceiver = this.mReceiver;
                SenderThread mSender = this.mSender;

                this.mReceiver = null;
                this.mSender = null;

                //释放线程
                if (null != mReceiver)
                {
                    mReceiver.End();
                    //mReceiver.WaitTermination();
                    //mReceiver.ReleaseThread();
                }
                if (null != mSender)
                {
                    mSender.End();
                    //mSender.WaitTermination();
                    //mSender.ReleaseThread();
                }

                try
                {
                    mTcpClient.GetStream().Close();
                    mTcpClient.Close();
                }
                catch(Exception e)
                {
                    Debug.LogException(e);
                }

                Thread.Sleep(10);//等待10毫秒
                //释放线程
                if (null != mReceiver)
                {
                    mReceiver.ReleaseThread();
                }
                if (null != mSender)
                {
                    mSender.ReleaseThread();
                }
                this.mTcpClient = null;
            }

            try
            {
                LuaFunction onEventChangeFn = this.onEventChangeFn;

                if (onEventChangeFn != null)
                {
                    onEventChangeFn.Call(NetWorkState.Closed.ToString());
                }
            }
            catch (System.Exception ex)
            {
                Debug.LogException(ex);
            }
            isconnecting = false;
        }

        //发送数据
        public void SendPkg(byte[] msg, ulong uMsgId)
		{

            bool isConnected = CheckConnection();

			// 断线检测
			if (!isConnected)
			{
				Debug.LogError("未连接,发送失败");
				return;
			}

            SenderThread mSender = this.mSender;
            if (mSender != null)
            {
                mSender.Send(msg, uMsgId);
            }
		}

		//判断是否已经连接服务器
		public bool CheckConnection()
		{

            ReceiverThread mReceiver = this.mReceiver;
            if (mReceiver == null || mReceiver.IsDisconnect)
			{
				Debug.Log("断开连接原因：服务器断开");
				return false;
			}

            TcpClient mTcpClient = this.mTcpClient;
            if (null == mTcpClient)
			{
				return false;
			}

			return mTcpClient.Connected;
		}

		//刷新接收事件
		public void Update()
		{

            TcpClient mTcpClient = this.mTcpClient;
            ReceiverThread mReceiver = this.mReceiver;
            if (mReceiver != null && mTcpClient != null)
			{
				ReceiveData pkg = null;
				lock (mReceiver.mPacketQueue)
				{
					if (mReceiver.mPacketQueue.Count != 0)
					{
						pkg = mReceiver.mPacketQueue.Dequeue();
						//HelpFun.LogMain("取出数据包 大小 = " + pkg.dataBuffer.Length);
					}
				}

                LuaFunction onReceiveMessageFn = this.onReceiveMessageFn;

                if (null != pkg && onReceiveMessageFn != null)
				{
                   // Debug.Log(" pkg ID " + pkg.nMsgID + "内容 " + pkg.ToString());
                    // 游戏服数据
                    onReceiveMessageFn.Call(pkg);
				}
			}
		}

		private void StartSendThread()
		{
            TcpClient mTcpClient = this.mTcpClient;
            if (mTcpClient != null)
            {
                SenderThread mSender = new SenderThread(mTcpClient.GetStream(), mTcpClient);
                mSender.Run();
                this.mSender = mSender;
            }
        }

		private void StartReceiverThread()
		{
            TcpClient mTcpClient = this.mTcpClient;
            if (mTcpClient != null)
            {
                ReceiverThread mReceiver = new ReceiverThread(mTcpClient.GetStream(), mTcpClient);
                mReceiver.Run();
                this.mReceiver = mReceiver;
            }
        }
	}


	//线程抽象基类
	public abstract class BasicThread
	{
		private Thread mThread;
		//终止标志
		private bool mTerminateFlag;
		//互斥的对象
		private System.Object mTerminateFlagMutex;
		protected bool mRun;

		public BasicThread()
		{
			mThread = new Thread(ThreadProc);
			mTerminateFlag = false;
			mTerminateFlagMutex = new System.Object();
			mRun = false;
		}

		public void Run()
		{
			mRun = true;
			mThread.Start(this);
		}

		public void End()
		{
			mRun = false;
		}

		protected static void ThreadProc(object obj)
		{
			BasicThread me = (BasicThread)obj;
			try
			{
				me.Main();
			}
			catch (System.Exception ex)
			{
				Debug.LogError(ex);
			}
		}

		protected abstract void Main();

		//等待线程终止
		public void WaitTermination()
		{
			if (null != mThread)
			{
				mThread.Join();
			}
		}

		//线程锁
		public void SetTerminateFlag()
		{
			lock (mTerminateFlagMutex)
			{
				mTerminateFlag = true;
			}
		}

		//判断对象是否被锁
		protected bool IsTerminateFlagSet()
		{
			lock (mTerminateFlagMutex)
			{
				return mTerminateFlag;
			}
		}

		//释放线程
		public void ReleaseThread()
		{
			if (mThread == null) return;
			if (mThread.IsAlive)
			{
				Debug.LogWarning("线程没有安全退出!");
				mThread.Abort();
			}

			mThread = null;
		}
	}


	//基本线程设置
	abstract class NetThread : BasicThread
	{
		private NetworkStream mNetStream;

		public NetThread(NetworkStream stream)
			: base()
		{
			mNetStream = stream;
		}

		protected NetworkStream NetStream
		{
			get
			{
				return mNetStream;
			}
		}

		public void SetStream(NetworkStream stream)
		{
			mNetStream = stream;
		}
	}

	//数据包接收线程
	class ReceiverThread : NetThread
	{
		const uint cMaxPacketSize = 65536;
		const uint cMinPacketSize = 4;
		const int  PackHeadLength = 4;	//包头大小

		private byte[] mRecBuf;
		private int mRecBufOffset;
		public Queue<ReceiveData> mPacketQueue;
		private int remainLength = 0;
		private int needLength = 0;
		private MemoryStream cache = new MemoryStream(8 * 1024);

		public bool IsDisconnect { get; set; }

        private TcpClient mTcpClient;

        public ReceiverThread(NetworkStream stream, TcpClient mTcpClient)
			: base(stream)
		{
			mRecBuf = new byte[cMaxPacketSize];
			mRecBufOffset = 0;
			mPacketQueue = new Queue<ReceiveData>();
			IsDisconnect = false;
            this.mTcpClient = mTcpClient;
		}

		protected override void Main()
		{
			while (!IsTerminateFlagSet())
			{
				if (!mRun)
				{
					break;
				}

				if (IsDisconnect)
				{
                    //Debug.Log("IsDisconnect------------------------------");
					Thread.Sleep(15);
					continue;
				}

				ReadFromStream();

				if (IsDisconnect)
				{
					Thread.Sleep(15);
					continue;
				}

				ScanPackets();
			}
            Debug.Log("ReceiverThread Exit!" + ",mTcpClient=" + mTcpClient.GetHashCode());
		}

		protected void ReadFromStream()
		{
			if (NetStream != null)
			{
				try
				{
					if (NetStream.CanRead)
					{
						if (mRecBuf.Length == mRecBufOffset)
						{
							Debug.LogError("ReadFromStream, buffer lack, read disabled!!");
							return;
						}

						int nCount = NetStream.Read(mRecBuf, mRecBufOffset, mRecBuf.Length - mRecBufOffset);
						mRecBufOffset += nCount;
                       

                    }
					else
					{
						Thread.Sleep(15);
					}
				}
				catch (Exception ex)
				{
					SocketException socketEx = ex as SocketException;
					if (socketEx == null)
					{
						socketEx = ex.InnerException as SocketException;
					}

					if (socketEx != null)
					{
                        Debug.Log("ReadFromStream Exception，Msg:" + ex + " ErrorCode:" + socketEx.ErrorCode + ",mTcpClient=" + mTcpClient.GetHashCode());
					}
					else
					{
                        Debug.Log("ReadFromStream Exception，Msg" + ex + " ErrorCode:" + ",mTcpClient=" + mTcpClient.GetHashCode());
					}

					IsDisconnect = true;
				}
			}
		}

		protected void ScanPackets()
		{
			if (mRecBufOffset < cMinPacketSize)
			{
				return;
			}

			bool packetFound;
			do
			{
				packetFound = false;
                // Treat input buffer as memory stream.
                short command = ByteConvert.BytesToInt16(mRecBuf, 0);
                int size = ByteConvert.BytesToInt32(mRecBuf, 2);
				
			
				if (mRecBufOffset >= size + 6)
				{
					packetFound = true;

					// Scan Packet.
					byte[] mPkgBuf = new byte[size];
					Array.Copy(mRecBuf, 6, mPkgBuf, 0, size);
                    //解密
                    for (int i = 0; i < size; i++)
                    {
                        mPkgBuf[i] = NetworkClient.MSG_DECODE_MAP[mPkgBuf[i]];
                    }
                    ReceiveData reData = new ReceiveData();
                    reData.nMsgID = command;
                    reData.SetData(mPkgBuf);
                    
                    lock (mPacketQueue)
					{
						//HelpFun.LogMain("添加数据包 大小 = " + (size - 4));
						mPacketQueue.Enqueue(reData);
					}

					// Advance within buf.
					if (mRecBufOffset > size + 6 )
					{
						Array.Copy(mRecBuf, size + 6, mRecBuf, 0, mRecBufOffset - size - 6);
						mRecBufOffset -= size + 6;
					}
					else
					{
						mRecBufOffset = 0;
					}
				}
			}
			while (packetFound);
		}
	}

	//数据包发送线程
	class SenderThread : NetThread
	{
		private Queue<SendData> mPacketQueue;
		private Queue<Stream> mPacketStreamQueue;
        private TcpClient mTcpClient;

        public SenderThread(NetworkStream stream, TcpClient mTcpClient)
			: base(stream)
		{
			mPacketQueue = new Queue<SendData>();
			mPacketStreamQueue = new Queue<Stream>();
            this.mTcpClient = mTcpClient;
		}

		//准备发送数据包
		public void Send(byte[] data, ulong uMsgId)
		{
			List<byte> pack = new List<byte>();

            pack.AddRange(ByteConvert.Int16ToBytes((short)uMsgId));
            pack.AddRange(ByteConvert.Int32ToBytes(data.Length));
            //加密
            for (int i = 0; i < data.Length; i++)
            {
                data[i] = NetworkClient.MSG_ENCODE_MAP[data[i]];
            }
            pack.AddRange(data);

			byte[] temp = pack.ToArray();
			lock (mPacketQueue)
			{
				mPacketQueue.Enqueue(new SendData() { data = temp, uMsgId = uMsgId });
			}
		}

		protected override void Main()
		{
			while (!IsTerminateFlagSet())
			{
				int nWaitMileSeconds = 0;

				lock (mPacketQueue)
				{
					if (mPacketQueue.Count > 0 && NetStream.CanWrite)
					{
						SendData sendData = mPacketQueue.Dequeue();
						try
						{
							NetStream.Write(sendData.data, 0, sendData.data.Length);
						}
						catch (System.Exception ex)
						{
                            Debug.LogError("Write Data Exception, Msg:" + ex + ",mTcpClient=" + mTcpClient.GetHashCode());
						}
					}
					else
					{
						nWaitMileSeconds = 15;
					}
				}

				if (nWaitMileSeconds > 0)
				{
					Thread.Sleep(nWaitMileSeconds);
				}

				if (!mRun)
				{
					break;
				}
			}
            Debug.Log("SenderThread Exit!! " + ",mTcpClient=" + mTcpClient.GetHashCode());
		}

	}


}
