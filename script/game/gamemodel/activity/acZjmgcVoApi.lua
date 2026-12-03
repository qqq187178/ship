acZjmgcVoApi={
	name="zjmgc",
}

function acZjmgcVoApi:getAcVo()
	return activityVoApi:getActivityVo("zjmgc")
end

function acZjmgcVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZjmgcVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZjmgcVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZjmgcVoApi:getRefitTankNeedCfg( ... )
	local vo=self:getAcVo()
	if vo and vo.consume then
		return vo.consume
	end
	return {}
end

function acZjmgcVoApi:getBigAward()
	local vo=self:getAcVo()
	local tankInfo=vo.getship
	local aid
	local tankID
	local tankNum
	if vo and vo.getship then
		for k,v in pairs(vo.getship) do
			aid=k
			tankNum=v
		end
	end
	if aid then
		local arr = Split(aid,"a")
		tankID =arr[2]
	end
	local tankName=tankCfg[ tonumber(tankID) ].name
	return tankName,tankNum
end

function acZjmgcVoApi:getTankId( ... )
	local vo=self:getAcVo()
	local aid
	local tankID
	if vo and vo.consume then
		for k,v in pairs(vo.consume) do
			aid=k
		end
	end
	if aid then
		local arr = Split(aid,"a")
		tankID =arr[2]
	end
	return aid,tonumber(tankID)
end

function acZjmgcVoApi:getTankType()
	local aid,id=self:getTankId()
	local boatType=tostring(tankCfg[id].type)
	print("aid.....",aid,id,boatType)
	if boatType=="1" then
		return 1
	elseif boatType=="2" then
		return 2
	elseif boatType=="4" then
		return 3
	elseif boatType=="8" then
		return 4
	end
	return 1
end

function acZjmgcVoApi:getRefitNeedTankIDAndNum( ... )
	local aid,tankID = self:getTankId()
	local consume = self:getRefitTankNeedCfg()
	local needAid
	local needTankID
	local upgradeShipConsume = {}
	if aid and consume and consume[aid] and consume[aid]["upgradeShipConsume"] then
		upgradeShipConsume=consume[aid]["upgradeShipConsume"]
		needAid = upgradeShipConsume[1]
		needNum = upgradeShipConsume[2]
	end
	if needAid then
		local arr = Split(needAid,"a")
		needTankID =arr[2]
	end
	return tonumber(needTankID),tonumber(needNum)
end

function acZjmgcVoApi:getUpgradedTankResources()
	local aid,tankID = self:getTankId()
	local consume = self:getRefitTankNeedCfg()
	local r1,r2,r3,r4,reUpgradedMoney=0,0,0,0,0
	print(consume,aid)
	if consume and aid then
		print("upgradeMetalConsume",consume[aid],consume[aid]["upgradeMetalConsume"])
		r1=tonumber(consume[aid]["upgradeMetalConsume"])
		r2=tonumber(consume[aid]["upgradeOilConsume"])
		r3=tonumber(consume[aid]["upgradeSiliconConsume"])
		r4=tonumber(consume[aid]["upgradeUraniumConsume"])
		reUpgradedMoney=tonumber(tankCfg[tankID]["upgradeTimeConsume"])
	end
    
    return r1,r2,r3,r4,reUpgradedMoney
end

function acZjmgcVoApi:getUpgradePropConsume( )
	local aid,tankID = self:getTankId()
	local consume = self:getRefitTankNeedCfg()
	local upgradePropConsume
	if consume and aid and consume[aid] and consume[aid]["upgradePropConsume"] then
		upgradePropConsume=consume[aid]["upgradePropConsume"]
	end
	return upgradePropConsume

end

function acZjmgcVoApi:canReward()

	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end
