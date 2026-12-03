acMmpyVoApi = {
    rankNum = -1,
}

function acMmpyVoApi:getAcVo()
    return activityVoApi:getActivityVo("mmpy")
end

function acMmpyVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acMmpyVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acMmpyVoApi:main(layerNum)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.mmpy then
            self:updateData(sData.data.mmpy) 
            require "luascript/script/game/scene/gamedialog/activityAndNote/mmpy/acMmpyDialog"
            local openDialog=acMmpyDialog:new()
            local acTitle =  getlocal('activity_mmpy_title_v' .. vo.appear)
            local tabTb = {getlocal("ac_mmpy_tab1_v" .. vo.appear),getlocal("ac_mmpy_tab2_v" .. vo.appear),getlocal("ac_mmpy_tab3_v" .. vo.appear)}
            local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum,nil,nil,1);
            sceneGame:addChild(vd,layerNum + 1)
        end
    end
    socketHelper:mmpy_get(realSwitchSubTab)
end


function acMmpyVoApi:isBegin()
    local vo = self:getAcVo()
    local able = false
	if vo and vo.s and vo.s > 0 then
        able = true
    end
    return able
end


function acMmpyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.b and vo.b[1] then
		isToday=G_isToday(vo.b[1])
	end
	return isToday
end

function acMmpyVoApi:getSortData()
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

function acMmpyVoApi:getAcCfg(key)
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
function acMmpyVoApi:checkTaskState(id)
    local vo = self:getAcVo()
	local task = vo.task 
	local cfg = vo.acCfg.taskList[id] 
    local type = cfg.type
    local tr = vo.tr and vo.tr[type] or {}
    
    if not cfg then
        return 1,0,0,0,0
    end

	local limit = cfg.limit

    local max = cfg.para

	if not task or SizeOfTable(task) == 0 then 
        return 1,0,max,0,limit
    end

	if not task[type] then
		return 1,0,max,0,limit
	end

    local cur = task[type] or 0
    local pro = 0--task[id][2]	 --领取次数

	-- if limit == -1 or limit > 1  then			--不限次数
	-- 	cur = math.floor((cur - pro * max))
	-- end

    if limit ~= -1 then
        if G_table_contains(tr, id) then
            return 3,cur,max,1,limit  
        end
    end
   
    if cur < max then
        return 1,cur,max,pro,limit
    else
        return 2,cur,max,pro,limit
    end
end


function acMmpyVoApi:getRdStateByQuality(quality)
    local num = 0
    local rList = acMmpyVoApi:getRlData()
    for k, v in pairs(rList) do
        if v == quality then
            num = num + 1
        end
    end
    return num
end

