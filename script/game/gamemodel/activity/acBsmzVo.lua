acBsmzVo = activityVo:new()

function acBsmzVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acBsmzVo:updateSpecialData(data)
	if data.cost1 then
		self.cost1=data.cost1
	end
	if data.cost2 then
		self.cost2=data.cost2
	end
	if data.score then
		self.jf=data.score
	end
	if data.section then
		self.section=data.section
	end
	if data.rLimit then
		self.rLimit=data.rLimit--排行榜上榜限制
	end
	if data.extraLimit then
		self.extraLimit=data.extraLimit--前三名额外奖励积分需求
	end
	if data.rewardTb then
		self.rankReward=data.rewardTb.rank
		self.exRank=data.rewardTb.exRank--排行榜额外奖励
		self.showList1=data.rewardTb.basePool
		self.showList2=data.rewardTb.pool
		-- self.showList3=data.rewardTb.pool
	end
	if data.currank then
		self.currank=data.currank--自己当前排名 如果等于-1 表示未上榜
	end
	if data.list then
		self.ranklist=data.list
	end
	if data.r then
		self.isDraw=data.r---0未领取  1已领取
	end
	if data.exlog then
		self.exlog=data.exlog
	end
end