acWxtmVoApi={
	
}

function acWxtmVoApi:getAcVo()
	return activityVoApi:getActivityVo("wxtm")
end

function acWxtmVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWxtmVoApi:isToday()
	-- local isToday=false
	-- local vo = self:getAcVo()
	-- if vo and vo.t then
	-- 	isToday=G_isToday(vo.t)
	-- end
	-- return isToday
	return false
end

function acWxtmVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWxtmVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWxtmVoApi:canReward()
	return false
end

function acWxtmVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWxtmVoApi:isOver()
	local vo=self:getAcVo()
	if self:getAcDays() <= vo.acCfg.days then
		return false
	end
	return true
end

-- 现在是活动的第几天
function acWxtmVoApi:getAcDays()
	local vo=self:getAcVo()
	local day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
	return day
end

-- 获取基地守卫状态  0 交战中 1 防守成功 2 防守失败 3 没有交战数据的
function acWxtmVoApi:getBaseState(baseIndex)
	local vo=self:getAcVo()
	local bossBloodValue = vo.binfo[baseIndex][1]
	local baseBloodValue = vo.binfo[baseIndex][2]
	local zeroTime = G_getWeeTs(base.serverTime)
	local baseState = 0
	if baseIndex > self:getAcDays() then
		baseState = 3
	elseif baseIndex == self:getAcDays() then
		if bossBloodValue <= 0 then -- 怪死了
			baseState = 1
		elseif (bossBloodValue > 0 and base.serverTime > (zeroTime + vo.acCfg.endTime[1]*3600 + vo.acCfg.endTime[2]*60)) or baseBloodValue <= 0  then -- 防守失败
			baseState = 2
		else -- 交战中
			baseState = 0
		end
	else
		if baseBloodValue <= 0 or bossBloodValue > 0 then
			baseState = 2
		else
			baseState = 1
		end
	end
	return baseState
end

-- 打怪兽
function acWxtmVoApi:goFight(n, bossId, callFun)
	local function serverResponse(fn,data)
        G_cancleLoginLoading()
        local ret,sData=base:checkServerData(data)
        if ret==true then
			acWxtmVoApi:updateData(sData.data.wxtm)
			FormatItem2(sData.data.wxtm.reward,true,false)
            sData.data.report.w=sData.data.report.r
			sData.data.report.r=sData.data.wxtm.reward
			if n == 5 and sData.data.report.d.stats.dmg then
				sData.data.report.d.stats.dmg[1] = sData.data.report.d.stats.dmg[1] * 5
			end
			
			
			local bossSkin,bossName,bossLevel,bossType=self:getBossData(bossId)
			sData.data.report.bossSkin=bossSkin
			sData.data.report.bossType=bossType
			sData.data.report.t[1]={{},{"a99997",1},{},{},{},{}}
			sData.data.report.p[1]={bossName,bossLevel,0}
			-- sData.data.report.se={0,"e901-0-0-0-0-0-0-0-0-0-0-m1"}

			local rt1=sData.data.report.t[1][2][1]
			local tanksId=tonumber(RemoveFirstChar(rt1))
			sData.battleType=G_FIGHT_TYPE_4TH
			battleScene4th:initData(sData)
			self:updateData(sData.data.wxtm)
			callFun()
            
        end
    end

    local tanks,hero,emblemId,planePos,equipSkillStr,at,airShipId = acWxtmSetTankDialog:getTroopsData()
    if tanks then
    	G_showLoginLoading()
    	socketHelper:wxtm_battle(n, hero, emblemId, tanks, planePos, equipSkillStr, at, airShipId, serverResponse)
    end
end

function acWxtmVoApi:getBossData(bossId)
	local bossSkin="ac_hglx_fight_big_boss.png"
	local bossName="ac_wxtm_lb2"
	local bossLevel=999
	local bossType=1
	if bossId== 1 or bossId == 4 or bossId == 6 then -- 章鱼
		bossType=-1
    elseif bossId == 2 then -- 海妖
		bossType=-2
    elseif bossId == 3 or bossId == 5 then -- 哥斯拉
		bossType=1
    end
	return bossSkin,getlocal(bossName),bossLevel,bossType
end

-- todo
function acWxtmVoApi:sendBossMsg(chapterId)
	-- local vo=self:getAcVo()
	-- local cfg=vo.acCfg.mapList[chapterId]
	-- local bossType=cfg.isboss
	-- local msg = {key="ac_wxtm_lb4"}
    -- chatVoApi:sendSystemMessage(msg)
    -- msg.loopc=3
    -- chatVoApi:sendUpdateMessage(1041,msg)
end

-- 获取所有的任务数据
function acWxtmVoApi:getTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg=v
		local info=vo.task[cfg.index]
		local sortIdx=cfg.index
		local taskAwardState = self:getTaskAwardState(k)
		if taskAwardState == 2 then  -- 完成的
			sortIdx=cfg.index+1000
		elseif taskAwardState == 1 then -- 可领奖的
			sortIdx=cfg.index+10
		else -- 其他的
			sortIdx=cfg.index+100
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

