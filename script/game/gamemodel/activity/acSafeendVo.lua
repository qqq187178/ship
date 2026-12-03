acSafeendVo = activityVo:new()

function acSafeendVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acSafeendVo:updateSpecialData(data)
	if data~=nil then
        print_r(data,"acSafeendVo")

        if data.rewardTb and data.rewardTb.taskList then -- 任务信息
            self.taskList = data.rewardTb.taskList
        end

        if data.rewardTb and data.rewardTb.taskExtra then -- 
            self.taskExtra = data.rewardTb.taskExtra
        end

        if data.rewardTb and data.rewardTb.pool then -- 
            self.pool = data.rewardTb.pool
        end

        if data.cost1 then -- 单抽花费
            self.cost1 = data.cost1
        end

        if data.cost2 then -- 多抽花费
            self.cost2 = data.cost2
        end

        if data.task then
            self.task = data.task
        end

        if data.t then
            self.t = data.t
        end
    end
end