acGxzjVo = activityVo:new()

function acGxzjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/gxzjCfg"
    return nc
end

function acGxzjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = gxzjCfg["cfg"..data.cfg]
        end

        if data.score then
            self.score = data.score -- 分值
        end

        if data.task then
            self.task = data.task -- 领取分值的任务进度
        end

        if data.rewardList then
            self.rewardList = data.rewardList -- 分值对应的奖励是否已领取
        end

        if data.chargeGem then
            self.chargeGem = data.chargeGem -- 充值金额
        end

        if data.chargeList then
            self.chargeList = data.chargeList -- 充值奖励是否已领取
        end

    end
end