using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class MonoBehaviourDispatcher : MonoBehaviour {

    static MonoBehaviourDispatcher mInstance;

    private List<IEnumerator> mCoroutine = new List<IEnumerator>();
	private List<Action> mAction = new List<Action>();

	public static MonoBehaviourDispatcher instance {
        get {
            if (mInstance == null) {
                mInstance = new GameObject("MonoBehaviourDispatcher").AddComponent<MonoBehaviourDispatcher>();
                DontDestroyOnLoad(mInstance);
            }
            return mInstance;
        }
    }


    private void Awake() {
        StartCoroutine(RunUpdateCoroutine());
    }

    private void Start() {

    }

    IEnumerator RunUpdateCoroutine() {
        while (true) {
            yield return null;
            try
            {
                for (int i = 0; i < mCoroutine.Count; i++)
                {
                    if (!mCoroutine[i].MoveNext())
                    {
                        mCoroutine.RemoveAt(i);
                        i--;
                    }
                }

                for (int i = 0; i < mAction.Count; i++)
                {
                    if (mAction[i] != null)
                    {
                        var fun = mAction[i];
                        mAction.RemoveAt(i);
                        i--;
                        fun();
                    }
                }
            }
            catch (Exception e)
            {
                Debug.LogError(e);
            }
        }
    }

    public void AddCoroutine(IEnumerator enumerator) {
        mCoroutine.Add(enumerator);
    }

	public void AddAction(Action action)
	{
		mAction.Add(action);
	}

}
