acLjczsjbVo=activityVo:new()
function acLjczsjbVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.steps = {}

	return nc
end

function acLjczsjbVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acLjczsjbVo")
        
        if data.rewardTb and data.rewardTb.step1 then 
            self.steps[1] = data.rewardTb.step1
        end

        if data.rewardTb and data.rewardTb.step2 then 
            self.steps[2] = data.rewardTb.step2
        end

        if data.rewardTb and data.rewardTb.step3 then 
            self.steps[3] = data.rewardTb.step3
        end
        
        if data.days then -- 持续天数
            self.days = data.days
        end
        -------------------------------------------
        if data.chargeInfo then -- 充值信息
            self.chargeInfo = data.chargeInfo
        end

        if data.giftlog then -- 领取情况
            self.giftlog = data.giftlog
        end
    end
end

function acLjczsjbVo:resetData()
    self.v = 0
end