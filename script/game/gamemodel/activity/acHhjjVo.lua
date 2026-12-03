acHhjjVo = activityVo:new()

function acHhjjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hhjjCfg"
    return nc
end

function acHhjjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.cfgVersion = data.cfg
            self.acCfg = hhjjCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.gems then
            self.gems=data.gems -- 已充值钻石数
        end

        if data.get then
            self.get=data.get -- {{{},{}},{{},{]}}} [是否领取 0未领取 1已领取, 1奖励选择]
        end

        if data.unlock then
            self.unlock=data.unlock -- 0未解锁 1已解锁
        end

    end
end