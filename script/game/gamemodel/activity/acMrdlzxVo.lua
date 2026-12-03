acMrdlzxVo = activityVo:new()

function acMrdlzxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/mrdlzxCfg"
    return nc
end

function acMrdlzxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = mrdlzxCfg["cfg"..data.cfg]
        end

        if data.s then  --各天选取奖励以及领取的情况
            self.s = data.s
        end

        if data.day then  --当前展示第几个宝箱
            self.day = data.day
            if self.day > 7 then
                self.day = 7
            end
        end

    end
end