-- 是不是领奖期
function acMmpyVoApi:isRewardTime(showTips)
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
function acMmpyVoApi:getRankReward(rank,callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data and sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data.mmpy then
				self:updateData(sData.data.mmpy)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:mmpy_rankreward(rank,requestCallBack)
end

function acMmpyVoApi:getPreRewardData()
    local vo = self:getAcVo()
    local temp = {}
    temp[1] = FormatItem(vo.acCfg.finishReward,nil,true)
    temp[2] = FormatItem(vo.acCfg.showR1,nil,true)
    temp[3] = FormatItem(vo.acCfg.showR2,nil,true)
    return temp
end

--是否是第一次领奖
function acMmpyVoApi:isFristCharge()
    local vo = self:getAcVo()
   local able = true
   if vo and vo.n and vo.n > 0 then
        able = false
   end
   return able
end


function acMmpyVoApi:getChargeRewardData()
    local temp = {}
    local chargeReward = acMmpyVoApi:getAcCfg("chargeReward")
    local firstChargeReward = acMmpyVoApi:getAcCfg("firstChargeReward")
    if self:isFristCharge() then
        return firstChargeReward
    else
        return chargeReward 
    end
end

--是否可以领取充值奖励
function acMmpyVoApi:isGetChargeReward()
    return false
 end

 --1未完成 2 可领取 3 已经领取
function acMmpyVoApi:getBoxState(idx,attackNum)
    local vo = self:getAcVo()
    local taskList = acMmpyVoApi:getAcCfg("taskList")
    local tfg = taskList[2]
    local cfg = tfg and tfg[idx]
    local score = cfg.value or 0

    if self:getBoxTaskState(idx) then
        return 3
    end
    local condition = false 
    if vo.tk then
        local fshh1 = vo.tk["fshh1"]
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

function acMmpyVoApi:getSelfKillNum(idx)
    local vo = self:getAcVo()
    local tempNum = 0
    local maxNum = 0
    local taskList = acMmpyVoApi:getAcCfg("taskList")
    local tfg = taskList[2]
    local cfg = tfg and tfg[idx]
    maxNum = cfg.condition or 0
    if vo.tk then
        local fshh1 = vo.tk["fshh1"]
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
function acMmpyVoApi:requestRankData(callback)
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
	socketHelper:mmpy_getrank(realSwitchSubTab)
end
 

function acMmpyVoApi:hasRankR()
	local vo = acMmpyVoApi:getAcVo()
	local rankNum = self:getSelfRank()
	if rankNum > 0 and self:isRewardTime() == true and vo and not vo.rank then
		return  true
	else
		return false
	end
end

function acMmpyVoApi:getSelfRank()
	return self.rankNum
end

function acMmpyVoApi:showResultDialog(params) 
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
function acMmpyVoApi:getShipCfg()
    local vo = self:getAcVo()
    local temp = {}
    if vo and SizeOfTable(vo.ship) > 0 then
        local group = self:getAcCfg("group")
        local shipList = self:getAcCfg("shipList")
        for key, value in pairs(vo.ship) do
            table.insert(temp,shipList[value[4]])
        end
    end
    return temp
 end

--获得船的状态 1 正常 2着火破损 3死亡
function acMmpyVoApi:getShipState(id)
     -- [
        --     2,  -- 贴纸位置
        --     100,  -- 剩余血量
        --     0  -- 已观察次数
        -- ],
    local vo = self:getAcVo()
    local state = 1
    if SizeOfTable(vo.ship) == 0 then 
        return 3
    end
    local cfg = self:getShipCfg()
    local shipCfgHp = cfg[id].hp
    local shipHp = vo.ship[id][2]
    if shipHp <= 0 then
        state = 3
    elseif shipHp < shipCfgHp then
        state = 2
    elseif shipHp == shipCfgHp then
        state = 1
    end
    return state
end

function acMmpyVoApi:attack(shipid,atp,callBack,canBack)
    local function attackFunc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fshh then
            acMmpyVoApi:updateData(sData.data.fshh)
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

function acMmpyVoApi:buyFind(callBack,canBack)
    local function attackFunc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fshh then
            acMmpyVoApi:updateData(sData.data.fshh)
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

function acMmpyVoApi:getFindCostNum()
    local vo = self:getAcVo()
   local costNum = 0
   local addCost = self:getAcCfg("addCost")
   if vo and vo.a7 and vo.a7 > 0 then
        costNum = 0
   else
        local fc = vo.fc + 1
        local size = SizeOfTable(addCost)
        local max = fc > size and size or fc
        costNum = addCost[max]
   end
   return costNum
end

function acMmpyVoApi:getAttackProList()
    local vo = self:getAcVo()
    local attackProps = acMmpyVoApi:getAcCfg("attackProps")
    local attackList = FormatItem(attackProps,nil,true)
    
    for key, value in pairs(attackList) do
        if vo[value.key] then
            value.num = vo[value.key]
        end
    end
    return attackList
end

function acMmpyVoApi:getProNum(key)
    local vo = self:getAcVo()
    local num = 0 
    if vo[key] then
        num = vo[key]
    end
    return num
end

function acMmpyVoApi:isOver()
    local vo = self:getAcVo()
    local able = false
    local list = self:getAttackProList()
    local p1,p2 = list[1].key,list[2].key
    if vo[p1] == 0 and vo[p2] == 0 then
        able = true
    end
    return able
end

function acMmpyVoApi:getRlData()
    local vo = self:getAcVo()
    local rl = vo.info
    -- if isAuto then
    --     rl = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
    -- end
    if not rl then
        return {}
    end
    return rl
end


function acMmpyVoApi:getTaskRedByKey(tkey)
    local able = false
    return able
end

function acMmpyVoApi:getTaskRedPoint()
    local vo = self:getAcVo()
    local able = false
    if vo then
        for k,v in pairs(vo.acCfg.taskList[1]) do
            local state = self:checkTaskState(v.index)
            if state == 2 then
                able = true
            end
        end
    end   
    return able
end

function acMmpyVoApi:canReward()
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

function acMmpyVoApi:checkTaskReward()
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
function acMmpyVoApi:syncData(sType,paramTb)
    -- 给军团其他玩家同步数据
    local params = {}
    if sType==205 then -- 全服击杀进度
        params.kill = paramTb.kill
    end
    chatVoApi:sendUpdateMessage(sType,params)
end

-- 前端收取同步消息 205
function acMmpyVoApi:reciveData(sType,params)
    if sType==205 then -- 建筑燃烧
        if params.kill then
            self:updateData(params)
            eventDispatcher:dispatchEvent("fshh.kill.refresh",params)
        end
    end 
end

--是否完美击杀
function acMmpyVoApi:getEndReward()
    local vo = self:getAcVo()
    local temp = {}
    local temp1 = {}
    local temp_wm = {}
    local temp1_wm = {}
    if vo.rw and SizeOfTable(vo.rw[2]) > 0 then
        local data = vo.rw[2]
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

function acMmpyVoApi:getTextVer()
    local ver = 1
    local textVer = self:getAcCfg("textVer")
    if textVer then
        ver = textVer
    end
    return ver
end

-- 是否是领奖时间
function acMmpyVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acMmpyVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end

function acMmpyVoApi:reset()
    local vo = self:getAcVo()
    if vo and vo.b then
        if vo.b[1] then
            vo.b[1] = base.serverTime
        end
        if vo.b[2] then
            vo.b[2] = 0
        end
    end
end

-- 1未充值 2已充值未领奖 3已领奖
function acMmpyVoApi:getRechargeState()
	local vo = self:getAcVo()
    local v = vo.v or 0
    local r = vo.r or 0
	if vo then
        if v ~= 1 then
            return 1
        end
        if v == 1 and r == 1 then
            return 3
        end
        if v == 1 and r ~= 1 then
            return 2
        end
    end
    return 1
end

function acMmpyVoApi:buyGift(dw,callback)
    local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret and sData.data.mmpy then
			self:updateData(sData.data.mmpy)
            if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)	
			end
			if callback then
				callback(sData.data.mmpy)
			end
		end
    end	
    socketHelper:mmpy_buygift(dw,socketCallback)
