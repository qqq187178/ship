-- 活动 幸运密码
acXymmVo = activityVo:new()

function acXymmVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    nc.doubleCardNumber = nil -- 双倍卡牌数字
    
    require "luascript/script/config/gameconfig/xymmCfg"
    return nc
end

function acXymmVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = xymmCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
            self.appear = self.acCfg.appear
        end
        if data.linfo then
            self.linfo = data.linfo
            if self.linfo == nil or next(self.linfo) == nil then
                self:setDoubleCardNumber(nil)
            end
        end
        if data.f then
            self.free = data.f 
        end
        if data.ln then
            self.luckyNum = data.ln 
        end
        if data.ts then
            self.time = data.ts 
        end
    end
end

function acXymmVo:linfoReset()
    self.linfo = {}
    self:setDoubleCardNumber(nil)
end

function acXymmVo:setDoubleCardNumber(value)
    self.doubleCardNumber = value
end

function acXymmVo:getDoubleCardNumber()
    return self.doubleCardNumber
end
