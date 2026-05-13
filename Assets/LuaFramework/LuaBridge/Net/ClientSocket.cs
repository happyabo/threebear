using UnityEngine;
using System.Collections;
using System.Net.Sockets;
using System;
using System.Net;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using System.Threading;
using System.Text;
using System.Linq;
using LuaInterface;

namespace DNet
{
    public class ClientSocket
    {
        [Serializable]
        public class CardMessageBase
        {
            public int sm;

            public bool nci;
        }

        public class ReceiveMsg
        {
            public short nMsgID;
            public string msg;
            public bool bFlag;

            //allData 数据格式 1-2位 nMsgID  3-4数据长度 后面的位数据
            public void SetData(short msgID, byte[] allData, int length)
            {
                this.nMsgID = msgID;
                this.msg = Encoding.UTF8.GetString(allData, 0, length);
                bFlag = false;
            }
        }

        public enum NetWorkState
        {
            /// <summary> 网络关闭 </summary>
            Closed,
            /// <summary> 网络已经连接 </summary>
            Connected,
            /// <summary> 网络断线，上一次状态为连接状态 </summary>
            HeartTimeout,
            /// <summary> 网络连接错误 </summary>
            ConnectError,
            /// <summary> 网络连接超时 </summary>
            ConnectTimeOut,
            /// <summary>
            /// 心跳逻辑错误
            /// </summary>
            HeartError,
            /// <summary>
            /// 连接失败
            /// </summary>
            ConnectFail,
            /// <summary>
            /// 接收数据报错
            /// </summary>
            ReceiveError,
            /// <summary>
            /// 发送 数据报错
            /// </summary>
            SendError,
        }

        private static byte[] MSG_ENCODE_MAP =
        {
            0x84,   0xA2,   0xDB,   0x54,   0x12,   0xEB,   0xBA,   0xF7,   0x94,   0x10,   0xDD,   0x9C,   0x8E,   0x3A,   0x15,   0x26,
            0x53,   0x0D,   0x06,   0x5B,   0x8B,   0x09,   0x33,   0x95,   0xF9,   0xE3,   0x1F,   0xBF,   0x27,   0x8D,   0xFC,   0xDF,
            0x83,   0x51,   0x31,   0x57,   0xCB,   0x40,   0x93,   0x5A,   0x7B,   0x56,   0x91,   0xC0,   0xC4,   0x3F,   0xC3,   0xAB,
            0x6B,   0xF0,   0xEA,   0x96,   0x11,   0x23,   0xCD,   0x78,   0x70,   0x47,   0x5F,   0x2F,   0xD0,   0xFD,   0xD3,   0x07,
            0x17,   0xFE,   0x1A,   0x44,   0x0C,   0xBE,   0x60,   0x1B,   0x7E,   0xB1,   0xDC,   0x3B,   0x7C,   0x73,   0xCF,   0xB8,
            0x24,   0x74,   0x55,   0x36,   0xA5,   0x6A,   0xD1,   0x66,   0x87,   0xB4,   0xE4,   0x86,   0xE2,   0x63,   0x89,   0x80,
            0x81,   0x88,   0xAC,   0xC6,   0x28,   0x7F,   0xA0,   0xAD,   0x9B,   0xD7,   0x16,   0x5D,   0x43,   0x9A,   0xFF,   0xFB,
            0x71,   0xA4,   0x0B,   0x52,   0xAE,   0xA6,   0x62,   0xB2,   0x2C,   0xB7,   0xC1,   0x4E,   0xE5,   0xD6,   0x30,   0x19,
            0x29,   0x59,   0xBB,   0xF3,   0xC9,   0x05,   0x92,   0x9F,   0xD9,   0xA9,   0x98,   0xCE,   0x48,   0x67,   0x1D,   0xEF,
            0xB3,   0xE7,   0x08,   0x3C,   0x4A,   0x2B,   0xD8,   0xE1,   0x1E,   0xFA,   0x8C,   0x6C,   0xC2,   0x3D,   0xC8,   0xBC,
            0x99,   0xF6,   0x34,   0xE9,   0xDA,   0x03,   0x35,   0x64,   0x0A,   0x69,   0x77,   0xF8,   0x01,   0x90,   0x4F,   0xB6,
            0x8A,   0xCA,   0x9E,   0xF4,   0xBD,   0xEE,   0xB5,   0xF5,   0x6F,   0xCC,   0xC7,   0xAF,   0x5C,   0x1C,   0xD4,   0x75,
            0xD5,   0xC5,   0x22,   0x42,   0x2D,   0x2E,   0x0F,   0x85,   0x8F,   0x7A,   0x32,   0xE0,   0x7D,   0xB9,   0xD2,   0x5E,
            0x76,   0xB0,   0xDE,   0xF1,   0x6D,   0xA3,   0xED,   0x6E,   0x21,   0x25,   0x45,   0x00,   0x2A,   0x4B,   0xEC,   0xE6,
            0x61,   0xE8,   0x13,   0x18,   0x4C,   0x02,   0x58,   0x46,   0x97,   0xF2,   0x3E,   0x20,   0x82,   0xA8,   0x41,   0x72,
            0xAA,   0x38,   0x14,   0x68,   0x39,   0xA1,   0xA7,   0x04,   0x9D,   0x4D,   0x0E,   0x79,   0x65,   0x37,   0x49,   0x50,
        };

