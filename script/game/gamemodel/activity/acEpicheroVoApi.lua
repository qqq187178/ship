acEpicheroVoApi = {
	name="epichero",
}

function acEpicheroVoApi:getAcVo()
	if self.vo==nil then
		self.vo=activityVoApi:getActivityVo("epichero")
	end
	return self.vo
end

function acEpicheroVoApi:getVersion()
	local vo=self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1 --默认
end

function acEpicheroVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acEpicheroVoApi:clear()

end

function acEpicheroVoApi:canReward()
	return self:isFree()
end

function acEpicheroVoApi:mustGetHero()
	local vo=self:getAcVo()
	if vo and vo.mustGetHero then
		return vo.mustGetHero
	end
	return nil
end

function acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)
    local hid 
    local heroProductOrder
    for k,v in pairs(mustgetHero) do
        hid=Split(k,"_")[2]
        heroProductOrder=v
    end
    return hid,heroProductOrder
end

function acEpicheroVoApi:getOneCost()
	local onceCost=0
	local vo=self:getAcVo()
	if vo and vo.onceCost then
		onceCost=vo.onceCost
	end
	return tonumber(onceCost)
end

function acEpicheroVoApi:getTenCost()
	local tenCost=0
	local vo=self:getAcVo()
	if vo and vo.tenCost then
		tenCost=vo.tenCost
	end
	return tonumber(tenCost)
end

function acEpicheroVoApi:getRewardRecords()
	local records={}
	return records
end

function acEpicheroVoApi:getMaxPoint()
	local maxPoint=0
	local vo=self:getAcVo()
	if vo and vo.maxPoint then
		maxPoint=vo.maxPoint
	end
	return maxPoint
end

function acEpicheroVoApi:getPointTimes()
	local pointTimes=0
	local vo=self:getAcVo()
	if vo and vo.pointTimes then
		pointTimes=vo.pointTimes
	end
	return pointTimes
end

function acEpicheroVoApi:getPointData()
	local vo=self:getAcVo()
	if vo and vo.pointTb then
		return vo.pointTb
	end
	return nil
end

function acEpicheroVoApi:setTrainPoint(index,addPoint)
	local vo=self:getAcVo()
	if vo and vo.pointTb and vo.pointTb[index] and vo.maxPoint then
		vo.pointTb[index]=vo.pointTb[index]+tonumber(addPoint)
		if vo.pointTb[index]>vo.maxPoint then
			vo.pointTb[index]=vo.maxPoint
		end
	end
end

function acEpicheroVoApi:getClientReward()
	local reward={}
	local vo=self:getAcVo()
	if vo then
		reward=vo.clientReward
	end
	return reward
end

function acEpicheroVoApi:isFree()
	local freeFlag=false --是否是免费
	local vo=self:getAcVo()
	if self:isToday()==false then
		self:resetFreeNum()
		freeFlag=true
	else
		if vo and vo.freeNum and vo.usedFree then
			if tonumber(vo.freeNum)>tonumber(vo.usedFree) or self:isToday()==false then
				freeFlag=true
			end
		end
	end
	return freeFlag
end

function acEpicheroVoApi:isAllTrainCompleted()
	local flag=true
	local pointTb=self:getPointData()
	local maxPoint=self:getMaxPoint()
	for i=1,4 do
		local point=pointTb[i] or 0
		if tonumber(point)<tonumber(maxPoint) and tonumber(maxPoint)>0 then
			flag=false
		end
	end
	return flag
end

function acEpicheroVoApi:isTrainCompleted(index)
	local pro=0
	local pointTb=self:getPointData()
	local maxPoint=self:getMaxPoint()
	if pointTb and pointTb[index] and maxPoint then
		pro=tonumber(pointTb[index])/tonumber(maxPoint)
	end
	if(pro>1)then
		pro = 1
	end
	return pro
end

function acEpicheroVoApi:isMultiplier()
	local flag=false
	local vo=self:getAcVo()
	if vo and vo.multiplierFlag then
		if tonumber(vo.multiplierFlag)==1 then
			flag=true
		end
	end
	return flag
end

function acEpicheroVoApi:multiplierDone()
	local vo=self:getAcVo()
	if vo and vo.multiplierFlag then
		vo.multiplierFlag=0
	end
end

function acEpicheroVoApi:getHeroDescStr(hid)
	hid=Split(hid,"h")[2]
	return getlocal("hero_des_"..hid)
end

function acEpicheroVoApi:resetFreeNum()
	local vo=self:getAcVo()
	if vo then
		vo.usedFree=0
	end
end

function acEpicheroVoApi:getFreeNum()
	local vo=self:getAcVo()
	if vo and vo.freeNum then
		return vo.freeNum
	end
	return 0
end

function acEpicheroVoApi:clearAc()
	local vo=self:getAcVo()
	if vo then
		vo.pointTb={0,0,0,0}
	end
end

function acEpicheroVoApi:updata(data)
	local vo=self:getAcVo()
	if vo and data then
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

function acEpicheroVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo and data then
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

function acEpicheroVoApi:getTrainItem(index)
	return "info_TankLv1.png","xxxx"
end

function acEpicheroVoApi:clearAll()
	self.vo=nil
end