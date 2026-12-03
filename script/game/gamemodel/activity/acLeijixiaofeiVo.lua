acLeijixiaofeiVo=activityVo:new()
function acLeijixiaofeiVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acLeijixiaofeiVo:updateSpecialData(data) 
	if data~=nil then
    	if data.rn then
    		self.score = data.rn-- 总消费值
    	end
    	if data.v then
		self.lastTime = data.v
    	end 
        if data.rk then 
            self.isReceive = data.rk-- 排行榜奖励是否领取
        end 
        if data.costLimit then
            self.scoreLimit=data.costLimit
        end
        if data.rankReward then
            self.rankReward=data.rankReward
        end
        if data.reward then
            self.reward=data.reward
        end
        if data.r then
            self.drawList = data.r-- 普通档次奖励领取信息
        end
        if data.cost then
            self.cost = data.cost
        end
        if data.listLimit then
            self.listLimit = data.listLimit
        end

    end
end