--判断自己是否在军团贡献排行榜上
function acWxtmVoApi:getSelfRankNum(rankList)
	local rankNum = 0
	local uid = playerVoApi:getUid()
	if rankList then
		for k,v in pairs(rankList) do
			if v and tonumber(v[1]) == uid then
				rankNum = k
			end
		end
	end
	return rankNum
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acWxtmVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[k] then
		local taskData = vo.task[k]
		local taskCfg = vo.acCfg.taskList[k]

		local taskSchedual = taskData[1]%taskCfg.value -- 进度
		local taskFinishNum = math.min(math.floor(taskData[1]/taskCfg.value), taskCfg.limit) -- 任务完成次数
		local canGet = taskData[2] < taskFinishNum -- 领取状态

		if taskFinishNum >= taskCfg.limit then -- 完成次数达到最大
			if canGet then -- 奖励没领
				state = 1
			else
				state = 2
			end
		else -- 没完成呢
			if canGet then
				state = 1
			else
				state = 0
			end
		end
	end
	return state
end

-- 获取自己军团应该得到的是那个档位的奖励
function acWxtmVoApi:getSelfRankAwardType(d, rankData, rankType)
	local stage = 0
	local vo = self:getAcVo()

	local rankNum = 0
	local selfAlliance=allianceVoApi:getSelfAlliance()
	local selfAid
	if(selfAlliance~=nil)then
		selfAid=selfAlliance.aid
	else
		selfAid = 0
	end
	if #rankData > 0 then
		for k,v in pairs(rankData) do
			if v and tonumber(v[1]) == selfAid then
				rankNum = k
				break
			end
		end
	end

	if rankNum > 0 then
		local rankRewardCfg
		if rankType == 1 then
			rankRewardCfg = vo.acCfg.killRankList
		elseif rankType == 2 then
			rankRewardCfg = vo.acCfg.recoverRankList
		end
		for kk, vv in pairs(rankRewardCfg) do
			if rankNum >= rankRewardCfg[kk].rank[1] and rankNum <= rankRewardCfg[kk].rank[2] then
				stage = rankRewardCfg[kk].index
				break
			end
		end

	end
	return stage
end

-- 获取排行奖励的领取状态
function acWxtmVoApi:hasDrawnRank(d, t) -- d 第几天 t 什么类型
	local hasDrawn = false
	local vo = self:getAcVo()
	if vo.rank and vo.rank[d] and vo.rank[d][t] == 1 then
		hasDrawn = true
	end
	return hasDrawn
end

-- 判断排行奖励是否可领取
function acWxtmVoApi:checkCanGetRankReward(d, t) -- d 第几天 t 什么类型
	local canGet = false
	local vo = self:getAcVo()
	if vo.ainfo.point and vo.ainfo.reward and vo.ainfo.point[d] and vo.ainfo.reward[d] then
		if t == 1 then -- 伤害
			if vo.ainfo.point[d][1] >= vo.acCfg.rankNeedDmg and vo.ainfo.reward[d][1] < vo.acCfg.rankRewardLimit then
				canGet = true
			end
		elseif t == 2 then -- 回复
			if vo.ainfo.point[d][2] >= vo.acCfg.rankNeedRecover and vo.ainfo.reward[d][2] < vo.acCfg.rankRewardLimit then
				canGet = true
			end
		end
	end
	return canGet

end

-- 当前是否在可攻击时间 0 可以正常攻击  1 没到时间  2 boss跑了
function acWxtmVoApi:checkInTime()
	local zeroTime = G_getWeeTs(base.serverTime)
	local state = 0
	local vo = self:getAcVo()
	if base.serverTime>=(zeroTime + vo.acCfg.startTime[1]*3600 + vo.acCfg.startTime[2]*60) and base.serverTime<=(zeroTime + vo.acCfg.endTime[1]*3600 + vo.acCfg.endTime[2]*60) then
		state = 0
	elseif base.serverTime < (zeroTime + vo.acCfg.startTime[1]*3600 + vo.acCfg.startTime[2]*60) then
		state = 1
	elseif base.serverTime > (zeroTime + vo.acCfg.endTime[1]*3600 + vo.acCfg.endTime[2]*60) then
		state = 1
	end
	return state
end

-- 当前是否在排行奖励领取时间
function acWxtmVoApi:checkRankRewardInTime(d)
	local canDraw = false
	if self:getAcDays() > d then
		canDraw = true
	elseif self:getAcDays() < d then
		canDraw = false
	else
		local zeroTime = G_getWeeTs(base.serverTime)
		local vo = self:getAcVo()
		if base.serverTime>=(zeroTime + vo.acCfg.endTime[1]*3600 + vo.acCfg.endTime[2]*60) then
			canDraw = true
		else
			canDraw = false
		end
	end
	return canDraw
end

-- 守卫商店
function acWxtmVoApi:showSwsdDialog(layerNum)	
	local openDialog = acSwsdDialog:new()
	local vd = openDialog:init("ac_lshg_frame.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, {}, getlocal("ac_swsd_title"), true, layerNum + 1)
	sceneGame:addChild(vd, layerNum + 1)
end