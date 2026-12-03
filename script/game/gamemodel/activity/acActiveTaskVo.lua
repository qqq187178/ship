acActiveTaskVo = activityVo:new()

function acActiveTaskVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/activeTaskCfg"
    return nc
end

function acActiveTaskVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = activeTaskCfg["cfg"..data.cfg]
            if not self.acCfg then
                self.acCfg = activeTaskCfg["cfg1"]
            end
            self.appear = self.acCfg.appear
        end
        if data.task then
            self.task1 = data.task[1]
            self.task2 = data.task[2]
        end

    end
end