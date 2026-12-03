-- 活动 猎杀海怪
acLshgVo = activityVo:new()

function acLshgVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/lshgCfg"
    return nc
end

function acLshgVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = lshgCfg["cfg"..data.cfg]
        end
        if data.p1 then -- 奖池1 已抽奖次数
            self.pool1LotteryNum = data.p1 
        end
        if data.p2 then -- 奖池2 已抽奖次数
            self.pool2LotteryNum = data.p2
        end
        if data.p2i then -- 奖池2 已抽奖标记位
            self.pool2LotteryFlag = data.p2i 
        end
        if data.p then -- 当前奖池 0=奖池1 1=奖池2
            self.poolStatus = data.p
        end
        if data.free then -- 每日已免费抽卡次数
            self.free = data.free
        end
        if data.ts then -- 上次刷新时间
            self.ts = data.ts
        end
    end
end
