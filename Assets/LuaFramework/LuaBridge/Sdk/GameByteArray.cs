using LuaInterface;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

public class GameByteArray
{
    [LuaByteBuffer]
    public byte[] dataBuffer;


    public override string ToString()
    {
        string str = "";
        for (int i = 0; i < dataBuffer.Length; ++i)
        {
            str += dataBuffer[i].ToString() + " ";
        }

        return str;
    }
}