        private static byte[] MSG_DECODE_MAP =
        {
            0xDB,   0xAC,   0xE5,   0xA5,   0xF7,   0x85,   0x12,   0x3F,   0x92,   0x15,   0xA8,   0x72,   0x44,   0x11,   0xFA,   0xC6,
            0x09,   0x34,   0x04,   0xE2,   0xF2,   0x0E,   0x6A,   0x40,   0xE3,   0x7F,   0x42,   0x47,   0xBD,   0x8E,   0x98,   0x1A,
            0xEB,   0xD8,   0xC2,   0x35,   0x50,   0xD9,   0x0F,   0x1C,   0x64,   0x80,   0xDC,   0x95,   0x78,   0xC4,   0xC5,   0x3B,
            0x7E,   0x22,   0xCA,   0x16,   0xA2,   0xA6,   0x53,   0xFD,   0xF1,   0xF4,   0x0D,   0x4B,   0x93,   0x9D,   0xEA,   0x2D,
            0x25,   0xEE,   0xC3,   0x6C,   0x43,   0xDA,   0xE7,   0x39,   0x8C,   0xFE,   0x94,   0xDD,   0xE4,   0xF9,   0x7B,   0xAE,
            0xFF,   0x21,   0x73,   0x10,   0x03,   0x52,   0x29,   0x23,   0xE6,   0x81,   0x27,   0x13,   0xBC,   0x6B,   0xCF,   0x3A,
            0x46,   0xE0,   0x76,   0x5D,   0xA7,   0xFC,   0x57,   0x8D,   0xF3,   0xA9,   0x55,   0x30,   0x9B,   0xD4,   0xD7,   0xB8,
            0x38,   0x70,   0xEF,   0x4D,   0x51,   0xBF,   0xD0,   0xAA,   0x37,   0xFB,   0xC9,   0x28,   0x4C,   0xCC,   0x48,   0x65,
            0x5F,   0x60,   0xEC,   0x20,   0x00,   0xC7,   0x5B,   0x58,   0x61,   0x5E,   0xB0,   0x14,   0x9A,   0x1D,   0x0C,   0xC8,
            0xAD,   0x2A,   0x86,   0x26,   0x08,   0x17,   0x33,   0xE8,   0x8A,   0xA0,   0x6D,   0x68,   0x0B,   0xF8,   0xB2,   0x87,
            0x66,   0xF5,   0x01,   0xD5,   0x71,   0x54,   0x75,   0xF6,   0xED,   0x89,   0xF0,   0x2F,   0x62,   0x67,   0x74,   0xBB,
            0xD1,   0x49,   0x77,   0x90,   0x59,   0xB6,   0xAF,   0x79,   0x4F,   0xCD,   0x06,   0x82,   0x9F,   0xB4,   0x45,   0x1B,
            0x2B,   0x7A,   0x9C,   0x2E,   0x2C,   0xC1,   0x63,   0xBA,   0x9E,   0x84,   0xB1,   0x24,   0xB9,   0x36,   0x8B,   0x4E,
            0x3C,   0x56,   0xCE,   0x3E,   0xBE,   0xC0,   0x7D,   0x69,   0x96,   0x88,   0xA4,   0x02,   0x4A,   0x0A,   0xD2,   0x1F,
            0xCB,   0x97,   0x5C,   0x19,   0x5A,   0x7C,   0xDF,   0x91,   0xE1,   0xA3,   0x32,   0x05,   0xDE,   0xD6,   0xB5,   0x8F,
            0x31,   0xD3,   0xE9,   0x83,   0xB3,   0xB7,   0xA1,   0x07,   0xAB,   0x18,   0x99,   0x6F,   0x1E,   0x3D,   0x41,   0x6E,
        };

