acSuperEquipLimitVoApi={
	name="limitsequip",
}

function acSuperEquipLimitVoApi:getAcVo()
	return activityVoApi:getActivityVo("limitsequip")
end

function acSuperEquipLimitVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end


function acSuperEquipLimitVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSuperEquipLimitVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSuperEquipLimitVoApi:canReward()
	local canDraw = acSuperEquipLimitVoApi:canDraw_equip()
	if canDraw then
		return true
	end
	return false
end

function acSuperEquipLimitVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acSuperEquipLimitVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSuperEquipLimitVoApi:getCostOne()
	local vo=self:getAcVo()
	if vo~=nil and vo.Cost1 then
		return vo.Cost1
	end
	return 0
end

function acSuperEquipLimitVoApi:getVersion()
	local vo=self:getAcVo()
	if vo~=nil and vo.version then
		return vo.version
	end
	return 0
end

function acSuperEquipLimitVoApi:isFree()
	local vo=self:getAcVo()
	if vo~=nil and vo.free then
		return vo.free>0
	end
	return 0
end

function acSuperEquipLimitVoApi:getCostTen()
	local vo=self:getAcVo()
	if vo~=nil and vo.Cost2 then
		return vo.Cost2
	end
	return 0
end

function acSuperEquipLimitVoApi:getAwardShow()
	local vo=self:getAcVo()
	if vo~=nil and vo.awardShowList then
		return vo.awardShowList
	end
	return 0
end

function acSuperEquipLimitVoApi:getSp()
	local vo=self:getAcVo()
	if vo~=nil and vo.sp then
		return vo.sp
	end
	return 0
end

function acSuperEquipLimitVoApi:getAwardHistory()
	local vo=self:getAcVo()
	if vo~=nil and vo.awardHistory then
		return vo.awardHistory
	end
	return nil
end

function acSuperEquipLimitVoApi:getExchage()
	local vo=self:getAcVo()
	if vo~=nil and vo.exchange then
		return vo.exchange
	end
	return 0
end

function acSuperEquipLimitVoApi:getEquipAward()
	local vo=self:getAcVo()
	if vo~=nil and vo.getSuperEquip then
		return vo.getSuperEquip
	end
	return 0
end

function acSuperEquipLimitVoApi:getTargetAward()
	local vo=self:getAcVo()
	if vo~=nil and vo.getSuperEquip then
		for k,v in pairs(vo.getSuperEquip) do
			if k then
				return k
			end
		end
	end
	return ""
end

function acSuperEquipLimitVoApi:getExchageCurDrawNumTab1ById(id)
	local vo=self:getAcVo()
	if vo.tbuy then
		for k,v in pairs(vo.tbuy) do
			if k==tostring(id) then
				return v
			end
		end
	end
	return 0
end

--兑换次数
function acSuperEquipLimitVoApi:getExchangeNum(type)
	local vo=self:getAcVo()
	if vo~=nil and vo.tbuy~=nil then
		for i,v in pairs(vo.tbuy) do
			if i==tostring(type) then
				return v
			end
		end
	end
	return 0
end

--抽奖进度
function acSuperEquipLimitVoApi:getMaskPro()
	local vo=self:getAcVo()
	return vo.se
end

--是否可以领取装备
function acSuperEquipLimitVoApi:canDraw_equip()
	local vo=self:getAcVo()
	local bool=true
	if vo and vo.se then
		for k,v in pairs(vo.se) do
			if v==0 then
				bool=false
			end
		end
		return bool
	end
	return false
end

function acSuperEquipLimitVoApi:canDraw()
	local vo=self:getAcVo()
	if vo.free==1 or self:canDraw_equip() then
		return true
	end
	return false
end

function acSuperEquipLimitVoApi:isDrawed()
	return false
end
