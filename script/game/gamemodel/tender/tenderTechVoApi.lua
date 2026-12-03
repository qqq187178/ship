-- 补给舰科技
require "luascript/script/config/gameconfig/tenderTechCfg"
-- 超时空补给舰
tenderTechVoApi=
{
    tech = {}, --科技等级
    buff_s = {}, -- buff生效状态
    queue = {}, -- 生产队列
    p1 = 0,
    p2 = 0,
    p3 = 0,
    p4 = 0,
    p5 = 0,
    techCfg = nil

}

function tenderTechVoApi:clear()
    self.tech = {}--科技等级
    self.buff_s = {} -- buff生效状态
    self.queue = {} -- 生产队列
    self.p1 = 0
    self.p2 = 0
    self.p3 = 0
    self.p4 = 0
    self.p5 = 0
    self.techCfg = nil
	
end

function tenderTechVoApi:getConfig(key)
    if key then
        return tenderTechCfg[key]
    else
        return tenderTechCfg
    end
end

function tenderTechVoApi:formatData(tenderTechData)
    self.techCfg = tenderTechCfg
    --科技等级
    if tenderTechData.tech then
        self.tech = tenderTechData.tech
    end
    --buff生效状态
    if tenderTechData.buff_s then
        self.buff_s = tenderTechData.buff_s
    end

    if tenderTechData.item then -- 道具信息
        if tenderTechData.item.p1 then
            self.p1 = tenderTechData.item.p1
        end

        if tenderTechData.item.p2 then
            self.p2 = tenderTechData.item.p2
        end

        if tenderTechData.item.p3 then
            self.p3 = tenderTechData.item.p3
        end

        if tenderTechData.item.p4 then
            self.p4 = tenderTechData.item.p4
        end

        if tenderTechData.item.p5 then
            self.p5 = tenderTechData.item.p5
        end
    end

    --生产队列
    if tenderTechData.queue then
        self.queue = tenderTechData.queue
    end
end

-- 拿到解锁的buff等级， 如果解锁了3级，则1、2级也解锁
function tenderTechVoApi:getAllTechLv()
    local totalLv = self:getAllTechTotalLV() 
    local buffListCfg = self:getConfig("buffList")
    local bRet = 0
    for k, v in pairs(buffListCfg) do
        if totalLv >= v.totalLv then
            bRet = v.index
        else
            do break end
        end
    end
    return bRet
end
--拿到总等级
function tenderTechVoApi:getAllTechTotalLV()
    local totalLv = 0 
    if self.tech then
        for k, v in pairs(self.tech) do 
            totalLv = totalLv + v
        end
    end
    return totalLv
end

-- 谋和合成队列需要的剩余时间
function tenderTechVoApi:getComposeLeftTime(queueId)
    local leftTime = 0
    local queueInfo
    for k, v in ipairs(self.queue) do
        if k == queueId and v.et and base.serverTime <= v.et then
            leftTime = v.et - base.serverTime
            queueInfo = v
            do break end
        end
    end
    return leftTime, queueInfo
end

-- 检测是否有可领取的 
function tenderTechVoApi:getIsHaveCanRecieve()
    local canRecieve = false
    if self:checkOpen() and self.queue then
        for i= 1, SizeOfTable(self.queue) do
            if base.serverTime >= tenderTechVoApi.queue[i].et then
                canRecieve = true
            end
        end
    end

    return canRecieve
end

function tenderTechVoApi:getQueueLeftNum()
    local maxNum = tenderTechVoApi:getConfig("produceNums")
    local leftNum = maxNum - SizeOfTable(self.queue)
    return leftNum,maxNum
end

function tenderTechVoApi:getPropNum(key)

    if key == "p1" then
        return self.p1
    elseif key == "p2" then
        return self.p2
    elseif key == "p3" then
        return self.p3
    elseif key == "p4" then
        return self.p4
    elseif key == "p5" then
        return self.p5
    end
end
-- 获取当前等级对船的加成
function tenderTechVoApi:getShipAdd(type)
    local techid = 1 
    if type == 1 then
        techid = 1
    elseif type == 2 then
        techid = 2
    elseif type == 4 then
        techid = 3
    elseif type == 8 then
        techid = 4
    end
    local adtb = {}
    local techlv = self.tech[techid]
    if techlv then
        if techlv <= 0 then
        else
            adtb = self:getConfig().techList[techid][techlv].attr
        end
    end
    return adtb 
end

function tenderTechVoApi:getTenderTechCanLevelUp()
    return tonumber(self:getAllTechTotalLV() / self:getTechMaxTotalLv())
end

function tenderTechVoApi:checkOpen()
    if G_checkSwitchOpen("tenderTechSwitch") == true  and tenderVoApi:getLevel() >= self:getConfig().NeedTenderLv then
        return true
    else
        return false
    end
end

--拿到最大总等级
function tenderTechVoApi:getTechMaxTotalLv()
    local totlalv = 0 
    local cfg = self:getConfig("techList")
    for k,v in pairs(cfg) do 
        totlalv = totlalv + SizeOfTable(v)
    end
    return totlalv
end

-- 使用合成加速道具
function tenderTechVoApi:useSpeedUpProp(queueId, propId, num, callBack)
    local function reqCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.tendertech then
            self:formatData(sData.data.tendertech)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tenderTech_useSpeedUpProp(queueId, propId, num, reqCallBack)
end

-- 刷新数据
function tenderTechVoApi:refreshData(callBack)
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.tendertech then
            self:formatData(sData.data.tendertech)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tenderTech_refresh(realSwitchSubTab)
end