acJjsjsVo = activityVo:new()

function acJjsjsVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJjsjsVo:updateSpecialData(data)
    if data.cfg then
        require "luascript/script/config/gameconfig/jjsjsCfg"
        self.acCfg = jjsjsCfg["cfg"..data.cfg]
    end
    if data.c then
        self.lqTimes = data.c
    end
    if data.v then
        self.charged = data.v
    end
    if data.v1 then
        self.maxCharge = data.v1
    end
    if data.dd then
        self.dl = data.dd
    end
    if data.p1 then
        self.p1 = data.p1
    end
    if data.co then
        self.choose = data.co
    end
    if data.vs then
        self.unlock = data.vs
    end
    if data.f then
        self.free = data.f
    end
    if data.sad then
        self.bdTimes = data.sad
    end
    if data.r then
        self.received = data.r
    end
end