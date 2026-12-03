acCypwVoApi={
	
}

function acCypwVoApi:getAcVo()
	return activityVoApi:getActivityVo("cypw")
end

function acCypwVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCypwVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acCypwVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acCypwVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCypwVoApi:canReward()
    local taskTb = self:getTaskTb()
    for i=1,#taskTb do
        if self:taskIsFinish( i ) == 1 then
            return true
        end
    end
	return false
end

function acCypwVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCypwVoApi:getLevelLimit( )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.levelLimit then
		return vo.acCfg.levelLimit
	end
	return 0
end

--添加活动时间文字
function acCypwVoApi:addTimeDes(parent, infoKey, layerNum, infoNum, st, et, posTb, ptb,bgpic,CCRect)
    ptb = ptb or {}
    local sy=ptb.sy or G_VisibleSizeHeight-160

    local titleW = ptb.titleW or G_VisibleSizeWidth-40
    local titleH = ptb.titleH or 80
    local keyIdx = string.find(infoKey,"_")
    local key = keyIdx and string.sub(infoKey,1,keyIdx-1) or infoKey
    local vo = activityVoApi:getActivityVo(key)
    local bg = bgpic or "ac_common_infoBkg2.png"
    local CCrect = CCRect or CCRect(50,40,1,1)
    local paramTb
    if ptb.paramTb then
        paramTb = ptb.paramTb
    end

    local backSprie = G_addScale9Sp(parent, ccp(20, sy), bg, CCrect, CCSizeMake(titleW, titleH), {anchorCcp=ccp(0,1)} )
    
    local anchorCcp=ptb.anchorCcp or ccp(0.5,1) -- 锚点
    local childNum=ptb.childNum or 1-- 加载层级
    local fsize=ptb.fsize or G_getLS(24,18)-- 文字大小
    local fColor=ptb.fColor or G_ColorYellow-- 文字颜色

    local timeLb1
    local timeLb2
    local timeStr=""
    local gap = ptb.gap or 0
    local posTb = posTb or ccp(backSprie:getContentSize().width*0.5, backSprie:getContentSize().height -10+gap)
    timeLb1 = G_addLb(backSprie, posTb, getlocal("activity_timeLabel"), fsize, {anchorCcp=anchorCcp, fColor=fColor})
    posTb.y=posTb.y-timeLb1:getContentSize().height-5
    timeStr=activityVoApi:getActivityTimeStr(st, et)
    timeLb2 = G_addLb(backSprie, posTb, timeStr, fsize, {anchorCcp=anchorCcp, fColor=fColor})

    local tb = {paramTb = paramTb}
    G_addInfoBtn(backSprie, layerNum, ccp(titleW-50, titleH/2), infoNum, "ac_"..infoKey.."_info",tb)

    return backSprie
end

--任务完成情况（后端）
function acCypwVoApi:getTaskTb( ... )
	local vo = self:getAcVo()
	if vo and vo.taskTb then
		return vo.taskTb
	end
	return {}
end

--任务奖励（任务每天重置）：index=排序，type=任务类型（xf=累计消费钻石数，dl2=当天登陆游戏，pb=飞机技能抽奖x次，fc=携带飞机在大地图战斗胜利X次，fj=升级一次飞机技能，pj=配件精炼X次，zd=装备大师洗练X次（装备精华洗练或钻石洗练）,bj=完成x个补给舰任务），value=任务参数，limit=每天最多可完成次数（若不填，表示不限次），r=奖励内容
function acCypwVoApi:getTaskRewardList(  )
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.taskRewardList then
		return vo.acCfg.taskRewardList
	end
	return {}
end

--tab1任务完成与否
function acCypwVoApi:taskIsFinish( idx )
    local taskTb= (self:getTaskTb())[idx]
    local taskRewardList = (self:getTaskRewardList())[idx]
    local value = taskRewardList.value1
    local limit = taskRewardList.limit
    local state 
    if taskTb[2]==limit then
        state=3  --已完成
    else
        if ((taskTb[2]+1)*value)<=taskTb[1] then
            state=1  --可领取
        else
            state=2  --进行中
        end
    end
    return state
end

--任务可领取个数
function acCypwVoApi:taskRechargeNum(idx )
    local taskTb= (self:getTaskTb())[idx]
    local taskRewardList = (self:getTaskRewardList())[idx]
    local value = taskRewardList.value1
    local limit = taskRewardList.limit
    if taskTb[2]==limit then
        return 0
    elseif taskTb[1]<value then
        return 0
    else
        local num1 = limit - taskTb[2]
        local num2 = math.floor((taskTb[1]-value*taskTb[2])/value)
        return math.min(num1,num2)
    end
end

--任务排序
function acCypwVoApi:getSortTaskList()
    local vo = self:getAcVo()
    if vo and vo.acCfg and vo.acCfg.taskRewardList then
        local taskList = G_clone(vo.acCfg.taskRewardList)
        local function sortFunc(a,b)
           local w1 = self:taskIsFinish(a.index)*1000+a.index
           local w2 = self:taskIsFinish(b.index)*1000+b.index
           if w1<w2 then
            return true
           end
           return false
        end
        table.sort( taskList, sortFunc )
        return taskList
    end
    return {}