        /// <summary>
        /// 字符串加密
        /// </summary>
        /// <param name="_str"></param>
        /// <returns></returns>
        public static byte[] EncodeStr(string _str)
        {
            if (string.IsNullOrEmpty(_str))
            {
                return null;
            }
            string str = "";
            byte[] data = Encoding.UTF8.GetBytes(_str);
            for (int i = 0; i < data.Length; i++)
            {
                data[i] = MSG_ENCODE_MAP[data[i]];
            }
            return data;
        }


        /// <summary>
        /// 字符串解密
        /// </summary>
        /// <param name="_str"></param>
        /// <returns></returns>
        public static string DecodeStr(byte[] data)
        {
            if (data.Length<1)
            {
                return "";
            }
            for (int i = 0; i < data.Length; i++)
            {
                data[i] = MSG_DECODE_MAP[data[i]];
            }
            return Encoding.UTF8.GetString(data);
        }


        private static ClientSocket _clientSocket;
        private TcpClient socket;

        //服务器IP地址
        private IPAddress address = null;// IPAddress.Parse(Const.IpAddress);
                                         //服务器端口
                                         //private int port = 9198;

        private bool flag = true;

        ReceiveSocket receiveThread;
        Thread heartBeatThread;

        public int HeartBeatFrequency = 5000;
        private bool isLastHeartBeatReceived = false;

        //收包传到lua
        public LuaFunction onReceiveMessageFn;
        //连接状态改变
        public LuaFunction onEventChangeFn;

        public List<ReceiveMsg> MessageList = new List<ReceiveMsg>();

        
        public Queue<String[]> NetEventQueue = new Queue<String[]>();

        public float lastMessageTime = 0f;
        public CardMessageBase lastTempMessage = null;
        /// <summary>
        /// 这个通道对应的lua网络编号
        /// </summary>
        public String luaclientID = "";

        public static ClientSocket GetInstance()
        {
            return _clientSocket;
        }

        private static object connectlock = new object();
        //单例模式
        public static ClientSocket ConnectDo(LuaFunction onEventChangeFn, LuaFunction onReceiveMessageFn, String luaclientID)
        {
            lock (connectlock)
            {
                if (_clientSocket != null)
                {
                    Debug.Log("thread new _clientSocket ");
                    ClientSocket.CloseSocket(false);
                    _clientSocket = null;
                }

                _clientSocket = new ClientSocket();
                _clientSocket.onEventChangeFn = onEventChangeFn;
                _clientSocket.onReceiveMessageFn = onReceiveMessageFn;
                _clientSocket.luaclientID = luaclientID;
                GlobalClient.mCardClientSocket = _clientSocket;

                _clientSocket.InitClientSocket();

                return _clientSocket;
            }
        }

        public void InitClientSocket()
        {
            lock (this)
            {
                Connect(new AsyncCallback(ConnectCallback));
            }
        }


        public  void Enqueue(ReceiveMsg message)
        {
            lock (MessageList)
            {
                //Debug.Log(GetTimeStamp() + ":Enqueue message enterlock");
                MessageList.Add(message);
                //Debug.Log(GetTimeStamp() + ":Enqueue message quitlock");
            }
        }

