platWarPointDetailVo={}
function platWarPointDetailVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

-- noWinner：type==2时用于判断是否已出战斗结果，未出结果不显示此条
function platWarPointDetailVo:initWithData(type,time,message,color,roundId)
	self.type=type
	self.time=time or 0
	self.message=message or ""
	self.color=color or G_ColorGreen
	self.roundId = roundId
end