end

--飞行高度
function acCypwVoApi:getprop1Num( ... )
    local vo = self:getAcVo()
    if vo and vo.prop1Num then
        return vo.prop1Num
    end
    return 0
end

--加速器数量
function acCypwVoApi:getprop2Num( ... )
    local vo = self:getAcVo()
    if vo and vo.prop2Num then
        return vo.prop2Num
    end
    return 0
end

--商店已购买次数
function acCypwVoApi:getShopBuyTb( ... )
    local vo = self:getAcVo()
    if vo and vo.shopBuyTb then
        return vo.shopBuyTb
    end
    return 0
end

--积分进度解锁抵扣券上限：index=排序，needScore=需要积分（表现为飞机高度值），unlockLimit=解锁购买每个商品可使用抵扣券数量上限
function acCypwVoApi:getUnlockLimitList(  )
    local vo = self:getAcVo()
    if vo and vo.acCfg and vo.acCfg.unlockLimitList then
        return vo.acCfg.unlockLimitList
    end
    return {}
end

--商店：index=排序，limit=活动期间每日限购次数（每天0点重置限购次数），gems=价格（钻石），r=商品内容
function acCypwVoApi:getShopList(  )
    local vo = self:getAcVo()
    if vo and vo.acCfg and vo.acCfg.shopList then
        return vo.acCfg.shopList
    end
    return {}
end


function acCypwVoApi:getPercent(  )
    local prop1Num = self:getprop1Num()
    local unlockLimitList = self:getUnlockLimitList()
    local beginScore
    local needScore
    local unlockLimitNow
    local unlockLimitNext
    local per = 0
    local num = 1
    local showNum = 1
    if prop1Num<unlockLimitList[1].needScore then
        beginScore = 0
        needScore = unlockLimitList[1].needScore
        unlockLimitNow = 0
        unlockLimitNext = unlockLimitList[1].unlockLimit
        per = (prop1Num/(needScore - beginScore))*100
        showNum=prop1Num - beginScore
    elseif  prop1Num>=unlockLimitList[#unlockLimitList].needScore then
        beginScore = unlockLimitList[#unlockLimitList-1].needScore
        needScore = unlockLimitList[#unlockLimitList].needScore
        unlockLimitNow = unlockLimitList[#unlockLimitList].unlockLimit
        unlockLimitNext = unlockLimitList[#unlockLimitList].unlockLimit
        per = 100
        num = #unlockLimitList
        showNum=needScore
    else
        for k,v in pairs(unlockLimitList) do
            if prop1Num<v.needScore then
                beginScore = unlockLimitList[k-1].needScore
                needScore = v.needScore
                unlockLimitNow = unlockLimitList[k-1].unlockLimit
                unlockLimitNext = v.unlockLimit
                num=k
                break
            -- else
            --     beginScore = v.needScore
            --     needScore = unlockLimitList[k+1].needScore
            --     unlockLimitNow = unlockLimitList[k-1].unlockLimit
            --     unlockLimitNext = v.unlockLimit
            --     num=k+1
            end
        end
        per = (prop1Num-beginScore)/(needScore-beginScore)*100
        showNum=prop1Num

    end
    return  per,num,needScore,unlockLimitNow,unlockLimitNext,showNum
end


function acCypwVoApi:getEqualGems(  )
    local vo = self:getAcVo()
    if vo and vo.acCfg and vo.acCfg.equalGems then
        return vo.acCfg.equalGems
    end
    return 0
end

function acCypwVoApi:refreshTab1( ... )
    local vo = self:getAcVo()
    local taskRewardList = self:getTaskRewardList()
    local index
    for k,v in pairs(taskRewardList) do
        if v.type=="dl2" then
            index = k
        end
    end
    if vo and vo.taskTb then
        for k,v in pairs(vo.taskTb) do
            if k ==index then
                v ={1,0}
            else
                v ={0,0}
            end
        end
    end
end

function acCypwVoApi:refreshTab2( ... )
    local vo = self:getAcVo()
    if vo and vo.shopBuyTb then
        for k,v in pairs(vo.shopBuyTb) do
            v=0
        end
    end
end

--完成任务
function acCypwVoApi:taskSocket( i,callback,num )
    local function rewardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.cypw then
                self:updateData(sData.data.cypw)
                FormatItem2(sData.data.cypw.reward,true,true)
                G_dadian2("ac_cypw_task_"..i,num)
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:cypw_task(i,rewardCallback)
end


--商店购买
function acCypwVoApi:shopSocket( i,u,callback )
    local function rewardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.cypw then
                self:updateData(sData.data.cypw)
                FormatItem2(sData.data.cypw.reward,true,true)
                G_dadian2("ac_cypw_shop_"..i,1)
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:cypw_shop(i,u,rewardCallback)
end