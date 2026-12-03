acMedalVo=activityVo:new()
function acMedalVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acMedalVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acMedalVo")
        
        if data.rewardTb and data.rewardTb.changeList then -- 商店信息
            self.changeList = data.rewardTb.changeList
        end

        if data.num then -- 活动期间每天兑换次数
            self.num = data.num
        end

        if data.discount then --活动期间折扣
            self.discount = data.discount
        end
    end
end

function acMedalVo:resetData()
    self.v = 0
end