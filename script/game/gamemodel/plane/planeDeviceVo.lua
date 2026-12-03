--战机控制室过载装置
planeDeviceVo={}

function planeDeviceVo:new(id)
	local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.id=id--后端拼成的 g11_1 ,g11配置id 1强化等级
    nc.num=0--总数量
    nc.lock=false--是否锁定
	return nc
end

function planeDeviceVo:initWithData(pData)
	if pData then
		self.num = pData[1] or 0
		self.lock = (pData[2] and pData[2] == 1) and true or false--是否锁定  0 未锁定 1 锁定
	end
	self.cfgId=Split(self.id,"_")[1]
    self.rank=tonumber(Split(self.id,"_")[2])
    local deviceCfg = planeOverLoadVoApi:getDeviceCfgById(self.cfgId)
	self.type = deviceCfg.type
	self.scoreGet = deviceCfg.scoreGet[self.rank+1]
    self.attType = string.sub(self.cfgId,1,-2)--不用中间数字表示 是因为存储时字符串更好用
	self.color = planeOverLoadVoApi:getDeviceColorById(self.cfgId)
end

function planeDeviceVo:getId()
	return self.id
end

function planeDeviceVo:getRank()
	return self.rank
end

function planeDeviceVo:getNum()
	return self.num
end

function planeDeviceVo:isLock()
	return self.lock
end

function planeDeviceVo:getCfgId()
	return self.cfgId
end

function planeDeviceVo:getType()
	return self.type
end

function planeDeviceVo:getScoreGet()
	return self.scoreGet
end

--属性类型  相同属性类型的装置代表属性类型attType相同
--装置孔不能装配同属性类型的装置
function planeDeviceVo:getAttType()
	return self.attType
end

function planeDeviceVo:getColor()
	return self.color
end

function planeDeviceVo:setNum(num)
	if num and type(num) == "number" then
		self.num = num
	end
end

function planeDeviceVo:getName()
	return getlocal("plane2_deviceName_quality"..self:getColor())..getlocal("plane2_deviceName_"..self:getAttType())
end

function planeDeviceVo:getIcon(clickCallBack)
	return planeOverLoadVoApi:getDeviceIcon(self.cfgId,self.rank,nil,clickCallBack)
end

--装置的属性
function planeDeviceVo:getAddAtt(nextRank)--, guozaiUp)
	-- local guozaiUp=guozaiUp or 0
    local attTb = {}
    local deviceCfg = planeOverLoadVoApi:getDeviceCfgById(self.cfgId)
	if deviceCfg then
        --基础
		local baseValue = deviceCfg.att
		if nextRank == true and self.rank < planeOverLoadVoApi:getMaxEnhance() then
			baseValue = baseValue + deviceCfg.enhanceUp[self.rank + 1]
		else
			if self.rank > 0 then
				baseValue = baseValue + deviceCfg.enhanceUp[self.rank] -- *(1+guozaiUp) 测试说先不更
			end
		end
		attTb[deviceCfg.attType] = baseValue
	end
    return attTb
end

function planeDeviceVo:getStrong(nextRank)
	return math.ceil(planeOverLoadVoApi:getStrongByAttTb(self:getAddAtt(nextRank)))
end

function planeDeviceVo:checkIfCanUpRank()
	if self.rank < planeOverLoadVoApi:getMaxEnhance() then
		return 1
	end
	return 0 --已强化至最大等级
end

--需要先判断（checkIfCanUpRank）再获取（getUpRankCost）
function planeDeviceVo:getUpRankCostExp(upRank)
	if upRank == nil then
		upRank = 1
	end
	local deviceCfg = planeOverLoadVoApi:getDeviceCfgById(self.cfgId)
	local maxRank = planeOverLoadVoApi:getMaxEnhance()
	local upCost = 0
	for i=self.rank+upRank,self.rank+1,-1 do
		if i <= maxRank then
			upCost = upCost + deviceCfg.scoreNeed[i]
	    end
	end
    return upCost
end

--升级到最大等级所需要的经验
function planeDeviceVo:getUpMaxRankCostExp()
	local maxRank = planeOverLoadVoApi:getMaxEnhance()
	if self.rank < maxRank then
		local deviceCfg = planeOverLoadVoApi:getDeviceCfgById(self.cfgId)
		local maxRank = planeOverLoadVoApi:getMaxEnhance()
		local upCost = 0
		for i=maxRank,self.rank+1,-1 do
			upCost = upCost + deviceCfg.scoreNeed[i]
		end
	    return upCost
	end
	return 0
end

--所选经验可以强化多少级
function planeDeviceVo:getUpRankByExp(selectExp)
	local maxRank = planeOverLoadVoApi:getMaxEnhance()
	if self.rank < maxRank then
		local deviceCfg = planeOverLoadVoApi:getDeviceCfgById(self.cfgId)
		local upRank = 0
	    for i=self.rank+1,maxRank do
	        if selectExp >= deviceCfg.scoreNeed[i] then
	        	selectExp = selectExp - deviceCfg.scoreNeed[i]
	        	upRank = i - self.rank
	        else
	        	break
	        end
	    end
	    return upRank,maxRank
	end
	return 0,maxRank
end

