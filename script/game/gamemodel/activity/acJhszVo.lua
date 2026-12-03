-- 活动 进化骰子
acJhszVo = activityVo:new()

function acJhszVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jhszCfg"
    return nc
end

function acJhszVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = jhszCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end
        if data.a1 then
            self.a1 = data.a1 
        end
        if data.lc then
            self.lotteryNum = data.lc 
        end
        if data.dicen then
            self.dicen = data.dicen 
        end
        if data.point then
            self.point = data.point 
        end
        if data.free then
            self.free = data.free 
        end
        if data.dim then
            self.recharge = data.dim 
        end
        if data.ly then
            self.lotteryRange = data.ly 
        end
        if data.store then
            self.shopFlag = data.store
        end
        if data.rw then
            self.rankRwdFlag = data.rw
        end
    end
end
