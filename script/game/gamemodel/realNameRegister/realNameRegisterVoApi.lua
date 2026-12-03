--实名认证管理类
realNameRegisterVoApi={
}

function realNameRegisterVoApi:checkName(name)
	local len = G_utfstrlen(name)
	if len < 2 or len > 5 then -- 名字长度2~5位
		return false
	end

	local len2 = string.len(name)
	if (len * 3) ~= len2 then -- 一个汉字占3个字符
        return false
    end
    return true
end

--id 身份证号
function realNameRegisterVoApi:checkIdentity(identity)
	local len = string.len(identity)
	if len == 15 or len == 18 then

	    local areaNum,dateNum,sexNum,endNum--省市县,出生年月,性别,校验码
        local checkEndFlag = true -- 最后一位是否需要经过验证
	    if self:checkIsNum(identity) then -- 是数值
		    if len == 15 then
                areaNum = string.sub(identity,1,6)
                dateNum = string.sub(identity,7,12)
                sexNum = string.sub(identity,13,15)
		    elseif len == 18 then
                areaNum = string.sub(identity,1,6)
                dateNum = string.sub(identity,7,14)
                sexNum = string.sub(identity,15,17)
                endNum = string.sub(identity,18,18) 
		    end
		elseif len == 18 and self:checkIsNum(string.sub(identity,1,17)) then--验证前17位为数值，且18位为字符x
			areaNum = string.sub(identity,1,6)
            dateNum = string.sub(identity,7,14)
            sexNum = string.sub(identity,15,17)
            endNum = string.sub(identity,18,18)
        else
        	return false
		end
		if self:checkArea(areaNum) == false then
			return false
		end

		local dataFlag,age = self:checkData(dateNum)
		if  dataFlag == false then
			return false
		end
        
        if self:checkEnd(endNum,identity) == false then
			return false
		end

	    return true,age
	end
    return false
end


--验证城市
function realNameRegisterVoApi:checkArea(area)
	local num1 = tonumber(string.sub(area,1,2))
	local num2 = tonumber(string.sub(area,3,4))
	local num3 = tonumber(string.sub(area,5,6))
	if num1 > 10 and num1 < 66 then -- 省市
        return true
	end
	return false
end

-- 验证平年润年，参数年份,返回 true为润年  false为平年
function realNameRegisterVoApi:checkY(y)
    local year = tonumber(y)
    if year % 100 == 0 then
    	if year % 400 == 0 then
    		return true
        else
        	return false
    	end
    elseif year % 4 == 0 then
    	return true
    end
    return false
end


--验证出生年月
function realNameRegisterVoApi:checkData(data)
	local data1,data2,data3,statusY,nowY,age
	local len = string.len(data)
	if len == 6 then
		data1 = tonumber(string.sub(data,1,2))
		data2 = tonumber(string.sub(data,3,4))
		data3 = tonumber(string.sub(data,5,6))
		age = self:getAge(data1,data2,data3)
		statusY = self:checkY("19",data1)
	else
		data1 = tonumber(string.sub(data,1,4))
		data2 = tonumber(string.sub(data,5,6))
		data3 = tonumber(string.sub(data,7,8))
		age = self:getAge(data1,data2,data3)
		nowY = self:getYearMonthData(base.serverTime)
		if data1 > 1900 and data1 <= nowY then
			statusY = self:checkY(data1)
		else
			return false
		end
	end

	if data2 > 0 and data2 < 13 then
        if data2 == 2 then
       	    if statusY then -- 闰年
	            if data3 > 0 and data3 < 30 then
	           	   return true,age
	           	else
	           		return false
	           	end
	        else  -- 平年
                if data3 > 0 and data3 < 29 then
	           	   return true,age
	           	else
	           		return false
	           	end
	        end
        else
            local maxDateNum = self:getDataNum(data2)
            if data3 > 0 and data3 <= maxDateNum then
                return true,age
            else
            	return false
            end 
        end
	end
	return false
end

--当月天数 参数月份（不包括2月）  返回天数
function  realNameRegisterVoApi:getDataNum(month)
	if month == 1 or month == 3 or month == 5 or month == 7 or month == 8 or month == 10 or month == 12 then
		return 31
	elseif month ~= 2 then
        return 30
    end
    return 0
end


function realNameRegisterVoApi:checkEnd(endNum,id)
	local checkHou = {1,0,"x",9,8,7,6,5,4,3,2}
    local checkGu = {7,9,10,5,8,4,2,1,6,3,7,9,10,5,8,4,2}
    local sum = 0
    for i=1,SizeOfTable(checkGu) do
    	sum = sum + tonumber(checkGu[i]) * tonumber(string.sub(id,i,i))
    end
    
    
    local checkHouParameter = sum % 11 + 1
    if checkHou[checkHouParameter] == "x" and (endNum == "x" or endNum == "X") then
       return true
    elseif checkHou[checkHouParameter] ~= tonumber(endNum) then
    	return false
    end
    return true
end

function realNameRegisterVoApi:checkIsNum(str)
	local len = string.len(str)
	for i=1,len do
		local char = string.sub(str,i,i)
		if tonumber(str) == nil then
           return false
        end
	end
	return true
end

function realNameRegisterVoApi:getYearMonthData(ts)
	--获得time时间table，有year,month,day,hour,min,sec等元素。
	local tab=os.date("*t",ts)
	return tab.year
end

--dateY,dateM,dateD身份证上的年月日
function realNameRegisterVoApi:getAge(dateY,dateM,dateD)
	local tab=os.date("*t",base.serverTime)
	local year = tab.year
	local month = tab.month
	local day = tab.day
	local age
	if dateY > 100 then
		age = year - dateY - 1
	else
		age = year - (dateY + 1900) - 1
	end
	if dateM < month or (dateM == month and dateD <= day) then
		age = age + 1
	end
    if age < 0 then
    	age = nil
    end
	return age
end