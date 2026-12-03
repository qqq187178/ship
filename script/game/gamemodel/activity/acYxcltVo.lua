acYxcltVo = activityVo:new()
function acYxcltVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acYxcltVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acYxcltVo")
        
        if data.rewardTb and data.rewardTb.taskList then --任务列表
            self.taskList = data.rewardTb.taskList
        end
        
        if data.rewardTb and data.rewardTb.pool1 then --普通奖池
            self.pool1 = data.rewardTb.pool1
        end
        
        if data.rewardTb and data.rewardTb.pool2 then --大奖奖池
            self.pool2 = data.rewardTb.pool2
        end
        
        if data.cost1 then ---单抽消耗
            self.cost1 = data.cost1
        end
        
        if data.cost2 then ---X连消耗
            self.cost2 = data.cost2
        end
        
        if data.costMul then ---第二个按钮为X连抽
            self.costMul = data.costMul
        end
        
        if data.giftMul then ---中间乘数（前端展示用）
            self.giftMul = data.giftMul
        end
        ------------------------------------------
        if data.t then
            self.t = data.t
        end
        
        if data.ct then
            self.ct = data.ct
        end
        
        if data.times then -- 抽到第几个奖励
            self.times = data.times
        end
        
        if data.task then -- 任务 第一个数是完成的数量  第二个数 0未完成,1已完成,2 已领取
            self.task = data.task
        end
        
        if data.rd then -- 历史获得奖励
            self.rd = data.rd
        end
        -- if(self.rd == nil)then self.rd = {} end
        -- local isComplete = true
        -- for k, v in pairs(self.rd) do
        --     if(type(v) ~= "table")then
        --         isComplete = false
        --     end
        -- end
        -- if(isComplete)then
        --     self.rd = {}
        -- end
    end
end

function acYxcltVo:resetData()
    self.v = 0
end
