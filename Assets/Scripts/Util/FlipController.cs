
/////////////using System.Collections;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class FlipController: MonoBehaviour {
	public const string ANIM_NAME = "Take 001";
	public const string ANIM_NAME2 = "Take 002";

    public Animation anim;
	public SkinnedMeshRenderer meshRender;
    
    public bool isPlay = false;

	private float mBeginY;
	private float mNextY;
	private string cardName;

    public UnityEvent OnFlip;
    public List<Image> handCards;

    // Use this for initialization
    void Start () {
	

    }

	public void init(List<string> cards) {
		isPlay = false;
       
        cardName = cards[cards.Count-1];
        for(int i=0;i<cards.Count-1;i++)
        {
            handCards[i].sprite = Resources.Load("SSS/Cards/" + cards[i], typeof(Sprite)) as Sprite;
        }
        anim.Play(ANIM_NAME);
		anim[ANIM_NAME].speed = 0;
        meshRender.materials[0].SetTexture("_MainTex2", (Texture2D)Resources.Load("FlipCardsNoNum/" + cardName, typeof(Texture2D)));
    }
	
	// Update is called once per frame
	void Update () {
		if (isPlay) {
            return;
		}
		if (Input.GetMouseButtonDown(0))
		{
			Ray ray = Camera.main.ScreenPointToRay(Input.mousePosition);
			RaycastHit hit;
			if (Physics.Raycast(ray, out hit, 100))
			{
				if (hit.transform != null)
				{
					mBeginY = Camera.main.WorldToScreenPoint(hit.point).y;
					anim.Play(ANIM_NAME);
					anim [ANIM_NAME].speed = 0;
				}
			}
		}
		if(Input.GetMouseButton(0))
		{
			Ray ray1 = Camera.main.ScreenPointToRay(Input.mousePosition);
			RaycastHit hit1;
			if (Physics.Raycast(ray1, out hit1, 1000))
			{
				if (hit1.transform != null)
				{
					// mNextY = hit1.point.y;    //获取最后的碰撞点的Y坐标
					Vector3 worldPos=    Camera.main.WorldToScreenPoint(hit1.point);

					mNextY = worldPos.y;
					{
						if (mNextY < mBeginY)
						{//鼠标下移
							anim[ANIM_NAME].time = anim[ANIM_NAME].length * (mNextY - mBeginY) / 300;
						}
						else if (mNextY > mBeginY)
						{//鼠标上移
							anim[ANIM_NAME].time = anim[ANIM_NAME].length * (mNextY - mBeginY) / 300;
							if (anim [ANIM_NAME].time >= anim[ANIM_NAME].length) {
								isPlay = true;
								anim.CrossFade(ANIM_NAME2,0.5f);
								anim[ANIM_NAME2].time = 0;
                                anim[ANIM_NAME2].speed = 2;
                                //anim[ANIM_NAME].speed = 1f;
                                StartCoroutine(FlipEnd());
                                return;
							}
						}
					}
				}
			}
		}

		if (Input.GetMouseButtonUp(0))
		{
			if (isPlay) {
				return;
			}
			anim [ANIM_NAME].speed = -4;
		}

       
    }
    IEnumerator FlipEnd()
    {
        yield return new WaitForSeconds(0.6f);
        meshRender.materials[0].SetTexture("_MainTex2", (Texture2D)Resources.Load("FlipCards/" + cardName, typeof(Texture2D)));
        yield return new WaitForSeconds(0.5f);

        ClosePanel();
    }

    public void ClosePanel()
    {
        if (OnFlip != null)
        {
            OnFlip.Invoke();
        }
    }

    public void onValueChange(float value)
    {
        Debug.Log("value : " + value);
		/*
        if (isPlay)
        {
            return;
        }

        anim.Play(ANIM_NAME);

        if (value >= 1f)
        {
            isPlay = true;
			anim.Play(ANIM_NAME2);
			anim[ANIM_NAME2].time = 0;
			anim[ANIM_NAME].speed = 1f;
			return;
        }
		anim[ANIM_NAME].time = anim[ANIM_NAME].length * value;
		anim [ANIM_NAME].speed = -2;
		*/
    }


}
