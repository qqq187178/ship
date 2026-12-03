acQbqqVo = activityVo:new()

function acQbqqVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/qbqqCfg"
    return nc
end

function acQbqqVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = qbqqCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if self.acCfg then
            --local rd = FormatItem(self.acCfg.activeProp)
            local max = 2--SizeOfTable(rd)
             for k = 1, max do
                local fkey = string.format("p%d", k)
                if data[fkey] then
                    self[fkey] = data[fkey]
                end
            end
        end

        if data.t and data.t > 0 then -- 当天的临晨时间戳跨天清除数据
            self.lastTime=data.t
        end
      
        if (data.task) then         
            self.task = data.task
        end
        
        if (self.rl == nil) then           -- -- 翻牌信息  -- 0 未翻
            self.rl = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
        end

        if (data.rl) then           -- -- 翻牌信息  -- 0 未翻
            self.rl = data.rl
        end

        if (data.p) then           -- 积分
            self.p = data.p
        end

        if (self.bl) == nil then          -- 每日钻石购买最大数量
            self.bl = 0
        end

        if (data.bl) then              -- 每日钻石购买最大数量
            self.bl = data.bl
        end

        if (self.s) == nil then            -- 使用使用道具开启本轮 1开启 成功后重置为 0
            self.s = 0
        end

        if (data.s) then                   -- 成功后重置为 0
            self.s = data.s
        end

        if (self.r) == nil then            --- 本轮次数
            self.r = 0
        end

        if (data.r) then                   --- 本轮次数
            self.r = data.r
        end

        if (data.rank) then                   --- 本轮次数
            self.rank = data.rank
        end
       
        if (data.task) then                --任务
            self.task = data.task
        end
    end
end


