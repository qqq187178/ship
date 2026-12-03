acJbtbVoApi={
}

function acJbtbVoApi:getAcVo()
	return activityVoApi:getActivityVo("jbtb")
end

function acJbtbVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acJbtbVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJbtbVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJbtbVoApi:getPoolCfgNum()
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        return vo.acCfg.poolNum
    end
    return 0
end

function acJbtbVoApi:getPoolCfgById(poolId)
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        return vo.acCfg["p"..poolId],vo.acCfg.poolTitle[poolId]
    end
    return nil
end

--翻倍位置
function acJbtbVoApi:getDoubleLocation()
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        return vo.acCfg.doubleLocation
    end
    return nil
end
--大奖位置
function acJbtbVoApi:getBigLocation()
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        return vo.acCfg.bigLocation
    end
    return nil
end

function acJbtbVoApi:getRefreshLimitCfg()
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        return vo.acCfg.refreshLimit
    end
    return 9999
end

function acJbtbVoApi:getFreeRefreshCfg()
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        return vo.acCfg.freeRefresh
    end
    return 0
end

function acJbtbVoApi:getFreeActCfg()
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        return vo.acCfg.freeAct
    end
    return 0
end
function acJbtbVoApi:getAppear()
    local vo=self:getAcVo()
    if vo and vo.appear then
        return vo.appear
    end
    return 1
end

function acJbtbVoApi:canReward()
    local num,cost = self:getLastRefreshNumAndCost()
    if num > 0 and cost == 0 then--有免费刷新次数
        return true
    end
    local goldNum,ticketData = self:getLotteryCost()--本次抽奖需要消耗的劵和钻石数量
    if goldNum and goldNum == 0 and (ticketData == nil or ticketData[1] == 0) then
        return true
    end
    return false
end

--是否等待开始(用来判断按钮的显示和操作)
function acJbtbVoApi:checkIfWaitToStart()
    local vo=self:getAcVo()
    if vo and vo.poolId > 0 and vo.lotteryState == 0 then
        return true
    end
    return false
end

--是否已抽取至少一次奖励
function acJbtbVoApi:checkIfLotteryed()
    local vo=self:getAcVo()
    if vo and vo.poolId > 0 and vo.lotteryTb and vo.lotteryTb[1] and vo.lotteryTb[1] > 0 then
        return true
    end
    return false
end

--是否可以开始抽奖
function acJbtbVoApi:checkIfCanLottery()
    local vo=self:getAcVo()
    if vo and vo.poolId > 0 and vo.lotteryState == 1 then
        return true
    end
    return false
end

--是否已经初始化了奖池
function acJbtbVoApi:checkIfInitedPool()
    local vo=self:getAcVo()
    if vo and vo.poolId > 0 then
        return true
    end
    return false
end

--获取剩余可刷新次数以及刷新消费
function acJbtbVoApi:getLastRefreshNumAndCost()
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        local num = 0
        if vo.refreshNum and vo.refreshResetTs then
            if G_isToday(vo.refreshResetTs) == true then
                num = vo.refreshNum
            else
                num = 0
            end
        end
        if num >= vo.acCfg.refreshLimit then
            return 0
        else
            local cost = vo.acCfg.refreshCost[num+1]
            return vo.acCfg.refreshLimit-num,cost
        end
    end
    return 0
end

--获取翻牌消耗（劵和钻石数）+当前劵的拥有数量
function acJbtbVoApi:getLotteryCost()
    local vo=self:getAcVo()
    if vo and vo.acCfg then
        local num = 0
        if vo.lotteryTb then
            for i=1,SizeOfTable(vo.lotteryTb) do
                if vo.lotteryTb[i] > 0 then
                    num = i
                end
            end
        end
        local cost
        if num < SizeOfTable(vo.acCfg.cost) then
            cost = vo.acCfg.cost[num+1]
        else
            cost = vo.acCfg.cost[SizeOfTable(vo.acCfg.cost)]
        end
        if vo.acCfg.isShow == 0 then
            return cost
        else
            if vo.ticketNum > 0 then
                local need = math.ceil(cost/vo.acCfg.itemWorth)
                if vo.ticketNum >= need then
                    return 0,{need,vo.ticketNum}
                else
                    return cost-(vo.ticketNum * vo.acCfg.itemWorth),{vo.ticketNum,vo.ticketNum}
                end
            end
            return cost,{0,0}--钻石花费，{夺宝劵花费、夺宝卷剩余数量}
        end
    end
    return nil
