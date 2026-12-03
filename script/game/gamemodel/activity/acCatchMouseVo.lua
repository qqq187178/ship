acCatchMouseVo=activityVo:new()
function acCatchMouseVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acCatchMouseVo:updateSpecialData(data)
    if data~=nil then
    	if data.cfg then
    		require "luascript/script/config/gameconfig/catchmouseCfg"
            self.version=data.cfg
            local cfg = catchmouseCfg["cfg"..self.version]
            self.tasks=cfg.taskList
            self.rodeData = cfg.r
            self.taData = cfg.t
            self.startPoint=cfg.startPoint
            self.endPoint=cfg.endPoint
            self.speed=1
            self.dealy=cfg.miceSpace
            self.cost1=cfg.cost1
            self.cost2=cfg.cost2
            self.showList=cfg.showList
            self.flickTb=cfg.flash
            self.mouseHpTb=cfg.balls
            self.taPosTb=cfg.towers
            self.attNumTb=cfg.attack
            self.taCostTb=cfg.towerCost
            self.allAttNum=cfg.allAttNum
            self.taskExtra=cfg.taskExtra
    	end

        if data.task then
            self.taskList={}
            for k,v in pairs(data.task) do
                local taskInfo=self:getTaskInfo(self.tasks,v)
                table.insert(self.taskList, taskInfo)
            end
        end

        if data.extranum then
            self.taskDrawNum=data.extranum
        end
        
    end
end

function acCatchMouseVo:getTaskInfo(taskCfg,taskInfo)
    local taskData={}
    for k,v in pairs(taskCfg) do
        if v.index==taskInfo.index then
            taskData.index=v.index
            taskData.type=v.type
            taskData.price=taskInfo.con--完成条件
            taskData.reward=v.reward
            taskData.state=taskInfo.r--0未完成,1可领取 2 已领取
            taskData.curPro=taskInfo.p--进度 1,2,3
            taskData.maxPro=v.maxNum
            taskData.curNum=taskInfo.cur
        end
    end
    return taskData
end