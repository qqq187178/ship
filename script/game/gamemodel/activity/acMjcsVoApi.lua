acMjcsVoApi={}

function acMjcsVoApi:getAcVo()
    return activityVoApi:getActivityVo("mjcs")
end

function acMjcsVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acMjcsVoApi:canReward()
    local vo = self:getAcVo()
    if vo==nil or vo.acCfg==nil or vo.loginDay==nil then
        return false
    end
    if self:tab1Reward() then
        return true
    end
    if  self:tab2Reward() then
        return true
    end
    return false
end

function acMjcsVoApi:tab1Reward( ... )
    if self:ifLoginTodayReward() or self:ifCanReceive()==2 then
        return true
    end
    return false
end

function acMjcsVoApi:tab2Reward( ... )
    local num = self:taskListNum()
    local vo = self:getAcVo()
    local finishSituation,receiveSituation = 0,0
    for i=1,num do
        if vo.tab2Version == 2 then -- activeType是2的情况
            finishSituation,receiveSituation = self:taskFinishSituation_v2(i)
            if finishSituation==1 and receiveSituation==0 then
                return true
            end
        else -- activeType是1的情况
            finishSituation,receiveSituation = self:taskFinishSituation(i)
            if finishSituation==1 and receiveSituation==0 then
                return true
            end
        end
    end
    return false
end

--获取后端任务完成情况,finishSituation-完成状态，receiveSituation-领取状态
function acMjcsVoApi:taskFinishSituation(k)
    local vo = self:getAcVo()
    local finishList = {}
    local finishSituation,receiveSituation = 0,0

	if vo and vo.task and vo.task[k] then
		local taskData = vo.task[k]
		local taskCfg = vo.acCfg.taskList[k]

        local value1 = taskCfg.d1
        if taskCfg.type == "fl" then
            value1 = taskCfg.d2
        end
		local taskSchedual = taskData[1]%value1-- 进度
		local taskFinishNum = math.min(math.floor(taskData[1]/value1), taskCfg.limit) -- 任务完成次数
        local canGet = taskData[2] < taskFinishNum -- 领取状态
        
        -- if taskCfg.type == "fl" then
        --     finishSituation,receiveSituation = taskData[1], taskData[2]
        -- else
            if taskFinishNum >= taskCfg.limit then -- 完成次数达到最大
                if canGet then -- 奖励没领
                    finishSituation,receiveSituation = 1,0
                else
                    finishSituation,receiveSituation = 1,1
                end
            else -- 没完成呢
                if canGet then
                    finishSituation,receiveSituation = 1,0
                else
                    finishSituation,receiveSituation = 0,0
                end
            end
        -- end
	end
	return finishSituation,receiveSituation
end

-- 任务完成情况（第二版）
function acMjcsVoApi:taskFinishSituation_v2(k)
    local vo = self:getAcVo()
    local finishList = {}
    local finishSituation,receiveSituation = 0, 0 -- finishSituation （0 没完成 1 完成了） receiveSituation（0 没领 1 领完了）
    local commonRewardState = 0 -- 普通奖励状态
    local chargeRewardState = 0 -- 充值奖励状态 （0 没充值 1 充了没领 2 都领过了）

    if vo and vo.task and vo.task[k] then
        local taskData = vo.task[k]
        commonRewardState = taskData[2]
		local taskCfg = vo.acCfg.taskList[k]
        local value1 = taskCfg.d1
        if taskCfg.type == "jd" then
            value1 = taskCfg.d2
        end
        local taskSchedual = taskData[1] -- 任务进度
        local taskIsFinish = (taskSchedual >= value1)
        if taskIsFinish then -- 任务本身已经完成
            finishSituation = 1
            local chargeNum = taskData[3] or 0 -- 充值次数
            local chargeRewardGetNum = taskData[4] or 0 -- 充值奖励领取次数
            if chargeNum > 0 and chargeRewardGetNum >= chargeNum then -- 充值奖励领完了
                receiveSituation, chargeRewardState = 1,2
            elseif chargeNum <= 0 then -- 没充值
                chargeRewardState = 0
                receiveSituation = commonRewardState -- 没充值的话由普通奖励的状态决定是否有能领的奖励
            elseif chargeNum > 0 and chargeRewardGetNum < chargeNum then -- 充值了，但是奖励没领
                receiveSituation, chargeRewardState = 0,1
            end
        else -- 进度不够，没完成也不能领奖
            finishSituation,receiveSituation, chargeRewardState = 0,0,0
        end
	end
	return finishSituation, receiveSituation, commonRewardState, chargeRewardState
end

