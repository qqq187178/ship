acSctjgiftVo=activityVo:new()
function acSctjgiftVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acSctjgiftVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acSctjgiftVo")
        
        if data.rewardTb and data.rewardTb.gift then -- 配置
            self.gift = data.rewardTb.gift
        end

        if data.show then -- 需要显示 其他值 不显示
            self.show = data.show
        end

        if data.gid then -- 礼包id(下标)
            self.gid = data.gid
        end

        if data.ch then ---当前礼包已充值钻石
            self.ch = data.ch
        end

        if data.r then ---0不能领取 1可领取 2已领取
            self.r = data.r
        end

        if data.ct then --创建礼包时间
            self.ct = data.ct
        end
    end
end

function acSctjgiftVo:resetData()
    self.v = 0
end