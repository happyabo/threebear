using UnityEngine;
using System.Collections;
using System.Collections.Generic;
using UnityEngine.EventSystems;
using UnityEngine.UI;
using DG.Tweening;
using System;
using System.Linq;
using UnityEngine.Events;

public class ShufflingCard : MonoBehaviour
{

    public List<RectTransform> SFCards;
    private List<KeyValuePair<string, float>> CardAndDis = new List<KeyValuePair<string, float>>();
    Dictionary<string, string> dictionary = new Dictionary<string, string>();
    private Vector2 originalPointPos;
    private Vector3 originalPanelLocalPosition;
    private RectTransform m_rect;
    public Vector2 parentBeginPos;
    public Vector2 parentTargetPos;
    public UnityAction m_callback;
    public bool IsFinish;
    private bool IsSingle = false;
    private void Awake()
    {
        m_rect = GetComponent<RectTransform>();

        for (int i = 0; i < SFCards.Count; i++)
        {
            EventTriggerListener.Get(SFCards[i].gameObject).onDrag += OnDragCard;
            EventTriggerListener.Get(SFCards[i].gameObject).onBeginDrag += OnBeginDragCard;
            EventTriggerListener.Get(SFCards[i].gameObject).onDragEnd += OnDragCardEnd;
        }

    }
    void Start()
    {

       

    }
    private void ShowCard()
    {
        Debug.Log("ShowCard");
    }
    private void Update()
    {


    }
    public void OnBeginDragCard(GameObject go, PointerEventData eventData)
    {
        originalPanelLocalPosition = go.GetComponent<RectTransform>().localPosition;
        RectTransformUtility.ScreenPointToLocalPointInRectangle(m_rect, eventData.position, eventData.pressEventCamera, out originalPointPos);
    }
    float m_LocalDistance;
    public void OnDragCard(GameObject go, PointerEventData eventData)
    {


        Vector2 localPointerPosition;
        // 获取本地鼠标位置  
        if (RectTransformUtility.ScreenPointToLocalPointInRectangle(m_rect, eventData.position, eventData.pressEventCamera, out localPointerPosition))
        {
            // 移动位置 = 本地鼠标当前位置 - 本地鼠标起点位置  
            Vector3 offsetToOriginal = localPointerPosition - originalPointPos;
            m_LocalDistance = Mathf.Sqrt(offsetToOriginal.sqrMagnitude);
            // 当前面板位置 = 面板起点 + 移动位置  
            go.GetComponent<RectTransform>().localPosition = originalPanelLocalPosition + offsetToOriginal;
        }
        if (m_LocalDistance > 40f)
        {
            if (!dictionary.ContainsKey(go.name))
            {
                dictionary.Add(go.name, m_LocalDistance.ToString());
            }
            else
            {
                dictionary[go.name] = m_LocalDistance.ToString();
            }

        }
    }
    private void IsPointerOverUIObjectA()
    {
        PointerEventData eventDataCurrentPosition = new PointerEventData(EventSystem.current);
        eventDataCurrentPosition.position = new Vector2(m_vectPos.x, m_vectPos.y);

        List<RaycastResult> results = new List<RaycastResult>();
        if (EventSystem.current.IsPointerOverGameObject())
        {
            EventSystem.current.RaycastAll(eventDataCurrentPosition, results);
            for (int i = 0; i < results.Count; i++)
            {
                Debug.Log(results[i].gameObject.name);
            }

        }
    }
    public void OnDragCardEnd(GameObject go, PointerEventData eventData)
    {
        if (!IsSingle)
        {
            if (SFCards.Count == 2)
            {
                if (dictionary.ContainsKey(SFCards[1].name) || dictionary.ContainsKey(SFCards[2].name))
                {
                    IsFinish = true;
                    EndShufflingCard();
                }
            }
            if (SFCards.Count == 3)
            {
                if (dictionary.ContainsKey(SFCards[1].name) && dictionary.ContainsKey(SFCards[2].name))
                {
                    IsFinish = true;
                    EndShufflingCard();
                }
            }
            if (SFCards.Count == 5)
            {
                if (dictionary.ContainsKey(SFCards[1].name) && dictionary.ContainsKey(SFCards[2].name) && dictionary.ContainsKey(SFCards[3].name))
                {
                    IsFinish = true;
                    EndShufflingCard();
                }
            }
        }
        else
        {
            if (dictionary.ContainsKey("back"))
            {
                IsFinish = true;

                Sequence seq = DOTween.Sequence();
                for (int i = 0; i < SFCards.Count; i++)
                {
                    seq.Append(SFCards[i].DORotate(Vector3.zero, 0.05f).SetEase(Ease.InOutCubic));
                    seq.Join(SFCards[i].DOAnchorPos(new Vector2(0, -310), 0.05f));

                }
                seq.Append(m_rect.DOAnchorPos(parentBeginPos, 0.5f));
                seq.AppendCallback(ClosePanel);


            }
        }


    }
    private Vector3 m_vectPos;
    public void InitShufflingCard(List<string> cards, UnityAction action = null)
    {
        IsSingle = false;
        gameObject.transform.parent.gameObject.SetActive(true);
        IsFinish = false;
        m_callback = action;
        dictionary.Clear();
        List<string> _card = new List<string>();
        _card.AddRange(cards);
        _card.Reverse();
        Sequence seq = DOTween.Sequence();
        seq.Append(m_rect.DOAnchorPos(parentTargetPos, 1f).SetEase(Ease.Linear));
        float beginZ = 4.5f;
        if (SFCards.Count == 5) beginZ = 4.5f;
        else if (SFCards.Count == 3) beginZ = 3;
        else if (SFCards.Count == 2) beginZ = 1;
        for (int i = SFCards.Count - 1; i > -1; i--)
        {
            seq.Append(SFCards[i].DORotate(new Vector3(0, 0, beginZ - 1.5f * i), 0.05f).SetEase(Ease.Linear));
            //Image image = SFCards[i].GetComponent<Image>();
            // image.sprite = Resources.Load("Cards/" + _card[i], typeof(Sprite)) as Sprite;
            RawImage rawimage = SFCards[i].GetComponent<RawImage>();
            rawimage.texture = Resources.Load("FlipCards/" + _card[i], typeof(Texture2D)) as Texture2D;
            rawimage.DOColor(Color.white, 0.2f);
            SFCards[i].gameObject.SetActive(true);
        }

    }
    public void InitShufflingSingleCard(string cardName, UnityAction action)
    {
        IsSingle = true;
        m_callback = action;
        gameObject.transform.parent.gameObject.SetActive(true);
        Sequence seq = DOTween.Sequence();
        seq.Append(m_rect.DOAnchorPos(parentTargetPos, 1f));
        seq.Append(SFCards[0].DORotate(new Vector3(0, 0, 2), 0.05f).SetEase(Ease.Linear));
        Image image = SFCards[0].GetComponent<Image>();
        image.sprite = Resources.Load("SSS/Cards/" + cardName, typeof(Sprite)) as Sprite;
        image.DOColor(Color.white, 0.2f);
        SFCards[0].gameObject.SetActive(true);
    }

