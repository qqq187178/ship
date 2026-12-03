sioFightVo={}
function sioFightVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function sioFightVo:initData()
    self.fightState=0 -- 0暂停 1运行
end

function sioFightVo:pause()
    self.fightState=0
end

function sioFightVo:start()
    self.fightState=1
end

function sioFightVo:isRuning()
    return self.fightState==1
end
