
using UnityEngine;  
using System.Collections;  
using UnityEngine.UI;  
using System.Collections.Generic;  

//[RequireComponent(typeof(GridLayoutGroup))]  
public class UGUIWrapContent : MonoBehaviour  
{  

	public float Distance=0;


	//public int MaxCount=1;

	float upLimit;
	float downLimit;
	float leftLimit;
	float rightLimit;
    float xLimit;
    float yLimit;


    Vector2 oldSize =Vector2.zero;
	Vector2 oldPos=Vector2.zero;

    RectTransform UpPoint ;
    RectTransform DownPoint ;
    RectTransform LeftPoint ;
    RectTransform RightPoint;



    List<Vector3> oldPointList=new List<Vector3>();

	protected void Awake()  
	{  
		m_hasInit = false;  
		m_realChildObjCnt = 0;  
		m_realIndex = -1;  
		m_realIndexUp = -1;  
		m_selfTrans = transform;  
		m_childsAnchoredPos = new Dictionary<Transform, Vector2>();  
		m_childsSiblingIndex = new Dictionary<Transform, int>();  
		m_childrenRectTransList = new List<RectTransform>(); 
		m_rectTrans = GetComponent<RectTransform>(); 
		m_gridLayoutGroup = GetComponent<GridLayoutGroup>();  
		m_gridLayoutGroup.enabled = false;  




		m_childrenRectTransList.Clear ();
		oldPointList.Clear ();
		//获取所有child;  
		for (int index = 0; index < m_selfTrans.childCount; index++)  
		{  
//			Transform trans = m_selfTrans.GetChild(index);  
			//trans.gameObject.SetActive(true);  

			m_childrenRectTransList.Add(m_selfTrans.GetChild(index).GetComponent<RectTransform>());  

			//初始化前面几个;  
			UpdateChildrenCallback(m_childrenRectTransList.Count - 1, m_selfTrans.GetChild(index), (int)FinishType.None);
			oldPointList.Add (m_selfTrans.GetChild(index).GetComponent<RectTransform>().anchoredPosition3D);
		}

        RectTransform parentrect = m_selfTrans.parent as RectTransform;
        Vector2 psize = parentrect.rect.size;
        Vector2 msize = m_rectTrans.rect.size;
        GameObject copy = new GameObject();
        copy.AddComponent<RectTransform>();
        GameObject anchored = GameObject.Instantiate(copy, parentrect);
        UpPoint = anchored.transform as RectTransform;
        UpPoint.anchoredPosition3D = new Vector3(0, (msize.y-psize.y/2-(m_gridLayoutGroup.cellSize.y + m_gridLayoutGroup.spacing.y)), 0);
        anchored.name = "UpPoint";
        anchored.SetActive(false);
        anchored = GameObject.Instantiate(copy, parentrect);
        DownPoint = anchored.transform as RectTransform;
        DownPoint.anchoredPosition3D = new Vector3(0, -(msize.y - psize.y/2 - (m_gridLayoutGroup.cellSize.y + m_gridLayoutGroup.spacing.y)), 0);
        anchored.name = "DownPoint";
        anchored.SetActive(false);
        anchored = GameObject.Instantiate(copy, parentrect);
        LeftPoint = anchored.transform as RectTransform;
        LeftPoint.anchoredPosition3D = new Vector3(-(msize.x - psize.x / 2 - (m_gridLayoutGroup.cellSize.x + m_gridLayoutGroup.spacing.x)), 0, 0);
        anchored.name = "LeftPoint";
        anchored.SetActive(false);
        anchored = GameObject.Instantiate(copy, parentrect);
        RightPoint = anchored.transform as RectTransform;
        RightPoint.anchoredPosition3D = new Vector3((msize.x - psize.x / 2 - (m_gridLayoutGroup.cellSize.x + m_gridLayoutGroup.spacing.x)), 0, 0);
        anchored.name = "RightPoint";
        anchored.SetActive(false);
        GameObject.Destroy(copy);




        //m_gridLayoutPos = m_rectTrans.anchoredPosition;
        oldPos = m_rectTrans.anchoredPosition;
		oldSize=m_rectTrans.sizeDelta;
		//m_gridLayoutSize = m_rectTrans.sizeDelta;  
		//SetAmount (MaxCount);
	}




    void InitChildrenNoCor()
    {
        if (!m_hasInit)
        {
            FirstTimeInit();
        }
        ReDrawChildren();
    }

