--涂装兑换
acTzdhVo=activityVo:new()

function acTzdhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acTzdhVo:updateSpecialData(data)
    if data.cfg then
        require "luascript/script/config/gameconfig/tzdhCfg"
        self.acCfg = tzdhCfg[data.cfg]
        self.version= self.acCfg.version
    end
    --玩家拥有的图纸数量
    if data.tzdh_p2 then
        self.p2Num = data.tzdh_p2
    end

    --玩家拥有的挖掘铲数量
    if data.tzdh_p3 then
        self.p3Num = data.tzdh_p3
    end
    if self.p2Num == nil then
        self.p2Num = 0
    end

    --玩家拥有的将领选票数量
    if data.tzdh_p5 then
        self.p5Num = data.tzdh_p5
    end
    if self.p5Num == nil then
        self.p5Num = 0
    end

    --玩家拥有的组件相关道具数量
    if data.tzdh_p6 then
        self.p6Num = data.tzdh_p6
    end
    if self.p6Num == nil then
        self.p6Num = 0
    end

    --玩家拥有的通用章数量
    if data.tzdh_p4 then
        self.p4Num = data.tzdh_p4
    end
    if self.p4Num == nil then
        self.p4Num = 0
    end

    --玩家当前的累计充值金额
    if data.gems then 
        self.totalRecharge=data.gems
    end
    if self.totalRecharge == nil then
        self.totalRecharge = 0
    end
    --玩家当前的累计充值奖励已领档位
    if data.cr then 
        self.rechargeGet=data.cr
    end
    if self.rechargeGet == nil then
        self.rechargeGet = 0--尚未领取
    end

    --玩家总抽奖次数（单次抽奖每日一次免费机会，0点重置）
    if data.d then
        self.lotteryNum = data.d
    end
    if self.lotteryNum == nil then
        self.lotteryNum = 0
    end
    --玩家上次免费抽奖的时间戳
    if data.free then
        self.freeTs = data.free
    end
    if self.freeTs == nil then
        self.freeTs = 0
    end
    
    --涂装兑换数量集合
    if data.br then
        self.skinGetTb = data.br
    end
    if self.skinGetTb == nil then
        self.skinGetTb = {}
    end


    --测试数据
    -- self.freeTs = G_getWeeTs(base.serverTime)
    -- self.lotteryNum = 2
    -- self.p2Num = 100
end