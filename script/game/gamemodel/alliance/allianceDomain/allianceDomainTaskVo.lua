--公海领地任务
allianceDomainTaskVo={}
function allianceDomainTaskVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function allianceDomainTaskVo:initWithData(type,sid,sIndex,num,cNum,isReward)
	self.type=tonumber(type)--任务类型（1个人 或 2军团）
	self.sid=tonumber(sid)
	self.sIndex= tonumber(sIndex)
	
	self.num=tonumber(num)--allianceDomainVoApi:getTaskCfgNum(self.type,self.sid,self.sIndex)--
	self.cNum=cNum
	self.isReward = isReward
end
function allianceDomainTaskVo:checkIfFinished()
	if type(self.cNum) == "table" then
      local total = 0
        for k,v in pairs(self.cNum) do
       	    total = total + v
        end
        return total >= self.num
	end
	return self.cNum >= self.num
end

function allianceDomainTaskVo:setIsRelease(isRelease)
	self.isRelease=isRelease
end

function allianceDomainTaskVo:getIsRelease()
	local resetTs = allianceDomainVoApi:getTaskResetTs()
	local publicTs = allianceDomainVoApi:getTaskPublicTs()
    if (base.serverTime > resetTs and base.serverTime < publicTs) and (self.isRelease and self.isRelease == 0) then
        return false
    end
    return true
end

