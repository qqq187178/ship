acTtjjVoApi={
	name="ttjj",
}

function acTtjjVoApi:getAcVo()
	return dailyActivityVoApi:getActivityVo("ttjj")
end

function acTtjjVoApi:getTimeStr()
	return ""
end

--获取截止今天基金总数
function acTtjjVoApi:getTodayFund()
	-- 判断是否跨天
	if G_isToday(playerVoApi:getTodatFundTime()) == false then
		return 0
	else
		return playerVoApi:getTodayFund()
	end
end

function acTtjjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	dailyActivityVoApi:updateShowState(vo)
end

function acTtjjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acTtjjVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acTtjjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


