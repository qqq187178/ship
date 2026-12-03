acCwzsVo = activityVo:new()

function acCwzsVo:new()
    local nc = {}
    setmetatable(nc, self)
    nc.task = {} -- 每日任务完成度和领奖状态集合
    nc.list = {} -- 每日任务时间戳
    self.__index = self
    require "luascript/script/config/gameconfig/cwzsCfg"
    return nc
end

function acCwzsVo:updateSpecialData(data)
    if data ~= nil then
        -- 数据结构
        if data.cfg then
            if not self.acCfg then
                self.acCfg = cwzsCfg["cfg" .. data.cfg]
            end
            self.version = data.cfg
            self.appear = self.acCfg.version
        end

        if (self.q) == nil then           
            self.q = 1
        end

        local max = 2 
        for k = 1, max do
            local fkey = string.format("p%d", k)
            if data[fkey] then
                self[fkey] = data[fkey]
            end
        end

        if data.task and type(data.task) == "table" then -- 日常任务
            self.task = data.task
        end

        if data.list and type(data.list) == "table" then -- 船坞任务
            self.list = data.list
        end

        if data.q then
            self.q = data.q
        end
    end
end
