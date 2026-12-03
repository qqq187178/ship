acJjhdVo=activityVo:new()
function acJjhdVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acJjhdVo:updateSpecialData(data)
    if data~=nil then
        --print_r(data,"acJjhdVo")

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

        if data.extraScore then -- 特殊目标额外分数
            self.extraScore = data.extraScore
        end
        if(self.extraScore==nil)then self.extraScore=0 end

        if data.shop then -- 商店已兑换次数列表
            self.shop = data.shop
        end
        if(self.shop==nil)then self.shop={0} end

        if data.t then -- 抽奖时间戳
            self.t = data.t
        end
        if(self.t==nil)then self.t=0 end

        if data.s then -- 积分
            self.s = data.s
        end
        if(self.s==nil)then self.s=0 end

        if data.sp then -- 特殊船
            self.sp = data.sp
        end
        if(self.sp==nil)then self.sp=0 end

        if data.flash then -- 闪光
            self.flash = data.flash
        end
        if(self.flash==nil)then self.flash={0} end

        -- --test data
        -- self.goldballs=math.random(501)
        -- self.grlist={1,0,0,0,0}
    end
end

function acJjhdVo:resetData()
    self.v = 0
end
