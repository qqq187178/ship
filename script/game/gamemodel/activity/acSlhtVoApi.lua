acSlhtVoApi={
	
}

function acSlhtVoApi:getAcVo()
	return activityVoApi:getActivityVo("slht")
end

function acSlhtVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSlhtVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSlhtVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acSlhtVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	if canReward == false then
		canReward = self:hasTaskReward()
	end
	
	return canReward
end

-- 活动时间的字符串
function acSlhtVoApi:getTimeStr()
	local str1=""
	local vo=self:getAcVo()
	if vo then
		str1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str1
end

-- 活动配置
function acSlhtVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acSlhtVoApi:getLotteryPercentList()
	local bRet = {}
	local function produceHandler(prop, percent, titltId)
		local list = FormatItem(prop, nil, true)
		for k, v in pairs(list) do
			local vo = {v, percent[k]}
			if k == 1 then
				vo[3] = "slht_title1"
			end
			table.insert(bRet, vo)
		end
	end
	-- 每个奖池 第一行 有一个小标题, 按idx取文字
	produceHandler(self:getAcCfg("p1"), self:getAcCfg("p1Rate"), 1)
	return bRet
end

-- 抽奖道具
function acSlhtVoApi:getRewardPropInfo()
	local proCfg = self:getAcCfg("drawProp")
	return FormatItem(proCfg)[1]
end

-- 解锁道具
function acSlhtVoApi:getUnlockPropInfo()
	local proCfg = self:getAcCfg("unlockProp")
	return FormatItem(proCfg)[1]
end

-- 线索道具购买
function acSlhtVoApi:getDailyGiftLeftNum()
	local vo=self:getAcVo()
    local hasBuy = 0
	if vo.bnum then
		hasBuy = vo.bnum or 0
		if self:isToday() == false then
			hasBuy = 0
		end
	end
    local maxNum = self:getAcCfg("bLimit")
    return (maxNum-hasBuy), maxNum
end

function acSlhtVoApi:getDailyGiftProp()
    return self:getRewardPropInfo()
end

function acSlhtVoApi:getDailyGiftCostGems()
    return self:getAcCfg("gem")
end

function acSlhtVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo then
		if key == "p1" then
			itemNum = vo.dn or 0
		elseif vo[key] then
			itemNum = vo[key]
		end
	end
	return itemNum
end

-- 暂存区奖励的个数
function acSlhtVoApi:getItemNumInTop(itemIndex)
	local vo=self:getAcVo()
	local num = self:getRewardNumByIdx(itemIndex)
	local total = self:getRewardNumByIdx(itemIndex)
	-- 打包区版本地数据
	local str=G_getCache("slht_propSet_data"..vo.st)

    if str==nil or str=="" then

    else
		local propSetInfo = G_Json.decode(str)

		local setNum = 0
		for k, v in pairs(propSetInfo) do
			if type(v) == "table" and v[3] and v[3] == itemIndex then
				setNum = setNum + 1
			end
		end
		num = math.max(0, total-setNum)
	end
	return num
end

-- 物品的形状
function acSlhtVoApi:getItemShapeType(idx)
	local itemCfg = self:getAcCfg("p1")
	local tb = FormatItem(itemCfg, nil, true)
	local shapeId
	if tb[idx] then
		shapeId = tb[idx].extend
		if shapeId == nil then
			shapeId = 0
		end
		return shapeId, tb[idx]
	end
	return shapeIds
end

function acSlhtVoApi:getRewardGetNum(k)
	local limitCfg = acSlhtVoApi:getAcCfg("rLimit")
	local useNum = 0
	local vo=self:getAcVo()
	if vo and vo.b and vo.b[k] then
		useNum = vo.b[k]
	end
	local limit = limitCfg[k]
	local getNum = limitCfg[k]
	if useNum > 0 and limitCfg[k] and limitCfg[k] ~= -1 then
		getNum = limit - useNum
	end
	return getNum
end

