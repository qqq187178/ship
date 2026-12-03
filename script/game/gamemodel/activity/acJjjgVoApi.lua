acJjjgVoApi={
	dmgLog = {},
}

function acJjjgVoApi:getAcVo()
	return activityVoApi:getActivityVo("jjjg")
end

function acJjjgVoApi:clearAll()
	self.dmgLog = {}
end

function acJjjgVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJjjgVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJjjgVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acJjjgVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	
	if self:checkHasTaskR() == true then
		do return true end
	end

	return canReward
end

-- 活动时间的字符串
function acJjjgVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	end
	return str
end

-- 活动配置
function acJjjgVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 进攻消耗的道具的数量
function acJjjgVoApi:getPropNum()
	local vo=self:getAcVo()
	local costProp = self:getAttackCostPropInfo()
	local pNum = 0
	if vo and vo[costProp.key] then
		pNum = vo[costProp.key]
	end
	return pNum
end

-- 进攻道具的格式化信息
function acJjjgVoApi:getAttackCostPropInfo()
	local pInfo = FormatItem(self:getAcCfg("activeProp"))[1]
	return pInfo
end

-- 怪物信息
function acJjjgVoApi:getCurMonsterInfo()
	local vo=self:getAcVo()
	local mInfo
	if vo and vo.m then
		mInfo = vo.m
	end
	return mInfo
end

-- 获取某类型怪物的配置
function acJjjgVoApi:getMonsterCfgByType(mType)
	local mList = self:getAcCfg("monsterList")[mType]
	return mList[1]
end

-- 获取当日累计伤害值
function acJjjgVoApi:getTodayDmg()
	local vo=self:getAcVo()
	local dmg = 0
	if vo and vo.dmg then
		dmg = vo.dmg
	end
	return dmg
end

-- 消耗道具数量
function acJjjgVoApi:getTotalDmgNum()
	local vo=self:getAcVo()
	local costNum = 0
	if vo and vo.s2 then
		costNum = vo.s2
	end
	return costNum
end

-- 自己的当日排名
function acJjjgVoApi:getSelfRank()
	local vo=self:getAcVo()
	local rankNum = -1
	local curDay = self:getCurDay()

	if vo and vo.r and vo.r[curDay+1] then
		rankNum = vo.r[curDay+1]
	end
	return rankNum
end

-- 幸运宝箱进度 todo
function acJjjgVoApi:getBoxPer()
	local sch = 0
	local vo=self:getAcVo()
	if vo and vo.box and vo.box[1] then
		sch = vo.box[1]
	end
	-- if self:isToday() == false then -- 跨天了
	-- 	sch = 0
	-- end
	return sch
end

-- 下一个幸运宝箱的发放结束剩余时间
function acJjjgVoApi:getBoxAppearLeftTime()
	local leftTime = 0
	local boxIndex = 1

	-- 当天0点的时间戳
	local zeroT = G_getWeeTs(base.serverTime)
	local sTime = base.serverTime

	local boxListCfg = self:getAcCfg("boxList")

	for k, v in pairs(boxListCfg) do
		if sTime >= zeroT + (v.boxTime[1]*3600) and sTime <= zeroT + (v.boxTime[2]*3600) then
			leftTime = zeroT + (v.boxTime[2]*3600) - sTime
			boxIndex = k
			do break end
		end
	end

	return leftTime, boxIndex
end

-- 单次最大攻击次数
function acJjjgVoApi:getMaxAttNum()
	return 10
end

-- 日榜天数信息
function acJjjgVoApi:getDayList()
    local nameList, idList = {}, {}
    local num = self:getCurDay()
    for k = 1, num, 1 do
        local nameStr = getlocal("activity_sevendays_dayCount", {k})
        table.insert(nameList, nameStr)
        table.insert(idList, 1)
    end
    return nameList, idList
end

-- 有没有任务奖励
function acJjjgVoApi:checkHasTaskR()
	local hasTaskR = false
	for bossType = 1, 2, 1 do
		local taskList = self:getAcCfg("taskList")[bossType]
		local len = #taskList
		for i = 1, len, 1 do
			local rFlag = self:getTaskRFlag(bossType, i)
			if rFlag == 1 then
				hasTaskR = true
				do break end
			end
		end
		if hasTaskR == true then
			do break end
		end
	end
	return hasTaskR
end

-- 判断进攻时间是否结束了
function acJjjgVoApi:checkAttackEnd()
	local vo=self:getAcVo()
	local isEnd = false
	if vo.et and base.serverTime >= (vo.et - 86400) then
		isEnd = true
	end
	return isEnd
end

-- 增加伤害数据
function acJjjgVoApi:addAttackData(data)
    if data and next(data) then
        table.insert(self.dmgLog, 1, data)
    end
