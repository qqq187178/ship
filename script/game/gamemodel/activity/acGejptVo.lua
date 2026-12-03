acGejptVo = activityVo:new()

function acGejptVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acGejptVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acGejptVo")
        
        if data.appear then -- 外观展现（1-感恩节，2-冬日）
            self.appear = data.appear
        end
        
        if data.partnerLimit then -- 投放战友数量限制
            self.partnerLimit = data.partnerLimit
        end
        
        if data.poolLevel then -- 正常奖池启用等级限制（小于这个等级的启用p0）
            self.poolLevel = data.poolLevel
        end
        
        if data.giftLimit then -- 拼图奖励领取上限(完成拼图)
            self.giftLimit = data.giftLimit
        end
        
        if data.pNum then -- 奖池循环（第N个玩家，将启用（mod(N,pNum)+1)的奖池）
            self.pNum = data.pNum
        end
        
        if data.puzzleItem then -- 拼图道具
            self.puzzleItem = data.puzzleItem
        end
        
        if data.getScore then -- 扔入一个道具获得的积分数
            self.getScore = data.getScore
        end
        
        if data.costScore then -- 兑换一个道具需要的积分数
            self.costScore = data.costScore
        end
        
        if data.gemCost then -- 钻石购买价格
            self.gemCost = data.gemCost
        end
        
        if data.scoreItem then -- 积分道具
            self.scoreItem = data.scoreItem
        end
        
        if data.rewardTb and data.rewardTb.puzzleGift then --拼图奖励
            self.puzzleGift = data.rewardTb.puzzleGift
        end
        
        --签到任务（num：第N天。这里需要特殊处理逻辑：玩家每天只能完成/领取一个奖励，奖励领取按照顺序领取。）
        --情况1：玩家第一天登录，没有领取奖励，第二天可以领取的也只有第一个奖励。
        --情况2：玩家之前没有登录，第二/三天登录领取的也是第一个奖励。
        --puzzleNum：送的拼图数量，送几个在玩家对应的奖池随机几次。
        if data.rewardTb and data.rewardTb.signList then
            self.signList = data.rewardTb.signList
        end
        
        --第二页签任务（num：数量需求，limit：限制次数，每日重置，r:奖励）
        --puzzleNum：送的拼图数量，送几个在玩家对应的奖池随机几次。
        if data.rewardTb and data.rewardTb.taskList1 then
            self.taskList1 = data.rewardTb.taskList1
        end
        
        --第三页签任务（num：数量需求，limit：限制次数，每日重置，r:奖励）
        --puzzleNum：送的拼图数量，送几个在玩家对应的奖池随机几次。
        if data.rewardTb and data.rewardTb.taskList2 then
            self.taskList2 = data.rewardTb.taskList2
        end
        ---------------------------------------------------
        if data.t then --
            self.t = data.t
        end
        
        if data.exflag~=nil then --false不能向军团碎片库存中投放碎片
            self.exflag = data.exflag
        end
        
        if data.snt then --签到零点时间 判断当天是否签到过
            self.snt = data.snt
        end
        
        if data.sign then ---签到记录 --下标对应第几次 0未签到 1已签
            self.sign = data.sign
        end
        
        if data.sn then ---累计签到次数
            self.sn = data.sn
        end
        
        --拼图碎片
        if(self.gejptNums==nil) then self.gejptNums = {} end
        for i = 1, 6 do
            if(data["gejpt_a"..i])then
                self.gejptNums[i] = data["gejpt_a"..i]
            end
        end

        if data.pscore then --当前积分
            self.pscore = data.pscore
        end

        ---taskList1下面的任务列表
        -- [-----任务下标
        --   0,----当前任务进度
        --   0,----当前可领取的任务数量
        --   0 ----已领取任务次数 可判断是否完成今日上限
        -- ],
        if data.tk1 then
            self.tk1 = data.tk1
        end

        if data.tk2 then
            self.tk2 = data.tk2
        end

        -----军团中个碎片库存量
        if data.astore then
            self.astore = data.astore
        end
        -- if(self.astore==nil or next(self.astore)==nil)then self.astore={0,0,0,0,0,0,} end

        -----已经领取的次数
        if data.gLimit then
            self.gLimit = data.gLimit
        end
    end
end
