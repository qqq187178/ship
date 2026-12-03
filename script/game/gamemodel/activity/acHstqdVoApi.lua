acHstqdVoApi={
}

function acHstqdVoApi:getAcVo()
	return activityVoApi:getActivityVo("hstqd")
end

function acHstqdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHstqdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

-- 活动时间的字符串
function acHstqdVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acHstqdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHstqdVoApi:canReward()
	local vo=self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	local rTime = self:getTaskRNum() -- 有循环充值任务奖励
	if rTime > 0 then
		do return true end
	end

    local hasR2 = (self:getFreeDrawTime() > 0) -- 有免费抽奖次数
	if hasR2 == true then
		do return true end
	end

	local hasR3 = self:checkCanActive()
	if hasR3 == true then
		do return true end
	end

	return false
end

-- 判断某个特权是不是可以激活 priIndex 不传的话就判断所有的特权
function acHstqdVoApi:checkCanActive(priIndex)
	local canActiveFlag = false
	local priTb = self:getPriUnlockTb()
	
	local function checkFunc(idx)
		local needSch = self:getAcCfg("opennum")[idx+1]
		local chargeSch = self:getMaxChargeValue()
		local retFlag = false
		if priTb[idx] == 0 and needSch <= chargeSch then
			retFlag = true
		end
		return retFlag
	end

	if priIndex then
		canActiveFlag = checkFunc(priIndex)
	else
		for i=1, 2, 1 do  -- 有可以激活的特权
			if checkFunc(i) == true then
				canActiveFlag = true
				do break end
			end
		end
	end
	return canActiveFlag
end

-- 当前单笔充值的最大数量
function acHstqdVoApi:getMaxChargeValue()
	local chargeValue = 0
	local vo = self:getAcVo()
	if vo and vo.maxSch then
		chargeValue = vo.maxSch
	end
	return chargeValue
end

-- 可领取的循环充值任务奖励次数
function acHstqdVoApi:getTaskRNum()	
	local vo=self:getAcVo()
	local tCfg = self:getAcCfg("tasklist")[1]
	local needSch = tCfg.value -- 完成任务需要的进度
	local curSch = 0 -- 已经充值的数量
	local getRTime = 0 -- 已经领取的充值奖励的次数
	local leftSch = 0 -- 剩余的进度

	local rTime = 0 -- 可以领奖的次数
	if vo and vo.task then
		if vo.task[1] then
			curSch = vo.task[1]
		end
		if vo.task[2] then
			getRTime = vo.task[2]
		end
	end

	rTime = math.floor(curSch/needSch)
	return rTime, tCfg, curSch
end

-- 获取某个位置可以获得的奖励
function acHstqdVoApi:getRewardByPosId(posId)
	local rData
	if posId then
		rData = self:getAcCfg("rewardList")[posId]
	else
		rData = self:getAcCfg("rewardList")
	end
	return rData
end

-- 获取奖励格子的总个数
function acHstqdVoApi:getTotalCellNum()
	return SizeOfTable(self:getAcCfg("rewardList"))
end

-- 可以免费抽奖的次数
function acHstqdVoApi:getFreeDrawTime()
	local vo = self:getAcVo()
	local freeTime = 0
	local maxFreeTime = self:getAcCfg("freenum")
	if vo and vo.freeDrawNum then
		freeTime = vo.freeDrawNum
	end
	return freeTime
end

function acHstqdVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动配置
function acHstqdVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 抽奖道具的配置
function acHstqdVoApi:getDrawPropInfo()
	local itemCfg = {hstqd={{p1=1,index=1}}}
	-- self:getAcCfg("acProp")
	return FormatItem(itemCfg)[1]
end

-- 活动道具数量
function acHstqdVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo[key] then
		itemNum = vo[key]
	end
	return itemNum
end

-- 两项特权解锁的状态
function acHstqdVoApi:getPriUnlockTb()
	local vo=self:getAcVo()
	local unlockTb = {0, 0}
	if vo and vo.priUnlockState then
		unlockTb = vo.priUnlockState 
	end
	return unlockTb
end

