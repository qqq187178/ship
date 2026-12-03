acQunfenglaixiVoApi={
	name="qunfenglaixi",
}

function acQunfenglaixiVoApi:getAcVo()
	return activityVoApi:getActivityVo("qunfenglaixi")
end

function acQunfenglaixiVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end
function acQunfenglaixiVoApi:updateShow()
    local vo=self:getAcVo()
    activityVoApi:updateShowState(vo)
end

function acQunfenglaixiVoApi:getVersion()
    local vo=self:getAcVo()
    return vo.cfg
end

function acQunfenglaixiVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acQunfenglaixiVoApi:getBigRewardsCfg()
	local vo=self:getAcVo()
	if vo and vo.bigRewardsCfg then
		return vo.bigRewardsCfg
	end
	return {}
end

function acQunfenglaixiVoApi:getAwardNum()
	local vo=self:getAcVo()
	if vo and vo.showNum then
		return vo.showNum
	end
	return {}
end

function acQunfenglaixiVoApi:getAllTankId()
	local vo=self:getAcVo()
	local ids={}
	local reports={}
	if vo and vo.report then
		for k,v in pairs(vo.report) do
            table.insert(ids,k)
            table.insert(reports,v)
        end
	end
	return ids,reports
end

function acQunfenglaixiVoApi:getTankId()
	local vo=self:getAcVo()
	if vo and vo.tankId then
		return vo.tankId
	end
	return nil
end

function acQunfenglaixiVoApi:lastNum()
	local vo=self:getAcVo()
	if vo and vo.ln then
		return vo.drawNum-vo.ln
	end
	return vo.drawNum
end

function acQunfenglaixiVoApi:awardNum()
	local vo=self:getAcVo()
	if vo and vo.bn then
		return vo.bn
	end
	return vo.baseNum
end

function acQunfenglaixiVoApi:getLotteryOnceCost( ... )
	local vo=self:getAcVo()
	if vo and vo.cost then
		return vo.cost
	end
	return 0
end

function acQunfenglaixiVoApi:getLotteryTenCost( ... )
	local vo=self:getAcVo()
	if vo and vo.cost10 then
		return vo.cost10
	end
	return 0
end

function acQunfenglaixiVoApi:getRefitTankNeedCfg( ... )
	local vo=self:getAcVo()
	if vo and vo.consume then
		return vo.consume
	end
	return {}
end

function acQunfenglaixiVoApi:getAwardHistory( ... )
	local vo=self:getAcVo()
	if vo and vo.rb then
		return vo.rb
	end
	return {}
end

function acQunfenglaixiVoApi:getTankID( ... )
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
function acQunfenglaixiVoApi:getRefitNeedTankIDAndNum( ... )
	local aid,tankID = acQunfenglaixiVoApi:getTankID()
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

function acQunfenglaixiVoApi:getUpgradedTankResources()
	local aid,tankID = acQunfenglaixiVoApi:getTankID()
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

function acQunfenglaixiVoApi:getUpgradePropConsume( )
	local aid,tankID = acQunfenglaixiVoApi:getTankID()
	local consume = self:getRefitTankNeedCfg()
	local upgradePropConsume
	if consume and aid and consume[aid] and consume[aid]["upgradePropConsume"] then
		upgradePropConsume=consume[aid]["upgradePropConsume"]
	end
	return upgradePropConsume

end

function acQunfenglaixiVoApi:getMaxRate()
	local vo=self:getAcVo()
	if vo and vo.maxVate then
		return vo.maxVate
	end
	return 1
end
function acQunfenglaixiVoApi:canReward()

	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end
