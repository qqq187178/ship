acAliencampsiteVo=activityVo:new()
function acAliencampsiteVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acAliencampsiteVo:updateSpecialData(data)
    if data~=nil then
        if data.cost1 then
            self.cost1=data.cost1
        end
        if data.cost2 then
            self.cost2=data.cost2
        end
        if data.showList then
            self.showList=data.showList
        end
        if data.taskList then
            self.taskList=data.taskList
        end
        if data.flash then
            self.flickTb=data.flash
        end
        if data.tk then
            self.tk=data.tk
        end
        if data.cfg then
            self.cfg=data.cfg
        end
    end
end

function acAliencampsiteVo:clear()
    self.tk={}
end

function acAliencampsiteVo:getTaskInfo()
    local taskInfo={}
    for k,v in pairs(self.taskList or {}) do
        local taskData={}
        taskData.index=v.index
        taskData.type=v.type
        taskData.reward=v.reward
        taskData.maxNum=v.num
        taskData.state=0
        taskData.curNum=0
        for m,n in pairs(self.tk or {}) do
            if v.index==n.index then
                taskData.state=n.r--0未完成,1可领取 2 已领取
                taskData.curNum=n.cur
            end
        end
        table.insert(taskInfo,taskData)
    end
    return taskInfo
end