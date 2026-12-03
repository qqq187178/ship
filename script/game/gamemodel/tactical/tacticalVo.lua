--战术组件之组件位
tacticalVo={}
function tacticalVo:new(tPos)
    local nc={
        pos = tPos,--组件位的位置
	    level=0,--初始等级为0
	    star=0,--初始星级为0
	    rank=0,--初始0星0阶
	    chipTb = {0,0,0},--该组件位上的芯片集合
	    zjtzLv = 0, --组件拓展等级
	    zjtzQuality = 0, --组件拓展品质
	    zjtzStar = 0,
	    zjtzTb = {}, --镶嵌的增幅器
	    zjtzIdx = 0,
	}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function tacticalVo:initWithData(data)
	self.level=tonumber(data[1]) or 0
	self.star=tonumber(data[2]) or 0
	self.rank=tonumber(data[3]) or 0
	self.chipTb=data[4] or {0,0,0}
	self.zjtzLv = tonumber(data[5]) or 0 --组件拓展等级
    self.zjtzIdx = tonumber(data[6]) or 0 --组件拓展索引，对应的配置rankup字段
    if self.zjtzIdx>0 then
    	local cfg = componentUpCfg.rankup[self.zjtzIdx]
    	self.zjtzQuality = cfg.rank
    	self.zjtzStar = cfg.star
    end
    self.zjtzTb = data[7] or {} --镶嵌的增幅器
    
end

function tacticalVo:getZjtzLv()
	return self.zjtzLv
end

function tacticalVo:getZjtzIdx()
	return self.zjtzIdx
end

function tacticalVo:getZjtzStar()
	return self.zjtzStar
end

function tacticalVo:getZjtzQuality()
	return self.zjtzQuality
end

function tacticalVo:getZjtzTb()
	return self.zjtzTb
end

function tacticalVo:getLevel()
	return self.level
end

function tacticalVo:getStar()
	return self.star
end

function tacticalVo:getRank()
	return self.rank
end

function tacticalVo:getChipTb()
	return self.chipTb
end

function tacticalVo:setChipTb(chipTb)
	if chipTb then
		self.chipTb = chipTb
	end
end

function tacticalVo:getChipByIndex(chipIndex)
	return self.chipTb[chipIndex]
end

function tacticalVo:setChipByIndex(chipIndex,chipId)
	self.chipTb[chipIndex] = chipId
end

--获得强度
function tacticalVo:getStrong()
	return tacticalVoApi:getStrongByLvStarRank(self.level,self.star,self.rank)
end

--是否所有的芯片都已达到最大品质
function tacticalVo:checkIfAllChipMaxQuality()
	local maxQuality = tacticalVoApi:getMaxQuality()
	for i=1,3 do
		local chipId = self.chipTb[i]
		if chipId == 0 then
			return false
		else
			local chipCfg = tacticalVoApi:getChipCfgById(chipId)
			if chipCfg == nil or chipCfg.color < maxQuality then
				return false
			end
		end
	end
	return true
end