    IEnumerator InitChildren()  
	{  
		yield return 0;  
		bool needReDraw = false;  
		if (!m_hasInit)  
		{  
			FirstTimeInit();  
			needReDraw = true;  
		}  
		else  
		{  
			bool needReLocate = false;  
			if (m_realChildObjCnt >= m_dataChildCnt)  
			{  
				needReDraw = true;  
				needReLocate = true;  
			}  

			if (needReLocate)  
			{  
				ResetChildrenPos();  
			}  
		}  
		if (needReDraw)  
		{  
			ReDrawChildren();  
		}
		m_gridLayoutGroup.enabled = true;
		yield return null;
		m_gridLayoutGroup.enabled = false;
	}  

	private void FirstTimeInit()  
	{  
		m_rectTrans.anchoredPosition = oldPos;
		m_rectTrans.sizeDelta = oldSize;
		m_gridLayoutSize = m_rectTrans.sizeDelta; 
		m_gridLayoutPos = m_rectTrans.anchoredPosition;
        //注册ScrollRect滚动回调;  
        if (null != m_scrollRect)
        {
            m_scrollRect.onValueChanged.AddListener((data) => { ScrollCallback(data); });
            m_scrollRectRct = m_scrollRect.transform as RectTransform;
        }
		else  
        {
            Debug.LogError("null == ScrollRect,请给脚本的ScrollRect赋值");
        }  

		m_realChildObjCnt = m_selfTrans.childCount;
		m_childsAnchoredPos.Clear ();
		m_childsSiblingIndex.Clear ();
		//获取所有child anchoredPosition 以及 SiblingIndex;  
		for (int index = 0, cnt = m_selfTrans.childCount; index < cnt; index++)  
		{  
			Transform child = m_selfTrans.GetChild(index);  
			RectTransform childRectTrans = child.GetComponent<RectTransform>();  
			m_childsAnchoredPos.Add(child, childRectTrans.anchoredPosition);  
			m_childsSiblingIndex.Add(child, child.GetSiblingIndex());  
		}  
	}  

	private void ResetChildrenPos()  
	{  
		m_rectTrans.anchoredPosition = m_gridLayoutPos;  
		m_rectTrans.sizeDelta = m_gridLayoutSize;  

		m_childrenRectTransList.Clear();  

		m_realIndex = -1;  
		m_realIndexUp = -1;  

		//children重新设置上下顺序;  
		foreach (var info in m_childsSiblingIndex)  
		{  
			info.Key.SetSiblingIndex(info.Value);  
		}  

		//children重新设置anchoredPosition;  
		for (int index = 0; index < m_selfTrans.childCount; index++)  
		{  
			Transform child = m_selfTrans.GetChild(index);  

			RectTransform childRectTrans = child.GetComponent<RectTransform>();  
			if (m_childsAnchoredPos.ContainsKey(child))  
			{  
				childRectTrans.anchoredPosition = m_childsAnchoredPos[child];  
			}  
			else  
			{  
				Debug.LogError("childsAnchoredPosition no contain " + child.name);  
			}  
		}  
	}  

	private void ReDrawChildren()  
	{  
		m_childrenRectTransList.Clear ();
		//获取所有child;  
		for (int index = 0; index < m_selfTrans.childCount; index++)  
		{  
//			Transform trans = m_selfTrans.GetChild(index);  
			//trans.gameObject.SetActive(true);  

			m_childrenRectTransList.Add(m_selfTrans.GetChild(index).GetComponent<RectTransform>());  

			//初始化前面几个;  
			UpdateChildrenCallback(m_childrenRectTransList.Count - 1, m_selfTrans.GetChild(index), (int)FinishType.None);  

			m_selfTrans.GetChild (index).GetComponent<RectTransform> ().anchoredPosition = oldPointList [index];
		}  

		m_startPos = m_rectTrans.anchoredPosition;  

		m_realIndex = m_childrenRectTransList.Count - 1;  
		m_hasInit = true;

        int activechild = 0;
		//如果需要显示的个数小于设定的个数;  
		for (int index = 0; index < m_selfTrans.childCount; index++)  
		{
            if (index < m_dataChildCnt)
            {
                activechild++;
                m_childrenRectTransList[index].gameObject.SetActive(true);
            }
            else
            {
                m_childrenRectTransList[index].gameObject.SetActive(false);
            }
		}

        Debug.Log("===m_dataChildCnt="+ m_dataChildCnt);
        if (m_scrollRect.vertical)  
		{  
			//如果小了一行，则需要把GridLayout的高度减去一行的高度;  
			int row = m_realChildObjCnt - m_dataChildCnt;
            //if (row > 0)  
            //{  
            m_rectTrans.sizeDelta = new Vector2(m_rectTrans.sizeDelta.x, (m_gridLayoutGroup.cellSize.y + m_gridLayoutGroup.spacing.y) * activechild);
            //m_rectTrans.sizeDelta -= new Vector2(0, (m_gridLayoutGroup.cellSize.y + m_gridLayoutGroup.spacing.y) * row);  
			//}  
		}  
		else  
		{  
			//如果小了一列，则需要把GridLayout的宽度减去一列的宽度;  
			int column = m_realChildObjCnt - m_dataChildCnt;
            //if (column > 0)  
            //{
            m_rectTrans.sizeDelta = new Vector2(
                    (m_gridLayoutGroup.cellSize.x + m_gridLayoutGroup.spacing.x) * activechild,
                    m_rectTrans.sizeDelta.y
                    );
            //m_rectTrans.sizeDelta -= new Vector2(
            //        (m_gridLayoutGroup.cellSize.x + m_gridLayoutGroup.spacing.x) * column, 
            //        0
            //        );  
            //}
        }
        m_realChildObjCnt = m_dataChildCnt;

    }  


