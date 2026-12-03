acHappydayVo=activityVo:new()
function acHappydayVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acHappydayVo:updateSpecialData(data)
    if data~=nil then
        -- print_r(data,"acHappydayVo")
        if data.cfg then -- 商店信息
            self.version = data.cfg
        end
        if data.rewardTb and data.rewardTb.shopList then -- 商店信息
            self.shopList = data.rewardTb.shopList
        end

        if data.rewardTb and data.rewardTb.basePool then -- 商店信息
            self.basePool = data.rewardTb.basePool
        end

        if data.rewardTb and data.rewardTb.pool then -- 商店信息
            self.pool = data.rewardTb.pool
        end

        if data.cost1 then -- 单抽
            self.cost1 = data.cost1
        end

        if data.cost2 then -- 多抽
            self.cost2 = data.cost2
        end

        if data.s1 then -- 代币1
            self.s1 = data.s1
        end

        if data.s2 then -- 代币2
            self.s2 = data.s2
        end

        if data.s3 then -- 代币3
            self.s3 = data.s3
        end
        
        if data.shop then -- 商店每项已购买数量
            self.shop = data.shop
        end
        
        if data.t then -- 抽奖时间戳
            self.t = data.t
        end
    end
end

function acHappydayVo:resetData()
    self.v = 0
end