-- 获取当前可选择的奖励范围
function acHstqdVoApi:getRewardCanSelect()
	local rCfg = self:getAcCfg("optionalReward1")
	local rTb = {}
	for k, v in pairs(rCfg) do
		local rData = FormatItem(v.r)[1]
		table.insert(rTb, rData)
	end
	return rTb
end

-- 当前选择的是哪个奖励
function acHstqdVoApi:getCurSelectRIndex()
	local rIndex
	local vo=self:getAcVo()
	if vo and vo.rIndex and vo.rIndex > 0 then
		rIndex = vo.rIndex
	end
	return rIndex
end

-- 已经获得的奖励信息
function acHstqdVoApi:getCurGetRInfo()
	local rTb = {}
	local totalNumTb = {}
	local rKeyTb = {}
	local priUnlockFlag = self:checkPriUnlcok(2)
	-- 排序好的奖励信息
	local sortCfg = self:getAcCfg("pool")
	if priUnlockFlag == true then
		sortCfg = self:getAcCfg("pool2")
	end
	local orderInfo = FormatItem(sortCfg, nil, true)
	for k, v in pairs(orderInfo) do
		local rKey = v.type.."_"..v.key
		totalNumTb[rKey] = v.num
		table.insert(rKeyTb, rKey)
	end

	-- 当前在哪个位置
	local cutPosIndex = self:getCurPos()
	local rList = self:getRewardByPosId()
	for k, v in pairs(rList) do

		local rData = self:getRInfo(k, false)
		local rData2 = self:getRInfo(k, false)
		local canGetNum = rData.num
		local rKey = rData.type.."_"..rData.key
		local total = totalNumTb[rKey]-- 累计可获得的数量
		rData2.num = total
		if rTb[rKey] == nil then
			rTb[rKey] = {
				totalN = 0, -- 总计可以获得的数量
				getN = 0, -- 当前已经获得的数量
				rInfo = rData2
			}
		end

		rTb[rKey].totalN = total

		if k <= cutPosIndex then
			rTb[rKey].getN = rTb[rKey].getN + canGetNum
		end
	end

	return rTb, rKeyTb
end

-- 当前停留的位置
function acHstqdVoApi:getCurPos()
	local posIndex = 0
	local vo = self:getAcVo()
	if vo and vo.curidx then
		posIndex = vo.curidx
	end
	return posIndex
end

-- 判断某个特权是不是解锁了
function acHstqdVoApi:checkPriUnlcok(priIndex)
	local unlockFlag = false
	local priTb = self:getPriUnlockTb()
	if priTb and priIndex and priTb[priIndex] == 1 then
		unlockFlag = true
	end
	return unlockFlag
end

-- 筛出来可以升级的奖励格子
function acHstqdVoApi:selectUpReward()
	local allRTb = self:getRewardByPosId()
	local retTb = {}
	for k, v in pairs(allRTb) do
		if v.up then
			table.insert(retTb, v)
		end
	end
	return retTb
end

-- 获取某个格子对应的奖励信息  showRealR展示实际会获得的奖励
function acHstqdVoApi:getRInfo(cellIndex, showRealR)
	local allRTb = self:getRewardByPosId()
	local rInfo
	local selectRIdx = self:getCurSelectRIndex()
	local cellCfg = allRTb[cellIndex]
	local rCfg
	-- 特权解锁了没
	if self:checkPriUnlcok(2) == true and cellCfg.up then
		rCfg = cellCfg.up
	else
		rCfg = cellCfg.r
	end

	local rFormat = FormatItem(rCfg)[1]
	local multipleNum = 1
	if cellCfg.assignbox == 1 and selectRIdx and (showRealR == true) then
		multipleNum = rFormat.num -- 箱子可以获得的个数  实际获得的奖励数量 箱子个数*每个箱子给的奖励个数
		rInfo = self:getAcCfg("optionalReward1")[selectRIdx].r
	else
		rInfo = rCfg
	end
	local retData = FormatItem(rInfo)[1]
	retData.num = retData.num * multipleNum

	return retData
end

