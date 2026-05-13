using System;
using LuaInterface;

public class GameModuleWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(GameModule), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("InitComponent", InitComponent);
		L.RegFunction("SetLayers", SetLayers);
		L.RegFunction("SetRendererSortingOrder", SetRendererSortingOrder);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("projectName", get_projectName, set_projectName);
		L.RegVar("packageName", get_packageName, set_packageName);
		L.RegVar("moduleName", get_moduleName, set_moduleName);
		L.RegVar("componentCache", get_componentCache, set_componentCache);
		L.RegVar("m_canvasList", get_m_canvasList, set_m_canvasList);
		L.RegVar("canvasRoot", get_canvasRoot, set_canvasRoot);
		L.RegVar("rendererSortingList", get_rendererSortingList, set_rendererSortingList);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int InitComponent(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			GameModule  obj  = (GameModule)ToLua.CheckObject<GameModule>(L, 1);
			LuaTable arg0 = ToLua.CheckLuaTable(L, 2);
			obj.InitComponent(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetLayers(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GameModule  obj  = (GameModule)ToLua.CheckObject<GameModule>(L, 1);
			obj.SetLayers();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetRendererSortingOrder(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			GameModule  obj  = (GameModule)ToLua.CheckObject<GameModule>(L, 1);
			obj.SetRendererSortingOrder();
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
	static int get_projectName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			string ret = obj.projectName;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index projectName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_packageName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			string ret = obj.packageName;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index packageName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_moduleName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			string ret = obj.moduleName;
			LuaDLL.lua_pushstring(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index moduleName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_componentCache(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			System.Collections.Generic.List<ComponentCache> ret = obj.componentCache;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index componentCache on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_canvasList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			System.Collections.Generic.List<CanvasData> ret = obj.m_canvasList;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_canvasList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_canvasRoot(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			UnityEngine.Canvas ret = obj.canvasRoot;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index canvasRoot on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_rendererSortingList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			System.Collections.Generic.List<RendererSorting> ret = obj.rendererSortingList;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index rendererSortingList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_projectName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.projectName = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index projectName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_packageName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.packageName = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index packageName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_moduleName(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			string arg0 = ToLua.CheckString(L, 2);
			obj.moduleName = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index moduleName on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_componentCache(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			System.Collections.Generic.List<ComponentCache> arg0 = (System.Collections.Generic.List<ComponentCache>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<ComponentCache>));
			obj.componentCache = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index componentCache on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_canvasList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			System.Collections.Generic.List<CanvasData> arg0 = (System.Collections.Generic.List<CanvasData>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<CanvasData>));
			obj.m_canvasList = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_canvasList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_canvasRoot(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			UnityEngine.Canvas arg0 = (UnityEngine.Canvas)ToLua.CheckObject(L, 2, typeof(UnityEngine.Canvas));
			obj.canvasRoot = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index canvasRoot on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_rendererSortingList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameModule obj = (GameModule)o;
			System.Collections.Generic.List<RendererSorting> arg0 = (System.Collections.Generic.List<RendererSorting>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<RendererSorting>));
			obj.rendererSortingList = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index rendererSortingList on a nil value");
		}
	}
}

