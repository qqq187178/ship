acQmngyVo = activityVo:new()

function acQmngyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acQmngyVo:updateSpecialData(data)
    -- dump(data, "acQmngyVo:updateSpecialData data ====> ", 10)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.cfg = data.cfg -- 兼容 activityVoApi:checkActivityEffective 的版本校验字段
            require "luascript/script/config/gameconfig/qmngyCfg"
            self.acCfg = qmngyCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.p1 then -- 道具数量
            self.p1 = data.p1
        end
        if data.p2 then -- 道具数量
            self.p2 = data.p2
        end
        if data.p3 then -- 道具数量
            self.p3 = data.p3
        end
        if data.p4 then
            self.p4 = data.p4
        end

        if data.p5 then
            self.p5 = data.p5
        end

        if data.p6 then
            self.p6 = data.p6
        end

        if data.p7 then
            self.p7 = data.p7
        end

        if data.buff then -- 当前生效中的buff
            self.buff = data.buff
        end

        if data.rewardList then -- 进度奖励
            self.rewardList = data.rewardList
        end

        if data.cellList then -- 格子状态，表示第一次经历次格子
            self.cellList = data.cellList
        end

        if data.loginReward then -- 登录任务奖励
            self.loginReward = data.loginReward
        end

        if data.stay then -- 当前停留的位置
            self.stay = data.stay
        end

        if data.record then -- 充值档位
            self.record = data.record
        end
        if data.dice_v then
            self.diceNum = data.dice_v
        end

        if data.task then
            self.task = data.task
        end

        if data.bigr then -- 成就大奖领取状态
            self.bigr = data.bigr
        end

        if data.attackinfo then
            self.attackinfo = data.attackinfo
        end

        if data.dmg then
            self.bossDmgTotal = data.dmg
        end

        if data.rank then -- 排名领奖标识
            self.rankFlag = data.rank
        end
    end
end
