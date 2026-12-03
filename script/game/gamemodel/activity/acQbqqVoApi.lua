acQbqqVoApi = {
    rankNum = -1,
}

function acQbqqVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("qbqq")
    return self.vo
end

function acQbqqVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acQbqqVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

--是否有可领奖的
-- function acQbqqVoApi:canReward()
--     local able = false
--     -- local extraAble = self:boxCanReward()  --宝箱进度奖励
--     -- if extraAble then
--     --     able = true
--     -- end

--     local taskAble = self:getTaskRedPoint()   --任务奖励
--     if taskAble then
--         able = true
--     end

--     -- local chargeAble = self:isGetChargeReward()   --累计充值奖励
--     -- if chargeAble then
--     --     able = true
--     -- end

--     return able
-- end

function acQbqqVoApi:isBegin()
    local able = false
	if self.vo and self.vo.s and self.vo.s > 0 then
        able = true
    end
    return able
end


function acQbqqVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

-- function acQbqqVoApi:isFree()
--     local able = false
-- 	if self.vo and self.vo.f and self.vo.f > 0 then
--         able = true
--     end
--     return able
-- end

function acQbqqVoApi:getSortData()
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList) do
        local tempData = G_clone(value)
        tempData.sortIndex = value.index
        local state = self:checkTaskState(value.index)
        if state == 1 then
            tempData.sort = 200
        elseif state == 2 then
            tempData.sort = 300
        elseif state == 3 then
            tempData.sort = 100
        end
        temp[#temp+ 1] = tempData
    end
    table.sort(temp,function(t1,t2)
        if t1.sort > t2.sort then
            return t1.sort > t2.sort
        elseif t1.sort == t2.sort then
            return t1.sortIndex < t2.sortIndex
        end
    end)
    return temp
end

function acQbqqVoApi:getAcCfg(key)
    local vo = self:getAcVo()
    if vo and vo.acCfg then
        if key then
            return vo.acCfg[key]
        else
            return vo.acCfg
        end
    end
    return nil
end

--任务状态 1未完成 2 已完成未领取 3已领取 
function acQbqqVoApi:checkTaskState(id)
    local vo = self:getAcVo()
	local task = vo.task 
	local cfg = vo.acCfg.taskList[id] 
    
    if not cfg then
        return 1,0,0,0,0
    end

	local limit = cfg.limit

    local max = cfg.para2 or cfg.para1 

	if not task or SizeOfTable(task) == 0 then 
        return 1,0,max,0,limit
    end

	if not task[id] then
		return 1,0,max,0,limit
	end

    local cur = task[id][1]  --任务进度
    local pro = task[id][2]	 --领取次数

	if limit == -1 or limit > 1  then			--不限次数
		cur = math.floor((cur - pro * max))
	end

    if limit ~= -1 and pro >= limit then
        return 3,cur,max,pro,limit
    end
   
    if cur < max then
        return 1,cur,max,pro,limit
    else
        return 2,cur,max,pro,limit
    end
end


function acQbqqVoApi:getRdStateByQuality(quality)
    local num = 0
    local rList = acQbqqVoApi:getRlData()
    for k, v in pairs(rList) do
        if v == quality then
            num = num + 1
        end
    end
    return num
end

-- 是不是领奖期
function acQbqqVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < 86400) then
		isRewardTime = true
	end
	if showTips == true and isRewardTime == true then
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
	end
	return isRewardTime
end

