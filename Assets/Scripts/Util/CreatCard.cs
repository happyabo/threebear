using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using DG.Tweening;
using LuaInterface;
using System;

public enum Fanpai_Fangxiang
{
    LEFT = 1,
    RIGHT = 2,
    UP = 4,
    DOWN = 8,
}

public class CreatCard : MonoBehaviour
{
    public Texture2D t;
    public Texture2D t2;
    //public Texture2D t3;
    public int sizeX;
    public int sizeY;
    public float radius;
    public float height;
    public Material m_Material;
    public float m_MaxX;
    public float m_MaxZ;

    public bool m_MouseStartMove;
    public Vector3 m_InitMousePos;
    public bool m_End;
    /// <summary>
    /// 翻牌翻到最上面调用
    /// </summary>
    private LuaFunction autofanFinish = null;
    public float maxpos = 3;
    public float indensity = 15;//翻牌系数
    public bool isinit = false;
    public bool isautojump = false;//是否自动翻牌

    public int fanpai_fangxiang = (int)Fanpai_Fangxiang.LEFT | (int)Fanpai_Fangxiang.RIGHT | (int)Fanpai_Fangxiang.UP | (int)Fanpai_Fangxiang.DOWN;
    // Use this for initialization
    void Start()
    {
    
        if (!isinit)
        {
            Init();
        }
    }

    public bool CheckFanpai(Fanpai_Fangxiang fangxiang)
    {
        int rs = (int)fangxiang & fanpai_fangxiang;
        if (rs == 0)
        {
            return false;
        }
        return true;
    }

    public void Init()
    {
        isinit = true;
        Vector3[] vertices = new Vector3[sizeX * sizeY];
        Vector2[] UV = new Vector2[sizeX * sizeY];
        for (int y = 0; y < sizeY; y++)
        {
            for (int x = 0; x < sizeX; x++)
            {
                vertices[y * sizeX + x] = new Vector3(x * 10.0f / (sizeX - 1), 0, y * ((float)sizeY / sizeX) * 10.0f / (sizeY - 1));
                UV[y * sizeX + x] = new Vector2(x * 1.0f / (sizeX - 1), y * 1.0f / (sizeY - 1));
            }
        }
        Mesh mesh = new Mesh();
        mesh.vertices = vertices;
        mesh.triangles = GetTriangles();
        mesh.uv = UV;
        MeshFilter mf = gameObject.GetComponent<MeshFilter>();
        if (mf !=  null)
        {
            mf.mesh = mesh;
        }
        else
        {
            gameObject.AddComponent<MeshFilter>().mesh = mesh;
        }
        
        m_Material = new Material(Shader.Find("Plane/RubCard"));
        m_Material.SetTexture("_MainTex", t);
        m_Material.SetTexture("_SecTex", t2);
        m_Material.SetFloat("_Radius", radius);
        m_Material.SetFloat("_PosHeight", height);
        MeshRenderer mr = gameObject.GetComponent<MeshRenderer>();
        if (mr != null)
        {
            mr.material = m_Material;
        }
        else
        {
            gameObject.AddComponent<MeshRenderer>().material = m_Material;
        }


        Vector3[] vertexs = GetComponent<MeshFilter>().mesh.vertices;
        foreach (var item in vertexs)
        {
            if (item.x > m_MaxX)
            {
                m_MaxX = item.x;
            }
            if (item.z > m_MaxZ)
            {
                m_MaxZ = item.z;
            }
        }
        m_Material.SetFloat("_PosXMax", m_MaxX);
        m_Material.SetFloat("_PosZMax", m_MaxZ);
        //Debug.Log(m_MaxX);
    }

    private int[] GetTriangles()
    {
        int index = 0;
        int[] tPolys = new int[(sizeX - 1) * (sizeY - 1) * 6];
        for (int y = 0; y < sizeY - 1; y++)
        {
            for (int x = 0; x < sizeX - 1; x++)
            {
                tPolys[index++] = (y * sizeX) + x;
                tPolys[index++] = ((y + 1) * sizeX) + x;
                tPolys[index++] = (y * sizeX) + x + 1;

                tPolys[index++] = ((y + 1) * sizeX) + x;
                tPolys[index++] = ((y + 1) * sizeX) + x + 1;
                tPolys[index++] = (y * sizeX) + x + 1;
            }
        }
        return tPolys;
    }

