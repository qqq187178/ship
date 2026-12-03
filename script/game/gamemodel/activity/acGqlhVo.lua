acGqlhVo=activityVo:new()
function acGqlhVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acGqlhVo:updateSpecialData(data)
    if data~=nil then
        -- print_r(data,"acGqlhVo")

        if data.cfg and data.cfg > 2 then
            self.appear = 2
        end

        if data.showList then -- 奖励展示
            self.showList = data.showList
        end
        if(self.showList==nil)then self.showList={0} end

        if data.cost1 then -- 单抽花费
            self.cost1 = data.cost1
        end
        if(self.cost1==nil)then self.cost1=0 end

        if data.cost2 then -- 多抽花费
            self.cost2 = data.cost2
        end
        if(self.cost2==nil)then self.cost2=0 end

        if data.shopList then -- 商店
            self.shopList = data.shopList
        end
        if(self.shopList==nil)then self.shopList={0} end

        if data.reward then -- 全服奖励
            self.reward = data.reward
        end
        if(self.reward==nil)then self.reward={0} end

        if data.s then -- 积分
            self.s = data.s
        end
        if(self.s==nil)then self.s=0 end

        if data.grlist then -- 全服奖励状态 0未领取 1已领取   
            self.grlist = data.grlist
        end
        if(self.grlist==nil)then self.grlist={0} end

        if data.shop then -- 商店已兑换次数列表
            self.shop = data.shop
        end
        if(self.shop==nil)then self.shop={0} end

        if data.goldballs then -- 全服金球出现次数
            self.goldballs = data.goldballs
        end
        if(self.goldballs==nil)then self.goldballs=0 end

        if data.v then -- 
            self.v = data.v
        end
        if(self.v==nil)then self.v=0 end

        if data.t then -- 抽奖时间戳
            self.t = data.t
        end
        if(self.t==nil)then self.t=0 end

        -- --test data
        -- self.goldballs=math.random(501)
        -- self.grlist={1,0,0,0,0}
    end
end

function acGqlhVo:resetData()
    self.v = 0
end