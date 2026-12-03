acDjjyVo = activityVo:new()
function acDjjyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acDjjyVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acDjjyVo")
        
        if data.rewardTb and data.rewardTb.taskList then -- 任务（标识，参数，奖励）
            self.taskList = data.rewardTb.taskList
        end
        
        if data.rewardTb and data.rewardTb.gift then -- 分数奖励
            self.gift = data.rewardTb.gift
        end
        
        if data.days then --充值天数
            self.days = data.days
        end
        
        if data.rechargeMax then -- 每天充值礼上限（前端展示用）
            self.rechargeMax = data.rechargeMax
        end

        if data.scoreNeed then -- 积分领取礼包
            self.scoreNeed = data.scoreNeed
        end
        
        --------------------------------------
        if data.r then ----各天充值领取奖励记录 ---下标对应奖励下标
            self.r = data.r
        end

        if data.score then ---当前积分
            self.score = data.score
        end

        if data.sr then ----积分领取奖励记录 ---0未领取 1已领取
            self.sr = data.sr
        end

        if data.ch then -----各天充值
            self.ch = data.ch
        end
    end
end

function acDjjyVo:resetData()
    self.v = 0
end
