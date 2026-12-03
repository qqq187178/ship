-- 活动 放大器共振
acFdqgzVo = activityVo:new()

function acFdqgzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fdqgzCfg"
    return nc
end

function acFdqgzVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = fdqgzCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end
        if data.a3 then
            self.a3 = data.a3 --排行分
        end
        if data.p1 then
            self.p1 = data.p1 --抽奖道具数
        end
        if data.c then
            self.c = data.c --  抽奖次数 后端用于10次给大奖池
        end
        if data.t then
            self.t = data.t --抽奖的时间戳 如果大于当天凌晨时间戳就是抽过 否则就是没有用过免费
        end
        if data.gb then
            self.gb = data.gb --充值金额
        end
        if data.v then
            self.drawNum = data.v --道具购买次数
        end
        if data.b then
            self.b = data.b --商店购买次数
        end
        if data.rank then
            self.rank = data.rank --领取排行榜标识  具体的排名 有字段就是领取过
        end
    end
end
