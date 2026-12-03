acArmamentsUpdateVoApi = {

}

function acArmamentsUpdateVoApi:clearAll()

end

function acArmamentsUpdateVoApi:getAcVo()
	local vo = activityVoApi:getActivityVo(self:isV2() and "armamentsUpdate2" or "armamentsUpdate1")
	return vo
end

function acArmamentsUpdateVoApi:isV2()
	local vo
	vo = activityVoApi:getActivityVo("armamentsUpdate2")
	if vo==nil then
		return false
	end
	return true
end

function acArmamentsUpdateVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acArmamentsUpdateVoApi:canReward( ... )
	return false
end

function acArmamentsUpdateVoApi:getNeedCfg()
	local vo=self:getAcVo()
	local shipId1=10026
	local shipId2=10036

	if self:isV2()==false then
		local cfg=activityCfg.armamentsUpdate1[vo.version]
		shipId1=cfg[1]
		shipId2=cfg[2]
	end 

	local shipCfg1=tankCfg[shipId1]
	local shipCfg2=tankCfg[shipId2]
	local itemId1 = shipCfg1.propConsume[2][1]
	local itemId2 = shipCfg2.propConsume[2][1]
	local itemName1=getlocal(propCfg[itemId1].name)
	local itemName2=getlocal(propCfg[itemId2].name)
	local shipName1=getlocal(shipCfg1.name)
	local shipName2=getlocal(shipCfg2.name)

	local cfg={}
	cfg.itemIcon=propCfg[itemId1].icon
	cfg.shipIcon=shipCfg1.icon
	cfg.itemNameTb={itemName1,itemName2}
	cfg.shipNameTb={shipName1,shipName2}

	return cfg
end

