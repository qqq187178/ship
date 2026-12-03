--战术组件探宝奖励
tacLotteryRewardVo={}
function tacLotteryRewardVo:new()
    local nc={
	}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function tacLotteryRewardVo:initWithData(id,data)
	if data then
		self.id = id
		self.step = data[1]--第几段探宝
	    self.ts = data[2]--奖励发放时间
	    if data[3] then
	    	self.up = data[3][1]--收益率(基础上提升的百分比+运气提升)
		    self.luck = data[3][2]--运气字段(随机出额外奖励的比例，tag：1-还好，2-不错，3-牛逼，4-碉堡了)
		    self.pool = data[3][3]--额外奖励奖池暂时不用（tag：1-还好，2-不错，3-牛逼，4-碉堡了）
		    --data[3][4]额外奖池中获得的奖励（服务端的格式）
		    self.reward = data[3][5]--{tac={{exp=100,index=1},{r1=10,index=2}}},--获得奖励
		end
		self.taskInfo = data[4]
	end
end

function tacLotteryRewardVo:getId()
	return self.id
end

function tacLotteryRewardVo:getReward()
	local baseRe = tacticalVoApi:getLotteryBaseReward()

	-- --b51刺激探宝基础奖励提升x%（增加类）
    local buffNum=G_addBuff("b51") or 0

	if self.up and self.up > 0 then
		for k,v in pairs(baseRe) do
			baseRe[k].num = math.ceil(v.num * (1 + self.up + buffNum))
		end
	end

    if self.reward then--奖池中的额外奖励
		local extra = FormatItem(self.reward)
		for k,v in pairs(extra) do
	    	if v and v.num > 0 then
	    		local had = false
	            for kk,vv in pairs(baseRe) do
					if vv and vv.type == v.type and vv.key == v.key then
						baseRe[kk].num = vv.num + v.num
						had = true
						break
					end
				end
				if had == false then
					table.insert(baseRe,v)
				end
	    	end
	    end
	end

	local addPoint = tacticalVoApi:getLotteryAcPointReward()
	table.insert(baseRe,addPoint[1])
	
	return baseRe
end

function tacLotteryRewardVo:IsExpired()
	if self.ts and self.ts + 86400 * 3 > base.serverTime then
		return false
	end
	return true
end

function tacLotteryRewardVo:getTaskQuality()
	if self.taskInfo then
		return tacticalVoApi:getTaskQualityByTankNum(self.taskInfo[2])
	end
	return 1
end



