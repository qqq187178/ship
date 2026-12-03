--玩家自己每一轮的送花记录
platWarBetVo={}

function platWarBetVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function platWarBetVo:init(data)
	self.roundID=data[1]		--献花的轮次ID
	self.battleID=data[2]		--献花的场次ID
	self.playerID=data[3]		--投注的选手ID
	self.ratioIdx=data[4]		--投注的比例 2:1 3:0
	self.hasGet=data[5]	or 0	--是否已经领取
	self.platId=data[6]			--平台id
end