-- 领排行奖励
function acQbqqVoApi:getRankReward(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.qbqq and sData.data.qbqq.reward then
				FormatItem2(sData.data.qbqq.reward, true, true)
			end

			if sData.data.qbqq then
				self:updateData(sData.data.qbqq)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:qbqq_rankreward(requestCallBack)
end

function acQbqqVoApi:getPreRewardData()
    local temp = {}
    temp[1] = FormatItem(self.vo.acCfg.finishReward,nil,true)
    temp[2] = FormatItem(self.vo.acCfg.showR1,nil,true)
    temp[3] = FormatItem(self.vo.acCfg.showR2,nil,true)
    return temp
end

--是否是第一次领奖
function acQbqqVoApi:isFristCharge()
   local able = true
   if self.vo and self.vo.n and self.vo.n > 0 then
        able = false
   end
   return able
end


function acQbqqVoApi:getChargeRewardData()
    local temp = {}
    local chargeReward = acQbqqVoApi:getAcCfg("chargeReward")
    local firstChargeReward = acQbqqVoApi:getAcCfg("firstChargeReward")
    if self:isFristCharge() then
        return firstChargeReward
    else
        return chargeReward 
    end
end

--是否可以领取充值奖励
function acQbqqVoApi:isGetChargeReward()
    -- local num = 0
    -- local able = false
    -- local chargeGem = self:getAcCfg("chargeGem")
    -- if self.vo and self.vo.c then
    --     local n = self.vo.n or 0
    --     num = (self.vo.c - (n * chargeGem)) / chargeGem
    --     if math.floor(num) > 0 then
    --         able = true
    --     end
    -- end
    return false
 end

 --1未完成 2 可领取 3 已经领取
function acQbqqVoApi:getBoxState(idx,attackNum)
    local taskList = acQbqqVoApi:getAcCfg("taskList")
    local tfg = taskList[2]
    local cfg = tfg and tfg[idx]
    local score = cfg.value or 0

    if self:getBoxTaskState(idx) then
        return 3
    end
    local condition = false 
    if self.vo.tk then
        local fshh1 = self.vo.tk["fshh1"]
        if fshh1 then
            local num  = fshh1["t" ..cfg.shipType]
            if num and num >= cfg.condition then
                condition = true
            end
        end
    end
    if attackNum >= score and condition then
        return 2
    end

    return 1
end

function acQbqqVoApi:getSelfKillNum(idx)
    local tempNum = 0
    local maxNum = 0
    local taskList = acQbqqVoApi:getAcCfg("taskList")
    local tfg = taskList[2]
    local cfg = tfg and tfg[idx]
    maxNum = cfg.condition or 0
    if self.vo.tk then
        local fshh1 = self.vo.tk["fshh1"]
        if fshh1 and cfg then
            local num  = fshh1["t" ..cfg.shipType]
            if num then
                tempNum = num > maxNum and maxNum or num
            end
        end
    end
    return tempNum,maxNum
end

-- 排行榜数据
function acQbqqVoApi:requestRankData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			-- if sData.data then
			-- 	self:updateData(sData.data)
			-- end
			if sData.data.rlist then
                for k, v in pairs(sData.data.rlist) do
                    if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
                        self.rankNum = k
                    end
                end
                if callback then
                    callback(sData.data.rlist)
                end
            end
		end
	end
	socketHelper:qbqq_getrank(realSwitchSubTab)
end
 

function acQbqqVoApi:hasRankR()
	local vo = acQbqqVoApi:getAcVo()
	local rankNum = self:getSelfRank()
	if rankNum > 0 and self:isRewardTime() == true and vo and not vo.rank then
		return  true
	else
		return false
	end
end

function acQbqqVoApi:getSelfRank()
	return self.rankNum
end

function acQbqqVoApi:showResultDialog(params) 
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFshhResultDialog"
    local td = acFshhResultDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = "",
        noTouch = false,
        isUseAmi = true,
        ship = params.ship,
        closeUseAmi = true,
        bkg = "BlackBg.png",
        dataTb = params.dataTb,
        closeCallBack = params.closeCallBack,
    }
    td:init(initData)
end

--是否是第一次领奖
function acQbqqVoApi:getShipCfg()
    local temp = {}
    if self.vo and SizeOfTable(self.vo.ship) > 0 then
        local group = self:getAcCfg("group")
        -- local shipG = group[self.vo.gid]
        local shipList = self:getAcCfg("shipList")
        for key, value in pairs(self.vo.ship) do
            table.insert(temp,shipList[value[4]])
        end
    end
    return temp
 end

--获得船的状态 1 正常 2着火破损 3死亡
function acQbqqVoApi:getShipState(id)
     -- [
        --     2,  -- 贴纸位置
        --     100,  -- 剩余血量
        --     0  -- 已观察次数
        -- ],
    local state = 1
    if SizeOfTable(self.vo.ship) == 0 then 
        return 3
    end
    local cfg = self:getShipCfg()
    local shipCfgHp = cfg[id].hp
    local shipHp = self.vo.ship[id][2]
    if shipHp <= 0 then
        state = 3
    elseif shipHp < shipCfgHp then
        state = 2
    elseif shipHp == shipCfgHp then
        state = 1
    end
    return state
end

function acQbqqVoApi:attack(shipid,atp,callBack,canBack)
    local function attackFunc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fshh then
            acQbqqVoApi:updateData(sData.data.fshh)
            if sData.data.fshh.reward then
                FormatItem2(sData.data.fshh.reward, true, true)
            end
           if callBack then
                callBack()
           end
           if sData.data.fshh.kill then 
                self:syncData(205,{kill = sData.data.fshh.kill})
           end
        else
            if canBack then
                canBack()
           end
        end
    end
    socketHelper:fshh_attack(shipid,atp,attackFunc)
end

