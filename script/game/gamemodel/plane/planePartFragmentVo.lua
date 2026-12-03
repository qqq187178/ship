--战机控制室零件碎片
planePartFragmentVo={}

function planePartFragmentVo:new(id)
	local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.id=id
    nc.num=0
	return nc
end

function planePartFragmentVo:getId()
	return self.id
end

function planePartFragmentVo:setNum(num)
	if num and type(num) == "number" then
		self.num = num
	end
end

function planePartFragmentVo:getNum()
	return self.num
end

function planePartFragmentVo:getName()
	return planeOverLoadVoApi:getPartFragmentNameById(self.id)
end

function planePartFragmentVo:getCfg()
	return planeOverLoadVoApi:getPartFragmentCfgById(self.id)
end

function planePartFragmentVo:getComponentPartId()
	local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(self.id)
	return partFragmentCfg.component
end

function planePartFragmentVo:getIcon(clickCallBack)
	return planeOverLoadVoApi:getPartFragmentIcon(self.id,self.num,clickCallBack)
end

function planePartFragmentVo:checkIfCanCompose()
	local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(self.id)
	if self.num >= partFragmentCfg.needNum then
		return true
	end
	return false
end

function planePartFragmentVo:getComposeCost()
	local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(self.id)
	return partFragmentCfg.needNum
end

--零件碎片类型
function planePartFragmentVo:getType()
	return planeOverLoadVoApi:getPartTypeById(self:getComponentPartId())
end

--零件碎片品质
function planePartFragmentVo:getColor()
	return planeOverLoadVoApi:getPartColorById(self:getComponentPartId())
end

function planePartFragmentVo:getDecomposExp()
	local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(self.id)
	return math.floor(partFragmentCfg.decompose * planeOverLoadVoApi:getDecomposExpBack())
end

function planePartFragmentVo:getDecomposReward()
	local expBack = self:getDecomposExp()
	return {overload={exp=expBack}}
end

--零件碎片的属性
function planePartFragmentVo:getPartAddAtt()
	local attTb = {}
	local partCfg = planeOverLoadVoApi:getPartCfgById(self:getComponentPartId())
	if partCfg then
		attTb[partCfg.attType] = partCfg.att
	end
	return attTb
end