end

--返回显示奖励
function acJbtbVoApi:getCardRewardForShowByIndex(cardIndex)
    local vo=self:getAcVo()
    if vo and vo.poolId > 0 then
        local poolCfg = vo.acCfg["p"..vo.poolId]
        if poolCfg then
            local rewardTb = FormatItem(poolCfg,nil,true)
            if vo.lotteryState and vo.lotteryState == 1 then--已开始抽奖
                if  vo.lotteryTb and vo.poolTb then
                    for k,v in pairs(vo.lotteryTb) do
                        if v and v == cardIndex then
                            local showReward = FormatItem(vo.poolTb[k])[1]
                            if showReward then
                                local bigReward = rewardTb[vo.acCfg.bigLocation]
                                if bigReward and showReward.type == bigReward.type and showReward.key == bigReward.key and showReward.num == bigReward.num then
                                    return bigReward,1
                                end
                                bigReward = rewardTb[vo.acCfg.doubleLocation]
                                if bigReward and showReward.type == bigReward.type and showReward.key == bigReward.key and showReward.num == bigReward.num then
                                    return bigReward,2
                                end
                                return showReward,0
                            end
                        end
                    end
                end
            else
                local bigRewardType = 0
                if cardIndex == vo.acCfg.bigLocation then
                    bigRewardType = 1 
                elseif cardIndex == vo.acCfg.doubleLocation then
                    bigRewardType = 2
                end
                return rewardTb[cardIndex],bigRewardType
                -- print("~~~~~~~~~~~~getShowReward: ", cardIndex)
                -- for k,v in pairs(rewardTb) do
                --     print("~~~~~~~~~v.index: ", v.index)
                --     if v and v.index == cardIndex then
                --         if v.index == vo.acCfg.bigLocation then
                --             print("~~~~~~~大奖")
                --             return v,true
                --         else
                --             print("~~~~~~~普通奖项")
                --             return v,false
                --         end
                --     end
                -- end
            end
        end
    end
    return nil
end

function acJbtbVoApi:refreshData(callBack)
	local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jbtb then
            self:updata(sData.data.jbtb)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:jbtb_refresh(onRequestEnd)
end

--cost 刷新消耗的钻石数
function acJbtbVoApi:refreshPool(cost,callBack)
	local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jbtb then
            if cost > 0 then
                playerVoApi:setGems(playerVoApi:getGems()-cost)
            end
            self:updata(sData.data.jbtb)
        end
        if callBack then
            callBack(ret)
        end
    end
    socketHelper:jbtb_refreshPool(onRequestEnd)
end

function acJbtbVoApi:getReward(num,callBack)
	local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jbtb then
            self:updata(sData.data.jbtb)
            if sData.data.jbtb.r then
                local award=FormatItem(sData.data.jbtb.r) or {}
                for k,v in pairs(award) do
                    G_addPlayerAward(v.type,v.key,v.id,v.num,false,true)
                end
                G_showRewardTip(award)
            end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:jbtb_getReward(num,onRequestEnd)
end

function acJbtbVoApi:goStart(callBack)
    local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jbtb then
            self:updata(sData.data.jbtb)
        end
        if callBack then
            callBack(ret)
        end
    end
    socketHelper:jbtb_goStart(onRequestEnd)
end


function acJbtbVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJbtbRewardSD"
    local td=acJbtbRewardSD:new()
    td:init(layerNum)
end

function acJbtbVoApi:dispose()
end

