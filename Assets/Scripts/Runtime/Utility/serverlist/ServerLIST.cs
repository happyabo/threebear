using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using ClientData;

[Serializable]
public class ServerList
{
    [Serializable]
    public class ServerData
    {
        public string name;
        public string socketinfo;
        public string mj_proxy;
        public string pk_proxy;
        public List<string> res;
        public List<ServerInfo> login;

    }
    public List<ServerData> serverlist;
}