end
-- 获取伤害数据
function acJjjgVoApi:getAttackData()
    if self.dmgLog == nil then
        self.dmgLog = {}
    end

    -- self.dmgLog = { -- 最新的在最前面，展示的时候从最后一条数据开始
    --     {"aaaa", 12, 255013426}, -- 名字 伤害值 uid
    --     {"bbbb", 2, 255013426},
    --     {"cccc", 17, 255013426},
    -- }

    return self.dmgLog
end
-- 移除对应位置的伤害信息
function acJjjgVoApi:delAttackData(index)
    if self.dmgLog and self.dmgLog[index] then
        table.remove(self.dmgLog, index)
    end
end

-- 上次造成伤害的时间
function acJjjgVoApi:getLastAttackTime()
	local timeKey = "ac_jjjg_attackTime_"..playerVoApi:getUid()
	local attackTime = 0
    if G_commonStringCheck2(timeKey) ~= nil and G_commonStringCheck2(timeKey) ~= "" then
        attackTime = tonumber(G_commonStringCheck2(timeKey))
    end
    return attackTime
end

function acJjjgVoApi:setLastAttackTime(stamp)
	local timeKey = "ac_jjjg_attackTime_"..playerVoApi:getUid()
	G_commonStringSave2(timeKey, tostring(stamp))
end


-- 击杀任务数据
function acJjjgVoApi:getTaskData()
    local acVo = self:getAcVo()
    return acVo and acVo.task or {}
end

-- 判断某个子任务是不是拥有可以领取的奖励
function acJjjgVoApi:getTaskRFlag(mType, tIdx)
    local taskData = self:getTaskData()
    local rFlag = 0 -- 0 未达到条件  1 可领取  2 已领取
    local allTaskCfg = self:getAcCfg("taskList")
    if taskData and taskData[mType] and taskData[mType][tIdx] then
        local tCfg = allTaskCfg[mType][tIdx]
        local tInfo = taskData[mType][tIdx]
        if tInfo[1] >= tCfg.value then
            if tInfo[2] <= 0 then -- 可领奖
                rFlag = 1
            else
                rFlag = 2
            end
        else
            rFlag = 0
        end
    end

    return rFlag
end

-- 当前是活动开启的第几天
function acJjjgVoApi:getCurDay()
	local vo=self:getAcVo()
	local day = 1
	if vo and vo.st then
		day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
	end
	return day
end

-- 当日目前某种怪物的等级信息
function acJjjgVoApi:getMonsterLvInfo(typeM)
	local killInfo = {1, 2}
	if typeM then
		return killInfo[typeM]
	else
		return killInfo
	end
end

-- 刷新
function acJjjgVoApi:refrshData(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.jjjg then
				self:updateData(sData.data.jjjg)
			end
			
			if callback then
				callback()
			end
		end
	end
	socketHelper:jjjg_refresh(requestCallBack)
end

-- 进攻boss
function acJjjgVoApi:attack(attackNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local attackR = {}

			if sData.data.jjjg and sData.data.jjjg.attackinfo then
				local rd = sData.data.jjjg.attackinfo
				for k, v in pairs(rd) do
					if v[4] then
						table.insert(attackR, FormatItem(v[4])[1])
					end
				end
			end

			if callback then
				callback(sData.data.jjjg, attackR)
			end

			if sData.data.jjjg.reward then
				FormatItem2(sData.data.jjjg.reward, true, false)
			end

			-- 打点 进攻
			G_dadian2("ac_jjjg_attack", attackNum)
		end
	end
	socketHelper:jjjg_attack(attackNum, requestCallBack)
end

-- 获取伤害信息
function acJjjgVoApi:getDmgInfo(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback(sData.data.dmginfo)
			end
		end
	end
	socketHelper:jjjg_damageIngo(requestCallBack)
end

-- 幸运榜
function acJjjgVoApi:getLuckyRank(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback(sData.data.luckyinfo)
			end
		end
	end
	socketHelper:jjjg_luckyInfo(requestCallBack)
end

-- 日榜和总榜
function acJjjgVoApi:getRankList(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback(sData.data.ranklist)
			end
		end
	end
	socketHelper:jjjg_rank(requestCallBack)
end

-- 奖励获得记录
function acJjjgVoApi:getRewardLog(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback(sData.data.report)
			end
		end
	end
	socketHelper:jjjg_rewardLog(requestCallBack)
end

-- 任务领奖
function acJjjgVoApi:getTaskReward(callback, tType, idx)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			-- 打点 任务领奖
			if tType == 1 then
				G_dadian2("ac_jjjg_task_"..tType.."_"..idx, 1)
			elseif tType == 2 then
				G_dadian2("ac_jjjg_task2_"..idx, 1)
			end

			if sData.data.jjjg then
				self:updateData(sData.data.jjjg)
			end

			if callback then
				callback(sData.data.jjjg)
			end

			if sData.data.jjjg.reward then
				FormatItem2(sData.data.jjjg.reward, true, true)
			end

		end
	end
	socketHelper:jjjg_taskReward(requestCallBack, tType, idx)
end

-- 打开主界面
function acJjjgVoApi:showDialog(layerNum, closeCallback)
	local acVo = self:getAcVo()
	local acTitle = zdyhdzVoApi:getAcNameByKey("jjjg")

	local function realOpen()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgDialog"
		local openDialog=acJjjgDialog:new(nil, closeCallback)
		local tabTb = {}
		local vd
		if acVo.appear == 3 then
			vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true});
		else
			vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
		end
		sceneGame:addChild(vd,layerNum + 1)
	end
	self:refrshData(realOpen)
end

-- 幸运宝箱奖励展示弹板
function acJjjgVoApi:showBoxRewardSD(layerNum)
	local td
	local acVo = self:getAcVo()
	if acVo.appear == 1 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgLuckyRSD_v1"
		td = acJjjgLuckyRSD_v1:new()
	else
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgLuckyRSD"
		td = acJjjgLuckyRSD:new()
	end
	local titleStr = getlocal("ac_jjjg_luckyBox")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
	td:init(params)
end

-- 奖励记录展示弹板
function acJjjgVoApi:showRewardLogSD(layerNum)
	local function getFunc(report)
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRewardLogSD"
		local td = acJjjgRewardLogSD:new(report)
		local titleStr = getlocal("activity_customLottery_RewardRecode")
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 600, noTouch=true}
		local vo = self:getAcVo()
		if vo and vo.appear == 3 then
			params.bkg="panelBgSD_Christmas.png"
			params.bottomDeco="Christmas2023"
			params.closeBtnPic = "btnClose_SD.png"
		end
		td:init(params)
	end
	self:getRewardLog(getFunc)
end

-- 进攻奖励预览
function acJjjgVoApi:showAttackReward(layerNum, bossType, closeCallFunc, mLv)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgBossInfoDialog"
	local acTitle="omegaTeam_lb2"
	local openDialog=acJjjgBossInfoDialog:new(bossType, closeCallFunc, mLv)
	local tabTb = {getlocal("ac_jjjg_bossName1"),getlocal("ac_jjjg_bossName2"),getlocal("ac_jjjg_bossName3")}

	local vd
	local vo = self:getAcVo()
	if vo.appear == 3 then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true, tabDisplayType="Christmas2023"});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum)
	end
	sceneGame:addChild(vd,layerNum)
