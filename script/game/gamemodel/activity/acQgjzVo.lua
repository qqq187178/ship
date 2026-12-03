acQgjzVo = activityVo:new()
function acQgjzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    require "luascript/script/config/gameconfig/qgjzCfg"

    return nc
end

function acQgjzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg

            self.acCfg = qgjzCfg["cfg"..data.cfg]
            for k, v in pairs(self.acCfg) do
                if k ~= "type" then
                    self[k] = v
                end
            end
        end

        -- 一堆配置
        -- if data.appear then
        --     self.appear=data.appear
        -- end
        -- if data.scoreStep then
        --     self.scoreStep = data.scoreStep
        -- end
        -- if data.scoreGet then
        --     self.scoreGet = data.scoreGet--积分获得
        -- end
        -- if data.needNum then
        --     self.needNum = data.needNum--每X朵获得宝箱
        -- end
        -- if data.sellGift then
        --     self.sellGift = data.sellGift--售卖礼包
        -- end
        -- if data.stepGift then
        --     self.stepGift = data.stepGift--阶段奖励（num：需求积分，r：奖励，阶段奖励是一次性的。）
        -- end
        -- if data.giftNum then
        --     self.giftNum = data.giftNum--共几个礼包
        -- end
        -- if data.giveGift then
        --     self.giveGift = data.giveGift--赠送获得的宝箱
        -- end
        -- if data.getGift then
        --     self.getGift = data.getGift--收花获得的宝箱
        -- end
        -- if data.announceNum then
        --     self.announceNum = data.announceNum--赠送上公告限制数量（大于等于本数量的会发公告）
        -- end
        -- if data.itemNeed then
        --     self.itemNeed = data.itemNeed--互赠道具（本次是玫瑰）
        -- end
        -- if data.rechargeNum then
        --     self.rechargeNum = data.rechargeNum--充值需求（循环累计，活动期间不重置）
        -- end
        --------------------------------------
        if data.buy then
            self.buy = data.buy--最大购买次数
        end
        if data.bought then
            self.bought = data.bought--已经购买的次数
        end
        if data.score then
            self.score = data.score--积分
        end
        if data.rose then
            self.rose = data.rose--拥有的玫瑰
        end
        if data.give then
            self.give = data.give--赠送的玫瑰数量
        end
        if data.get then
            self.get = data.get--收到的玫瑰数量
        end
        if data.gems then
            self.gems = data.gems--累计充值
        end
        if data.rd then
            self.rd = data.rd--领取赠送与收到的奖励次数
        end
        if data.step then
            self.step = data.step--积分进度奖励
        end
        if data.giverd then
            self.giverd = data.giverd--最近赠送记录
        end
        if data.getrd then
            self.getrd = data.getrd--最近收到记录
        end
    end
end
