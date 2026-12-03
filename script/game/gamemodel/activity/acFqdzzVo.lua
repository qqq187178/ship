acFqdzzVo = activityVo:new()

function acFqdzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acFqdzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then --配置版本
            self.version = data.cfg
        end
        
        if data.appear then -- 外观展现（1-番茄大作战）
            self.appear = data.appear
        end

        if data.appear2 then -- 外观展现2 新版UI
            self.isNewUI = true
        end
        
        if data.rGetLimit then -- 共享奖励、排行榜奖励、番茄数奖励领取数量限制
            self.rGetLimit = data.rGetLimit
        end
        
        if data.rLimit then -- 排行榜上榜限制（番茄数）
            self.rLimit = data.rLimit
        end
        
        if data.rNumLimit then -- 排行榜排名上限
            self.rNumLimit = data.rNumLimit
        end
        
        if data.partnerLimit then -- 番茄战友数量限制
            self.partnerLimit = data.partnerLimit
        end
        
        if data.section then -- 排名区间
            self.section = data.section
        end
        
        if data.targetNum then -- 扔番茄目标数
            self.targetNum = data.targetNum
        end
        
        if data.throwNum then -- 扔番茄数量
            self.throwNum = data.throwNum
        end
        
        if data.critCost then -- 强力一击花费（对应每个番茄，实际花费按照实际扔出的番茄数量计算）
            self.critCost = data.critCost
        end
        
        if data.scoreUp then -- 番茄增加自身番茄汁数量
            self.scoreUp = data.scoreUp
        end
        
        if data.scoreDown then -- 番茄减少目标番茄汁数量
            self.scoreDown = data.scoreDown
        end
        
        -- 强力一击增加分数比例（向上取整）（自身增加番茄汁=scoreUp*(1+critRate)，目标减少番茄汁数量=scoreDown*(1+critRate)）
        if data.critRate then
            self.critRate = data.critRate
        end
        
        if data.rewardTb and data.rewardTb.pool1 then --奖池1
            self.pool1 = data.rewardTb.pool1
        end
        
        --任务（limit：0-无限制，N-限制为N次，rewardType：1-只有个人奖励，2-只有全团奖励，3-既有个人奖励也有全团奖励，r：个人奖励，tr：全团奖励）
        if data.rewardTb and data.rewardTb.taskList then
            self.taskList = data.rewardTb.taskList
        end
        
        --（番茄数奖励：scoreNeed：需求累计番茄数。Score：如果有则表示获得番茄汁数量。
        if data.rewardTb and data.rewardTb.giftList then
            self.giftList = data.rewardTb.giftList
        end
        
        --
        if data.rewardTb and data.rewardTb.rank then
            self.rank = data.rewardTb.rank
        end
        
        ---------------------------------------------------
        
        if data.tomato then -- 可领取军团的番茄数
            self.tomato = data.tomato
        end
        if self.tomato==nil then self.tomato = 0 end
        
        if data.fqdzz_a1 then -- 个人番茄数
            self.fqdzz_a1 = data.fqdzz_a1
        end
        if self.fqdzz_a1==nil then self.fqdzz_a1 = 0 end
        
        if data.t then ----用于有每日刷新的任务判断
            self.t = data.t
        end
        if self.t==nil then self.t = base.serverTime end
        
        if data.ar then --军团累计积分 领取宝箱记录---下标对应奖励   1已领取0未领取
            self.ar = data.ar
        end
        if self.ar==nil then self.ar = {0,0,0,0,0,0,0,0,0,0} end
        
        -- [
        --   0,---可领取次数
        --   0,---已领取次数
        --   0,---进度数据
        -- ],
        if data.tk then ---任务数据
            self.tk = data.tk
        end
        if self.tk==nil then self.tk = {{0,0,0},{0,0,0},{0,0,0},{0,0,0},{0,0,0},{0,0,0},{0,0,0},{0,0,0},{0,0,0},{0,0,0}} end
        
        if data.r then ---有没有领取排行榜奖励
            self.r = data.r
        end
        if self.r==nil then self.r = 0 end
        
        if data.score then ----本军团当前的积分
            self.score = data.score
        end
        if self.score==nil then self.score = 0 end
        
        if data.rt then ---军团排行榜已领取次数
            self.rt = data.rt
        end
        if self.rt==nil then self.rt = 0 end
        
        if data.alliance then --- 可被扔番茄的军团
            self.alliance = data.alliance
        end
        if self.alliance==nil then self.alliance = {} end
        
        if data.rankingList then --- 排行榜
            self.rankingList = data.rankingList
        end
        if self.rankingList==nil then self.rankingList = {} end
        
        if data.myrank then --- 排名
            self.myrank = data.myrank
        end
        if self.myrank==nil then self.myrank = 0 end

        if data.tfqdzz_a1 then --- 军团历史总番茄数
            self.tfqdzz_a1 = data.tfqdzz_a1
        end
        if self.tfqdzz_a1==nil then self.tfqdzz_a1 = 0 end

        if data.thrownum then --- 扔番茄玩家数量
            self.thrownum = data.thrownum
        end
        if self.thrownum==nil then self.thrownum = 0 end

        if data.sr then ---各个奖励军团已领取的次数
            self.sr = data.sr
        end
        if self.sr==nil then self.sr = {0,0,0,0,0,0,0,0,0,0} end

    end
end
