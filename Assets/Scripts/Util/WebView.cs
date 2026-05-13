using LuaInterface;
using UnityEngine;

public class WebView : MonoBehaviour {
    
    public Camera cam;
	public GameObject objClose;
	public Transform anchor_Top;
	public Transform anchor_Bottom;
	public Transform anchor_Left;
	public Transform anchor_Right;

    public LuaFunction onLoadComplete;
    public LuaFunction onReceivedMessage;
    public LuaFunction onEvalJavaScriptFinished;
    public LuaFunction onReceivedKeyCode;


#if !UNITY_STANDALONE
    public UniWebView UniWenview
    {
        get
        {
            return _webView;
            return null;
        }
    }
#endif

#if !UNITY_STANDALONE
    private UniWebView _webView;
    private UniWebView.MessageReceivedDelegate _onReceivedMessage;
#endif
    public void Init(string url, Color c, int type = 0, bool autoshow = true)
    {
        Debug.Log("Open:" + url);
#if !UNITY_STANDALONE
        
        if (_webView != null)
        {
            _webView.CleanCache();
            //_webView.Load(url);
        }
        else
        {
            GameObject go = new GameObject("WebView");
            go.transform.SetParent(transform);
            _webView = go.AddComponent<UniWebView>();
            //_webView.Load(url);
            //back键不关闭页面
            _webView.OnShouldClose += (view) => { return false; };
            _webView.BackgroundColor = c;

            Debug.Log("anchor_Top.position:" + anchor_Top.position);
            Vector3 v3Top = cam.WorldToScreenPoint(anchor_Top.position);
            Vector3 v3Left = cam.WorldToScreenPoint(anchor_Left.position);
            Vector3 v3Bottom = cam.WorldToScreenPoint(anchor_Bottom.position);
            Vector3 v3Right = cam.WorldToScreenPoint(anchor_Right.position);
            int nTop = UniWebViewEx.ConvertPixelToPoint(Screen.height - v3Top.y, false);
            int nLeft = UniWebViewEx.ConvertPixelToPoint(v3Left.x, true);
            int nBottom = UniWebViewEx.ConvertPixelToPoint(v3Bottom.y, false);
            int nRight = UniWebViewEx.ConvertPixelToPoint(Screen.width - v3Right.x, true);

            Debug.LogError("nTop " + nTop);
            Debug.LogError("nLeft " + nLeft);
            Debug.LogError("nBottom " + nBottom);
            Debug.LogError("nRight " + nRight);

            _webView.Frame = new Rect(nTop, nLeft, nBottom, nRight);
            _webView.SetShowSpinnerWhileLoading(false);
            _webView.SetBackButtonEnabled(false);
            //_webView.immersiveMode = false;

            _webView.OnPageFinished += (x, y, z) => {
                if (onLoadComplete != null)
                {
                    onLoadComplete.Call(y, z);
                }
            };
            _webView.OnMessageReceived += (x, y) => {
                if (onReceivedMessage != null)
                {
                    onReceivedMessage.Call(y.RawMessage);
                }
            };

            _webView.OnKeyCodeReceived += (x, y) => {
                if (onReceivedKeyCode != null)
                {
                    onReceivedKeyCode.Call(y);
                }
            };
        }
        _webView.Load(url);
        if (autoshow)
        {
            _webView.Show();
        }
#endif
    }

		public void Close()
        {
        #if !UNITY_STANDALONE
            if (_webView != null)
            {
                _webView.CleanCache();
                _webView.Hide();
                //Destroy(_webView.gameObject);
            }
        #endif
        }
}
