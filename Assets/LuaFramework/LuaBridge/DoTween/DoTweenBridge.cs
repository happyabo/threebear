using DG.Tweening;
using UnityEngine;
using UnityEngine.UI;

public static class DoTweenBridge
{
    public static Tweener DOAnchorPos(RectTransform target, Vector2 endValue, float duration, bool snapping = false)
    {
        return target.DOAnchorPos(endValue, duration, snapping);
    }

    public static Tweener DOAnchorPos3D(RectTransform target, Vector3 endValue, float duration, bool snapping = false)
    {
        return target.DOAnchorPos3D(endValue, duration, snapping);
    }

    public static Tweener DOBlendableColor(Graphic target, Color endValue, float duration)
    {
        return target.DOBlendableColor(endValue, duration);
    }

    public static Tweener DOBlendableColor(Image target, Color endValue, float duration)
    {
        return target.DOBlendableColor(endValue, duration);
    }

    public static Tweener DOBlendableColor(Text target, Color endValue, float duration)
    {
        return target.DOBlendableColor(endValue, duration);
    }

    public static Tweener DOColor(Graphic target, Color endValue, float duration)
    {
        return target.DOColor(endValue, duration);
    }

    public static Tweener DOColor(Text target, Color endValue, float duration)
    {
        return target.DOColor(endValue, duration);
    }

    public static Tweener DOColor(Outline target, Color endValue, float duration)
    {
        return target.DOColor(endValue, duration);
    }

    public static Tweener DOColor(Image target, Color endValue, float duration)
    {
        return target.DOColor(endValue, duration);
    }

    public static Tweener DOFade(CanvasGroup target, float endValue, float duration)
    {
        return target.DOFade(endValue, duration);
    }

    public static Tweener DOFade(Text target, float endValue, float duration)
    {
        return target.DOFade(endValue, duration);
    }

    public static Tweener DOFade(Outline target, float endValue, float duration)
    {
        return target.DOFade(endValue, duration);
    }

    public static Tweener DOFade(Image target, float endValue, float duration)
    {
        return target.DOFade(endValue, duration);

    }

    public static Tweener DOFade(Graphic target, float endValue, float duration)
    {
        return target.DOFade(endValue, duration);
    }

    public static Tweener DOFillAmount(Image target, float endValue, float duration)
    {
        return target.DOFillAmount(endValue, duration);
    }

    public static Tweener DOFlexibleSize(LayoutElement target, Vector2 endValue, float duration, bool snapping = false)
    {
        return target.DOFlexibleSize(endValue, duration, snapping);
    }

    public static Sequence DOJumpAnchorPos(RectTransform target, Vector2 endValue, float jumpPower, int numJumps, float duration, bool snapping = false)
    {
        return target.DOJumpAnchorPos(endValue, jumpPower, numJumps, duration, snapping);
    }
    public static Tweener DOMinSize(LayoutElement target, Vector2 endValue, float duration, bool snapping = false)
    {
        return target.DOMinSize(endValue, duration, snapping);
    }

    public static Tweener DOPreferredSize(LayoutElement target, Vector2 endValue, float duration, bool snapping = false)
    {
        return target.DOPreferredSize(endValue, duration, snapping);
    }

    public static Tweener DOPunchAnchorPos(RectTransform target, Vector2 punch, float duration, int vibrato = 10, float elasticity = 1, bool snapping = false)
    {
        return target.DOPunchAnchorPos(punch, duration, vibrato, elasticity, snapping);
    }

    public static Tweener DOScale(Outline target, Vector2 endValue, float duration)
    {
        return target.DOScale(endValue, duration);
    }

    public static Tweener DOShakeAnchorPos(RectTransform target, float duration, float strength = 100, int vibrato = 10, float randomness = 90, bool snapping = false)
    {
        return target.DOShakeAnchorPos(duration, strength, vibrato, randomness, snapping);
    }


    public static Tweener DOShakeAnchorPos(RectTransform target, float duration, Vector2 strength, int vibrato = 10, float randomness = 90, bool snapping = false)
    {
        return target.DOShakeAnchorPos(duration, strength, vibrato, randomness, snapping);
    }

    public static Tweener DOSizeDelta(RectTransform target, Vector2 endValue, float duration, bool snapping = false)
    {
        return target.DOSizeDelta(endValue, duration, snapping);
    }

    public static Tweener DOText(Text target, string endValue, float duration, bool richTextEnabled = true, ScrambleMode scrambleMode = ScrambleMode.None, string scrambleChars = null)
    {
        return target.DOText(endValue, duration, richTextEnabled, scrambleMode, scrambleChars);
    }


    public static Tweener DOValue(Slider target, float endValue, float duration, bool snapping = false)
    {
        return target.DOValue(endValue, duration, snapping);
    }

}

