using System;
using LuaInterface;

public class ScrollViewPageWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(ScrollViewPage), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("OnPointerDown", OnPointerDown);
		L.RegFunction("OnPointerUp", OnPointerUp);
		L.RegFunction("DestroyAllItem", DestroyAllItem);
		L.RegFunction("AddItem", AddItem);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("m_Scrollbar", get_m_Scrollbar, set_m_Scrollbar);
		L.RegVar("m_ScrollRect", get_m_ScrollRect, set_m_ScrollRect);
		L.RegVar("ItemList", get_ItemList, set_ItemList);
		L.RegVar("autoPlay", get_autoPlay, set_autoPlay);
		L.RegVar("currentPage", get_currentPage, set_currentPage);
		L.RegVar("countPage", get_countPage, set_countPage);
		L.RegVar("startPage", get_startPage, set_startPage);
		L.RegVar("endPage", get_endPage, set_endPage);
		L.RegVar("intervalTime", get_intervalTime, set_intervalTime);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnPointerDown(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			ScrollViewPage  obj  = (ScrollViewPage)ToLua.CheckObject<ScrollViewPage>(L, 1);
			obj.OnPointerDown();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnPointerUp(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			ScrollViewPage  obj  = (ScrollViewPage)ToLua.CheckObject<ScrollViewPage>(L, 1);
			obj.OnPointerUp();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int DestroyAllItem(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 1);
			ScrollViewPage  obj  = (ScrollViewPage)ToLua.CheckObject<ScrollViewPage>(L, 1);
			obj.DestroyAllItem();
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int AddItem(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			ScrollViewPage  obj  = (ScrollViewPage)ToLua.CheckObject<ScrollViewPage>(L, 1);
			UnityEngine.GameObject arg0 = (UnityEngine.GameObject)ToLua.CheckObject(L, 2, typeof(UnityEngine.GameObject));
			obj.AddItem(arg0);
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
	static int get_m_Scrollbar(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			UnityEngine.UI.Scrollbar ret = obj.m_Scrollbar;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_Scrollbar on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_m_ScrollRect(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			UnityEngine.UI.ScrollRect ret = obj.m_ScrollRect;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_ScrollRect on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_ItemList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			System.Collections.Generic.List<UnityEngine.GameObject> ret = obj.ItemList;
			ToLua.PushSealed(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ItemList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_autoPlay(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			bool ret = obj.autoPlay;
			LuaDLL.lua_pushboolean(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index autoPlay on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_currentPage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float ret = obj.currentPage;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index currentPage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_countPage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float ret = obj.countPage;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index countPage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_startPage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float ret = obj.startPage;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index startPage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_endPage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float ret = obj.endPage;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index endPage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_intervalTime(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float ret = obj.intervalTime;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index intervalTime on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_Scrollbar(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			UnityEngine.UI.Scrollbar arg0 = (UnityEngine.UI.Scrollbar)ToLua.CheckObject<UnityEngine.UI.Scrollbar>(L, 2);
			obj.m_Scrollbar = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_Scrollbar on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_m_ScrollRect(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			UnityEngine.UI.ScrollRect arg0 = (UnityEngine.UI.ScrollRect)ToLua.CheckObject<UnityEngine.UI.ScrollRect>(L, 2);
			obj.m_ScrollRect = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index m_ScrollRect on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_ItemList(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			System.Collections.Generic.List<UnityEngine.GameObject> arg0 = (System.Collections.Generic.List<UnityEngine.GameObject>)ToLua.CheckObject(L, 2, typeof(System.Collections.Generic.List<UnityEngine.GameObject>));
			obj.ItemList = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index ItemList on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_autoPlay(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			bool arg0 = LuaDLL.luaL_checkboolean(L, 2);
			obj.autoPlay = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index autoPlay on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_currentPage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.currentPage = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index currentPage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_countPage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.countPage = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index countPage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_startPage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.startPage = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index startPage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_endPage(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.endPage = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index endPage on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_intervalTime(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			ScrollViewPage obj = (ScrollViewPage)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.intervalTime = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index intervalTime on a nil value");
		}
	}
}

