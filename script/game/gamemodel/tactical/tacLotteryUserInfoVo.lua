--战术组件军团内成员的探宝信息
tacLotteryUserInfoVo={}
function tacLotteryUserInfoVo:new()
    local nc={
	}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function tacLotteryUserInfoVo:initWithData(data)
	if data then
		self.uid = tonumber(data.uid)
		self.name= data.name
		self.tId = data.troopid
		self.taskId = data.tid--探宝任务id
	    self.st = tonumber(data.st)--开始
	    self.et = tonumber(data.et)--结束
	    self.helpNum = tonumber(data.xnum)
	    self.helper = data.helper--{{uid,name,pic,tid,tnum}}
	    self.taskInfo = data.taskinfo--任务信息{完美匹配id,需要部队数量}
	end
end

function tacLotteryUserInfoVo:getTaskId()
	return self.taskId
end

function tacLotteryUserInfoVo:getShipId()
	return self.tId
end

function tacLotteryUserInfoVo:getPerfectId()
	if self.taskInfo then
		return self.taskInfo[1]
	end
	return 0
end

function tacLotteryUserInfoVo:getShipNum()
	if self.taskInfo then
		return self.taskInfo[2]
	end
	return 0
end

function tacLotteryUserInfoVo:getShipNumForHelp()
	return math.floor(self:getShipNum() * tacticalVoApi:getHelpNeedTroopNum())
end

function tacLotteryUserInfoVo:getTaskQuality()
	if self.taskInfo then
		return tacticalVoApi:getTaskQualityByTankNum(self.taskInfo[2])
	end
	return nil
end

function tacLotteryUserInfoVo:IsExpired()
	if self.st and self.et and base.serverTime >= self.st and base.serverTime <= self.et then
		return false
	end
	return true
end

function tacLotteryUserInfoVo:getHelperNum()
	if self.helper then
		local num = 0
		for k,v in pairs(self.helper) do
			if v then
				num = num + 1
			end
		end
		return num
	end
	return self.helpNum or 0
end

function tacLotteryUserInfoVo:getStStr()
	if self.st then
		return G_getDateStr(self.st)
	end
	return ""
end

--添加协助者
function tacLotteryUserInfoVo:addHelper(uid,name,pic,tid,tnum)
	if self.helper then
		local max = tacticalVoApi:getHelpPlaceCfg()
		for i=1,max do
			if self.helper[i] == nil then
				self.helper[i] = {uid,name,pic,tid,tnum}
				if self.helpNum then
	                self.helpNum = self.helpNum + 1
	            end
				break
			end
		end
	end
end

--协助者取消协助
function tacLotteryUserInfoVo:removeHelper(uid)
	if self.helper then
		for k,v in pairs(self.helper) do
			if v and v[1] == uid then
                self.helper[k] = nil
                if self.helpNum and self.helpNum > 0 then
	                self.helpNum = self.helpNum - 1
	            end
                break
			end
		end
	end
end

--当前玩家是否协助过
function tacLotteryUserInfoVo:checkIfHelped()
	local helped = false
    for k,v in pairs(self.helper) do
        if v and v[1] == playerVoApi:getUid() then
            helped = true
            break
        end
    end
    return helped
end


