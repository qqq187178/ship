-- 活动 仿生聚能炉
acFsjnlVo = activityVo:new()

function acFsjnlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fsjnlCfg"
    return nc
end

function acFsjnlVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = fsjnlCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end
        if data.a1 then
            self.a1 = data.a1 
        end
        if data.a2 then
            self.a2 = data.a2 
        end
        if data.a3 then
            self.a3 = data.a3 
        end
        if data.task then
            self.task = data.task 
        end
        if data.c then
            self.rechargeRwdNum = data.c 
        end
        if data.t then
            self.free = data.t 
        end
        if data.v then
            self.buyNum = data.v 
        end
        if data.r then
            self.taskFlag = data.r
        end
        if data.rank then
            self.rankRwdFlag = data.rank
        end
    end
end