-- 第二版任务中普通奖励状态 0 不能领 1 条件够了没领 2 已经领了
function acMjcsVoApi:commonState(idx)
    local finishSituation, receiveSituation, commonRewardState, chargeRewardState = self:taskFinishSituation_v2(idx)
    local state = 0 -- 默认不能领
    if finishSituation == 1 then
        if commonRewardState == 1 then
            state = 2
        elseif commonRewardState == 0 then
            state = 1
        end
    end
    return state
end

-- 第二版任务中充值奖励状态 0 不能领 1 没充值 2 充值了没领奖 3 领完奖了
function acMjcsVoApi:chargeState(idx)
    local finishSituation, receiveSituation, commonRewardState, chargeRewardState = self:taskFinishSituation_v2(idx)
    local state = 0 -- 默认不能领
    if finishSituation == 1 then
        if chargeRewardState == 0 then
            state = 1
        elseif chargeRewardState == 1 then
            state = 2
        elseif chargeRewardState == 2 then
            state = 3
        end
    end
    return state
end

function acMjcsVoApi:setActiveName(name)
    self.name=name
end

-- 是不是今天
function acMjcsVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

-- 活动时间
function acMjcsVoApi:getTimeStr( ... )
    local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

--登录奖励列表
function acMjcsVoApi:loginReward(day)
    local rewardlist={}
    local vo = self:getAcVo()
    if vo then
        local rewardTb = vo.acCfg.landReward[day].reward 
        rewardlist = FormatItem(rewardTb,n)
    end
    return rewardlist
end

--累计登录天数
function acMjcsVoApi:loginDay()
    local vo = self:getAcVo()
    local day = 1
    local cfgLoginNum = 0 --配置中的登录天数
    if vo then
        local rewardTb = vo.acCfg.landReward
        cfgLoginNum=SizeOfTable(rewardTb)
    end
    if vo and vo.loginDay and vo.loginDay[1] and vo.loginDay[1] >= 1 then
        day = vo.loginDay[1]
    end
    if cfgLoginNum < day then
        day=cfgLoginNum
    end
    return day
end

--累计登录领取奖励状态,判断奖励是否可领
function acMjcsVoApi:ifLoginTodayReward()
    local vo = self:getAcVo()
    local cfgLoginNum = 0 --配置中的登录天数
    local day = 1
    if vo then
        local rewardTb = vo.acCfg.landReward
        cfgLoginNum=SizeOfTable(rewardTb)
    end
    if vo and vo.loginDay and vo.loginDay[1] and vo.loginDay[1] > 0 then -- 累计登陆天数
        day = vo.loginDay[1]
    end
    if day>cfgLoginNum then
        day=cfgLoginNum
    end
    if vo then
        if cfgLoginNum>=day then
            if vo.loginDay and vo.loginDay[2] and day > vo.loginDay[2] then
                return true
            end
        end
    end
    return false
end

--获取配置中累计登录的奖励天数，判断是否明日还有奖励
function acMjcsVoApi:ifTomorrowLoginReward()
    local rewardlist={}
    local vo = self:getAcVo()
    local cfgLoginNum = 0 --配置中的登录天数
    local loginDay = self:loginDay() --累计登录天数
    if vo then
        local rewardTb = vo.acCfg.landReward
        cfgLoginNum=SizeOfTable(rewardTb)
    end
    if loginDay<cfgLoginNum then
        return true
    end
    return false
end

--跨天登录奖励处理
function acMjcsVoApi:loginDaySpan()
    local vo = self:getAcVo()
    local loginDay = self:loginDay() -- 已经登陆的天数
    local cfgLoginNum = 0 --配置中的登录天数
    if vo then
        local rewardTb = vo.acCfg.landReward
        cfgLoginNum=SizeOfTable(rewardTb)
    end
    if vo then
        if loginDay<cfgLoginNum then
            vo.loginDay[1]=loginDay+1
        end
    end
end

--充值奖励
function acMjcsVoApi:payRewardList( ... )
    local rewardlist={}
    local diamond = " "
    local count = 0
    local vo = self:getAcVo()
    if vo then
        local rewardTb = vo.acCfg.payReward[1].reward
        rewardlist = FormatItem(rewardTb)
        diamond = vo.acCfg.payReward[1].diamond
        count = vo.acCfg.payReward[1].count
    end
    return rewardlist,diamond,count
end

--获取充值奖励领取的剩余次数
function acMjcsVoApi:payRewardNum( ... )
    local rewardlist,diamond,count = self:payRewardList()
    local num = 0
    local cn = 0
    local vo = self:getAcVo()
    if vo and vo.gb and vo.gb[2] then
        cn = vo.gb[2] -- 后端已领取次数
        if cn>count then
            cn=count
        end
        num = count-cn -- 还能领取多少次
    end
    return cn, num