        public void SetMessageFlag()
        {
            for (int i = 0; i < MessageList.Count; ++i)
            {
                MessageList[i].bFlag = true;
            }
        }

        public void EnqueueEvent(String luaclientID, String netWorkState, String errmsg)
        {
            String[] msg = new string[] { luaclientID, netWorkState, errmsg };
            lock (NetEventQueue)
            {
                NetEventQueue.Enqueue(msg);
            }
        }

        public void Update()
        {

            if (lastTempMessage != null && (Time.realtimeSinceStartup - lastMessageTime) < (float)lastTempMessage.sm / 1000.0)
            {
                return;
            }
            

            if (MessageList.Count > 0)
            {
                ReceiveMsg message = null;
                lock (MessageList)
                {
                    //Debug.Log(GetTimeStamp() + ":Update message enterlock");
                    message = MessageList[0];
                    if (message == null)
                    {
                        //Debug.Log(GetTimeStamp() + ":Update message null");
                        return;
                    }
                    MessageList.Remove(message);
                }
                //Debug.Log(GetTimeStamp() + ":Update message quitlock");
                //Debug.Log(GetTimeStamp() + ":Update message 1111111111111");
                //Debug.Log("ReceiveMsg  msg= " + message.msg);
                try
                {
                    CardMessageBase temp = JsonUtility.FromJson<CardMessageBase>(message.msg);
                    if (temp.sm > 0 && !message.bFlag)
                    {
                        lastTempMessage = temp;
                        lastMessageTime = Time.realtimeSinceStartup;
                    }
                    else
                    {
                        lastTempMessage = null;
                    }
                }
                catch (Exception e)
                {
                    Debug.LogError(GetTimeStamp() + ":JsonUtility FromJson fail.msg=" + message.msg + ",code " + message.nMsgID + ",e:" + e.Message);
                }

                //Debug.Log(GetTimeStamp() + ":Update message 222222222222222");

                //Debug.Log(GetTimeStamp() + ":Update message 33333333333333333");
                if (onReceiveMessageFn != null && message != null)
                {
                    try
                    {
                        HelpFun.LogMain(GetTimeStamp() + ":" + message.msg + ",code " + message.nMsgID);
                        onReceiveMessageFn.Call(luaclientID, message);
                    }
                    catch(Exception e)
                    {
                        Debug.LogError(GetTimeStamp() + ":onReceiveMessageFn call fail..msg=" + message.msg + ",msgid = " + message.nMsgID + ",e:" + e.Message);
                    }
                }
                //Debug.Log(GetTimeStamp() + ":Update message 44444444444444");

            }
            if (NetEventQueue.Count > 0)
            {
                String[] eventmsg = null;
                lock (NetEventQueue)
                {
                    if (NetEventQueue.Count > 0)
                    {
                        eventmsg = NetEventQueue.Dequeue();
                    }
                }
                if (eventmsg != null)
                {
                    if (onEventChangeFn != null)
                    {
                        onEventChangeFn.Call(eventmsg[0], eventmsg[1], eventmsg[2]);
                    }
                }
            }
        }

        public void ClearMesage()
        {
            lock (MessageList)
            {
                //Debug.Log(GetTimeStamp() + ":Update message enterlock");
                MessageList.Clear();
                //Debug.Log(GetTimeStamp() + ":Update message quitlock");
            }
        }