-- 剩余的免费提取次数
function acSlhtVoApi:getFreeNum()
	local useNum = 0
	local vo=self:getAcVo()
	local freeCfg = self:getAcCfg("freeGet")
	if vo and vo.v then
		useNum = vo.v
		if self:isToday() == false then
			useNum = 0
		end
	end
	return math.max(0, freeCfg-useNum)
end

-- 当前选择的大奖
function acSlhtVoApi:getChooseIdx()
	local vo=self:getAcVo()
	local chooseFlag, chooseIdx = false, 1
	
	if vo and vo.c and vo.c > 0 then
		chooseFlag = true
		chooseIdx = vo.c
	end

	return chooseFlag, chooseIdx 
end

-- 暂存区各种奖励的数量
function acSlhtVoApi:getRewardNumByIdx(idx)
	local vo=self:getAcVo()
	local num = 0
	if vo and vo.draw and next(vo.draw) and vo.draw[idx] and type(vo.draw[idx]) ~= "userdata" then
		num = vo.draw[idx]
	end
	return num
end

-- 任务数据
function acSlhtVoApi:getTaskList()
	local vo = self:getAcVo()
	local bRet1, bRet2, bRet3 = {}, {}, {}
	local taskInfo = vo.tk or {}
	local cfg = self:getAcCfg("taskList")
	local tCfg = G_clone(cfg)
	for k, v in pairs(tCfg) do
		local curSch, getNum = 0 , 0
		
		if k > 1 and self:isToday() == false then -- 跨天重置
		else
			if taskInfo[k] then
				curSch = taskInfo[k][1]
				getNum = taskInfo[k][2]
			end
		end
		v.curSch = curSch
		v.getNum = getNum
		v.canReward = false
		if k == 1 then
			local canReward = math.floor(curSch/v.v) > getNum
			v.canReward = canReward
			table.insert(bRet1, v)
		else
			if getNum == 1 then -- 领过奖的
				table.insert(bRet3, v)
			elseif curSch >= v.v then -- 可领奖
				v.canReward = true
				table.insert(bRet1, v)
			else -- 没完成
				table.insert(bRet2, v)
			end
		end
	end
	local function sortFunc(a,b)
		return a.i < b.i
	end
	table.sort(bRet1, sortFunc)
	table.sort(bRet2, sortFunc)
	table.sort(bRet3, sortFunc)
	for k, v in pairs(bRet2) do
		table.insert(bRet1, v)
	end
	for k, v in pairs(bRet3) do
		table.insert(bRet1, v)
	end
	return bRet1
end

function acSlhtVoApi:checkTaskCanReward(taskIdx)
	local cfg = self:getAcCfg("taskList")[taskIdx]
	local vo = self:getAcVo()
	local taskInfo = {0, 0}
	if vo.tk and vo.tk[taskIdx] then
		taskInfo = vo.tk[taskIdx]
	end
	if taskIdx == 1 then
		return math.floor(taskInfo[1]/cfg.v) > taskInfo[2]
	elseif taskInfo[1] >= cfg.v and taskInfo[2] == 0 then
		return true
	end
	return false
end

function acSlhtVoApi:hasTaskReward()
	local list = self:getTaskList()
	local hasR = false
	for k, v in pairs(list) do
		if v.canReward == true then
			hasR = true
			do break end
		end
	end
	return hasR
end

-- 某个区域是不是解锁了
function acSlhtVoApi:checkUnlock(aType, idx)
	local vo = self:getAcVo()
	local unlock = false
	if vo and vo.box and vo.box[aType] and type(vo.box[aType]) == "table" then
		unlock = vo.box[aType][idx] == 1
	end
	return unlock
end

