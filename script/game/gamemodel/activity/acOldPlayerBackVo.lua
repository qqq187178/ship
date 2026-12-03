acOldPlayerBackVo=activityVo:new()

function acOldPlayerBackVo:updateSpecialData(data)
    --reward 可领取的奖励
    --v 是否已经领取过奖励
    if self.needLv == nil then
        self.needLv = 30
    end

    if data.levelLimit ~= nil then
        self.needLv = data.levelLimit
    end


    if self.needVipLv == nil then
        self.needVipLv = 0
    end

    if data.vipLimit ~= nil then
        self.needVipLv = data.vipLimit
    end

    --回归老玩家未登录间隔时间(以天为单位)
    if self.intervalDay == nil then
        self.intervalDay = 15
    end

    if data.lastLogin ~= nil then
        self.intervalDay = data.lastLogin
    end

    --版本号
    if self.version == nil then
        self.version = 1
    end

    if data.version then
        self.version=data.version
    end

    --后端判断，前端就不判断了
    --  playerVoApi:getPlayerLevel()> self.needLv and  playerVoApi:getRegdate() < self.st and self.intervalDay > 0 and math.ceil(self.t - G_getWeeTs(base.serverTime))/(24 * 60 * 60) + 1 >= self.intervalDay 

end