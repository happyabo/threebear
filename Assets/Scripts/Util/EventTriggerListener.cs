using UnityEngine;
using System.Collections;
using UnityEngine.EventSystems;
public class EventTriggerListener : UnityEngine.EventSystems.EventTrigger
{
    public delegate void PointDelegate(GameObject go, PointerEventData eventData);
    public delegate void BaseDelegate(GameObject go, BaseEventData eventData);
    public delegate void AxisDelegate(GameObject go, AxisEventData eventData);
    public PointDelegate onClick;
    public PointDelegate onDown;
    public PointDelegate onEnter;
    public PointDelegate onExit;
    public PointDelegate onUp;
    public PointDelegate onBeginDrag;
    public PointDelegate onDrag;
    public PointDelegate onDragEnd;
    public PointDelegate onDrop;
    public PointDelegate onScroll;
    public BaseDelegate onSelect;
    public BaseDelegate onUpdateSelect;
    public event BaseDelegate onSubmit;
    public event BaseDelegate onCancel;
    public AxisDelegate onMove;

    public object parameter;
    static public EventTriggerListener Get(GameObject go)
    {
        EventTriggerListener listener = go.GetComponent<EventTriggerListener>();
        if (listener == null) listener = go.AddComponent<EventTriggerListener>();
        return listener;
    }
    public override void OnPointerClick(PointerEventData eventData)
    {
        if (onClick != null) onClick(gameObject, eventData);
    }
    public override void OnPointerDown(PointerEventData eventData)
    {
        if (onDown != null) onDown(gameObject, eventData);
    }
    public override void OnPointerEnter(PointerEventData eventData)
    {
        if (onEnter != null) onEnter(gameObject, eventData);
    }
    public override void OnPointerExit(PointerEventData eventData)
    {
        if (onExit != null) onExit(gameObject, eventData);
    }
    public override void OnPointerUp(PointerEventData eventData)
    {
        if (onUp != null) onUp(gameObject, eventData);
    }
    public override void OnSelect(BaseEventData eventData)
    {
        if (onSelect != null) onSelect(gameObject, eventData);
    }
    public override void OnUpdateSelected(BaseEventData eventData)
    {
        if (onUpdateSelect != null) onUpdateSelect(gameObject, eventData);
    }
    public override void OnSubmit(BaseEventData eventData)
    {
        if (onSubmit != null) onSubmit(gameObject, eventData);
    }
    public override void OnCancel(BaseEventData eventData)
    {
        if (onCancel != null) onCancel(gameObject, eventData);
    }

    public override void OnBeginDrag(PointerEventData eventData) { if (onBeginDrag != null) onBeginDrag(gameObject, eventData); }
    public override void OnDrag(PointerEventData eventData) { if (onDrag != null) onDrag(gameObject, eventData); }
    public override void OnEndDrag(PointerEventData eventData) { if (onDragEnd != null) onDragEnd(gameObject, eventData); }
    public override void OnDrop(PointerEventData eventData) { if (onDrop != null) onDrop(gameObject, eventData); }
    public override void OnScroll(PointerEventData eventData) { if (onScroll != null) onScroll(gameObject, eventData); }
    public override void OnMove(AxisEventData eventData) { if (onMove != null) onMove(gameObject, eventData); }
}