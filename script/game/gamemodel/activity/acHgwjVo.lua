acHgwjVo = activityVo:new()

function acHgwjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hgwjCfg"
    return nc
end

function acHgwjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = hgwjCfg["cfg"..data.cfg]
        end

        if data.s then -- 个人积分（当日的）
            self.s = data.s
        end

        if data.ts then -- 个人总积分
            self.ts = data.ts
        end

        self.allianceRewardTimes = 0
        self.allianceTotalScore = 0
        if data.ainfo then
            self.allianceRewardTimes = data.ainfo[1] or 0 -- 军团奖励已领取次数 无此字段则为未领取过
            self.allianceTotalScore = data.ainfo[2] or 0 -- 军团积分，没这个字段的话积分就是0
        end

        if data.l then  -- 积分宝箱上次重置
            self.l = data.l
        end

        if data.r then -- 积分宝箱领取情况 0未领取 1已领取
            self.r = data.r 
        end

        if data.rr then -- 排名奖励领取情况 0未领取 1已领取  (rr[1]=个人排名奖励, rr[2]=军团排名奖励)
            self.rr = data.rr 
        end

        if data.rank then -- 原始的排行数据（可能是个人排行也可能是军团排行）
            self.rank = data.rank
        end

        if data.rank1 then -- 个人排行数据
            self.rank1 = data.rank1
        end

        if data.rank2 then -- 军团排行数据
            self.rank2 = data.rank2
        end

        if data.lv then -- 玩家等级(用于读取配置)
            self.lv = data.lv
        end

    end
end

function acHgwjVo:initRefresh()
    self.needRefresh = true -- 跨天需要刷新
    self.refresh = false --循环刷新，非一次性
    self.refreshTs = G_getWeeTs(base.serverTime)+86400 -- 刷新时间
end