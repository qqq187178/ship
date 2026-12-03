acJlbyVoApi = {}

function acJlbyVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("jlby")
    return self.vo
end

function acJlbyVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acJlbyVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acJlbyVoApi:isFree()
    local vo = self:getAcVo()
    return vo.f and vo.f > 0
end

function acJlbyVoApi:canReward()
    local canDraw1 = self:canReward1()
    return canDraw1
end

function acJlbyVoApi:canReward1()
    local acVo=self:getAcVo()
    local acCfg = acVo.acCfg

    local taskNeed = acCfg.recharge
    local taskSchedule = acVo.gb-acVo.rt*taskNeed
    local canDrawNum = math.floor(taskSchedule/taskNeed)
    if canDrawNum>0 then
        return true
    end

    return self:isFree()
    
end

function acJlbyVoApi:isEnd()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et then
        return false
    end
    return true
end


function acJlbyVoApi:getCfg(key)
    local vo = self:getAcVo()
    if key ~= nil then
        return vo.acCfg[key]
    else
        return vo.acCfg
    end
end

function acJlbyVoApi:canGetNum()
    local hasNum = self:getAcVo().bagNum
    local maxNum = shipFormationCfg.gemStore
    return maxNum-hasNum
end

--打开选择奖励界面
function acJlbyVoApi:openSelectGift(layerNum, colorIdx, refreshCellFun)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJlbySelectSD"
    local td = acJlbySelectSD:new()
    td:init(layerNum, CCSizeMake(536, 585), colorIdx, refreshCellFun)
end


