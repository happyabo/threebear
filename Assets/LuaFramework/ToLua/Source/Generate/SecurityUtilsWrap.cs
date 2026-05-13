using System;
using LuaInterface;

public class SecurityUtilsWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(SecurityUtils), typeof(System.Object));
		L.RegFunction("EncryptData", EncryptData);
		L.RegFunction("DecryptData", DecryptData);
		L.RegFunction("DeConfusionKeyIV", DeConfusionKeyIV);
		L.RegFunction("FindIp", FindIp);
		L.RegFunction("DownloadSam", DownloadSam);
		L.RegFunction("FindDomain", FindDomain);
		L.RegFunction("DownloadTom", DownloadTom);
		L.RegFunction("GetIpAndCarrier", GetIpAndCarrier);
		L.RegFunction("GetIpAndCarrierFromServer", GetIpAndCarrierFromServer);
		L.RegFunction("Md5", Md5);
		L.RegFunction("New", _CreateSecurityUtils);
		L.RegFunction("__tostring", ToLua.op_ToString);		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int _CreateSecurityUtils(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				SecurityUtils obj = new SecurityUtils();
				ToLua.PushObject(L, obj);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to ctor method: SecurityUtils.New");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int EncryptData(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			byte[] arg0 = ToLua.CheckByteBuffer(L, 1);
			byte[] arg1 = ToLua.CheckByteBuffer(L, 2);
			byte[] arg2 = ToLua.CheckByteBuffer(L, 3);
			byte[] o = SecurityUtils.EncryptData(arg0, arg1, arg2);
			ToLua.Push(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DecryptData(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			byte[] arg0 = ToLua.CheckByteBuffer(L, 1);
			byte[] arg1 = ToLua.CheckByteBuffer(L, 2);
			byte[] arg2 = ToLua.CheckByteBuffer(L, 3);
			byte[] o = SecurityUtils.DecryptData(arg0, arg1, arg2);
			ToLua.Push(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DeConfusionKeyIV(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			byte[] arg0 = ToLua.CheckByteBuffer(L, 1);
			byte[] arg1 = null;
			byte[] arg2 = null;
			SecurityUtils.DeConfusionKeyIV(arg0, out arg1, out arg2);
			ToLua.Push(L, arg1);
			ToLua.Push(L, arg2);
			return 2;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int FindIp(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			string o = SecurityUtils.FindIp(arg0);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DownloadSam(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			SecurityUtils.DownloadSam();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int FindDomain(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			string o = SecurityUtils.FindDomain(arg0);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DownloadTom(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			SecurityUtils.DownloadTom();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetIpAndCarrier(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 0)
			{
				string o = SecurityUtils.GetIpAndCarrier();
				LuaDLL.lua_pushstring(L, o);
				return 1;
			}
			else if (count == 1)
			{
				string arg0 = ToLua.CheckString(L, 1);
				string o = SecurityUtils.GetIpAndCarrier(arg0);
				LuaDLL.lua_pushstring(L, o);
				return 1;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: SecurityUtils.GetIpAndCarrier");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetIpAndCarrierFromServer(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 0);
			string o = SecurityUtils.GetIpAndCarrierFromServer();
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Md5(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			string arg0 = ToLua.CheckString(L, 1);
			string o = SecurityUtils.Md5(arg0);
			LuaDLL.lua_pushstring(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