end

-- 上次进攻的进攻次数
function acJjjgVoApi:getLastAttackNum()
	local vo = self:getAcVo()
	local numKey = "ac_jjjg_attackNum"..(vo and vo.st or 0)
	local attackNum = 1
    if G_commonStringCheck2(numKey) ~= nil and G_commonStringCheck2(numKey) ~= "" then
        attackNum = tonumber(G_commonStringCheck2(numKey))
    end
    return attackNum
end

-- 排行榜
function acJjjgVoApi:showRankDialog(layerNum)
	local function realOpen()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRankDialog"
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRankTab1"
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRankTab2"
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRankTab3"
		
		local acTitle="mainRank"
		local openDialog=acJjjgRankDialog:new(closeCallFunc)
		local tabTb = {getlocal("ac_jjjg_rankTab1"),getlocal("ac_jjjg_rankTab2"),getlocal("ac_jjjg_rankTab3")}
		local vd
		local vo = self:getAcVo()
		if vo and vo.appear == 3 then
			vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true, tabDisplayType="Christmas2023"});
		else
			vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum)
		end
		sceneGame:addChild(vd,layerNum)
	end
	realOpen()
end

-- 排行奖励预览弹板 {{range={1, 2}, r={p={xxx=1, index=1}}}, {range={3, 5}, r={p={xxx=1, index=1}}}}
function acJjjgVoApi:showRankRewardSD(layerNum, rTb)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRankRewardSD"
	local td = acJjjgRankRewardSD:new(rTb)
	local titleStr = getlocal("arena_rankReward")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
	local vo = self:getAcVo()
	if vo and vo.appear == 3 then
		params.bkg="panelBgSD_Christmas.png"
		params.bottomDeco="Christmas2023"
		params.closeBtnPic = "btnClose_SD.png"
	end
	td:init(params)
end

function acJjjgVoApi:getDailyGiftLeftNum()
	local vo = self:getAcVo()
    local hasBuy = vo.bn or 0
    local maxNum = vo.acCfg.buyLimit
    return (maxNum-hasBuy), maxNum
end

function acJjjgVoApi:getDailyGiftProp()
	local vo = self:getAcVo()
    return FormatItem(vo.acCfg.activeProp,nil,true)[1]
end

function acJjjgVoApi:getDailyGiftCostGems()
	local vo = self:getAcVo()
    return vo.acCfg.price
end

function acJjjgVoApi:requestDailyGiftBuy(callBack,num)
    local function jjjgBuyCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jjjg then
            self:updateData(sData.data.jjjg)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:jjjg_buy(jjjgBuyCallBack,num)
end
