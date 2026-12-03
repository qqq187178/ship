acShcjVo = activityVo:new()
function acShcjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/shcjCfg"
    return nc
end

function acShcjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.acCfg = shcjCfg["cfg"..data.cfg]
        end
        if data.p1 then
            self.p1 = data.p1
        elseif self.p1 == nil then
            self.p1 = 0
        end
        if data.lc then
            self.curCz = data.lc[1]
            self.gotTimes = data.lc[2]
        elseif self.curCz == nil or self.gotTimes == nil then
            self.curCz = 0
            self.gotTimes = 0
        end
        if data.task then
            self.task = data.task
        elseif self.task == nil then
            self.task = {}
        end
        if data.rf then
            self.buyFlag = data.rf
        elseif self.buyFlag == nil then
            self.buyFlag = 0
        end
    end
end