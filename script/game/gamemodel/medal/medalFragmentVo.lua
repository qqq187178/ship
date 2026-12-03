--指挥官勋章碎片
medalFragmentVo={}
function medalFragmentVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function medalFragmentVo:initWithData(fId,fNum)
	self.id=fId or 0 				--碎片对应指挥官勋章配置ID
	self.num=tonumber(fNum)			--指挥官勋章碎片数量,number
end

function medalFragmentVo:getCfg()
	local cfg = medalVoApi:getMedalFragmentCfgByType(self.id)
	return cfg
end

function medalFragmentVo:getNum()
	return self.num
end

function medalFragmentVo:getIdToNumber()
	return tonumber(string.sub(self.id,3))
end

function medalFragmentVo:getCfgQuality()
    local cfg = medalVoApi:getMedalFragmentCfgByType(self.id)
	if cfg and cfg.quality then
		return cfg.quality
	end
	return nil
end

function medalFragmentVo:getId()
	return self.id
end