    public void EndShufflingCard()
    {
        StartCoroutine(PlayEndShuffAnima());
    }
    IEnumerator PlayEndShuffAnima()
    {
        yield return new WaitForEndOfFrame();
        Sequence seq = DOTween.Sequence();
        for (int i = 0; i < SFCards.Count; i++)
        {
            seq.Append(SFCards[i].DOAnchorPos(new Vector2(0, -310), 0.05f));
        }
        yield return new WaitForSeconds(0.1f);

        for (int i = 0; i < SFCards.Count; i++)
        {
            yield return new WaitForSeconds(0.01f);
            seq.Append(SFCards[i].DORotate(new Vector3(0, 0, 375 - 15 * i), 0.05f).SetEase(Ease.InOutCubic));
        }
        yield return new WaitForSeconds(0.5f);
        ;
        for (int i = SFCards.Count - 1; i > -1; i--)
        {
            yield return new WaitForSeconds(0.01f);
            seq.Append(SFCards[i].DORotate(Vector3.zero, 0.05f).SetEase(Ease.InOutCubic));
        }
        yield return new WaitForSeconds(0.3f);
        seq.Append(m_rect.DOAnchorPos(parentBeginPos, 0.5f));
        // seq.Append(m_rect.DOMoveY(mRectPos.y, 0.5f).SetEase(Ease.InOutCubic));
        //    .OnComplete(()=> {
        //    m_callback.Invoke();
        //    m_rect.parent.gameObject.SetActive(false);
        //});
        yield return new WaitForSeconds(0.5f);
        ClosePanel();




    }

    public void ClosePanel()
    {
        m_callback.Invoke();
        m_rect.anchoredPosition = parentBeginPos;
        for (int i = SFCards.Count - 1; i > -1; i--)
        {
            SFCards[i].anchoredPosition = new Vector2(0, -310);
        }
        m_rect.parent.gameObject.SetActive(false);
        Debug.Log("closePanel");
    }


}
