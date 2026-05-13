
#if EMOJIASSIST_DEV
using UnityEngine;
using System.Collections;
using UnityEditor;


public class EditorEmojiKeyboard : EditorWindow {
	public Vector2 scrollPos;

	[MenuItem("Tastybits/Emoji Keyboard")]
	public static void open(){
		var wnd  = EditorWindow.GetWindow<EditorEmojiKeyboard> (true, "Emoji Keyboard", true);
		wnd.Show ();
	}


	void OnGUI() {

		scrollPos = 
		GUILayout.BeginScrollView ( scrollPos );

		GUILayout.BeginHorizontal ();

		if (GUILayout.Button ("Open", GUILayout.Width (150))) {
			Debug.Log ("asdasd");
		}

		GUILayout.EndHorizontal ();

		GUILayout.EndScrollView ();
	}


}
#endif 
