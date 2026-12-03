acHeartVo=activityVo:new()
function acHeartVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acHeartVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acHeartVo")
        
        if data.cost1 then -- 单抽
            self.cost1 = data.cost1
        end

        if data.cost2 then -- 多抽
            self.cost2 = data.cost2
        end

        if data.rewardTb and data.rewardTb.pool then -- 商店信息
            self.pool = data.rewardTb.pool
        end

        if data.post then -- 翻牌信息
            self.post = data.post
        end

        if data.rewardLimit then -- 多抽
            self.rewardLimit = data.rewardLimit
        end

        if data.count then -- 已经领取大奖数量
            self.count = data.count
        end

        if data.t then -- 抽奖时间戳
            self.t = data.t
        end
    end
end

function acHeartVo:resetData()
    self.v = 0
end