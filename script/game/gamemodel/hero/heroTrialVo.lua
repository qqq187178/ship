heroTrialVo={}
function heroTrialVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--task 任务列表数据 "h29_1", taskData 选中的任务数据
function heroTrialVo:initWithData(taskId,task,taskData)
	-- 英雄的等级,英雄的等级点数,英雄的品阶，英雄的技能 ,防守标识
	self.tid=taskId --任务ID
	--配置
	if task then
		local taskArr = Split(task,"_")
		self.hid=tostring(taskArr[1]) --任务对应的将领id 
	    self.color=tonumber(taskArr[2]) --任务的品阶
	end

    --数据
    if taskData then
		self.tState = tonumber(taskData.stat) --任务的当前状态(未完成1   已过期3   已完成2)
	    self.startTs=taskData.ts --任务的开始时间(任务的接受时间)
	    self.endTs=taskData.expireTs --任务的过期时间
	    self.tPointx = taskData.x--任务点的坐标
	    self.tPointy = taskData.y

	    self.currentLife=taskData.hp --任务点的剩余生命值
	    self.totalLife=taskData.maxHp --任务点的总生命值
	    self.rewardGet={0,0,0} --成功击杀任务点后奖励的获取状态{{已领取/未领取},{}}
	    if taskData.r  and type(taskData.r) == "table" then
	    	for i=1,SizeOfTable(taskData.r) do
	    		if tonumber(taskData.r[i]) > 0 then
	    			self.rewardGet[i] = tonumber(taskData.r[i])
	    		end
	    	end
	    end
	    self.level = taskData.lv
	end
end