        private readonly static ManualResetEvent ConnectTimeoutObject = new ManualResetEvent(false);
        private int nReConnectTimes = 0;
        private bool Connect(AsyncCallback ConnectCallback, bool bIsFirst = true)
        {
            if (bIsFirst)
            {
                nReConnectTimes = 0;
            }
            else
            {
                ++nReConnectTimes;
            }
            
            try
            {
                if (socket != null)
                {
                    Closed();
                    Debug.Log("Connect Closed flag=");
                    socket = null;
                }

                string useip = Const.GameServerinfo.ip;
                int useport = Const.GameServerinfo.port;
                if (Const.GameServerinfo.usesdk)
                {
                    string ret = GameSDKInterface.instance.GetServerIPAndPort(useip, useport);
                    IPAndPort ipandport = JsonUtility.FromJson<IPAndPort>(ret);
                    Debug.Log("游戏内获取盾返回:" + ret);
                    if (ipandport != null)
                    {
                        useip = ipandport.ip;
                        useport = ipandport.port;
                    }
                }

                if (!Const.IsDebug)
                {
                    //审核版本
                    if (Const.Serverstats)
                    {
                        IPAddress[] addressArray = Dns.GetHostAddresses(Const.ProxyDomain);
                        address = addressArray[0];
                        useip = address.ToString();
                    }
                    else
                    {
                        //分析ipv4、ipv6
                        if (Regex.IsMatch(useip, @"^((25[0-5]|2[0-4]\d|[01]?\d\d?)($|(?!\.$)\.)){4}$"))
                        {
                            address = IPAddress.Parse(useip);
                        }
                        else
                        {
                            //IPHostEntry hostIp = Dns.GetHostEntry(domain);
                            //IPAddress[] addressArray = hostIp.AddressList;
                            IPAddress[] addressArray = Dns.GetHostAddresses(useip);
                            address = addressArray[0];
                            useip = address.ToString();
                        }
                    }
                }
                else
                {
                    address = IPAddress.Parse(useip);
                }

                //采用TCP方式连接  分析ipv4、ipv6
                if (address.AddressFamily == AddressFamily.InterNetworkV6)
                {
                    socket = new TcpClient(AddressFamily.InterNetworkV6);
                }
                else
                {
                    socket = new TcpClient(AddressFamily.InterNetwork);
                }
                socket.SendTimeout = 1000;

                //心跳重新计算
                StopHeartBeat();
                isLastHeartBeatReceived = true;
                
                Debug.Log("thread add socket " + socket.GetHashCode() + ",clientsocket=" + this.GetHashCode());
                //连接成功调用connectCallback方法




                IAsyncResult result = socket.BeginConnect(address, useport, ConnectCallback, socket);
                Debug.Log(DateTime.Now.ToString("mm:ss") + "  try to connect." + useip + " ip:" + address + ":" + useport);
               
            }
            catch (Exception e)
            {
                //异常处理 继续重连
                Debug.LogError(e);
                Debug.LogError("测试日志,ClientSocket异常 连接失败 准备重连 当前重连次数:" + nReConnectTimes);
                EnqueueEvent(luaclientID, NetWorkState.ConnectError.ToString(), e.Message);
            }
            return true;
        }

        private void ConnectCallback(IAsyncResult asyncConnect)
        {
            try
            {
                if (socket.Connected && flag)
                {
                    Debug.Log(DateTime.Now.ToString("mm:ss") + " connect " + Const.GameServerinfo.ip + ":" + Const.GameServerinfo.port + " success");

                    //与socket建立连接成功，开启线程接受服务端数据。
                    if (receiveThread != null)
                    {
                        receiveThread.End();
                        receiveThread.ReleaseThread();
                    }

                    receiveThread = new ReceiveSocket(socket.GetStream(), socket, this);
                    receiveThread.Start();

                    //连接成功，直接开始心跳检测（连接房间过程中，代理也有心跳返回）
                    StartHeartBeat();

                    EnqueueEvent(luaclientID, NetWorkState.Connected.ToString(), "");
                }
                else
                {
                    EnqueueEvent(luaclientID, NetWorkState.ConnectFail.ToString(), "");
                }
            }
            catch(Exception e)
            {
                Debug.LogError(e);
                EnqueueEvent(luaclientID, NetWorkState.ConnectError.ToString(), e.Message);
            }
            
        }

        class ReceiveSocket
        {
            private Thread mThread;
            private NetworkStream mNetStream;
            private TcpClient mTcpClient;
            private bool flag = true;
            private ClientSocket clientSocket;
            public ReceiveSocket(NetworkStream stream, TcpClient mTcpClient, ClientSocket clientSocket)
            {
                mThread = new Thread(Main);
                mNetStream = stream;
                this.mTcpClient = mTcpClient;
                this.clientSocket = clientSocket;
            }

            public void Start()
            {
                mThread.Start(this);
            }

