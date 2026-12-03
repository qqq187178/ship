acDresshatVo=activityVo:new()
function acDresshatVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acDresshatVo:updateSpecialData(data)
    if data~=nil then
        -- print_r(data,"acDresshatVo")

        if data.rewardTb and data.rewardTb.shopList then -- 商店信息
            self.shopList = data.rewardTb.shopList
        end

        if data.rewardTb and data.rewardTb.gift then -- 全服积分奖励
            self.gift = data.rewardTb.gift
        end 

        if data.rewardTb and data.rewardTb.pool then -- 捐献奖池
            self.pool = data.rewardTb.pool
        end

        if data.rewardTb and data.rewardTb.recharge then -- 累计充值达到X钻时奖励（循环）
            self.recharge = data.rewardTb.recharge
        end

        if data.rewardTb and data.rewardTb.fbreward then -- fb分享奖励
            self.fbreward = data.rewardTb.fbreward
        end

        if data.levelLimit then -- 进入等级
            self.levelLimit = data.levelLimit
        end

        if data.supportNeed then -- 积分需求
            self.supportNeed = data.supportNeed
        end

        if data.rechargeNum then -- 充值额度
            self.rechargeNum = data.rechargeNum
        end

        if data.singleNeed then -- 三种积分需求(三个进度条)
            self.singleNeed = data.singleNeed
        end

        if data.getScore then -- 三种道具积分提供比例
            self.getScore = data.getScore
        end

        -------------------------------------------

        if data.shop then -- 商店领取状态
            self.shop = data.shop
        end

        if data.c1 then --道具1使用数量
            self.c1 = data.c1
        end
        if data.c2 then --道具2使用数量
            self.c2 = data.c2
        end
        if data.c3 then --道具3使用数量
            self.c3 = data.c3
        end

        if data.gn then --累计充值可领奖次数
            self.gn = data.gn
        end

        if data.dresshat_a1 then --道具1数量
            self.dresshat_a1 = data.dresshat_a1
        end
        if data.dresshat_a2 then --道具2数量
            self.dresshat_a2 = data.dresshat_a2
        end
        if data.dresshat_a3 then --道具3数量
            self.dresshat_a3 = data.dresshat_a3
        end

        if data.alldresshat_a1 then --全服道具1使用数量
            self.alldresshat_a1 = data.alldresshat_a1
        end
        if data.alldresshat_a2 then --全服道具2使用数量
            self.alldresshat_a2 = data.alldresshat_a2
        end
        if data.alldresshat_a3 then --全服道具3使用数量
            self.alldresshat_a3 = data.alldresshat_a3
        end

        if data.s then --全服积分1
            self.s = data.s
        end
        if data.fb then --facebook分享标识 1为已分享
            self.fb = data.fb
        end

        if data.giftlog then --全服奖励领取状态 1为已领取
            self.giftlog = data.giftlog
        end

        if data.gem then --累计充值数量
            self.gem = data.gem
        end

        if data.rate then --全服完成百分比
            if self.singleNeed and self.singleNeed[1] then -- 三种积分需求(三个进度条)
                self.rate = math.floor((self.alldresshat_a1+self.alldresshat_a2+self.alldresshat_a3)/(self.singleNeed[1]+self.singleNeed[2]+self.singleNeed[3])*10000)/10000
            else
                self.rate = data.rate
            end
        end

        if data.appear then --外观展现（1-爱尔兰节日版，2-国内清明节版）
            self.appear = data.appear
        end
    end
end

function acDresshatVo:resetData()
end