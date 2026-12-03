acAiyfVo = activityVo:new()

function acAiyfVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/aiyfCfg"
    return nc
end

function acAiyfVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = aiyfCfg["cfg"..data.cfg]
        end

        if data.task then
            self.taskTb = data.task
        end

        --累计充值钻石数
        if data.gems then
            self.gemsNum = data.gems
        end
    end
end