-- 某个格子是不是在需要解锁的区域
function acSlhtVoApi:checkInLockArea(r, c)
	local pCfg1 = self:getAcCfg("cBoxPos")
	local pCfg2 = self:getAcCfg("gBoxPos")

	local typeIdx, areaIdx -- typeIdx 道具 1 钻石 2

	for k, v in pairs(pCfg1) do
		for kk, vv in pairs(v) do
			if r-1 == vv[1] and c-1 == vv[2] then
				typeIdx = 1
				areaIdx = k

				do break end
			end
		end
	end

	if typeIdx == nil then
		for k, v in pairs(pCfg2) do
			for kk, vv in pairs(v) do
				if r-1 == vv[1] and c-1 == vv[2] then
					typeIdx = 2
					areaIdx = k

					do break end
				end
			end
		end
	end
	return typeIdx, areaIdx
end

-- 判断提取区域某个格子是不是不可用 0 普通格子 -1 不可用 -2 未解锁
function acSlhtVoApi:getBoxStatue(r, c)
	local statue = 0
	local lockBox = self:getAcCfg("lockBox")
    for k, v in pairs(lockBox) do
        if r-1 == v[1] and c-1 == v[2] then
            statue = -1
            do break end
        end
    end
	if statue == 0 then -- 解锁状态
		local tIdx, area = self:checkInLockArea(r, c)
		if tIdx and area then
			if self:checkUnlock(tIdx, area) == false then
				statue = -2
			end
		end
	end
	return statue
end

-- 刷新接口
function acSlhtVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.slht then
			self:updateData(sData.data.slht)
			if callback then
				callback()
			end
		end
	end
	socketHelper:tzjh_get(realSwitchSubTab)
end

-- 打包奖励
function acSlhtVoApi:takeReward(idTb, doubleId, free, callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.slht then
			if free then
			else
				-- 钻石消耗
				local gemCost = self:getAcCfg("cGet")
				playerVoApi:setGems(playerVoApi:getGems()-gemCost)
			end
            self:updateData(sData.data.slht)
            if callBack then
                callBack(sData.data.slht.reward)
            end
        end
	end
   socketHelper:slht_extract(idTb, doubleId, free, realSwitchSubTab)
end

-- 任务奖励
function acSlhtVoApi:getTaskReward(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.slht then
			self:updateData(sData.data.slht)
			if sData.data.slht.reward then
				FormatItem2(sData.data.slht.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:slht_taskRwd(requestCallBack)
end

-- 领奖记录
function acSlhtVoApi:requestLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.log then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:slht_rLog(requestCallBack)
end

-- 钻石买线索买道具
function acSlhtVoApi:requestDailyGiftBuy(callBack,num)

    local function buyCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.slht then
            self:updateData(sData.data.slht)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:slht_buy(buyCallBack,num)
end

-- 选择大奖
function acSlhtVoApi:chooseRwd(callBack, id)
    local function chooseCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.slht then
            self:updateData(sData.data.slht)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:slht_chooseRwd(id, chooseCallBack)
end

-- 解锁格子
function acSlhtVoApi:unlockGrid(callBack, ctype, idx)
    local function chooseCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.slht then
            self:updateData(sData.data.slht)
            if callBack then
                callBack()
            end
        end
    end
	socketHelper:slht_unlockBox(ctype, idx, chooseCallBack)
end

-- 打开主界面
function acSlhtVoApi:main(layerNum, tabIdx)
	local acTitle = "activity_slht_title"
	local openDialog=acSlhtDialog:new()
	local tabTb ={getlocal("ac_slht_tab1"), getlocal("ac_slht_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
	if tabIdx then
		openDialog:tabClick(tabIdx)
	end
end

-- 奖励日志
function acSlhtVoApi:showLogSD(data, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acSlhtLogSD"
    local td = acSlhtLogSD:new(data)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_log"), width = 540, height = 610}
    td:init(params)
end

-- 奖励预览
function acSlhtVoApi:showRewardSD(layerNum,rCfg,titleStr,ptb)
	if not(ptb) then
		ptb = {}
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acSlhtRewardSD"
	local td = acSlhtRewardSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 530, height = 743, noTouch=true, dataTb={rCfg=rCfg, noFormat=ptb.noFormat,showProNum = ptb.showProNum}}
	if ptb.closeCallBack then
		params.closeCallBack = ptb.closeCallBack
	end
	td:init(params)
end
