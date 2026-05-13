using UnityEngine;
using System.Collections;
using EnhancedUI;
using EnhancedUI.EnhancedScroller;
using System;
using LuaInterface;

namespace EnhancedScrollerDemos.Pagination
{
    /// <summary>
    /// This demo shows how you can load small chunks of data when the user reaches the end of the scroller
    /// </summary>
    public class LoopScrollerGridController : MonoBehaviour, IEnhancedScrollerDelegate
    {
        public int nCellCount;
        public EnhancedScroller scroller;
        public CellView cellViewPrefab;
        public int cellHeight;

		public int numberOfCellsPerRow = 1;

		public LuaFunction onEventCreateFn;

        void Start()
        {
            scroller.Delegate = this;
            scroller.scrollerScrolled = ScrollerScrolled;
			nCellCount = 0;
        }

        public void SetDataCount(int Count)
        {
			int nJumpIndex = nCellCount;
			if (Count <= 0)
			{
				nCellCount = 0;
				nJumpIndex = 0;
			}
			else
			{
				if (nCellCount <= Count)
				{
					nJumpIndex = nCellCount;
				}
				else
				{
					nJumpIndex = Count;
				}
			}
			nCellCount = Count;

            scroller.ReloadData();

			if (nJumpIndex > 0)
			{
				scroller.JumpToDataIndex(nJumpIndex-1, 1, 1);
			}
        }


        public int GetNumberOfCells(EnhancedScroller scroller)
        {
			return Mathf.CeilToInt((float)nCellCount / (float)numberOfCellsPerRow);
		}

        public float GetCellViewSize(EnhancedScroller scroller, int dataIndex)
        {
            return cellHeight;
        }

        public EnhancedScrollerCellView GetCellView(EnhancedScroller scroller, int dataIndex, int cellIndex)
        {

			CellView cellView = scroller.GetCellView(cellViewPrefab) as CellView;

			cellView.name = dataIndex.ToString();
			cellView.gameObject.name = cellView.name;

			if (onEventCreateFn != null)
			{
				onEventCreateFn.BeginPCall();
				onEventCreateFn.Push(cellView.gameObject);
				onEventCreateFn.Push(dataIndex);
				onEventCreateFn.PCall();
				onEventCreateFn.EndPCall();
			}

			return cellView;

		}

        private void ScrollerScrolled(EnhancedScroller scroller, Vector2 val, float scrollPosition)
        {
            
        }

    }
}
