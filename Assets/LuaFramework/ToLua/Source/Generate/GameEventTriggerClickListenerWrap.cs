using System;
using LuaInterface;

public class GameEventTriggerClickListenerWrap
{
	public static void Register(LuaState L)	{
		L.BeginClass(typeof(GameEventTriggerClickListener), typeof(UnityEngine.MonoBehaviour));
		L.RegFunction("OnPointerClick", OnPointerClick);
		L.RegFunction("OnPointerDown", OnPointerDown);
		L.RegFunction("OnPointerUp", OnPointerUp);
		L.RegFunction("__eq", op_Equality);		L.RegFunction("__tostring", ToLua.op_ToString);		L.RegVar("gameEventCollector", get_gameEventCollector, set_gameEventCollector);
		L.RegVar("gameModule", get_gameModule, set_gameModule);
		L.EndClass();
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnPointerClick(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			GameEventTriggerClickListener  obj  = (GameEventTriggerClickListener)ToLua.CheckObject<GameEventTriggerClickListener>(L, 1);
			UnityEngine.EventSystems.PointerEventData arg0 = (UnityEngine.EventSystems.PointerEventData)ToLua.CheckObject<UnityEngine.EventSystems.PointerEventData>(L, 2);
			obj.OnPointerClick(arg0);
			return 0;
		}
		catch (Exception e)		{
			return LuaDLL.toluaL_exception(L, e);		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int OnPointerDown(IntPtr L)
	{
		try
		{
			ToLua.CheckArgsCount(L, 2);
			GameEventTriggerClickListener  obj  = (GameEventTriggerClickListener)ToLua.CheckObject<GameEventTriggerClickListener>(L, 1);
			UnityEngine.EventSystems.PointerEventData arg0 = (UnityEngine.EventSystems.PointerEventData)ToLua.CheckObject<UnityEngine.EventSystems.PointerEventData>(L, 2);
			obj.OnPointerDown(arg0);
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
			ToLua.CheckArgsCount(L, 2);
			GameEventTriggerClickListener  obj  = (GameEventTriggerClickListener)ToLua.CheckObject<GameEventTriggerClickListener>(L, 1);
			UnityEngine.EventSystems.PointerEventData arg0 = (UnityEngine.EventSystems.PointerEventData)ToLua.CheckObject<UnityEngine.EventSystems.PointerEventData>(L, 2);
			obj.OnPointerUp(arg0);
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
	static int get_gameEventCollector(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameEventTriggerClickListener obj = (GameEventTriggerClickListener)o;
			UGUIExtend.GameEventCollector ret = obj.gameEventCollector;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index gameEventCollector on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int get_gameModule(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameEventTriggerClickListener obj = (GameEventTriggerClickListener)o;
			GameModule ret = obj.gameModule;
			ToLua.Push(L, ret);
			return 1;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index gameModule on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_gameEventCollector(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameEventTriggerClickListener obj = (GameEventTriggerClickListener)o;
			UGUIExtend.GameEventCollector arg0 = (UGUIExtend.GameEventCollector)ToLua.CheckObject<UGUIExtend.GameEventCollector>(L, 2);
			obj.gameEventCollector = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index gameEventCollector on a nil value");
		}
	}

	[MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
	static int set_gameModule(IntPtr L)
	{
		object o = null;
		try
		{
			o = ToLua.ToObject(L, 1);			GameEventTriggerClickListener obj = (GameEventTriggerClickListener)o;
			GameModule arg0 = (GameModule)ToLua.CheckObject<GameModule>(L, 2);
			obj.gameModule = arg0;
			return 0;
		}
		catch(Exception e)		{
			return LuaDLL.toluaL_exception(L, e, o, "attempt to index gameModule on a nil value");
		}
	}
}

