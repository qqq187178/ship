acNqctVo = activityVo:new()

function acNqctVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/nqctCfg"
    return nc
end

function acNqctVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = nqctCfg["cfg"..data.cfg]
        end

        if data.r then -- 奖励领取状态
            self.r = data.r
        end

        if data.u then -- 特别奖励解锁状态
            self.u = data.u
        end

        if data.ch then -- 直购奖励解锁状态
            self.ch = data.ch
        end

        if data.exp then -- 总经验值
            self.exp = data.exp
        end
    end
end