end

function acMmpyVoApi:getGift(callback)
    local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret and sData.data.mmpy then
			self:updateData(sData.data.mmpy)
            if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)	
			end
			if callback then
				callback(sData.data.mmpy)
			end
		end
    end	
    socketHelper:mmpy_reward(socketCallback)
end

function acMmpyVoApi:showGiftSD(layerNum,parent)
    local td = acMmpyZGSD:new()
    local initData = {
        layerNum = layerNum + 1,
        width = G_SW,
        height = G_SH,
        titleStr = "",
        -- noTouch = true,
        parent = parent,
        dataTb = {}
    }
    td:init(initData)
end

function acMmpyVoApi:getAcIconSp(ver)
	local vo = self:getAcVo()
	local ver = vo and vo.appear or 1
    local picStr = "ac_mmpy_icon_v1.png"
    if ver > 1 then
        picStr = "ac_mmpy_icon_v"..ver..".png"
    end
	return CCSprite:createWithSpriteFrameName(picStr)
end

function acMmpyVoApi:getBNum()
    local vo = self:getAcVo()
    if not self:isToday() then
        self:reset()
    end
	if vo.b and vo.b[2] then
        return vo.b[2]
    end
    return 0
end

function acMmpyVoApi:getGkRdNum()
    local vo = self:getAcVo()
    local awardPara = acMmpyVoApi:getAcCfg("awardPara")
    local baseAward = acMmpyVoApi:getAcCfg("baseAward")
    local rcost = FormatItem(baseAward,nil,true)[1]
    --关卡奖励数量计算 奖励道具数=min(（关卡数-1）*参数2+参数1，参数3）
    local num = math.min((vo.c-1)*awardPara[2]+awardPara[1],awardPara[3])
    return num,rcost
end