    // Update is called once per frame
    void Update()
    {
        //if(Input.GetMouseButtonDown(0))
        //   {
        //       m_Material.SetFloat("_PosZ", 0);
        //       m_Material.SetFloat("_Lerp", 0);
        //       m_Material.DOFloat(m_MaxX * 0.4f, "_PosZ", 1).OnComplete(()=> {
        //           m_Material.SetFloat("_PosZ", 0);
        //           m_Material.DOFloat(1, "_Lerp", 0.5f);
        //       });
        //   }


        bool click = Input.GetMouseButton(0);
        bool clickDown = Input.GetMouseButtonDown(0);
        bool clickUp = Input.GetMouseButtonUp(0);
        Vector3 mousePosition = new Vector3(Input.mousePosition.x / (float)Screen.width, Input.mousePosition.y / (float)Screen.height, 0);
        if (click)
        {
            if (!m_MouseStartMove)
            {
                m_InitMousePos = mousePosition;
                m_MouseStartMove = true;
            }
            else
            {
                if (!m_End)
                {
                    float distanceY = mousePosition.y - m_InitMousePos.y;
                    float distanceX = mousePosition.x - m_InitMousePos.x;
                    
                    
                    //Debug.Log(distanceY);
                    if (Mathf.Abs(distanceX) > Mathf.Abs(distanceY))
                    {
                        if (distanceX > 0)
                        {
                            //Debug.Log("LEFTLEFTLEFTLEFTLEFTLEFT");
                            bool canmove = CheckFanpai(Fanpai_Fangxiang.LEFT);
                            if (canmove)
                            {
                                distanceX = Mathf.Clamp(distanceX, 0, 1);
                                InitValue();
                                m_Material.SetFloat("_PosX", Mathf.Clamp(distanceX * indensity, 0, maxpos));
                                //m_Material.SetFloat("_PosZ", Mathf.Clamp(distanceY * 6, 0, 3));
                            }
                        }
                        else if (distanceX < 0)
                        {
                            //Debug.Log("RIGHTRIGHTRIGHTRIGHTRIGHT");
                            bool canmove = CheckFanpai(Fanpai_Fangxiang.RIGHT);
                            if (canmove)
                            {
                                distanceX = Mathf.Clamp(distanceX, -1, 0);
                                InitValue();
                                m_Material.SetFloat("_Pos_X", Mathf.Clamp(-distanceX * indensity, 0, maxpos));
                            }
                        }
                    }
                    else
                    {
                        if (distanceY > 0)
                        {
                            //Debug.Log("UPUPUPUPUPUPUPUPUPUP");
                            bool canmove = CheckFanpai(Fanpai_Fangxiang.UP);
                            if (canmove)
                            {
                                distanceY = Mathf.Clamp(distanceY, 0, 1);
                                InitValue();
                                m_Material.SetFloat("_PosZ", Mathf.Clamp(distanceY * indensity / 1.5f, 0, maxpos));
                            }
                        }
                        else if (distanceY < 0)
                        {
                            //Debug.Log("DOWNDOWNDOWNDOWNDOWNDOWN");
                            bool canmove = CheckFanpai(Fanpai_Fangxiang.DOWN);
                            if (canmove)
                            {
                                distanceY = Mathf.Clamp(distanceY, -1, 0);
                                InitValue();
                                m_Material.SetFloat("_Pos_Z", Mathf.Clamp(-distanceY * indensity / 1.5f, 0, maxpos));
                            }
                        }
                    }
                }
                else
                {

                }
                if (isautojump)
                {
                    bool isfinish = isReachMax();

                    if (isfinish)
                    {
                        Jump();
                    }
                }
            }
        }
        if (clickUp)
        {
            bool isfinish = isReachMax();

            if (!isautojump && isfinish)
            {
                Jump();
            }
            else
            {
                InitValue();
            }
            m_End = false;
            m_MouseStartMove = false;
            //DOTween.KillAll();

        }
        //Debug.Log(1);
    }

    public bool isReachMax()
    {
        bool isfinish = false;
        if (m_Material.GetFloat("_PosZ") >= maxpos)
        {
            isfinish = true;
        }
        else if (m_Material.GetFloat("_Pos_Z") >= maxpos)
        {
            isfinish = true;
        }
        else if (m_Material.GetFloat("_PosX") >= maxpos)
        {
            isfinish = true;
        }
        else if (m_Material.GetFloat("_Pos_X") >= maxpos)
        {
            isfinish = true;
        }
        return isfinish;
    }

    public void FanPai()
    {
        m_Material.DOFloat(1, "_Lerp", 0.5f);
    }

    public void Jump()
    {
        //InitValue();
        m_End = true;

        if (autofanFinish != null)
        {
            try
            {
                autofanFinish.BeginPCall();
                autofanFinish.PCall();
                autofanFinish.EndPCall();
            }
            catch(Exception e)
            {
                Debug.LogError(e);
            }
            autofanFinish = null;
        }
    }

    public void Begin(Sprite sprite, LuaFunction _autofanFinish, bool _isautojump)
    {
        if (!isinit)
        {
            Init();
        }

        Texture2D targetTex = new Texture2D((int)sprite.rect.width, (int)sprite.rect.height);
        Color[] pixels = sprite.texture.GetPixels(
            (int)sprite.textureRect.x,
            (int)sprite.textureRect.y,
            (int)sprite.textureRect.width,
            (int)sprite.textureRect.height);
        targetTex.SetPixels(pixels);
        targetTex.Apply();

        isautojump = _isautojump;
        autofanFinish = _autofanFinish;
        t2 = targetTex;
        m_End = false;
        InitValue();
    }

    public void Begin(Texture2D targetTex, LuaFunction _autofanFinish, bool _isautojump)
    {
        if (!isinit)
        {
            Init();
        }

        isautojump = _isautojump;
        autofanFinish = _autofanFinish;
        t2 = targetTex;
        m_End = false;
        m_MouseStartMove = false;
        InitValue();
    }

    public void InitValue()
    {
        if (m_Material != null)
        {
            m_Material.SetTexture("_SecTex", t2);
            m_Material.SetFloat("_Pos_X", 0);
            m_Material.SetFloat("_PosZ", 0);
            m_Material.SetFloat("_Pos_Z", 0);
            m_Material.SetFloat("_PosX", 0);
            m_Material.SetFloat("_Lerp", 0);
        }
    }
}

