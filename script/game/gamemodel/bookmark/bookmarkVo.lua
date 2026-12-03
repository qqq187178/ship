bookmarkVo={}
function bookmarkVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function bookmarkVo:initWithData(id,type,name,x,y)
	self.id=id
	self.sortId = 0
	if self.id and tonumber(self.id) then
		self.sortId = tonumber(self.id)
	end
	self.type=type
	self.name=name
	self.x=x
	self.y=y
end