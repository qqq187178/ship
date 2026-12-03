acLjmxVo = activityVo:new()

function acLjmxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/ljmxCfg"
    return nc
end

function acLjmxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = ljmxCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if (data.cd) then  -- 当前第几天
            self.cd = data.cd
        end

        if (data.b) then         --//大奖  0:未领奖  1:已领奖 
            self.b = data.b
        end

        if (data.task) then      --[1]任务进度 [2] 0:未领奖 1:已领奖
            self.task = data.task
        end
    end
end


