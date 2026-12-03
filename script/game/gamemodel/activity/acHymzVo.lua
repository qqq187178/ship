-- 活动 鸿运满载
acHymzVo = activityVo:new()

function acHymzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    

    require "luascript/script/config/gameconfig/hymzCfg"
    return nc
end

function acHymzVo:updateSpecialData(data)
    if data then

        if data.cfg then
            self.acCfg = hymzCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.choose1 then -- 第1位选择的奖励idx
            self.choose1 = data.choose1
        end

        if data.choose2 then -- 第2位选择的奖励idx
            self.choose2 = data.choose2
        end

        if data.choose3 then -- 第3位选择的奖励idx
            self.choose3 = data.choose3
        end
        
        if data.rcost then -- 当前礼包价格
            self.giftPrice = data.rcost 
        end

        if data.disc then -- 当前礼包折扣
            self.sale = data.disc 
        end

        if data.bc then -- 抽奖道具购买次数
            self.buyNum = data.bc 
        end

        if data.p1 then -- 消耗道具数量
            self.p1 = data.p1 
        end

        if data.f then -- 已使用的免费抽奖次数
            self.freeNum = data.f 
        end
    end
end

function acHymzVo:resetTask()
    self.task = {}
end


