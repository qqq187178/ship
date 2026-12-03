-- 狂暴海兽 
acKbhsVo = activityVo:new()

function acKbhsVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acKbhsVo:updateSpecialData(data)
    if data.cfg then
        self.version = data.cfg
        self.acCfg = nil -- 没有配置
        self.appear = 1
    end
end