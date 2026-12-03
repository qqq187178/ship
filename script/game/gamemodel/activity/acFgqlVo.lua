acFgqlVo = activityVo:new()

function acFgqlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fgqlCfg"
    return nc
end

function acFgqlVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = fgqlCfg[data.cfg]
        end

        --充值任务
        if data.task and data.task[1] then
            self.gem = data.task[1][1] --充值数量
            self.rechargeNum = data.task[1][2]  --完成数量
        else
            self.gem = 0
            self.rechargeNum = 0
        end

        --礼物道具数量
        if data.fgql_p1 then
            self.fgql_p1 = data.fgql_p1
        else
            self.fgql_p1 = 0
        end

        --商店兑换道具数量
        if data.fgql_p2 then
            self.fgql_p2 = data.fgql_p2
        else
            self.fgql_p2 = 0
        end

        --副官送礼信息  [1]:副官选择 0为未选择  [2]:当前已贡献好感度   [3]:已完成次数
        if data.pool then
            self.pool = data.pool
        end

        --礼包购买数量
        if data.gift then
            self.boxNum = data.gift
        end

        --商店兑换数量
        if data.shop then
            self.shopBuyNumTb = data.shop
        end

        --礼包上次重置时间
        if data.reset then
            self.resetTime = data.reset
        end

    end
end