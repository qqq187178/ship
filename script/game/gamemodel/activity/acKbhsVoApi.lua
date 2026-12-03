-- 活动 狂暴海兽 
acKbhsVoApi = {
    vo = nil,
    lastTeamSyncTime = nil, -- 上一次同步队伍数据的时间戳
    syncFlag = nil, -- 同步线程锁
    rwdPoolList = nil, -- 奖励配置格式，防止重复无用的FormatItem
    displayRewardFlag = nil, -- 记录最近一次展示奖励掉落的队伍key
}

function acKbhsVoApi:clearAll()
    self.vo = nil
    self.lastTeamSyncTime = nil
    self.syncFlag = nil
    self.rwdPoolList = nil
    self.displayRewardFlag = nil
end

function acKbhsVoApi:getVo()
    if not self.vo then
        self.vo = activityVoApi:getActivityVo("kbhs")
    end
    return self.vo
end

function acKbhsVoApi:getAcVo()
    return self:getVo()
end

function acKbhsVoApi:getCfg(key)
    local vo = self:getVo()
    local cfg = nil
    if vo and vo.acCfg then
        cfg = vo.acCfg
    end
    if key then
        return cfg[key]
    else
        return cfg
    end
end

function acKbhsVoApi:getVersion()
    local vo = self:getVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acKbhsVoApi:canReward()
    return false
end

function acKbhsVoApi:updateSpecialData(data)
    local vo = self:getVo()
    if vo then
        vo:updateSpecialData(data)
    end
end

function acKbhsVoApi:updateData(data)
    if not data or not next(data) then
        do return end
    end

end

function acKbhsVoApi:isEnd()
    local vo = self:getVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 获取活动的剩余时间
function acKbhsVoApi:getAcLeftTime()
    local et = base.serverTime
    if self:getVo() and self:getVo().et then
        et = self:getVo().et
    end 
    return et - base.serverTime
end

-- 是否是领奖时间
function acKbhsVoApi:acIsStop()
    local vo = self:getVo()
    if vo and base.serverTime < (vo.et) then
        return false
    end
    return true
end

function acKbhsVoApi:showMainSD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acKbhsSD"
    local td=acKbhsSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("activity_kbhs_title"), width = 540, height = 800}
    td:init(params)
end



