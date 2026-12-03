acHhjsVo = activityVo:new()

function acHhjsVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hhjsCfg"
    return nc
end

function acHhjsVo:updateSpecialData(data)
    if data.cfg then
        self.version = data.cfg
        self.acCfg = hhjsCfg["cfg"..data.cfg]
        self.appear = self.acCfg.version
    end

    --道具数量
    if data.a1 then
        self.a1 = data.a1
    end

    --购买体力的数量
    if data.bc then
        self.hBuyNum = data.bc
    end

    --最近一次购买体力的时间
    if data.v then
        self.hBuyTs = data.v
    end

    --体力数量
    if data.c then
        self.heart = data.c
    end

    --恢复体力的时间
    if data.t then
        self.heartSt = data.t
    end

    --道具使用次数
    if data.b then
        self.pUseNum = data.b
    end

    --进度奖励领奖标识
    if data.jd then
        self.jd = data.jd
    end

    --历史击杀最高
    if data.max then
        self.max = data.max
    end

    --已玩的局数
    if data.uc then
        self.uc = data.uc
    end

    --每天最高三次击杀
    if data.dm then
        self.dm = data.dm
    end
    --所有天最高击杀
    if data.dmx then
        self.dmx = data.dmx
    end
end