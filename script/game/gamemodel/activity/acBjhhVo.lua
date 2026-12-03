-- 活动 保驾护航
acBjhhVo = activityVo:new()

function acBjhhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/bjhhCfg"
    return nc
end

function acBjhhVo:updateSpecialData(data)
    if data.cfg then
        self.version = data.cfg
        self.acCfg = bjhhCfg["cfg"..data.cfg]
        self.appear = 1
    end
end