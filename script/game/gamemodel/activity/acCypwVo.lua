acCypwVo = activityVo:new()

function acCypwVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/cypwCfg"
    return nc
end

function acCypwVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = cypwCfg["cfg"..data.cfg]
        end

        if data.last then
            self.last = data.last
        end
        --任务
        if data.task then
            self.taskTb = data.task
        end

        --飞行高度
        if data.cypw_p1 then
            self.prop1Num = data.cypw_p1
        end

        --抵扣卷
        if data.cypw_p2 then
            self.prop2Num = data.cypw_p2
        end

        --商店已购买次数
        if data.s then
            self.shopBuyTb = data.s
        end
    end
end