	void ScrollCallback(Vector2 data)  
	{  
		UpdateChildren(data);  
	}  

	void UpdateChildren(Vector2 data)  
	{  
		if (m_selfTrans.childCount >= m_realChildObjCnt)  
		{  
			return;  
		}
        //Debug.Log("UpdateChildrenUpdateChildrenUpdateChildren");
//		MDebug.Log (m_realIndex+":"+MaxCount);
//		if (m_realIndex >= MaxCount) {
//			return;
//		}
		Vector2 currentPos = m_rectTrans.localPosition;
        if (m_scrollRect.vertical)  
		{  
			float offsetY = currentPos.y - m_startPos.y;  

			if (offsetY > 0)  
			{  
				if (!OnMoveUp(currentPos)) return;  
			}  
			else if (offsetY < 0) 
			{  
				//向下拉，下面收缩;  
				if (!OnMoveDown(currentPos)) return;  
			}  
		}  
		else  
		{  
			float offsetX = currentPos.x - m_startPos.x;  

			if (offsetX < 0)  
			{  
				//向左拉，向右扩展;  
				if (!OnMoveLeft(currentPos)) return;  
			}  
			else  if (offsetX > 0)
			{  
				//向右拉，右边收缩;  
				if (!OnMoveRight(currentPos)) return;  
			}  
		}  

		m_startPos = currentPos;  
	}  

	private bool OnMoveUp(Vector2 currentPos)  
	{

		//向上拉，向下扩展;  
		if (m_realIndex >= m_dataChildCnt - 1)  
		{  
			m_startPos = currentPos; 
			if (OnDragFinsh != null)
				OnDragFinsh (FinishType.Down,m_realIndex+1);
			return false;  
		}  

//		float scrollRectUp = m_scrollRect.transform.TransformPoint(Vector3.zero).y;  
		var topChild = m_childrenRectTransList[0];  
		var bottomChild = m_childrenRectTransList[m_childrenRectTransList.Count - 1];  

//		Vector3 childBottomLeft = new Vector3(topChild.anchoredPosition.x, topChild.anchoredPosition.y - m_gridLayoutGroup.cellSize.y, 0f);  
//		float childBottom = m_selfTrans.TransformPoint(childBottomLeft).y;  
		if (topChild.transform.position.y >= UpPoint.position.y)  
		{

			//移动到底部//  
			topChild.SetAsLastSibling();  
			var posY = bottomChild.anchoredPosition.y - m_gridLayoutGroup.cellSize.y - m_gridLayoutGroup.spacing.y;  
			topChild.anchoredPosition = new Vector2(topChild.anchoredPosition.x, posY);  

			m_realIndex++;  

			if (m_realIndex > m_dataChildCnt - 1)  
			{  
				topChild.gameObject.SetActive(false);  
			}  
			else  
			{  
				UpdateChildrenCallback(m_realIndex, topChild, (int)FinishType.Up);  
			}  


			//GridLayoutGroup 底部加长;  
			m_rectTrans.sizeDelta += new Vector2(0, m_gridLayoutGroup.cellSize.y + m_gridLayoutGroup.spacing.y);  

			//更新child;  
			RetTagChildren();  
		}  
		return true;  
	}  

