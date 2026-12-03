acFlzkVo = activityVo:new()

function acFlzkVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/flzkCfg"
    return nc
end

function acFlzkVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = flzkCfg["cfg"..data.cfg]
        end

        if data.task then --任务数据
            self.task = data.task
        end

        if data.freenum then -- 免费次数
            self.freenum = data.freenum
        end

        if data.pool then -- 奖池
            self.pool = data.pool
        end

        if data.deadline then -- 本轮商品过期时间
            self.deadline = data.deadline
        end

        if data.item and data.item.flzk_p1 then -- 抽奖券数量
            self.flzk_p1 = data.item.flzk_p1
        end

        if data.prop then -- 本轮奖品
            self.prop = data.prop
        end
    end
end
