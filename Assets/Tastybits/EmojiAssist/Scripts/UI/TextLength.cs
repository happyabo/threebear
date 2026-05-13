using UnityEngine;
using System.Collections;

public class TextLength : MonoBehaviour {
	public UnityEngine.UI.Text t;
	void Update () {
		this.gameObject.GetComponent<UnityEngine.UI.Text>().text = "Len:" + t.text.Length;
	}
}
