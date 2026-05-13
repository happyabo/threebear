using System;
using LuaInterface;

public class EnhancedScrollerDemos_Pagination_LoopScrollerControllerWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(EnhancedScrollerDemos.Pagination.LoopScrollerController), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("SetDataCount", SetDataCount);
		L.RegFunction("GetNumberOfCells", GetNumberOfCells);
		L.RegFunction("GetCellViewSize", GetCellViewSize);
		L.RegFunction("GetCellView", GetCellView);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("nCellCount", get_nCellCount, set_nCellCount);
		L.RegVar("scroller", get_scroller, set_scroller);
		L.RegVar("cellViewPrefab", get_cellViewPrefab, set_cellViewPrefab);
		L.RegVar("cellHeight", get_cellHeight, set_cellHeight);
		L.RegVar("onEventCreateFn", get_onEventCreateFn, set_onEventCreateFn);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetDataCount(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			EnhancedScrollerDemos.Pagination.LoopScrollerController  obj  = (EnhancedScrollerDemos.Pagination.LoopScrollerController)ToLua.CheckObject<EnhancedScrollerDemos.Pagination.LoopScrollerController>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.SetDataCount(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetNumberOfCells(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			EnhancedScrollerDemos.Pagination.LoopScrollerController  obj  = (EnhancedScrollerDemos.Pagination.LoopScrollerController)ToLua.CheckObject<EnhancedScrollerDemos.Pagination.LoopScrollerController>(L, 1);
			EnhancedUI.EnhancedScroller.EnhancedScroller arg0 = (EnhancedUI.EnhancedScroller.EnhancedScroller)ToLua.CheckObject<EnhancedUI.EnhancedScroller.EnhancedScroller>(L, 2);
			int o = obj.GetNumberOfCells(arg0);
			LuaDLL.lua_pushinteger(L,o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetCellViewSize(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 3);
			EnhancedScrollerDemos.Pagination.LoopScrollerController  obj  = (EnhancedScrollerDemos.Pagination.LoopScrollerController)ToLua.CheckObject<EnhancedScrollerDemos.Pagination.LoopScrollerController>(L, 1);
			EnhancedUI.EnhancedScroller.EnhancedScroller arg0 = (EnhancedUI.EnhancedScroller.EnhancedScroller)ToLua.CheckObject<EnhancedUI.EnhancedScroller.EnhancedScroller>(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			float o = obj.GetCellViewSize(arg0, arg1);
			LuaDLL.lua_pushnumber(L, o);
			return 1;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int GetCellView(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 4);
			EnhancedScrollerDemos.Pagination.LoopScrollerController  obj  = (EnhancedScrollerDemos.Pagination.LoopScrollerController)ToLua.CheckObject<EnhancedScrollerDemos.Pagination.LoopScrollerController>(L, 1);
			EnhancedUI.EnhancedScroller.EnhancedScroller arg0 = (EnhancedUI.EnhancedScroller.EnhancedScroller)ToLua.CheckObject<EnhancedUI.EnhancedScroller.EnhancedScroller>(L, 2);
			int arg1 = (int)LuaDLL.luaL_checknumber(L, 3);
			int arg2 = (int)LuaDLL.luaL_checknumber(L, 4);
			EnhancedUI.EnhancedScroller.EnhancedScrollerCellView o = obj.GetCellView(arg0, arg1, arg2);
			ToLua.Push(L, o);
			return 1;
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
	static int get_nCellCount(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			int ret = obj.nCellCount;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index nCellCount on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_scroller(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			EnhancedUI.EnhancedScroller.EnhancedScroller ret = obj.scroller;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index scroller on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_cellViewPrefab(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			EnhancedScrollerDemos.Pagination.CellView ret = obj.cellViewPrefab;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index cellViewPrefab on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_cellHeight(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			int ret = obj.cellHeight;
			LuaDLL.lua_pushinteger(L,ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index cellHeight on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_onEventCreateFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			LuaInterface.LuaFunction ret = obj.onEventCreateFn;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onEventCreateFn on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_nCellCount(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.nCellCount = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index nCellCount on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_scroller(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			EnhancedUI.EnhancedScroller.EnhancedScroller arg0 = (EnhancedUI.EnhancedScroller.EnhancedScroller)ToLua.CheckObject<EnhancedUI.EnhancedScroller.EnhancedScroller>(L, 2);
			obj.scroller = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index scroller on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_cellViewPrefab(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			EnhancedScrollerDemos.Pagination.CellView arg0 = (EnhancedScrollerDemos.Pagination.CellView)ToLua.CheckObject<EnhancedScrollerDemos.Pagination.CellView>(L, 2);
			obj.cellViewPrefab = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index cellViewPrefab on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_cellHeight(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.cellHeight = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index cellHeight on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_onEventCreateFn(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			EnhancedScrollerDemos.Pagination.LoopScrollerController obj = (EnhancedScrollerDemos.Pagination.LoopScrollerController)o;
			LuaFunction arg0 = ToLua.CheckLuaFunction(L, 2);
			obj.onEventCreateFn = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index onEventCreateFn on a nil value");
		}
	}
}

