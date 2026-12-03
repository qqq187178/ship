acAlientaskVo=activityVo:new()

function acAlientaskVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acAlientaskVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/alientask"
            self.version=data.cfg
            local cfg = alientask["cfg"..self.version]
            self.tasks=cfg.taskList
            self.showList=cfg.showList
        end
        if data.extranum then
            self.taskDrawNum=data.extranum
        end
        if data.task then
            self.taskList={}
            for k,v in pairs(data.task) do
                local taskInfo=self:getTaskInfo(self.tasks,v)
                table.insert(self.taskList, taskInfo)
            end
        end
    end
end

function acAlientaskVo:getTaskInfo(taskCfg,taskInfo)
    local taskData={}
    for k,v in pairs(taskCfg) do
        if v.index==taskInfo.index then
            taskData.index=v.index
            taskData.type=v.type
            taskData.priceTb=taskInfo.con--完成条件
            taskData.reward=v.reward
            taskData.state=taskInfo.r--0未完成,1可领取 2 已领取
            taskData.curPro=taskInfo.p--进度 1,2,3
            taskData.maxPro=v.maxNum
            taskData.curNum=taskInfo.cur
        end
    end
    return taskData
end