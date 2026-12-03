acHundredactiveVo = activityVo:new()

function acHundredactiveVo:new( )
	local nc = {}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acHundredactiveVo:updateSpecialData( data )
	
	if self.version==nil then 
		self.version = data.version
	end

	if data.reward then
		self.rewardCfg = data.reward--配置
	end

	if data.v then
		self.value = data.v -- 当前全服总资源量
	end

	if data.ct then
		self.get = data.ct-- 每个档次购买的个数
	end

end