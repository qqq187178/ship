rankVo={}
function rankVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function rankVo:initWithData(uid,name,level,crank,value,fc,pic,rank,aName)
	self.uid=uid
	self.nickname=name
	self.level=level
	self.cRank=crank
    self.value=value
    self.fc=fc
    self.pic=pic
    self.rank=rank--军衔
    self.aName=aName
end