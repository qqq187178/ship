acHqwyVo = activityVo:new()
function acHqwyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hqwyCfg"
    return nc
end

function acHqwyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = hqwyCfg["cfg"..data.cfg]
        end

        if data.score then
            self.score=data.score--兑换积分
        end
        if data.gold then
            self.gold=data.gold--累计消费
        end
        if data.exchange then
            self.exchange=data.exchange--兑换次数
        end
        if data.gems then
            self.gems=data.gems--累计充值
        end
        if data.tasks then
            self.tasks=data.tasks
        end
        
    end
end