acLshgVoApi = {}

function acLshgVoApi:getAcVo()
    return activityVoApi:getActivityVo("lshg")
end

function acLshgVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acLshgVoApi:getCfg()
    local vo = self:getAcVo()
    return vo.acCfg
end

function acLshgVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.last then
        isToday = G_isToday(vo.last)
    end
    return isToday
end

function acLshgVoApi:isFree()
    if self:isToday() == true then
        return false
    else
        return true
    end
end

function acLshgVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

function acLshgVoApi:canReward()
    local canReward = false
    if self:getFreeDrawTimes() > 0 then
        canReward = true
    end
    return canReward
end

function acLshgVoApi:isEnd()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

function acLshgVoApi:getOpenDate()
    local vo = self:getAcVo()
    return vo.st, vo.et
end

function acLshgVoApi:requestInitData(callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.lshg then
            self:updateData(sData.data.lshg)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:lshg_refresh(requestCallBack)
end

-- 获取普通抽奖的道具（杀小怪）
function acLshgVoApi:getLotteryProp1()
    local item = self:getCfg()["drawProp"]
    item = FormatItem(item)
    item = item[1]
    return item
end

-- 获取抽奖道具的数量
function acLshgVoApi:getDrawPropNum()
    local propNum = 0
    local lotteryProp = self:getLotteryProp1()
    if lotteryProp.type == "lshg" then -- 单独开这个活动的话只能用钻石抽奖，道具数量直接赋值成0就行
        propNum = 0
    else  
        propNum = bagVoApi:getItemNumId(lotteryProp.id)
    end

    return propNum
end

-- 今天剩余的免费抽奖次数
function acLshgVoApi:getFreeDrawTimes()
    local vo = self:getAcVo()
    local freeTimes = 0
    if vo.free and vo.free < vo.acCfg.freeNums then
        freeTimes = vo.acCfg.freeNums - vo.free 
    end
    return freeTimes
end

-- 获取高级抽奖的需要消耗的钻石
function acLshgVoApi:getPool2CostGems(times)
    local bRet = 0
    for k = 1, times do
        bRet = bRet + self:getCfg()["cost2"][acLshgVoApi:getPool2LotteryNum() + k]
    end
    return bRet
end

-- 奖池1已抽奖次数
function acLshgVoApi:getPool1LotteryNum()
    local vo = self:getAcVo()
    return vo.pool1LotteryNum
end

-- 奖池2已抽奖次数
function acLshgVoApi:getPool2LotteryNum()
    local vo = self:getAcVo()
    return vo.pool2LotteryNum
end

-- 获取当前抽奖类型 1=小怪  2=boss
function acLshgVoApi:getPoolStatus()
    local vo = self:getAcVo()
    return vo.poolStatus + 1
end

-- 检测奖池2是否还未翻过牌，初始状态
function acLshgVoApi:checkPool2IsNew()
    local bRet = true
    local num = 0
    local vo = self:getAcVo()
    if vo.pool2LotteryFlag then
        for k, v in pairs(vo.pool2LotteryFlag) do
            if v > 0 then
                bRet = false
            else
                num = num + 1
            end
        end
    end
    return bRet, num
end

-- 奖池2 获取翻牌状态
function acLshgVoApi:getPool2CardStatus(idx)
    local vo = self:getAcVo()
    local bRet = 0
    if vo.pool2LotteryFlag then
        bRet = vo.pool2LotteryFlag[idx]
    end
    return (bRet > 0 and 2 or 1), bRet
end

-- 获取奖池2已经翻开的奖励
function acLshgVoApi:getPool2ShowedReward(idx)
    local cartStatus, rewardIdx = self:getPool2CardStatus(idx)
    local bRet = nil
    if cartStatus == 2 then
        local rwd = FormatItem(acLshgVoApi:getCfg()["pool2"], nil, true)
        bRet = rwd[rewardIdx]
    end
    return bRet
end

function acLshgVoApi:showDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLshgDialog"
    local td = acLshgDialog:new(true)
    local dialog = td:init("ac_lshg_frame.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, {"acAnniversary5_exit1.png","acAnniversary5_exit1.png"}, getlocal("ac_lshg_title"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

function acLshgVoApi:showBossDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLshgBossDialog"
    local td = acLshgBossDialog:new()
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_lshg_title"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

function acLshgVoApi:showDisplayRewardSD(layerNum, parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLshgDisplayRewardSD"
    local td = acLshgDisplayRewardSD:new()
    td:init(layerNum, parent)
end
