clickRecordVo={}
function clickRecordVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function clickRecordVo:initWithData(id,type,name,x,y)
	self.id=id
	self.type=type
	self.name=name
	self.x=x
	self.y=y
end