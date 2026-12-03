-- 繁荣度的模块
boomVo={

curBoom = 0, -- 当前繁荣度
maxBoom = 0, -- 当前繁荣度最大值
updateTime = 0, -- 更新时间

} 

function boomVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function boomVo:initWithData(data)
  
    self.curBoom = data.boom==nil and 0 or tonumber(data.boom)

    self.maxBoom = data.boom_max==nil and 0 or tonumber(data.boom_max)

    self.updateTime = data.boom_ts==nil and 0 or tonumber(data.boom_ts)

    print("init boom",self.curBoom,self.maxBoom,self.updateTime)
end

function boomVo:setLastUpdateTime(t)
    self.updateTime = t
end

function boomVo:getLastUpdateTime()
    if self.updateTime ~= nil then
        return self.updateTime
    end
    return -1
end

