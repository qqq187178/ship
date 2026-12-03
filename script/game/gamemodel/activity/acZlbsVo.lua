-- 活动 战略部署
acZlbsVo = activityVo:new()

function acZlbsVo:new()
    local nc = {
        rewardTb = {}, --当天已领取的宝箱idx
        goldNum = 0, --当天已充值的金币数
        rankScore = 0, --排行榜积分
        resetTime = 0, --标记重置的零点时间戳
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zlbsCfg"
    return nc
end

function acZlbsVo:overDayFunc()
    if self.resetTime ~= 0 and G_isToday(self.resetTime) == false then
        self.rewardTb = {}
        self.goldNum = 0
    end
end

function acZlbsVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = zlbsCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.r then
            self.rewardTb = data.r
        end

        if data.c then
            self.goldNum = data.c
        end

        if data.v then
            self.rankScore = data.v
        end

        if data.t then
            self.resetTime = data.t
            if G_isToday(self.resetTime) == false then
                self.rewardTb = {}
                self.goldNum = 0
            end
        end
    end
end