            //释放线程
            public void ReleaseThread()
            {
                if (mThread == null) return;
                if (mThread.IsAlive)
                {
                    Debug.LogWarning(GetTimeStamp() + ":线程没有安全退出!");
                    mThread.Abort();
                }

                mThread = null;
            }

            public void End()
            {
                
                flag = false;
                Debug.Log(GetTimeStamp() + ":===flag set false=" + this.GetHashCode());

                try
                {
                    mNetStream.Close();
                    //Debug.Log(GetTimeStamp() + ":===mNetStream.Dispose");
                    mNetStream.Dispose();
                    //Debug.Log(GetTimeStamp() + ":===mTcpClient.Close");
                    mTcpClient.Close();
                }
                catch (Exception e)
                {
                    Debug.LogException(e);
                }

                try
                {
                    //Debug.Log(GetTimeStamp() + ":===WaitTermination");
                    WaitTermination();
                    //Debug.Log(GetTimeStamp() + ":===ReleaseThread");
                    ReleaseThread();
                }
                catch (Exception e)
                {
                    Debug.LogException(e);
                }
                //Debug.Log(GetTimeStamp() + ":===after ReleaseThread");
            }

            public void WaitTermination()
            {
                if (null != mThread)
                {
                    mThread.Join();
                }
            }

            protected void Main()
            {
                byte[] bytes = new byte[Const.NET_MAX_PACKAGE];
                int receivedLength = 0;
                int packageLength = 0;
                int headLength = 6;
                short messageCode = 0;

                //在这个线程中接受客户端返回的数据
                while (flag)
                {
                    try
                    {
                        int readlength = 0;//本次读取到的数据
                        //Debug.Log(GetTimeStamp() + ":===startread");
                        int avaliable = mTcpClient.Available;
                        if (mNetStream.CanRead && mNetStream.DataAvailable && avaliable > 0)
                        {
                            int getslen = avaliable;
                            int maxlen = Const.NET_MAX_PACKAGE - receivedLength;
                            //Debug.Log("mTcpClient.Available=" + getslen + ",maxlen=" + maxlen + ",flag=" + flag + ",thread=" + Thread.CurrentThread.ManagedThreadId + "," + Thread.CurrentThread.GetHashCode() + ",socket=" + mTcpClient.GetHashCode());

                            if (mTcpClient.Available > maxlen)// buff 可用缓存不够存下当前接收的所有数据
                            {
                                getslen = Const.NET_MAX_PACKAGE - receivedLength;
                            }

                            //Debug.Log(GetTimeStamp() + ":===readlen="+ getslen + ",mTcpClient.Available="+ mTcpClient.Available);
                            readlength = mNetStream.Read(bytes, receivedLength, getslen);
                            //Debug.Log(GetTimeStamp() + ":===after readlen=" + getslen + ",mTcpClient.Available=" + mTcpClient.Available);

                            receivedLength += readlength;
                        }
                        else
                        {
                            Thread.Sleep(20);
                            continue;
                        }

                        //Debug.Log("receivedLength=" + receivedLength + ",readlength=" + readlength + ",flag=" + flag + ",thread=" + Thread.CurrentThread.ManagedThreadId + "," + Thread.CurrentThread.GetHashCode() + ",socket=" + mTcpClient.GetHashCode());
                        while (flag && receivedLength > 0)
                        {
                            //Debug.Log(GetTimeStamp() + ":===flag=" + flag + ",receivedLength=" + receivedLength);

                            //解析包头
                            if (packageLength == 0)
                            {
                                if (receivedLength < 6)
                                    break;

                                messageCode = ByteConvert.BytesToInt16(bytes, 0);

                                packageLength = ByteConvert.BytesToInt32(bytes, 2);
                            }
                            //半包，继续接收
                            if (headLength + packageLength > receivedLength)
                            {
                                break;
                            }

                            //包体
                            byte[] packageBytes = bytes.Skip(6).Take(packageLength).ToArray();
                            //清理buffer
                            for (int i = 0; i < receivedLength - headLength - packageLength; i++)
                                bytes[i] = bytes[i + headLength + packageLength];
                            receivedLength -= (headLength + packageLength);

                            //Debug.Log(GetTimeStamp() + ":===receive messageCode=" + messageCode + ",packageLength=" + packageLength);

                            if (messageCode == 0 && packageLength == 0)
                            {
                                //收到心跳包
                                //Debug.Log(DateTime.Now.ToString("mm:ss") + " " + "clientsocket heart beat reveive.");
                                this.clientSocket.isLastHeartBeatReceived = true;
                                //Debug.Log("<color=#00FF00>" + "收到心跳包" + "</color>");
                            }
                            else
                            {
                                //protobuf反序列化


                                ReceiveMsg data = new ReceiveMsg();
                                //解密
                                for (int i = 0; i < packageBytes.Length; i++)
                                {
                                    packageBytes[i] = MSG_DECODE_MAP[packageBytes[i]];
                                }
                                data.SetData(messageCode, packageBytes, packageLength);

                                //Debug.Log(GetTimeStamp() + ":Enqueue  data messageCode=" + messageCode + ",packageLength=" + packageLength);
                                this.clientSocket.Enqueue(data);
                                //Debug.Log(GetTimeStamp() + ":after Enqueue  data messageCode=" + messageCode + ",packageLength=" + packageLength);

                                //Debug.Log("<color=#00FF00>" + "收到protobuf数据" + "ID " + data.nMsgID + "msg " + data.msg + "</color>");
                            }

                            //包体长度置为0，循环继续下一个包的解析
                            packageLength = 0;
                        }
                    }
                    catch (Exception ex)
                    {
                        Debug.LogError(ex);
                        receivedLength = 0;
                        packageLength = 0;
                        clientSocket.EnqueueEvent(clientSocket.luaclientID, NetWorkState.ReceiveError.ToString(), ex.Message);
                    }
                }
                Debug.Log("ReceiverThread Exit!" + ",mTcpClient=" + mTcpClient.GetHashCode() + "," + this.GetHashCode());
            }
        }

