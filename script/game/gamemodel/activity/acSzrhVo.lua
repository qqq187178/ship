acSzrhVo = activityVo:new()

function acSzrhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/szrhCfg"
    return nc
end

function acSzrhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = szrhCfg["cfg"..data.cfg]
        end
        if data.p1 then
            self.p1 = data.p1
        elseif self.p1 == nil then
            self.p1 = 0
        end
        if data.p2 then
            self.p2 = data.p2
        elseif self.p2 == nil then
            self.p2 = 0
        end
        if data.jd then
            self.gotjd = data.jd
        elseif self.gotjd == nil then
            self.gotjd = 0
        end
        if data.r then
            self.rankGot = data.r
        elseif self.rankGot == nil then
            self.rankGot = 0
        end
        if data.c then
            if G_getWeeTs(base.serverTime) ~= G_getWeeTs(data.t) then--跨天
                self.buyTimes = 0
            else
                self.buyTimes = data.c
            end
        elseif self.buyTimes == nil then
            self.buyTimes = 0
        end
        if data.n then
            self.jd = data.n
        elseif self.jd == nil then
            self.jd = 0
        end
        if data.p then
            self.score = data.p
        elseif self.score == nil then
            self.score = 0
        end
    end
end