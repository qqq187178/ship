-- 携友共进
acXygjVo = activityVo:new()

function acXygjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xygjCfg"
    return nc
end

function acXygjVo:updateSpecialData(data)
    if data.cfg then
        self.version = data.cfg
        self.acCfg = xygjCfg["cfg"..data.cfg]
        self.appear = self.acCfg.version
    end

    -- 当前选择的大奖
    if data.select then
        self.select = data.select
    end

    -- 组队券
    if data.p1 then
        self.teamCoin = data.p1
    end

    -- 组队数据
    if data.teamData then
        self.teamData = data.teamData
    end

    -- 队伍key
    if data.join then
        self.teamInfo = data.join
    end

    -- 特惠礼包购买次数
    if data.n then
        self.giftBuyNum = data.n
    end

    -- 特惠礼包跨天时间戳
    if data.t then
        self.giftTime = data.t
    end

    -- 当前已选择的牌序号
    if data.card then
        self.selectCardIdx = data.card
    end
end