acYrjVo = activityVo:new()

function acYrjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/foolday2022Cfg"
    return nc
end

function acYrjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = foolday2022Cfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.record then -- 礼包购买记录
            self.giftBuyRecord = data.record
        end

        if data.cnum then -- 剩余挑战次数
            self.challengeTime_left = data.cnum
        end

        if data.item then -- 活动道具数量
            self.itemData = data.item
        end

        if data.charge then -- 当前充值的进度
            self.chargeSchedule = data.charge
        end

        -- 本轮的翻牌的信息
        if data.round then
            local roundInfo = data.round

            if roundInfo.ridx then -- 当前选择的是哪种类型的奖励
                self.poolType = roundInfo.ridx
            end

            if roundInfo.cardinfo then -- 奖励牌面信息
                -- {
                --     {牌面值,牌状态,是否已经领过奖励}
                -- }
                self.cardInfo = roundInfo.cardinfo
            end
    
            -- if roundInfo.lastOpenCard then -- 上次翻开的是哪张牌
            --     self.lastOpenCard = roundInfo.lastOpenCard
            -- end
    
            -- if roundInfo.curOpenCard then -- 当前翻开的是哪张牌
            --     self.curOpenCard = roundInfo.curOpenCard
            -- end
            
            if roundInfo.fnum then -- 剩余的免费翻牌次数
                self.freeDrawTime = roundInfo.fnum
            end
    
            if roundInfo.snum then -- 当前轮已经翻开过的牌的个数
                self.snum = roundInfo.snum
            end

            if roundInfo.spool then -- 本轮随机出来的奖池
                self.spool = roundInfo.spool
            end
        end
    end
end
