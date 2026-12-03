acLighttowerVoApi={
}

function acLighttowerVoApi:getAcVo()
	return activityVoApi:getActivityVo("lighttower")
end

function acLighttowerVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acLighttowerVoApi:getAllNumTb()
    local allNumTb={}
    local vo = self:getAcVo()
    local allServerRewardTb=vo.allReward
    for k,v in pairs(allServerRewardTb) do
        local curN=vo.allServerNum or 0
        local preNum=0
        for i=1,k-1 do
            if k~=1 and allServerRewardTb[i] then
                preNum=allServerRewardTb[i][1]+preNum
            end
        end
        curN=curN-preNum
        if curN<0 then
            curN=0
        end
        if vo.taInfoTb[k]==0 then
            if curN>=v[1] then
                allNumTb[k]=v[1]
            else
                allNumTb[k]=curN
            end
        else
            allNumTb[k]=v[1]
        end
    end
    return allNumTb
end

function acLighttowerVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLighttowerVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acLighttowerVoApi:canReward()
    local vo = self:getAcVo()
    local allServerRewardTb=vo.allReward
    
    if vo and allServerRewardTb and vo.allServerNum and vo.totalAtt and vo.tkInfo and vo.taInfoTb and vo.shopInfo then
    	--全服奖励
    	local allLen=SizeOfTable(allServerRewardTb)
		for k,v in pairs(allServerRewardTb) do
	        local curN=self:getAllNumTb()[k]
	        if vo.taInfoTb[k]==0 then
	            if curN>=v[1] then
	                return true
	            end
	        end
	        
	    end
	    --终极大奖
	    if vo.allServerNum>=vo.totalAtt and vo.taInfoTb[allLen+1]==0 then
	       return true
	    end
	    --任务奖励
	    if vo.tkInfo.r==1 then
	    	return true
	    end
	    --充值奖励
	    local acVo = acLighttowerVoApi:getAcVo()
        if vo.shopInfo.c.r[1]==1 or vo.shopInfo.c.r[2]==1 then
        	return true
        end
    end

	return false
end

function acLighttowerVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