	private bool OnMoveDown(Vector2 currentPos)  
	{
		if (m_realIndex + 1 <= m_childrenRectTransList.Count)  
		{  
			m_startPos = currentPos;
			if (OnDragFinsh != null)
				OnDragFinsh (FinishType.Up,m_realIndex+1);
			return false;  
		}  
//		RectTransform scrollRectTransform = m_scrollRect.GetComponent<RectTransform>();  
//		Vector3 scrollRectAnchorBottom = new Vector3(0, -scrollRectTransform.rect.height - m_gridLayoutGroup.spacing.y, 0f);  
//		float scrollRectBottom = m_scrollRect.transform.TransformPoint(scrollRectAnchorBottom).y;  
		var lastChild = m_childrenRectTransList[m_childrenRectTransList.Count - 1];
        //		Vector2 childUpLeft = lastChild.anchoredPosition + new Vector2(0, m_gridLayoutGroup.cellSize.y);  

        //		float childUp = m_selfTrans.TransformPoint(childUpLeft).y;  

        var childCnt = m_childrenRectTransList.Count;
        var bottomChild = m_childrenRectTransList[childCnt - 1];
        var topChild = m_childrenRectTransList[0];

        if (bottomChild.transform.position.y< DownPoint.position.y)  
		{

            //把底部的一行 移动到顶部   
            bottomChild.SetAsFirstSibling();  
			var posY = topChild.anchoredPosition.y + m_gridLayoutGroup.cellSize.y + m_gridLayoutGroup.spacing.y;  
			bottomChild.anchoredPosition = new Vector2(bottomChild.anchoredPosition.x, posY);  

			bottomChild.gameObject.SetActive(true);  

			UpdateChildrenCallback(m_realIndex - childCnt, bottomChild, (int)FinishType.Down);  
			--m_realIndex;  
			//GridLayoutGroup 底部缩短;  
			m_rectTrans.sizeDelta -= new Vector2(0, m_gridLayoutGroup.cellSize.y + m_gridLayoutGroup.spacing.y);  

			//更新child;  
			RetTagChildren();  
		}  
		return true;  
	}  

	private bool OnMoveLeft(Vector2 currentPos)  
	{  
		if (m_realIndex >= m_dataChildCnt - 1)  
		{  
			m_startPos = currentPos;
			if (OnDragFinsh != null)
				OnDragFinsh (FinishType.Right,m_realIndex+1);
			return false;  
		}  

		//float scrollRectLeft = m_scrollRect.transform.TransformPoint(Vector3.zero).x;  
		var leftestChild = m_childrenRectTransList[0];  
		var leftestChildPos = leftestChild.anchoredPosition;  
		var rightestChild = m_childrenRectTransList[m_childrenRectTransList.Count - 1];  
//		Vector3 childBottomRight = new Vector3(leftestChildPos.x + m_gridLayoutGroup.cellSize.x, leftestChildPos.y, 0f);  
//		float childRight = m_selfTrans.TransformPoint(childBottomRight).x;  

		if (leftestChild.transform.position.x < LeftPoint.transform.position.x)  
		{  
			//移动到右边;  
			leftestChild.SetAsLastSibling();  
			var posX = rightestChild.anchoredPosition.x + m_gridLayoutGroup.cellSize.x + m_gridLayoutGroup.spacing.x;  

			leftestChild.anchoredPosition = new Vector2(posX, leftestChildPos.y);  

			m_realIndex++;  

			if (m_realIndex > m_dataChildCnt - 1)  
			{  
				leftestChild.gameObject.SetActive(false);  
			}  
			else  
			{  
				UpdateChildrenCallback(m_realIndex, leftestChild, (int)FinishType.Left);  
			}

            Debug.Log("GridLayoutGroup 右侧加长");
			//GridLayoutGroup 右侧加长;  
			m_rectTrans.sizeDelta += new Vector2(m_gridLayoutGroup.cellSize.x + m_gridLayoutGroup.spacing.x, 0);  

			//更新child;  
			RetTagChildren();  
		}  
		return true;  
	}  

