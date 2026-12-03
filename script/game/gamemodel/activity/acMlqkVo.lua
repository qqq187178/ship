acMlqkVo = activityVo:new()

function acMlqkVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

--解析来自服务器的活动配置数据
function acMlqkVo:updateSpecialData(data)
	if data.rewardTb then
        self.shopList=data.rewardTb.shopList
        self.taskList=data.rewardTb.taskList
    end
    if data.discount then
        self.discount=data.discount
    end
    if data.energyNeed then
        self.energyNeed=data.energyNeed
    end
    if data.energy then
        self.energy=data.energy
    end
    if data.bnum then
        self.bnum=data.bnum
    end
    if data.task then
        self.task=data.task
    end
    if data.rebate then
        self.rebate=data.rebate
    end
    
end