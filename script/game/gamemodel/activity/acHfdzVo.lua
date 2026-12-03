acHfdzVo = activityVo:new()

function acHfdzVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	return nc
end

--解析来自服务器的活动配置数据
function acHfdzVo:updateSpecialData(data)
	if data.task then
		self.task=data.task
	end
	if data.rewardTb then
		self.taskList=data.rewardTb.taskList
		self.rank=data.rewardTb.rank
		self.shareReward=data.rewardTb.shareReward
	end
	if data.bn then
		self.bn=data.bn
	end
	if data.ascore then
		self.ascore=data.ascore
	end
	if data.arank then
		self.arank=data.arank
	end
	if data.currank then
		self.currank=math.max(0,data.currank)
	end
	if data.task then
		self.task=data.task
	end
	if data.section then
		self.section=data.section
	end
	if data.a1 then
		self.a1=data.a1
	end
	if data.a2 then
		self.a2=data.a2
	end
	if data.scoreLimit then
		self.scoreLimit=data.scoreLimit
	end
end
