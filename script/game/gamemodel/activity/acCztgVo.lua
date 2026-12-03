acCztgVo = activityVo:new()
function acCztgVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acCztgVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acCztgVo")
        
        -- 是否包含军团页签（1-包含，2-不包含）
        if data.aliExist then
            self.aliExist = data.aliExist
        end
        
        -- 充值人数分组
        if data.playerNum then
            self.playerNum = data.playerNum
        end
        
        -- 军团累计充值档位
        if data.rechargeNum then
            self.rechargeNum = data.rechargeNum
        end
        
        --全服团购人数分档奖励（奖励都是一次性的，每日重置，注意每个组里的任务除了本身的限制外，还需要本组第一个任务完成（其实可以理解为按顺序解锁，只有前一个任务为已领取/可完成状态下，下一个任务才能被完成，不过注意玩家领取与否并不影响任务是否能完成）
        if data.rewardTb and data.rewardTb.list1 then
            self.list1 = data.rewardTb.list1
        end
        
        --军团累计重置分档奖励（奖励都是一次性的，每日重置，注意每个组里的任务除了本身的限制外，还需要本组第一个任务完成（其实可以理解为按顺序解锁，只有前一个任务为已领取/可完成状态下，下一个任务才能被完成，不过注意玩家领取与否并不影响任务是否能完成）
        if data.rewardTb and data.rewardTb.list2 then
            self.list2 = data.rewardTb.list2
        end
        
        ------------------------------------------
        --第几天
        if data.t then
            self.t = data.t
        end

        -- 军团累计充值
        if data.legion then
            self.legion = data.legion
        end
        
        -- --军团
        if data.atask then --0未完成1已完成2以领取
            self.atask = data.atask
        end 

        -- --个人充值数量
        if data.gems then
            self.gems = data.gems
        end 

        -- --全服充值人数
        if data.pnum then
            self.pnum = data.pnum
        end 

        -- -- 全服
        if data.stask then --0未完成1已完成2以领取
            self.stask = data.stask
        end 

         --当天初始时间
        if data.time then
            self.time = data.time
        end
    end
end

function acCztgVo:resetData()
    self.v = 0
end