	private bool OnMoveRight(Vector2 currentPos)  
	{  
		if (m_realIndex + 1 <= m_childrenRectTransList.Count)  
		{  
			m_startPos = currentPos;
			if (OnDragFinsh != null)
				OnDragFinsh (FinishType.Left,m_realIndex+1);
			return false;  
		}  

		var rightestChild = m_childrenRectTransList[m_childrenRectTransList.Count - 1];  
		var rightestChildPos = rightestChild.anchoredPosition;  
		var leftestChild = m_childrenRectTransList[0];  
		//RectTransform scrollRectTransform = m_scrollRect.GetComponent<RectTransform>();  
		//Vector3 scrollRectAnchorRight = new Vector3(scrollRectTransform.rect.width + m_gridLayoutGroup.spacing.x, 0, 0f);  
		//float scrollRectRight = m_scrollRect.transform.TransformPoint(scrollRectAnchorRight).x;  

		//Vector2 childUpLeft = rightestChildPos - new Vector2(m_gridLayoutGroup.cellSize.x, 0);  

		//float childLeft = m_selfTrans.TransformPoint(childUpLeft).x;  

		if (rightestChild.transform.position.x > RightPoint.transform.position.x)  
		{  
			//把右边的一行 移动到左边;  
			rightestChild.SetAsFirstSibling();  
			var posX = leftestChild.anchoredPosition.x - m_gridLayoutGroup.cellSize.x - m_gridLayoutGroup.spacing.x;  
			rightestChild.anchoredPosition = new Vector2(posX, rightestChildPos.y);  

			rightestChild.gameObject.SetActive(true);  

			UpdateChildrenCallback(m_realIndex - m_childrenRectTransList.Count, rightestChild, (int)FinishType.Right);  
			--m_realIndex;  
			//GridLayoutGroup 右侧缩短;  
			m_rectTrans.sizeDelta -= new Vector2(m_gridLayoutGroup.cellSize.x + m_gridLayoutGroup.spacing.x, 0);  

			//更新child;  
			RetTagChildren();  
		}  
		return true;  
	}  

	private void RetTagChildren()  
	{  
		for (int index = 0, cnt = m_childrenRectTransList.Count; index < cnt; ++index)  
		{  
			var child = m_selfTrans.GetChild(index);  
			m_childrenRectTransList[index] = child.GetComponent<RectTransform>();  
		}  
	}  

	void UpdateChildrenCallback(int index, Transform trans,int type)  
	{
        //MDebug.Log ("UpdateChildrenCallback"+index);
        trans.gameObject.name = index + "";
        if (updateChildrenCallback != null)  
		{  
			updateChildrenCallback(index, trans.gameObject,type);  
		}  
	}  


	/// <summary>  
	/// 设置总的个数;  
	/// </summary>  
	/// <param name="count"></param>  
	public void SetAmount(int count)  
	{  
		//m_hasInit = false;
		m_dataChildCnt = count;
        if (gameObject.activeInHierarchy)
            InitChildrenNoCor();

        //StartCoroutine(InitChildren());  
	} 

	public void AddCount(int count)
	{

            if (m_dataChildCnt > m_selfTrans.childCount)
            {
                m_dataChildCnt += count;
            }
            else {
                m_dataChildCnt += count;
                SetAmount(m_dataChildCnt);
            }
	}

	/// <summary>  
	/// 是否初始化过  
	/// </summary>  
	private bool m_hasInit = false;  

	/// <summary>  
	/// 实际的子项Obj数量  
	/// </summary>  
	private int m_realChildObjCnt;  
	/// <summary>  
	/// 数据子项数量  
	/// </summary>  
	private int m_dataChildCnt;  

	private RectTransform m_rectTrans;  
	private Transform m_selfTrans;  
	private GridLayoutGroup m_gridLayoutGroup;  

	private List<RectTransform> m_childrenRectTransList;  
	private Vector2 m_startPos;  

	private int m_realIndex;  
	private int m_realIndexUp;  

	private Vector2 m_gridLayoutSize;  
	private Dictionary<Transform, Vector2> m_childsAnchoredPos;  
	private Vector2 m_gridLayoutPos;  
	private Dictionary<Transform, int> m_childsSiblingIndex;  

	[SerializeField]  
	private ScrollRect m_scrollRect;
    private RectTransform m_scrollRectRct;

    public delegate void UpdateChildrenCallbackDelegate(int index, GameObject obj,int type);  
	public System.Action<FinishType,int> OnDragFinsh=null;
	public UpdateChildrenCallbackDelegate updateChildrenCallback = null;  


	public enum FinishType
	{
        None,
		Up,
		Down,
		Left,
		Right,

	}
} 