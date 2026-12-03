enemyVo={}
function enemyVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--place 地点 {x,y}
function enemyVo:initWithData(islandType,level,place,time,attackerName,isdeadfight)
	self.islandType=islandType
    self.level=level
	self.place=place
	self.time=time
	self.attackerName=attackerName
    self.isdeadfight=isdeadfight
end