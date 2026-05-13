using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class Delay : MonoBehaviour
{
    public Action action;
    public float Time = 0.5f;
    private float _time = 0;
	
	// Update is called once per frame
	void Update ()
	{
        if(action==null)
            return;
	    _time += UnityEngine.Time.deltaTime;
	    if (_time > Time)
	    {
	        action.Invoke();
	        action = null;
            _time = 0;
        }
	}

    private void OnDisable()
    {
        action = null;
    }

    private void OnEnable()
    {
        if(action!=null)
            action.Invoke();
    }
}
