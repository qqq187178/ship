-- 超级装备的数据模型
superEquipVo={}

function superEquipVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--eId 装备Id,eNum 装备数量
-- isNew 新数据结构
function superEquipVo:initWithData(eId,eNum,isNew,newData)
	self.id = eId
	self.num = eNum

	self.isNew = isNew
	if isNew==true and newData then
		self.key = newData[1]
		self.riseStar = newData[2]
		self.orangeKey = newData[3]
	end
end

--装备总数量
function superEquipVo:getEquipNum()
	return self.num
end

--装备出征数量
function superEquipVo:getEquipBattleNum()
	return superEquipVoApi:getBattleNumById(self.id)
end

--装备装配到大师上的数量
function superEquipVo:getMasterEquipNum()
	return superEquipVoApi:getMasterEquipNumById(self.id)
end

--装备未出征且未装配的数量
function superEquipVo:getFreeNum()
	local battleNum = self:getEquipBattleNum()
    local masterNum =  self:getMasterEquipNum()
    if self.num > battleNum + masterNum then
    	return self.num - (battleNum + masterNum)
    end
    return 0
end

function superEquipVo:addNum(eNum)
	if self.num == nil then
		self.num = eNum
	else
		self.num = self.num + eNum
	end
end



