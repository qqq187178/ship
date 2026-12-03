acXhlbVo = activityVo:new()
function acXhlbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xhlbCfg"
    return nc
end

function acXhlbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xhlbCfg["cfg"..data.cfg]
        end

        if data.buy then
            self.buy=data.buy--购买的总次数
        end
        if data.times then
            self.times=data.times--分别购买的次数
        end
        if data.gems then
            self.gems=data.gems--累计充值/消费的钻石
        end
        if data.free then
            self.free=data.free
        end
        
    end
end
