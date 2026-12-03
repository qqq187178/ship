acJnttVo = activityVo:new()

function acJnttVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jnttCfg"
    return nc
end

function acJnttVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jnttCfg["cfg"..data.cfg]
        end

        if data.b then -- 宝箱已领取次数
            self.b = data.b
        end

        if data.s then -- 积分值
            self.s = data.s
        end

        if data.task then -- 任务
            self.task = data.task
        end

        if data.buyflag then
            self.buyed = data.buyflag > 0
        end

    end
end