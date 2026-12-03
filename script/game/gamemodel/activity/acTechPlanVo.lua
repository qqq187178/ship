acTechPlanVo = activityVo:new()

function acTechPlanVo:new(type)
    local nc = {}
    nc.type = type
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/techPlanCfg"
    return nc
end

function acTechPlanVo:updateSpecialData(data)
    if data ~= nil then
        if data.vip then
            self.vip = data.vip
        end
        if data.preward then
            self.preward = data.preward
        end
    end
end

function acTechPlanVo:canReward()
    for i=1,4 do
        local rewardList = techPlanCfg.shopList[i]
        for curIdx,cfg in pairs(rewardList) do
            local vo = acTechPlanVoApi:getAcVo()
            local isVip = vo.vip and vo.vip==1 or false
            local info = vo.preward and vo.preward[i] or {{}, {}}
            local curLv = acTechPlanVoApi:getTotalLv(i)
            local drawState1 = 0 --0未达到 1可领取 2已领取
            local drawState2 = 0 --0未达到 1可领取 2已领取
            if cfg.points<=curLv then
                drawState1 = 1
                drawState2 = 1
            end
            for k,v in pairs(info[1]) do
                if v==curIdx then
                    drawState1 = 2
                end
            end
            for k,v in pairs(info[2]) do
                if v==curIdx then
                    drawState2 = 2
                end
            end

            if drawState1==1 or (drawState2==1 and isVip==true) then
                return true
            end
        end
    end
    return false
end