-- 刷新数据
function acHstqdVoApi:requestInitData(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.hstqd)

			if callback then
				callback()
			end
		end
	end
	socketHelper:hstqd_refresh(requestCallBack, zlist)
end

-- 随机前进步数
function acHstqdVoApi:random(callback, gemCostNum)
	-- local drawProp = self:getDrawPropInfo() todo
	-- local itemOwnNum = self:getAcItemNum(drawProp.key)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			-- 没道具消耗钻石、打点
			if gemCostNum and gemCostNum > 0 then
				playerVoApi:setGems(playerVoApi:getGems()-gemCostNum)
				G_dadian2("ac_hstqd_gemDraw", 1)
			else
				G_dadian2("ac_hstqd_propDraw", 1)
			end

			-- sData.data.hstqd.curidx = 1
			-- sData.data.hstqd.step = 2

			self:updateData(sData.data.hstqd)

			if sData.data.hstqd and callback then
				callback(sData.data.hstqd)
			end
		end
	end
	socketHelper:hstqd_random(requestCallBack)
end

-- 选择节点奖励
function acHstqdVoApi:chooseReward(rId, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.hstqd)

			if callback then
				callback()
			end
		end
	end
	socketHelper:hstqd_choose(rId, requestCallBack)
end

-- 领循环充值奖励 times 可以领的奖励次数
function acHstqdVoApi:getTReward(callback, times)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.hstqd and sData.data.hstqd.reward then
				FormatItem2(sData.data.hstqd.reward, true, true)
			end

			self:updateData(sData.data.hstqd)

			-- 打点
			G_dadian2("ac_hstqd_taskR", times)

			if callback then
				callback()
			end
		end
	end
	socketHelper:hstqd_task(requestCallBack)
end

function acHstqdVoApi:unlockPri(callback, priIndex)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.hstqd and sData.data.hstqd.reward then
				FormatItem2(sData.data.hstqd.reward, true, true)
			end

			self:updateData(sData.data.hstqd)

			if callback then
				callback()
			end
		end
	end
	socketHelper:hstqd_unlock(priIndex, requestCallBack)
end

-- function acHstqdVoApi:showMainDialog(layerNum, closeCallFunc)
-- 	local acTitle="activity_hstqd_title"
--     require("luascript/script/game/scene/gamedialog/activityAndNote/acHstqdDialog")
-- 	local openDialog=acHstqdDialog:new(closeCallFunc)
-- 	local tabTb ={}
-- 	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
-- 	sceneGame:addChild(vd,layerNum+1)
-- end

-- 选择奖励的弹板
function acHstqdVoApi:showRewardSelectSD(layerNum, callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acHstqdRewardSelectSD"
	local titleStr = getlocal("ac_concharge_lab2")
	local rTb = self:getRewardCanSelect()
	local curItemIndex = self:getCurSelectRIndex()
	local td = acHstqdRewardSelectSD:new()
	local function confirmCallBack(tag)
		local function reqCallFunc()
			if callBack then
				callBack(tag)
			end
		end
		self:chooseReward(tag, reqCallFunc)
	end
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 450, dataTb={confirmFun=confirmCallBack, curIdx=curItemIndex, rTb=rTb}}
	td:init(params)
end

-- 特权解锁的弹板
function acHstqdVoApi:showPrivilegeSD(layerNum, confirmCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acHstqdPrivilegeSD"
	local titleStr = getlocal("unlock_privilege")
	local td = acHstqdPrivilegeSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 540, noTouch=true, dataTb={confirmFun=confirmCallBack}}
	td:init(params)
end

-- 已经获得的奖励展示
function acHstqdVoApi:showRPreviewSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acHstqdPreviewSD"
	local titleStr = getlocal("ac_hstqd_lbRewardTitle")
	local td = acHstqdPreviewSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 490, noTouch=true, dataTb={}}
	td:init(params)
end

-- 升级奖励展示
function acHstqdVoApi:showRewardUpSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acHstqdRewardUpSD"
	local titleStr = getlocal("acUpgradeBtn_lable")
	local td = acHstqdRewardUpSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 415, noTouch=true, dataTb={}}
	td:init(params)
end