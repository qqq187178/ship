acBind_ContinueRechargeVo=activityVo:new()

function acBind_ContinueRechargeVo:updateSpecialData(data)
    
     --每日充值的满足条件的最小值

    if self.dayCfg == nil then
      self.dayCfg = 99999
    end

    if data.dC ~= nil then
      self.dayCfg = data.dC
    end


    if self.continueDay == nil then
      self.continueDay = 99999
    end

    if data.continueDay ~= nil then
      self.continueDay = data.continueDay
    end
    
    --最终奖励
    if self.bigReward == nil then
      self.bigReward = {}
    end

    if data.bR ~= nil then
      self.bigReward = data.bR
    end

    --每日是否领奖
    if self.dayReward == nil then
      self.dayReward = {}
    end

    if data.dr ~= nil then
      self.dayReward = data.dr
    end

    
    --每天奖励特效显示配置
    if self.flick == nil then
      self.flick = {}
    end

    if data.flick ~= nil then
      self.flick = data.flick
    end

    --最终大奖的特效显示配置
    if self.endflick == nil then
      self.endflick = {}
    end

    if data.endflick ~= nil then
      self.endflick = data.endflick
    end
    -- self.v = {400,1200,1122,700,800,900,1000}
    -- v -- v = {400,500,540,300,2,19,32}
    -- c -- 是否已领取奖励c = 0 未领取  1 已领取
end