--指挥官勋章
medalVo={}
function medalVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function medalVo:initWithData(mID,param)
	self.id=mID or 0 				    --指挥官勋章唯一ID
	self.mtype=param[1]					--指挥官勋章配置ID，是哪种指挥官勋章
	self.lv=tonumber(param[2])			--指挥官勋章等级,number
	self.rank=tonumber(param[3])        --突破等级,number
end

function medalVo:getCfg()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	return cfg
end

function medalVo:getAttType()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.attType then
		return cfg.attType
	end
	return nil
end

function medalVo:getCfgPos()
    local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.part then
		return cfg.part
	end
	return nil
end

function medalVo:getCfgSuitType()
    local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.suitType then
		return cfg.suitType
	end
	return nil
end

function medalVo:getCfgQuality()
    local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.quality then
		return cfg.quality
	end
	return nil
end
function medalVo:getCfgMaxLevel()
    local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.maxLevel then
		return cfg.maxLevel
	end
	return nil
end

function medalVo:getBreakCost()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.btCost then
		local costTb = cfg.btCost[math.min(self.rank+1,SizeOfTable(cfg.btCost))]
		return {badge=costTb}
	end
	return nil
end

function medalVo:getCfgId()
	return self.mtype
end

function medalVo:getCfgIdToNumber()
	return tonumber(string.sub(self.mtype,3))
end

function medalVo:getLevel()
	return self.lv
end

function medalVo:getRank()
	return self.rank
end

--当前勋章是否已装配
function medalVo:checkIfPosed()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.part then
		local medalId = medalVoApi:getMedalIDByPos(cfg.part)
		if medalId and medalId ~= 0 and medalId == self.id then
			return true
		end
	end
	return false
end

--是否可以突破
function medalVo:checkIfCanEvolution()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.btLevel then
		local num = 0--可突破次数
		for i=1,SizeOfTable(cfg.btLevel) do
			if self.lv >= cfg.btLevel[i] then
				num = num + 1
			end
		end
		if self.rank < num then
			return true
		end
	end
	return false
end

--是否已经达到最大等级/满级
function medalVo:checkIfToTopLvAndRank()
	if self:checkIfToMaxLv() == true and self:checkIfToMaxRank() == true then
		return true
	end
	return false
end

--是否已经达到最大等级/满级
function medalVo:checkIfToMaxLv()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.maxLevel and self.lv >= cfg.maxLevel then
		return true
	end
	return false
end


--是否已经突破最大等级
function medalVo:checkIfToMaxRank()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg and cfg.btLevel and self.rank >= SizeOfTable(cfg.btLevel) then
		return true
	end
	return false
end

function medalVo:getAttDefault()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	return cfg.att
end

function medalVo:getAtt()
	return medalVoApi:getMedalAttByLvAndRank(self.mtype, self.lv, self.rank)
end

function medalVo:getNextLvNeedExp()
	return medalVoApi:getNextLvNeedExp(self:getCfgQuality(),self.lv+1)
end

--获得该勋章最大可升级次数
function medalVo:getMaxUpgradeTimes()
	local cfg = medalVoApi:getMedalCfgByType(self.mtype)
	if cfg then
		local quality = cfg.quality
		local exp = medalVoApi:getTotalExp()
		local maxLv = cfg.maxLevel

		if self.rank < SizeOfTable(cfg.btLevel) then
			local nextBreakLv = cfg.btLevel[self.rank+1]--下一次突破等级
			maxLv = math.min(maxLv,nextBreakLv)
		end
		
		if maxLv > 0 and self.lv < maxLv then
			local needExp = 0
			local maxUpgrade = maxLv - self.lv
			local enoughtLv = 0
			for i=1,maxUpgrade do
				needExp = needExp + medalVoApi:getNextLvNeedExp(quality,self.lv+i)
				if exp >= needExp then
					enoughtLv = i
				else
					break
				end
			end
			return math.min(5,enoughtLv)
		end
	end
	return 0	
end

function medalVo:getStrong()
	return medalVoApi:getMedalStrong(self.mtype, self.lv, self.rank)
end

