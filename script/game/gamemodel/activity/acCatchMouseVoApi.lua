acCatchMouseVoApi={
	zhiYinV=true,
	taVTb={true,false,false,false,false},
}

function acCatchMouseVoApi:getAcVo()
	return activityVoApi:getActivityVo("catchmouse")
end

function acCatchMouseVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acCatchMouseVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCatchMouseVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acCatchMouseVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acCatchMouseVoApi:canReward()
	local acVo=self:getAcVo()
    
    if isFree==true then
    	return true
    end

    if acVo and acVo.taskList then
    	for k,v in pairs(acVo.taskList) do
	    	if v.state==1 then
	    		return true
	    	end
	    end
    end

	return false
end

function acCatchMouseVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCatchMouseVoApi:getMapDta()
	--路长
	local rodeData={200,200,200}
	--rodeType 哪条路上的塔 scopexxx 攻击范围 attNum 攻击次数 att 攻击力
	local taData={{rodeType=1,scopeMin=20,scopeMax=30,attNum=5,att=10}}
	
end

function acCatchMouseVoApi:dispose()
	self.zhiYinV=true
	self.taVTb={true,false,false,false,false}
end

