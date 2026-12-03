acXpgglVo = activityVo:new()

function acXpgglVo:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xpgglCfg"
    return nc
end

function acXpgglVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = xpgglCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.c then
            self.core = data.c
        end

        if data.v then
            self.buyT = data.v
        end

        if data.shop then
            self.shopList = data.shop
        end

        if data.b then
            self.buyLog = data.b
        else
            self.buyLog = nil
        end

        if data.t then
            self.rewardPro = data.t
        end

        if data.jd then
            self.rewardLog = data.jd
        end

        if data.a1 then
            self.a1 = data.a1
        end

        if data.f then
            self.freeFlag = data.f
        end
    end
end

function acXpgglVo:overDayFunc()
    self.fFlag = 0
end