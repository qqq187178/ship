acBaijiVo=activityVo:new()--百级成就（每日领奖+做任务+排行榜）

function acBaijiVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/levelopenCfg"
    return nc
end

function acBaijiVo:updateSpecialData(data)

    if self.cfg==nil and data.cfg then
        self.version = data.cfg
        self:updateSpecialData(levelopenCfg["cfg"..data.cfg])
    end

    --配置
    if self.openLv == nil then
        self.openLv = 0
    end

    if self.signMaxNum == nil then
        self.signMaxNum = 0 --总签到次数 
    end

    if self.costCoupons == nil then
        self.costCoupons = 999999  --每领一次冲级劵奖励需要消耗的冲级劵数量
    end 

    if self.rankMaxShowNum == nil then    
        self.rankMaxShowNum = 10 --排行榜显示的最大数量
    end

    --玩家数据
    if self.signNum == nil then
        self.signNum = 0 --签到次数
    end
    if self.signFlag == nil then
        self.signFlag = 0 --当前签到状态标识
    end

    if self.couponCount == nil then
        self.couponCount = 0 --当前冲级劵数量（剩余冲级劵数量）
    end
    if self.exchangeNum == nil then
        self.exchangeNum = 0 --冲级劵兑换次数
    end
    if self.pointCount == nil then
        self.pointCount = 0 --当前积分数量
    end
    
    if self.isHadRankReward == nil then
        self.isHadRankReward = false --是否已经领取
    end

    if data then
        if data.version then--版本号
            self.version=data.version
        end

        if data.levelLimit then
            self.openLv=data.levelLimit
        end

        if data.signDays then
            self.signMaxNum = data.signDays
        end

        if data.welfareLimit then--冲级劵奖励领取数量上限（活动期间上限）
            self.couponMaxNum = data.welfareLimit
        end

        if data.section then--排行榜奖励对应的排名
            self.rankToRewardCfg = data.section
        end

        if data.rLimit then--排行榜上榜积分显示
            self.rankMax = data.rLimit
        end

        if data.version then
          self.version =data.version
        end

        if data.rewardTb then
            if data.rewardTb.career then--签到奖励
                self.signReward = data.rewardTb.career
            end
            
            if data.rewardTb.welfareCost then--冲级劵兑换福利消耗道具和数量
                self.costCoupons = data.rewardTb.welfareCost[2]
            end

            if data.rewardTb.welfare then--冲级劵兑换福利内容
                self.couponReward = data.rewardTb.welfare
            end

            if data.rewardTb.rank then--排行榜奖励
                self.rankCfg = data.rewardTb.rank
            end

            if data.rewardTb.srank then--服务器普发排行榜奖励
                self.serverRankCfg = data.rewardTb.srank
            end

            if data.rewardTb.taskList then--任务列表
                self.taskCfg = data.rewardTb.taskList
            end
        end
 
        if data.sign then
            self.signNum = tonumber(data.sign)--签到次数
        end

        if data.remark then
            self.signFlag = tonumber(data.remark)----0未领取 1当天已领取 2已领满7天
        end

        if data.levelopen_a1 then
            self.couponCount = tonumber(data.levelopen_a1)--当前冲级劵数量（剩余冲级劵数量）
        end

        if data.welnum then
            self.exchangeNum = tonumber(data.welnum)--冲级劵兑换次数
        end

        if data.levelopen_a2 then
            self.pointCount = tonumber(data.levelopen_a2)--当前积分数量
        end

        if data.task then
            -- "f5":{
            --         "r":0,--0未完成、1可领取、2已领取
            --         "index":4,--任务下标
            --         "cron":50,--完成条件
            --         "cur":0 --当前完成进度
            --     }
            self.taskData = data.task --冲级任务
        end
        if data.ranklist then
             -- {
             --        "uid":"5000268",--uid
             --        "score":"3600",--积分
             --        "zoneid":"5",--服务器
             --        "updated_at":"2008507733",--上榜时间
             --        "nickname":"托马尼尔蒂斯"--名字
             --    },
            self.rankData    = data.ranklist--排行数据
        end

        if data.r and data.r == 1 then
            self.isHadRankReward = true --是否已经领取
        end
    end
end


function acBaijiVo:initRefresh()
    self.needRefresh = true -- 跨天需要刷新
    self.refresh = false --循环刷新，非一次性
    self.refreshTs = G_getWeeTs(base.serverTime)+86400 -- 刷新时间（跨天刷新，包括每日领奖和排行榜）
end