end

--已充值金额
function acMjcsVoApi:haveRecharge()
    local vo = self:getAcVo()
    local v = 0
    if vo and vo.gb and vo.gb[1] then
        v = vo.gb[1] 
    end
    return v
end

--充值是否可领取
function acMjcsVoApi:ifCanReceive( ... )
    local rewardlist,diamond,count = self:payRewardList()
    local cn,num = self:payRewardNum()
    local haveRecharge = self:haveRecharge()
    local canRewardNum = math.floor(haveRecharge/diamond)  -- 实际能领取的次数
    local situation = canRewardNum-cn
    local judge = 0 --不可领取
    if cn==count then
        judge=1  --没有领取机会
    elseif situation>0 then
        judge=2 --可领取
    end
    return judge
end

--充值未领取次数
function acMjcsVoApi:canReceiveNum( ... )
    local rewardlist,diamond,count = self:payRewardList()
    local cn,num = self:payRewardNum()
    local haveRecharge = self:haveRecharge()
    local canRewardNum = math.floor(haveRecharge/diamond)-cn  --实际能领取的次数
    if canRewardNum>num then
        canRewardNum=num
    end
    local situation = canRewardNum
    return situation
end

--下方金币购买项的配置
function acMjcsVoApi:shopSell(idx)
    local vo = self:getAcVo()
    local shopSellList = ""
    local commodityCost = ""
    local commodityCount = 0
    local commodityList = vo.acCfg.shop
    if vo and commodityList then
        local commodityTb = commodityList[idx].item
        shopSellList = FormatItem(commodityTb)
        commodityCost = commodityList[idx].cost
        commodityCount = commodityList[idx].count      
    end
    return shopSellList,commodityCost,commodityCount
end

--下方金币购买项的数量（配置里的）
function acMjcsVoApi:shopSellNum( ... )
    local vo = self:getAcVo()
    local commodityNum = 0
    local commodityList = vo.acCfg.shop
    if vo and commodityList then
         commodityNum = SizeOfTable(commodityList)
    end
    return commodityNum
end

--后端返回的购买数量
function acMjcsVoApi:purchaseQuantity(idx)
    local vo = self:getAcVo()
    local purchaseNum = 0  --后端返回的已购买的数量
    if vo then
        if vo.shop and vo.shop[idx] ~= nil then
            purchaseNum = vo.shop[idx]
        end
    end
    return purchaseNum
end

--判断购买是否达到上限
function acMjcsVoApi:shopIsNotFinish(idx)
    local vo = self:getAcVo()
    local purchaseNum = self:purchaseQuantity(idx)  --后端返回的已购买的数量
    local shopSellList,commodityCost,commodityCount = self:shopSell(idx) --配置里的限购数量
    if purchaseNum<commodityCount then
        return true
    end
    return false
end

--限购数量描述（配置加后端返回）
function acMjcsVoApi:limitedPurchaseQuantityDes(idx)
    local vo = self:getAcVo()
    local purchaseNum = self:purchaseQuantity(idx)  --后端返回的已购买的数量
    local shopSellList,commodityCost,commodityCount = self:shopSell(idx) --配置里的限购数量
    local str = "i"..idx
    return getlocal("activity_mjcs_tab1_des4",{purchaseNum,commodityCount})
end

function acMjcsVoApi:getSortTaskList()
    local vo = self:getAcVo()
    if vo and vo.acCfg and vo.acCfg.taskList then
        local taskList = G_clone(vo.acCfg.taskList)
        local function sortFunc(a,b)
            local w1 = self:taskIsFinish(a.id)*1000+a.id
            local w2 = self:taskIsFinish(b.id)*1000+b.id
            if w1<w2 then
                return true
            end
            return false
        end
        table.sort(taskList, sortFunc)
        return taskList
    end
    return {}
end

--tab2任务列表,taskRwardList-奖励列表，tasktype-任务类型，taskLimit-任务，starClass-将领星级
function acMjcsVoApi:taskList(idx)
    local vo = self:getAcVo()
    local taskRwardList_common = {}
    local taskRwardList_charge = {}
    if vo and vo.acCfg.taskList then
        local taskList = vo.acCfg.taskList
        taskRwardList_common = FormatItem(taskList[idx].reward,nil,true)
        if taskList[idx].chargeReward then
            taskRwardList_charge = FormatItem(taskList[idx].chargeReward,nil,true)
        end
    end
    return taskRwardList_common, taskRwardList_charge
end

