xxlVo=commonDialog:new()

function xxlVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.type="xxl"
    return nc
end

function xxlVo:updateData(data)
end

function xxlVo:canReward()
    return false
end




