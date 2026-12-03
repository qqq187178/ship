-- 汤圆抽奖
acTycjVo = activityVo:new()

function acTycjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/tycjCfg"
    return nc
end

function acTycjVo:updateSpecialData(data)
    if data.cfg then
        self.version = data.cfg
        self.acCfg = tycjCfg["cfg"..data.cfg]
        self.appear = self.acCfg.version
    end

    -- 道具p1
    if data.p1 then
        self.prop1 = data.p1
    end

    -- 道具p2
    if data.p2 then
        self.prop2 = data.p2
    end

    -- 任务
    if data.task then
        self.task = data.task
    end

    -- 商店购买次数
    if data.sl then
        self.shopBuyNum = data.sl
    end

    -- 自选奖励
    if data.cr then
        self.chooseRwd = data.cr
    end

    if data.sta then
        -- 拆红包次数
        if data.sta.l1 then
            self.lotteryNum1 = data.sta.l1
        end

        -- 吃汤圆次数
        if data.sta.l2 then
            self.lotteryNum2 = data.sta.l2
        end
    end

    -- 当前汤圆的状态
    if data.rl then
        self.tyStatus = data.rl
    end

    -- 当前红包的状态
    if data.hl then
        self.rbStatus = data.hl
    end
end