using System;
using LuaInterface;

public class WebViewWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(WebView), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("Init", Init);
		L.RegFunction("Close", Close);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("cam", get_cam, set_cam);
		L.RegVar("objClose", get_objClose, set_objClose);
		L.RegVar("anchor_Top", get_anchor_Top, set_anchor_Top);
		L.RegVar("anchor_Bottom", get_anchor_Bottom, set_anchor_Bottom);
		L.RegVar("anchor_Left", get_anchor_Left, set_anchor_Left);
		L.RegVar("anchor_Right", get_anchor_Right, set_anchor_Right);
		L.RegVar("onLoadComplete", get_onLoadComplete, set_onLoadComplete);
		L.RegVar("onReceivedMessage", get_onReceivedMessage, set_onReceivedMessage);
		L.RegVar("onEvalJavaScriptFinished", get_onEvalJavaScriptFinished, set_onEvalJavaScriptFinished);
		L.RegVar("onReceivedKeyCode", get_onReceivedKeyCode, set_onReceivedKeyCode);
		L.RegVar("UniWenview", get_UniWenview, null);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Init(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);
			if (count == 3)
			{
				WebView  obj  = (WebView)ToLua.CheckObject<WebView>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				UnityEngine.Color arg1 = ToLua.ToColor(L, 3);
				obj.Init(arg0, arg1);
				return 0;
			}
			else if (count == 4)
			{
				WebView  obj  = (WebView)ToLua.CheckObject<WebView>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				UnityEngine.Color arg1 = ToLua.ToColor(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				obj.Init(arg0, arg1, arg2);
				return 0;
			}
			else if (count == 5)
			{
				WebView  obj  = (WebView)ToLua.CheckObject<WebView>(L, 1);
				string arg0 = ToLua.CheckString(L, 2);
				UnityEngine.Color arg1 = ToLua.ToColor(L, 3);
				int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
				bool arg3 = LuaDLL.luaL_checkboolean(L, 5);
				obj.Init(arg0, arg1, arg2, arg3);
				return 0;
			}
			else
			{
				return LuaDLL.luaL_throw(L, "invalid arguments to method: WebView.Init");
			}
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int Close(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			WebView  obj  = (WebView)ToLua.CheckObject<WebView>(L, 1);
			obj.Close();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int op_Equality(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UnityEngine.Object arg0 = (UnityEngine.Object)ToLua.ToObject(L, 1);
			UnityEngine.Object arg1 = (UnityEngine.Object)ToLua.ToObject(L, 2);
			bool o = arg0 == arg1;
			LuaDLL.lua_pushboolean(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_cam(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Camera ret = obj.cam;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index cam on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_objClose(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.GameObject ret = obj.objClose;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index objClose on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_anchor_Top(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Transform ret = obj.anchor_Top;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index anchor_Top on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_anchor_Bottom(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Transform ret = obj.anchor_Bottom;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index anchor_Bottom on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_anchor_Left(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Transform ret = obj.anchor_Left;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index anchor_Left on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_anchor_Right(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Transform ret = obj.anchor_Right;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index anchor_Right on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onLoadComplete(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			LuaInterface.LuaFunction ret = obj.onLoadComplete;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onLoadComplete on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onReceivedMessage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			LuaInterface.LuaFunction ret = obj.onReceivedMessage;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceivedMessage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onEvalJavaScriptFinished(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			LuaInterface.LuaFunction ret = obj.onEvalJavaScriptFinished;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onEvalJavaScriptFinished on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onReceivedKeyCode(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			LuaInterface.LuaFunction ret = obj.onReceivedKeyCode;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceivedKeyCode on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_UniWenview(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UniWebView ret = obj.UniWenview;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index UniWenview on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_cam(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Camera arg0 = (UnityEngine.Camera)ToLua.CheckObject(L, 2, typeof(UnityEngine.Camera));
			obj.cam = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index cam on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_objClose(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.GameObject arg0 = (UnityEngine.GameObject)ToLua.CheckObject(L, 2, typeof(UnityEngine.GameObject));
			obj.objClose = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index objClose on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_anchor_Top(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Transform arg0 = (UnityEngine.Transform)ToLua.CheckObject<UnityEngine.Transform>(L, 2);
			obj.anchor_Top = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index anchor_Top on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_anchor_Bottom(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Transform arg0 = (UnityEngine.Transform)ToLua.CheckObject<UnityEngine.Transform>(L, 2);
			obj.anchor_Bottom = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index anchor_Bottom on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_anchor_Left(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Transform arg0 = (UnityEngine.Transform)ToLua.CheckObject<UnityEngine.Transform>(L, 2);
			obj.anchor_Left = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index anchor_Left on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_anchor_Right(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			UnityEngine.Transform arg0 = (UnityEngine.Transform)ToLua.CheckObject<UnityEngine.Transform>(L, 2);
			obj.anchor_Right = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index anchor_Right on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onLoadComplete(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onLoadComplete = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onLoadComplete on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onReceivedMessage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onReceivedMessage = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceivedMessage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onEvalJavaScriptFinished(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onEvalJavaScriptFinished = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onEvalJavaScriptFinished on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onReceivedKeyCode(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			WebView obj = (WebView)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onReceivedKeyCode = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onReceivedKeyCode on a nil value");
		}
	}
}