--tab2任务列表数量
function acMjcsVoApi:taskListNum( ... )
    local vo = self:getAcVo()
    local num = 0
    if vo and vo.acCfg.taskList then
        local taskList = vo.acCfg.taskList
        num = SizeOfTable(taskList)
    end
    return num
end

--tab2任务完成与否
function acMjcsVoApi:taskIsFinish(idx)
    local vo = self:getAcVo()
    local finishSituation,receiveSituation, commonState, chargeState
    if vo.tab2Version == 2 then -- activeType是2的情况
        finishSituation,receiveSituation = self:taskFinishSituation_v2(idx)
    else -- activeType是1的情况
        finishSituation,receiveSituation = self:taskFinishSituation(idx)
    end
    local judge 
    if finishSituation==0 then
        judge=1  --未完成
    else
        if vo.tab2Version == 2 then
            local chargeState = acMjcsVoApi:chargeState(idx)
            if chargeState == 3 then
                judge=2 -- 已领取
            else
                judge=0
            end
        else
            if receiveSituation==0 then
                judge=0  --完成未领取
            else
                judge=2  --已领取
            end
        end
    end
    return judge
end

-- 从前一天过度到后一天时重新获取数据
function acMjcsVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
	-- 	local function updateRefreshTs()
			acVo.refreshTs = base.serverTime + 86400
	-- 	end
	-- 	self:requestInitData(updateRefreshTs)		
	end
end

-- 领任务奖励
function acMjcsVoApi:socketMjcsTask(t,refreshFunc,i)
    local function callBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.mjcs then
                self:updateData(sData.data.mjcs)
            end
            
            local reward={}
            if sData and sData.data and sData.data.mjcs then
                local item=FormatItem(sData.data.mjcs.reward)
                for k,v in pairs(item) do
                    table.insert(reward,v)
                    if v.type == "h" then
                        heroVoApi:addSoul(v.key,v.num)
                    else
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end
            end
            if refreshFunc then
                refreshFunc(reward)
            end
        end
    end
    socketHelper:acMjcsSocketTask(t,callBack,i)
end

-- 买东西
function acMjcsVoApi:socketMjcsBuy(refreshFunc,index,num)
    local function callBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.mjcs then
                self:updateData(sData.data.mjcs)
            end
            local reward={}
            if sData and sData.data and sData.data.mjcs then
                local item=FormatItem(sData.data.mjcs.reward)
                for k,v in pairs(item) do
                    table.insert(reward,v)
                    if v.type == "h" then
                        heroVoApi:addSoul(v.key,v.num)
                    else
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end
            end
            -- 打点
			G_dadian2("ac_mjcs_exchange_"..index, num)
            if refreshFunc then
                refreshFunc(reward)
            end
        end
    end
    socketHelper:acMjcsSocketBuy(callBack,index,num)
end

-- 刷新接口
function acMjcsVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.mjcs then
            self:updateData(sData.data.mjcs)
            if callBack then
            	callBack()
            end
        end
        -- print(debug.traceback())
    end
	socketHelper:mjcs_refresh(requestCallBack)
end

-- 领直购奖励
function acMjcsVoApi:getZgReward(i, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            if sData.data.mjcs then
                self:updateData(sData.data.mjcs)
            end
            if sData.data.mjcs.reward then

                local award = FormatItem(sData.data.mjcs.reward,true)
                for k,v in pairs(award) do
                    if v.type=="h" then
                        heroVoApi:addSoul(v.key,v.num)
                    else
                        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                    end
                end
                G_showRewardTip(award,true)

                -- 打点
                G_dadian2("ac_mjcs_getZgreward_"..i)

				-- FormatItem2(sData.data.mjcs.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
        -- print(debug.traceback())
    end
    socketHelper:mjcs_zgreward(i, requestCallBack)
end

function acMjcsVoApi:showHeroInfo(hid,layerNum)
    local skills = {}
    for k,v in pairs(heroListCfg[hid].skills) do
        skills[v[1]]=1
    end
    local vo = heroVo:new()
    vo:initWithData(hid,{80,0,6,skills})
    heroVoApi:showHeroInfoSmallDialog(vo,true,true,layerNum)
end

function acMjcsVoApi:isEnd()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et then
        return false
    end
    return true
end

function acMjcsVoApi:getVersion()
    local vo = self:getAcVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acMjcsVoApi:addActivieIcon()
    spriteController:addPlist("public/activeCommonImage3.plist")
    spriteController:addTexture("public/activeCommonImage3.png")
end

function acMjcsVoApi:removeActivieIcon()
    spriteController:removePlist("public/activeCommonImage3.plist")
    spriteController:removeTexture("public/activeCommonImage3.png")
end

