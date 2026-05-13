local stringutil = {}

local json = require("cjson")

-- 左移
local function leftShift(num, shift, frombase)
    return math.floor(num * (frombase ^ shift));
end
 
-- 右移
local function rightShift(num, shift, tobase)
    return math.floor(num / (tobase ^ shift));
end

-- 进制转int  frombase str代表的数的进制 只支持 2 8 16进制 其他进制返回nil
local function ToInt32(str, frombase)
	if frombase ~= 2 and frombase ~= 8 and frombase ~= 16 then
		return nil
	end
	local table16str = {}
	table16str["A"] = 10
	table16str["B"] = 11
	table16str["C"] = 12
	table16str["D"] = 13
	table16str["E"] = 14
	table16str["F"] = 15
	local num = 0
	local len = string.len(str)
	for i=1,len do
		local strtemp = string.sub(str,i,i)
		local charv = table16str[strtemp]
		if charv ~= nil then
			strtemp = charv
		end
		num = num + leftShift(tonumber(strtemp), len - i, tonumber(frombase))
	end
    return num
end

-- int转字符串 tobase 字符串的进制 只支持 2 8 16进制 其他进制返回nil
local function ToString(num, tobase)
	if tobase ~= 2 and tobase ~= 8 and tobase ~= 16 then
		return nil
	end
	local table16str = {"A","B","C","D","E","F"}
	local str = ""
	local numtemp = num
	while( true )
	do
		local t = numtemp % tobase
		if t > 9 then
			str = table16str[t-9] .. str
		else
			str = tostring(t) .. str
		end
		
	   	numtemp = rightShift(numtemp, 1, tobase)
	   	if numtemp <= tobase - 1 then
			if numtemp > 9 then
				str = table16str[numtemp-9] .. str
			else
				str = tostring(numtemp) .. str
			end
	   		break
	   	end
	end
    return str
end

--判断是空字符串
local function IsNullOrEmpty( str )
	if str == nil or str == "" or str == json.null then
		return true
	end
	return false
end

local function table2string(tbl, concatstr, tag)
    if concatstr == nil then
        concatstr = " "
    end
    if tag == nil then
        tag = ""
    end
    if tbl == nil then
        return "nil"
    end
    
    if type(tbl) == 'string' then
    	return tbl
    end
    local tem = {}
    for idx, msg in pairs(tbl) do
    	local islog = true
    	local logmsg = ""
    	if type(msg) == 'table' then
    		-- print("idx="..tostring(idx))
    		if tostring(idx) ~= "class" then
	    		local innerstr = table2string(msg, concatstr, tag.."    ")
	    		if innerstr == nil then
	    			logmsg = ""
	    		else
	    			logmsg = "{".. "\n" ..concatstr..innerstr..tag..concatstr.."}"
	    		end
	    	end
        elseif type(msg) ~= 'string' then
            logmsg = tostring(msg)
        elseif type(msg) == 'function' then
        	islog = false
        else 
        	logmsg = tostring(msg)
        end
		--msg = string.gsub(msg, '\n', '')
		--msg = string.gsub(msg, '\t', '')
		if islog then
			logmsg = logmsg .. "\n"
	        table.insert(tem, tag..tostring(idx)..": ")
	        table.insert(tem, logmsg)
	    end
    end
    return table.concat(tem, concatstr)
end