        public void SendMessageForLua(short code, string jsonMsg)
        {
            //Debug.Log("游戏发送消息: code = " + code + "  msg:" + jsonMsg);

            byte[] data = Encoding.UTF8.GetBytes(jsonMsg);

            List<byte> pack = new List<byte>();
            //增加包头的code和length
            pack.AddRange(ByteConvert.Int16ToBytes(code));
            pack.AddRange(ByteConvert.Int32ToBytes(data.Length));
            //加密
            for (int i = 0; i < data.Length; i++)
            {
                data[i] = MSG_ENCODE_MAP[data[i]];
            }
            pack.AddRange(data);

            SendMessage(pack.ToArray());
        }


        public bool SendHeartBeat()
        {
            byte[] heartBeat = new byte[] { 0, 0, 0, 0, 0, 0 };
            return SendMessage(heartBeat);
        }

        public void SendMessage(string str)
        {
            Debug.LogWarning("send string:" + str);
            byte[] data = Encoding.UTF8.GetBytes(str);

            List<byte> pack = new List<byte>();
            //增加包头的code和length
            short code = 0;
            pack.AddRange(ByteConvert.Int16ToBytes(code));
            pack.AddRange(ByteConvert.Int32ToBytes(data.Length));
            //加密
            for (int i = 0; i < data.Length; i++)
            {
                data[i] = MSG_ENCODE_MAP[data[i]];
            }
            pack.AddRange(data);

            SendMessage(pack.ToArray());
        }

        private bool SendMessage(byte[] msg)
        {
            if (msg == null || msg.Length == 0)
                return false;

            if (socket == null || !socket.Connected)
            {
                return false;
            }

            try
            {
                if (msg.Length == 6)
                {
                    //Debug.Log("<color=#00FF00>" + "发送心跳包" + "</color>");
                }
                
                socket.GetStream().Write(msg, 0, msg.Length);
                socket.GetStream().Flush();

                return true;
            }
            catch(Exception e)
            {
                //StopHeartBeat();
                //Connect(new AsyncCallback(ConnectCallback));
                Debug.Log("send message error");
                EnqueueEvent(luaclientID, NetWorkState.SendError.ToString(), e.Message);
                return false;
            }
        }

