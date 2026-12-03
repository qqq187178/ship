friendMailVo={}
function friendMailVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function friendMailVo:initWithData(param)
    self.uid = param.uid
    self.nickname = param.nickname
    self.fc = tonumber(param.fc)
    self.rank = param.rank
    self.level = param.level
    self.pic = param.pic
end