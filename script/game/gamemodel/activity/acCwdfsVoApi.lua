acCwdfsVoApi={
}

function acCwdfsVoApi:getAcVo()
	return activityVoApi:getActivityVo("cwdfs")
end

function acCwdfsVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acCwdfsVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCwdfsVoApi:getCurList(pageNum)
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local len=#cfg.powerList
	local preNum=pageNum-1
	local curNum=pageNum
	local nextNum=pageNum+1
	if pageNum==1 then
		preNum=len
	end
	if pageNum==len then
		nextNum=1
	end
	local tb = {cfg.powerList[preNum],cfg.powerList[curNum],cfg.powerList[nextNum]}
	local idxTb={preNum, curNum, nextNum}
	return tb,idxTb
end

function acCwdfsVoApi:isToday()
	-- local isToday=false
	-- local vo=self:getAcVo()
	-- if vo and vo.t then
	-- 	isToday=G_isToday(vo.t)
	-- end
	-- return isToday
	return false
end

function acCwdfsVoApi:canReward()
	return false
end