        public static bool IsSocketExist()
        {
            return _clientSocket != null;
        }

        public static string GetTimeStamp()
        {
			var now = DateTime.Now;
			return now.ToLongTimeString() + "---" + now.Millisecond;
            TimeSpan ts = DateTime.UtcNow - new DateTime(1970, 1, 1, 0, 0, 0, 0);
            return Convert.ToInt64(ts.TotalMilliseconds).ToString();
        }


        private static object closesocketlock = new object();
        public static void CloseSocket(bool isAppRuning = true)
        {
            lock (closesocketlock)
            {
                ClientSocket cs = _clientSocket;
                if (cs != null)
                {
                    Debug.LogError(GetTimeStamp() + ":CloseSocket");
                    cs.StopHeartBeat();

                    Debug.Log(GetTimeStamp() + ":CloseSocket Closed flag=");
                    cs.Closed(isAppRuning);
                }
            }
        }

        private void Closed(bool isAppRuning = true)
        {
            lock (this)
            {
                TcpClient _socket = socket;
                flag = isAppRuning;
                Debug.Log(GetTimeStamp() + ":Closed flag=" + flag);

                try
                {
                    if (_socket != null)
                    {
                        _socket.GetStream().Close();
                        _socket.Close();
                    }
                    socket = null;
                }
                catch (Exception e)
                {
                    Debug.LogException(e);
                }
                //Debug.Log(GetTimeStamp() + ":Closed 1111111111111");

                try
                {
                    if (receiveThread != null)
                    {
                        receiveThread.End();
                    }
                }
                catch (Exception e)
                {
                    Debug.LogError(e.ToString());
                }
                receiveThread = null;

                //Debug.Log(GetTimeStamp() + ":heartBeatThreadAbort");
                if (!isAppRuning)
                {
                    if (heartBeatThread != null)
                    {
                        try
                        {
                            heartBeatThread.Abort();
                        }
                        catch(Exception ex)
                        {

                        }
                        heartBeatThread = null;
                    }

                    //Debug.Log(GetTimeStamp() + ":NetWorkState.Closed.ToString()");
                    _clientSocket = null;
                    EnqueueEvent(luaclientID, NetWorkState.Closed.ToString(), "");
                    //Debug.Log(GetTimeStamp() + ":after NetWorkState.Closed===.ToString()");
                }
            }
        }

        public void StartHeartBeat()
        {
            heartBeatEnable = true;
            //避免重连成功的时候再次重连
            if (heartBeatThread == null)
            {
                heartBeatThread = new Thread(new ThreadStart(HeartBeatCheck));
                heartBeatThread.Start();
            }
        }

        public void StopHeartBeat()
        {
            heartBeatEnable = false;
        }

        private bool heartBeatEnable = false;
        private void HeartBeatCheck()
        {
            //Thread.Sleep(5000);
            try
            {
                while (flag)
                {
                    if (heartBeatEnable)
                    {
                        try
                        {
                            isLastHeartBeatReceived = false;
                            //Debug.Log(DateTime.Now.ToString("mm:ss") + " " + "clientsocket heart beat end.");
                            SendHeartBeat();
                            Thread.Sleep(HeartBeatFrequency);

                            if (heartBeatEnable && !isLastHeartBeatReceived)
                            {
                                Debug.Log(DateTime.Now.ToString("mm:ss") + " " + "clientsocket heart beat timeout.");
                                EnqueueEvent(luaclientID, NetWorkState.HeartTimeout.ToString(), "");
                            }
                        }
                        catch (ThreadAbortException e)
                        {
                            throw e;
                        }
                        catch (Exception e)
                        {
                            EnqueueEvent(luaclientID, NetWorkState.HeartError.ToString(), e.Message);
                        }
                    }
                    else
                    {
                        Thread.Sleep(HeartBeatFrequency);
                    }
                }
            }
            catch(Exception e)
            {
                Debug.LogError(e);
            }
            
            Debug.Log("HeartBeatCheck finished");
        }
    }
}