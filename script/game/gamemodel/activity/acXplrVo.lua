-- 芯片录入
acXplrVo = activityVo:new()

function acXplrVo:new()
    local nc = {
        costNum = 0,
        rollData = {},
        drawInfo = {},
        appear = 1
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xplrCfg"

    return nc
end

function acXplrVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xplrCfg["cfg"..data.cfg]
        end

        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.n then -- 当前已经抽奖的次数
            self.curDrawNum = data.n 
        end

        if data.c then -- 当前已经充值的进度
            self.recharge = data.c
        end

        if data.core then -- 当前选的是哪个奖励
            self.chooseIdx = data.core
        end

        if data.p1 then -- 抽奖券数量
            self.p1 = data.p1
        end

        if data.lj then -- 充值进度奖励领取状态
            self.lj = data.lj
        end

        if data.jd then -- 抽奖进度奖励
            self.getBoxIdx = data.jd -- 当前已经领取的进度宝箱最大索引
        end

        if data.pr1 then -- 芯片商店按折扣价买了多少次
            self.pr1 = data.pr1
        end

        if data.al then -- 芯片商店额外增加的次数用了几次
            self.al = data.al
        end
    end
end


-- 刷新商店已经折扣兑换的次数
function acXplrVo:refreshExchangeNum(buyNum)
    local curBuyNum = self.pr1 or 0
    self.pr1 = curBuyNum + buyNum
end

function acXplrVo:refreshAddLimit(useLimitNum)
    local curUseNum = self.al or 0
    self.al = math.min(useLimitNum + curUseNum, self.acCfg["addLimit"])
end