function acQbqqVoApi:buyFind(callBack,canBack)
    local function attackFunc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fshh then
            acQbqqVoApi:updateData(sData.data.fshh)
           if callBack then
                callBack()
           end
        else
            if canBack then
                canBack()
           end
        end
    end
    socketHelper:fshh_buyfind(attackFunc)
end

function acQbqqVoApi:getFindCostNum()
   local costNum = 0
   local addCost = self:getAcCfg("addCost")
   if self.vo and self.vo.a7 and self.vo.a7 > 0 then
        costNum = 0
   else
        local fc = self.vo.fc + 1
        local size = SizeOfTable(addCost)
        local max = fc > size and size or fc
        costNum = addCost[max]
   end
   return costNum
end

function acQbqqVoApi:getAttackProList()
    local attackProps = acQbqqVoApi:getAcCfg("attackProps")
    local attackList = FormatItem(attackProps,nil,true)
    
    for key, value in pairs(attackList) do
        if self.vo[value.key] then
            value.num = self.vo[value.key]
        end
    end
    return attackList
end

function acQbqqVoApi:getProNum(key)
    local num = 0 
    if self.vo[key] then
        num = self.vo[key]
    end
    return num
end

function acQbqqVoApi:isOver()
    local able = false
    local list = self:getAttackProList()
    local p1,p2 = list[1].key,list[2].key
    if self.vo[p1] == 0 and self.vo[p2] == 0 then
        able = true
    end
    return able
end

function acQbqqVoApi:getRlData(isAuto)
    local rl = self.vo.rl
    if isAuto then
        rl = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
    end
    if not rl then
        return {}
    end
    return rl
end


function acQbqqVoApi:getTaskRedByKey(tkey)
    local able = false
    -- local cfg = self.vo.acCfg.taskList[tkey]
    -- for key, value in pairs(cfg) do
    --     local state = self:getTaskState(tkey,value.index)
    --     if state == 2 then
    --         able = true
    --     end
    -- end
    return able
end

function acQbqqVoApi:getTaskRedPoint()
    local able = false
    if self.vo then
        for k,v in pairs(self.vo.acCfg.taskList[1]) do
            local state = self:checkTaskState(v.index)
            if state == 2 then
                able = true
            end
        end
    end   
    return able
end

function acQbqqVoApi:canReward()
    local canReward = false
	local vo = self:getAcVo()

	if activityVoApi:isStart(vo) == false then
		do return false end
	end

    canReward = self:checkTaskReward()

	if canReward == false then
		canReward = self:hasRankR()
	end

	return canReward
end

function acQbqqVoApi:checkTaskReward()
    local able = false
    local list = self:getSortData()
    for k, v in pairs(list) do
        local state = self:checkTaskState(v.index)
        if state == 2 then
            able = true
            break
        end
    end
    return able
end


-- 前端发送同步消息 205
function acQbqqVoApi:syncData(sType,paramTb)
    -- 给军团其他玩家同步数据
    local params = {}
    if sType==205 then -- 全服击杀进度
        params.kill = paramTb.kill
    end
    chatVoApi:sendUpdateMessage(sType,params)
end

-- 前端收取同步消息 205
function acQbqqVoApi:reciveData(sType,params)
    if sType==205 then -- 建筑燃烧
        if params.kill then
            self:updateData(params)
            eventDispatcher:dispatchEvent("fshh.kill.refresh",params)
        end
    end 
end

--是否完美击杀
function acQbqqVoApi:getEndReward()
    local temp = {}
    local temp1 = {}
    local temp_wm = {}
    local temp1_wm = {}
    if self.vo.rw and SizeOfTable(self.vo.rw[2]) > 0 then
        local data = self.vo.rw[2]
        for k, v in pairs(data) do
            if v[1] then
                table.insert(temp,v[1])
                -- for key, value in pairs(v[1]) do
                    
                -- end
            end
            if v[2] then
                table.insert(temp_wm,v[2])
                -- for key, value in pairs(v[2]) do
                --     table.insert(temp_wm,value)
                -- end
            end
        end
    end

    local insert = function(t1,t2)
        for key, value in pairs(t1) do
            local rd = FormatItem(value,nil,true)
            for i,iv in pairs(rd) do
                table.insert(t2,iv)
            end
        end
    end
    insert(temp,temp1)
    insert(temp_wm,temp1_wm)
    return temp1,temp1_wm
end

function acQbqqVoApi:getTextVer()
    local ver = 1
    local textVer = self:getAcCfg("textVer")
    if textVer then
        ver = textVer
    end
    return ver
end

-- 是否是领奖时间
function acQbqqVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acQbqqVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end

function acQbqqVoApi:reset()
    local vo = self:getAcVo()
    if vo then
        vo.bl = 0
        vo.t=base.serverTime
    end
end