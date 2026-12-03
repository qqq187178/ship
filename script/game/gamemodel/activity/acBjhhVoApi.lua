-- 活动 保驾护航
acBjhhVoApi = {
    vo = nil,
}

function acBjhhVoApi:clearAll()
    self.vo = nil
end

function acBjhhVoApi:getVo()
    if not self.vo then
        self.vo = activityVoApi:getActivityVo("bjhh")
    end
    return self.vo
end

function acBjhhVoApi:getAcVo()
    return self:getVo()
end

function acBjhhVoApi:getCfg(key)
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

function acBjhhVoApi:getVersion()
    local vo = self:getVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acBjhhVoApi:canReward()
    return false
end

function acBjhhVoApi:updateSpecialData(data)
    local vo = self:getVo()
    if vo then
        vo:updateSpecialData(data)
    end
end

function acBjhhVoApi:updateData(data)
    if not data or not next(data) then
        do return end
    end

end

function acBjhhVoApi:isOpen()
    local vo = self:getVo()
    if vo and vo.st and vo.et and base.serverTime >= vo.st and base.serverTime < vo.et then
        return true
    end
    return false
end

function acBjhhVoApi:isEnd()
    local vo = self:getVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 获取活动的剩余时间
function acBjhhVoApi:getAcLeftTime()
    local et = base.serverTime
    if self:getVo() and self:getVo().et then
        et = self:getVo().et
    end 
    return et - base.serverTime
end

-- 是否是领奖时间
function acBjhhVoApi:acIsStop()
    local vo = self:getVo()
    if vo and base.serverTime < (vo.et) then
        return false
    end
    return true
end

function acBjhhVoApi:showMainSD(layerNum,parent,cb)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acBjhhSD"
    local td=acBjhhSD:new()
    local params = {layerNum = layerNum, parent=parent, width = 640, height = 574, closeCallBack = cb, bkg="newUI_bkg6.png", bkgRect=CCRect(13, 13, 2, 2), noTouch=true}
    td:init(params)
end



