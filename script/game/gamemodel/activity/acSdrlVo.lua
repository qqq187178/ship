acSdrlVo = activityVo:new()
function acSdrlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acSdrlVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acSdrlVo")
        
        --限制等级
        if data.limitLevel then
            self.levelLimit = data.limitLevel
        end
        
        --圣诞币
        if data.needItem then
            for k, v in pairs(data.needItem) do
                self.needItem = Split(k, "_")[2] -- 签到获得物品
                self.signGet = v -- 签到获得数量
                break
            end
        end
        
        --补签消耗
        if data.supplement then
            self.supplement = data.supplement
        end
        
        --每日购买日历奖品限制次数
        if data.limitNum then
            self.limitNum = data.limitNum
        end
        
        --日历开启消耗圣诞币数量
        if data.calendarCost then
            self.calendarCost = data.calendarCost
        end
        
        --fa:打海盗,pe:打矿点,cn:打关卡,pp:打玩家
        if data.rewardTb and data.rewardTb.taskLib then
            self.taskLib = data.rewardTb.taskLib
        end
        
        if data.rewardTb and data.rewardTb.taskList then
            self.taskList = data.rewardTb.taskList
        end
        
        -- 进度奖励
        if data.rewardTb and data.rewardTb.scheduleReward then
            self.scheduleReward = data.rewardTb.scheduleReward
        end
        
        --日历奖励
        --pj:配件,fj:飞机,jz:矩阵,zj:战舰,wq:异星武器,kj:异星科技,cj:超级武器
        if data.rewardTb and data.rewardTb.calendarReward then
            self.calendarReward = data.rewardTb.calendarReward
        end
        
        --dh:兑换x次,xf:累计消费x钻,zc:正常,没有限制
        if data.rewardTb and data.rewardTb.shop then
            self.shop = data.rewardTb.shop
        end
        
        --连抽次数
        if data.conNum then
            self.conNum = data.conNum
        end
        ------------------------------------------
        --第一页签到 0未签到，1已签到
        if data.signin then
            self.signin = data.signin
        end
        
        -- "tasks":[
        -- [            --任务1
        --     1,       --随机任务ID
        --     0       --获得道具次数
        -- ],
        -- [
        --     4,
        --     0
        -- ],
        -- [             --购买任务
        --     0,
        --     0       --购买次数
        -- ],
        -- [            --消费任务
        --     0,      --累计消费金币
        --     0       --领奖次数
        -- ]
        if data.tasks then
            self.tasks = data.tasks
        end
        
        -- 第二页兑换信息列表(补签不会修改这个列表)
        if data.exc then
            self.exc = data.exc
        end
        
        --商店已经购买数量
        if data.bnum then
            self.bnum = data.bnum
        end
        
        --第二页已兑换天数
        if data.c then
            self.c = data.c
        end
        
        --补兑换天数 
        if data.v then
            self.v = data.v
        end
        
        --当天初始时间
        if data.t then
            self.t = data.t
        end
        
        --兑换进度 -- 0未完成 1 完成 2 以领取
        if data.boxs then
            self.boxs = data.boxs
        end

        -- 已消费钻石
        if data.gems then
            self.gems = data.gems
        end
        if(self.gems==nil)then self.gems = 0 end
    end
end

function acSdrlVo:resetData()
    self.v = 0
end