local function vardump(object, label)
    local lookupTable = {}
    local result = {}

    local function _v(v)
        if type(v) == "string" then
            v = "\"" .. v .. "\""
        end
        return tostring(v)
    end

    local function _vardump(object, label, indent, nest)
        label = label or "<var>"
        local postfix = ""
        if nest > 1 then postfix = "," end
        if type(object) ~= "table" then
            -- if type(label) == "string" then
                result[#result +1] = string.format("%s%s = %s%s", indent, label, _v(object), postfix)
            -- else
            --     result[#result +1] = string.format("%s%s%s", indent, _v(object), postfix)
            -- end
        elseif not lookupTable[object] then
            lookupTable[object] = true

            -- if type(label) == "string" then
                result[#result +1 ] = string.format("%s%s = {", indent, label)
            -- else
            --     result[#result +1 ] = string.format("%s{", indent)
            -- end
            local indent2 = indent .. "    "
            local keys = {}
            local values = {}
            for k, v in pairs(object) do
                keys[#keys + 1] = k
                values[k] = v
            end
            table.sort(keys, function(a, b)
                if type(a) == "number" and type(b) == "number" then
                    return a < b
                else
                    return tostring(a) < tostring(b)
                end
            end)
            for i, k in ipairs(keys) do
                _vardump(values[k], k, indent2, nest + 1)
            end
            result[#result +1] = string.format("%s}%s", indent, postfix)
        end
    end
    _vardump(object, label, "", 1)

    return table.concat(result, "\n")
end

-- 钱币 千位分割加逗号
local function formatnumberthousands(num,deperator)
    local function checknumber(value)
		return tonumber(value) or 0
	end
	local formatted = tostring(checknumber(num))
	local k
	while true do
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
		if k == 0 then 
			break end
		end
	return formatted

end


-- 分割Lua 自带的不能分割小数点
local function split( str,reps )
	local resultStrList = {}
	string.gsub(str,'[^'..reps..']+',function ( w )
		table.insert(resultStrList,w)
	end)
	return resultStrList
end

-- 数字切割以千分位格式化加点后 有小数的需要拼接
local function thousands(num)
	local str = ""
    local arr = stringutil.split(num, '.')
    str = stringutil.formatnumberthousands(arr[1])
    if arr[2] then
        str = str .. ".".. arr[2]
	end
	return str
end

local function thousands2(num)
	local str = ""
    local arr = stringutil.split(num, '.')
    str = stringutil.formatnumberthousands(arr[1])
    if arr[2] then
        str = str .. ".".. arr[2]
	end
	return str
end


-- 数字以十万分位格式化 
local function itemNumberToString(num)
	num = tonumber(num)
	if num > 100000 then
		local str = string.format("%.2f",(num / 100000))
		local arr = stringutil.split(str, '.')
		return string.format("%s%s%swg",arr[1],"\'",arr[2])
	else
		return string.format("%dg",num)
	end
end

--为空的时候会返回0
local function tonumberorzero( num )
	if IsNullOrEmpty(num) then
		return 0
	end
	local textnum = tonumber(num)
	if textnum == nil then
		return 0
	end
	return textnum
end


-- 钱币 千位分割加逗号
local function thousandsformat2number(num)
	local numstr = string.gsub(num, ',', '')
    return tonumberorzero(numstr)
end

local function encodeURI(s)
    s = string.gsub(s, "([^%w%.%- ])", function(c) return string.format("%%%02X", string.byte(c)) end)
    return string.gsub(s, " ", "+")
end





local function change(num)
	if num ~= nil then
		return tostring(num)
	end
	local str = ""
    local arr = stringutil.split(num, '.')
	if arr[2] then
		arr[2]=string.sub(arr[2],1,2)
        str = arr[1] .. "\'".. arr[2]
	end
	return str
end



local function numtoint(n)
    local s = tostring(n)
    local i,j = s:find('%.')
    if i then
        return tonumber(s:sub(1,i-1))
    else
        return n
    end
end


--字符串转时间戳
local function str2timestamp(str)
	local _, _, y, m, d, _hour, _min, _sec = string.find(str, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")

	
	--转化为时间戳
	local timestamp = os.time({year=y, month = m, day = d, hour = _hour, min = _min, sec = _sec})
	return  timestamp

end

function stringutil.replace( str, replacestr, index,  length )
	-- print("replace str="..str..",replacestr="..replacestr..",index="..tostring(index)..",length="..tostring(length))
	-- print("str len="..tostring(string.len(str)))
	if length < 1  then
		return str
	end
	if index < 1  then
		return str
	end
	local maxlen  = stringutil.utf8len(str)
	if index >= maxlen  then
		return str
	end

	local replacelen = length 
	if replacelen + index > maxlen then
		replacelen = maxlen - index
	end

	local returnstr = ""
	local strtable = stringutil.utf8table(str)
	for i=1,index do
		returnstr = returnstr .. strtable[i]
	end
	for i=1,replacelen do
		returnstr = returnstr .. replacestr
	end
	if replacelen + index < maxlen then
		for i=replacelen + index + 1,maxlen do
			returnstr = returnstr .. strtable[i]
		end
	end 
	return returnstr
end

function stringutil.utf8table(inputstr)
	print("inputstr="..tostring(inputstr))
    -- 计算字符串宽度
    -- 可以计算出字符宽度，用于显示使用
   	local lenInByte = #inputstr
   	local splittable = {}
   	local i = 1
   	local width = 0
   	while (i<=lenInByte) 
    do
        local curByte = string.byte(inputstr, i)
        local byteCount = 1;
        if curByte>0 and curByte<=127 then
            byteCount = 1                                           --1字节字符
        elseif curByte>=192 and curByte<223 then
            byteCount = 2                                           --双字节字符
        elseif curByte>=224 and curByte<239 then
            byteCount = 3                                           --汉字
        elseif curByte>=240 and curByte<=247 then
            byteCount = 4                                           --4字节字符
        end

        local char = string.sub(inputstr, i, i+byteCount-1)
        table.insert(splittable, char)                                                        

        i = i + byteCount                                 -- 重置下一字节的索引
        width = width + 1                                 -- 字符的个数（长度）
    end
    return splittable
end

function stringutil.utf8len(inputstr)
	print("utf8len inputstr="..tostring(inputstr))
    -- 计算字符串宽度
    -- 可以计算出字符宽度，用于显示使用
   local lenInByte = #inputstr
   local width = 0
   local i = 1
   while (i<=lenInByte) 
    do
        local curByte = string.byte(inputstr, i)
        local byteCount = 1;
        if curByte>0 and curByte<=127 then
            byteCount = 1                                           --1字节字符
        elseif curByte>=192 and curByte<223 then
            byteCount = 2                                           --双字节字符
        elseif curByte>=224 and curByte<239 then
            byteCount = 3                                           --汉字
        elseif curByte>=240 and curByte<=247 then
            byteCount = 4                                           --4字节字符
        end

        local char = string.sub(inputstr, i, i+byteCount-1)
        -- print(char)                                                         

        i = i + byteCount                                 -- 重置下一字节的索引
        width = width + 1                                 -- 字符的个数（长度）
    end
    return width
end

stringutil.split = split
stringutil.ToInt32 = ToInt32
stringutil.ToString = ToString
stringutil.IsNullOrEmpty = IsNullOrEmpty
stringutil.table2string = table2string
stringutil.vardump = vardump
stringutil.formatnumberthousands = formatnumberthousands
stringutil.thousands = thousands
stringutil.itemNumberToString = itemNumberToString
stringutil.thousands2 = thousands2
stringutil.tonumberorzero = tonumberorzero
stringutil.thousandsformat2number = thousandsformat2number
stringutil.encodeURI = encodeURI
stringutil.change=change
stringutil.numtoint=numtoint
stringutil.str2timestamp=str2timestamp

return stringutil