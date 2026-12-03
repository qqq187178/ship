acLabordayVoApi={
}

function acLabordayVoApi:getAcVo()
	return activityVoApi:getActivityVo("laborday")
end

function acLabordayVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acLabordayVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acLabordayVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLabordayVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acLabordayVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acLabordayVoApi:canReward()
	local acVo=self:getAcVo()
	return false
end

-- 前端实际展示的buff数据
function acLabordayVoApi:getShowBuff()
	local vo=self:getAcVo()
	local buffTb = {}
	if vo.upRate then
		buffTb = G_clone(vo.upRate)
		if buffTb[2] then
			table.remove(buffTb, 2, 1)
		end
	end
	return buffTb
end

function acLabordayVoApi:dispose()
end

