dailyAnswerVo=dailyActivityVo:new()

function dailyAnswerVo:new(type)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.type=type
    return nc
end

function dailyAnswerVo:dispose()
	dailyAnswerVoApi:clear()
end

function dailyAnswerVo:updateData(data)
    if data[1] then
      self.st = data[1]
    end
    if data[2] then
        self.et = data[2]
    end
end