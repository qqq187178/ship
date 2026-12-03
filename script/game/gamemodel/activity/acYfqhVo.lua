acYfqhVo = activityVo:new()

function acYfqhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yfqhCfg"
    return nc
end

function acYfqhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = yfqhCfg["cfg"..data.cfg]
            self.appear = self.acCfg.version
        end

        if data.r then --奖励领取情况
            self.r = data.r
        end

        if data.u then --钻石奖励是否解锁
            self.u = data.u
        end

        if data.ch then --直购奖励是否解锁
            self.ch = data.ch
        end

        if data.exp then --进度
            self.exp = data.exp
        end

        if data.item then --道具数量
            for key, value in pairs(data.item) do
                self.item = value
            end
        end

        if data.task then --任务
            self.task = data.task
        end

    end
end