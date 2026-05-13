using UnityEngine;
using System.Collections;
using System.Collections.Generic;
using UnityEngine.UI;
using System;
using UnityEngine.Events;

[RequireComponent(typeof(Image))]
public class UGUISpriteAnimation : MonoBehaviour
{
	private Image ImageSource;
	private int mCurFrame = 0;
	private float mDelta = 0;
	private int mLoopCount = -1;
	private float mDelayDelta = 0;
	private float mDelay = -1;

	public float FPS = 5;
	public List<Sprite> SpriteFrames;
	public bool IsPlaying = false;
	public bool Foward = true;
	public bool AutoPlay = false;
    public bool FrameSetNativeSize = false;
	public bool Loop = false;
	public int LoopCount = -1; //无限次
	public float delay = -1;
	public bool delayRandom = false;
	public float delayRandomRange = 10f;
	public UnityEvent OnUnityEventComplete;
	public UnityAction OnUnityActionComplete;

	public int FrameCount
	{
		get
		{
			return SpriteFrames.Count;
		}
	}

	void Awake()
	{
		ImageSource = GetComponent<Image>();
	}

	void Start()
	{
		mLoopCount = LoopCount;
		mDelay = delay;
		if (AutoPlay)
		{
			Play();
		}
		else
		{
			IsPlaying = false;
		}
	}

	private void SetSprite(int idx)
	{
		ImageSource.sprite = SpriteFrames[idx];
        if (FrameSetNativeSize)
        {
			//该部分为设置成原始图片大小，如果只需要显示Image设定好的图片大小，注释掉该行即可。
			ImageSource.SetNativeSize();
        }
	}

	public void Play()
	{
		IsPlaying = true;
		Foward = true;
	}

	public void PlayReverse()
	{
		IsPlaying = true;
		Foward = false;
	}

	void Update()
	{
		if (!IsPlaying || 0 == FrameCount)
		{
			return;
		}

		mDelta += Time.deltaTime;

		if (delay > 0)
		{
			if (mCurFrame == 0)
			{
				if (delayRandom)
				{
					if (mDelayDelta == 0)
					{
						delay = mDelay + UnityEngine.Random.Range(0, delayRandomRange);
					}
				}

				mDelayDelta += Time.deltaTime;

				if (mDelayDelta < delay)
				{
					return;
				}
				else
				{
					mDelayDelta = 0;
				}
			}
		}

	
		if (mDelta > 1 / FPS)
		{
			mDelta = 0;
			if (Foward)
			{
				mCurFrame++;
			}
			else
			{
				mCurFrame--;
			}

			if (mCurFrame >= FrameCount)
			{
				if (Loop)
				{
					mCurFrame = 0;

					if (mLoopCount > 0)
					{
						mLoopCount--;
					}

					if (mLoopCount == 0)
					{
						if (OnUnityEventComplete != null)
						{
							OnUnityEventComplete.Invoke();
						}

						if (OnUnityActionComplete != null)
						{
							OnUnityActionComplete.Invoke();
						}

						IsPlaying = false;
						return;
					}
				}
				else
				{
					if (OnUnityEventComplete != null)
					{
						OnUnityEventComplete.Invoke();
					}

					if (OnUnityActionComplete != null)
					{
						OnUnityActionComplete.Invoke();
					}

					IsPlaying = false;
					return;
				}
			}
			else if (mCurFrame < 0)
			{
				if (Loop)
				{
					mCurFrame = FrameCount - 1;

					if (mLoopCount > 0)
					{
						mLoopCount--;
					}

					if (mLoopCount == 0)
					{
						if (OnUnityEventComplete != null)
						{
							OnUnityEventComplete.Invoke();
						}

						if (OnUnityActionComplete != null)
						{
							OnUnityActionComplete.Invoke();
						}

						IsPlaying = false;
						return;
					}
				}
				else
				{
					if (OnUnityEventComplete != null)
					{
						OnUnityEventComplete.Invoke();
					}

					if (OnUnityActionComplete != null)
					{
						OnUnityActionComplete.Invoke();
					}

					IsPlaying = false;
					return;
				}
			}

			SetSprite(mCurFrame);
		}
	}

	public void Pause()
	{
		IsPlaying = false;
	}

	public void Resume()
	{
		if (!IsPlaying)
		{
			IsPlaying = true;
		}
	}

	public void Stop()
	{
		mLoopCount = LoopCount;
		mCurFrame = 0;
		SetSprite(mCurFrame);
		IsPlaying = false;
	}

	public void Rewind()
	{
		mLoopCount = LoopCount;
		mCurFrame = 0;
		SetSprite(mCurFrame);
		Play();
	}
}