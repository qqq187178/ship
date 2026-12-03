acSuperEquipOffVoApi={}

function acSuperEquipOffVoApi:getAcVo()
	return activityVoApi:getActivityVo("superEquipOff")
end

function acSuperEquipOffVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSuperEquipOffVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acSuperEquipOffVoApi:canReward()
	return false
end

function acSuperEquipOffVoApi:getCostGold()
	local vo = self:getAcVo()
	if vo and vo.costGoldArr then
		return vo.costGoldArr[self:getGoldNum()]
	end
	return 0
end

function acSuperEquipOffVoApi:getCostGold2()
	local vo = self:getAcVo()
	if vo and vo.costGold2Arr then
		local costNum = 0
		for i=0,4 do
			local maxGoldLen = SizeOfTable(vo.costGold2Arr)
			if self:getGoldNum()+i > maxGoldLen then
				costNum = costNum + vo.costGold2Arr[maxGoldLen]
			else
				costNum = costNum + vo.costGold2Arr[self:getGoldNum()+i]
			end
		end
		return costNum
	end
	return 0
end

function acSuperEquipOffVoApi:getCostXiTu()
	local vo = self:getAcVo()
	if vo and vo.costXiTuArr then
		return vo.costXiTuArr[self:getXiTuNum()]
	end
	return 0
end

function acSuperEquipOffVoApi:getCostXiTu2()
	local vo = self:getAcVo()
	if vo and vo.costXiTu2Arr then
		local costNum = 0
		for i=0,4 do
			local maxXiTuLen = SizeOfTable(vo.costXiTuArr)
			if self:getXiTuNum()+i > maxXiTuLen then
				costNum = costNum + vo.costXiTu2Arr[maxXiTuLen]
			else
				costNum = costNum + vo.costXiTu2Arr[self:getXiTuNum()+i]
			end
		end
		return costNum
	end
	return 0
end

function acSuperEquipOffVoApi:getGoldZ()
	local vo = self:getAcVo()
	if vo and vo.goldZArr then
		return vo.goldZArr[self:getGoldNum()]
	end
	return 0
end

function acSuperEquipOffVoApi:getGoldZ2()
	local vo = self:getAcVo()
	if vo and vo.goldZ2Arr then
		return vo.goldZ2Arr[self:getGoldNum()]
	end
	return 0
end

function acSuperEquipOffVoApi:getXiTuZ()
	local vo = self:getAcVo()
	if vo and vo.xituZArr then
		return vo.xituZArr[self:getXiTuNum()]
	end
	return 0
end

function acSuperEquipOffVoApi:getXiTuZ2()
	local vo = self:getAcVo()
	if vo and vo.xituZ2Arr then
		return vo.xituZ2Arr[self:getXiTuNum()]
	end
	return 0
end

function acSuperEquipOffVoApi:getSaveGold()
	local vo = self:getAcVo()
	if vo and vo.saveGold then
		return vo.saveGold
	end
	return 0
end

function acSuperEquipOffVoApi:getSaveXiTu()
	local vo = self:getAcVo()
	if vo and vo.saveXiTu then
		return vo.saveXiTu
	end
	return 0
end

function acSuperEquipOffVoApi:getGoldMore()
	local vo = self:getAcVo()
	local num = 1
	if vo and vo.goldZArr then
		for k,v in pairs(vo.goldZArr) do
			if k>self:getGoldNum() then
				if v<vo.goldZArr[self:getGoldNum()] then
					return num
				else
					num = num+1
				end
			end
		end
	end
	return 0
end

function acSuperEquipOffVoApi:getXiTuMore()
	local vo = self:getAcVo()
	local num = 1
	if vo and vo.xituZArr then
		for k,v in pairs(vo.xituZArr) do
			if k>self:getXiTuNum() then
				if v<vo.xituZArr[self:getXiTuNum()] then
					return num
				else
					num = num+1
				end
			end
		end
	end
	return 0
end

function acSuperEquipOffVoApi:getGoldNum()
	local vo = self:getAcVo()
	if vo and vo.costGoldArr then
		local costGoldCount = self:getGoldCount()
		local maxGoldLen = SizeOfTable(vo.costGoldArr)
		if costGoldCount > maxGoldLen then
			costGoldCount = maxGoldLen
		end
		return costGoldCount
	end
	return 1
end

function acSuperEquipOffVoApi:getXiTuNum()
	local vo = self:getAcVo()
	if vo and vo.costXiTuArr then
		local costXiTuCount = self:getXiTuCount()
		local maxXiTuLen = SizeOfTable(vo.costXiTuArr)
		if costXiTuCount > maxXiTuLen then
			costXiTuCount = maxXiTuLen
		end
		return costXiTuCount
	end
	return 1
end

function acSuperEquipOffVoApi:getGoldCount()
	local vo = self:getAcVo()
	if vo and vo.costGoldCount then
		return vo.costGoldCount+1
	end
end 

function acSuperEquipOffVoApi:getXiTuCount()
	local vo = self:getAcVo()
	if vo and vo.costXiTuCount then
		return vo.costXiTuCount+1
	end
end 