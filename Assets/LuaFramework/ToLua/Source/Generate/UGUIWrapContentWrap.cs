using System;
using LuaInterface;

public class UGUIWrapContentWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(UGUIWrapContent), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("SetAmount", SetAmount);
		L.RegFunction("AddCount", AddCount);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("Distance", get_Distance, set_Distance);
		L.RegVar("OnDragFinsh", get_OnDragFinsh, set_OnDragFinsh);
		L.RegVar("updateChildrenCallback", get_updateChildrenCallback, set_updateChildrenCallback);
		L.RegFunction("UpdateChildrenCallbackDelegate", UGUIWrapContent_UpdateChildrenCallbackDelegate);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int SetAmount(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UGUIWrapContent  obj  = (UGUIWrapContent)ToLua.CheckObject<UGUIWrapContent>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.SetAmount(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int AddCount(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			UGUIWrapContent  obj  = (UGUIWrapContent)ToLua.CheckObject<UGUIWrapContent>(L, 1);
			int arg0 = (int)LuaDLL.luaL_checknumber(L, 2);
			obj.AddCount(arg0);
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
	static int get_Distance(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UGUIWrapContent obj = (UGUIWrapContent)o;
			float ret = obj.Distance;
			LuaDLL.lua_pushnumber(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index Distance on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_OnDragFinsh(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UGUIWrapContent obj = (UGUIWrapContent)o;
			System.Action<UGUIWrapContent.FinishType,int> ret = obj.OnDragFinsh;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index OnDragFinsh on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_updateChildrenCallback(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UGUIWrapContent obj = (UGUIWrapContent)o;
			UGUIWrapContent.UpdateChildrenCallbackDelegate ret = obj.updateChildrenCallback;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index updateChildrenCallback on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_Distance(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UGUIWrapContent obj = (UGUIWrapContent)o;
			float arg0 = (float)LuaDLL.luaL_checknumber(L, 2);
			obj.Distance = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index Distance on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_OnDragFinsh(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UGUIWrapContent obj = (UGUIWrapContent)o;
			System.Action<UGUIWrapContent.FinishType,int> arg0 = (System.Action<UGUIWrapContent.FinishType,int>)ToLua.CheckDelegate<System.Action<UGUIWrapContent.FinishType,int>>(L, 2);
			obj.OnDragFinsh = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index OnDragFinsh on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_updateChildrenCallback(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			UGUIWrapContent obj = (UGUIWrapContent)o;
			UGUIWrapContent.UpdateChildrenCallbackDelegate arg0 = (UGUIWrapContent.UpdateChildrenCallbackDelegate)ToLua.CheckDelegate<UGUIWrapContent.UpdateChildrenCallbackDelegate>(L, 2);
			obj.updateChildrenCallback = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index updateChildrenCallback on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int UGUIWrapContent_UpdateChildrenCallbackDelegate(IntPtr L)
	{
		try
		{
			int count = LuaDLL.lua_gettop(L);			LuaFunction func = ToLua.CheckLuaFunction(L, 1);
			if (count == 1)			{
				Delegate arg1 = DelegateTraits<UGUIWrapContent.UpdateChildrenCallbackDelegate>.Create(func);
				ToLua.Push(L, arg1);			}
			else
			{
				LuaTable self = ToLua.CheckLuaTable(L, 2);				Delegate arg1 = DelegateTraits<UGUIWrapContent.UpdateChildrenCallbackDelegate>.Create(func, self);
				ToLua.Push(L, arg1);
			}
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}
}

