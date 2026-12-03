acQmqgVo = activityVo:new()

function acQmqgVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acQmqgVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            require "luascript/script/config/gameconfig/qmqgCfg"
            self.acCfg = qmqgCfg["cfg"..data.cfg]
        end
        if data.buy then
            self.hasCz = data.buy>0
        end
        if data.bagLimit then
            self.curNum = data.bagLimit
        end
        if data.bagCount then
            self.bagCount = data.bagCount
        end
        if data.task then
            self.taskList = data.task
        end
    end
end