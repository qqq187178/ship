-- 活动 火炮行军
acHpxjVo = activityVo:new()

function acHpxjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.curGrid = 0

    require "luascript/script/config/gameconfig/hpxjCfg"
    return nc
end

function acHpxjVo:updateSpecialData(data)
    if data then

        if data.cfg then
            self.acCfg = hpxjCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.task then -- 任务数据
            self.task = data.task
        end
        
        if data.ep then -- 当前能量
            self.energy = data.ep 
        end

        if data.eps then -- 能量状态，1=过载
            self.energyStatus = data.eps 
        end

        if data.p then -- 当前所在格子
            self.curGrid = (data.h or 0) * (#self.acCfg.boxList) + data.p
        end

        if data.p1 then -- 消耗道具数量
            self.p1 = data.p1 
        end
    end
end

function acHpxjVo:resetTask()
    self.task = {}
end


