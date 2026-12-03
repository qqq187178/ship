acLhgfVoApi={
	
}

function acLhgfVoApi:getAcVo()
	return activityVoApi:getActivityVo("lhgf")
end

function acLhgfVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLhgfVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acLhgfVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) then
		-- 有充值奖励
		local curPriIdx, rFlag = self:getMaxUnlockPri()
		if curPriIdx == 2 and rFlag == 0 then
			do return true end
		end
		-- 有代币奖励
		if canReward == false then
			local subFacNum = #(self:getAcCfg("branch"))
			for i = 1, subFacNum, 1 do
				local status = self:getSubFactoryStatus(i)
				if status ~= 0 then
					canReward = true
					do break end
				end
			end
		end
		-- 有等级奖
		if canReward == false then
			local allMainCfg = self:getAcCfg("headquarter")
			for k, v in pairs(allMainCfg) do
				local mainLv = v.lv
				local rGetFlag = self:getLvRewardFlag(mainLv) -- 0 条件不够 1 可领取 2 已领取
				if rGetFlag and (rGetFlag[1] == 1 or rGetFlag[2] == 1) then
					canReward = true
					do break end
				end
			end
		end
	end
	return canReward
end

function acLhgfVoApi:clearAll()

end

-- 是不是领奖期
function acLhgfVoApi:isRewardTime(showTips)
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

-- 活动配置
function acLhgfVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acLhgfVoApi:getPropNum(key)
	local pNum = 0
	local vo=self:getAcVo()
	if vo and vo[key] then
		pNum = vo[key]
	end
	return pNum
end

function acLhgfVoApi:addPropNum(key, num)
	local vo=self:getAcVo()
	if vo == nil then
		do return end
	end
	local oldNum = self:getPropNum(key)
	if vo[key] then
		vo[key] = oldNum + num
	else
		vo[key] = num
	end
end

-- 生产截止时间
function acLhgfVoApi:getProductEndTime()
	local vo = self:getAcVo()
	return vo.et - 86400
end

-- 大工坊是不是能升级
function acLhgfVoApi:checkMainCanUp()
	local flag = true
	local mainLv = self:getMainLv()
	local allMainCfg = self:getAcCfg("headquarter")
	local maxLv = #allMainCfg

	if mainLv < maxLv then
		local nextLv = mainLv+1
		local subFacNum = #self:getAcCfg("branch")

		for i = 1, subFacNum, 1 do
			local curNum = self:getSubProInfo(i)[2] or 0
			local requireNum = allMainCfg[nextLv].num[i]
			if requireNum and requireNum > curNum then
				flag = false
				do break end
			end
		end
	else
		flag = false
	end
	return flag
end

-- 小工坊生产信息
function acLhgfVoApi:getSubProInfo(fIdx)
	local vo = self:getAcVo()
	local info

	if fIdx then
		if vo.res and vo.res[fIdx] then
			return vo.res[fIdx]
		else
			return {vo.st, 0}
		end
	end
	return info
end

-- 小工坊当前生产指标
function acLhgfVoApi:getSubQuotaValue(fIdx)
	local allCfg = self:getAcCfg("branch")[fIdx]
	local maxValue = allCfg[#allCfg].num
	local curNum = self:getSubProInfo(fIdx)[2] or 0

	return math.min(maxValue, curNum)
end

-- 小工坊当前等级
function acLhgfVoApi:getSubFacLv(fIdx, quotaValue)
	local facInfo = self:getSubProInfo(fIdx)
	local compareQuota = facInfo[2] or 0
	if quotaValue then
		compareQuota = quotaValue
	end
	local allSubCfg = self:getSubFactoryCfg(fIdx)
	local lv = 1
	for k, v in pairs(allSubCfg) do
		if compareQuota >= v.num then
			lv = k
		end
	end
	return lv
end

-- 小工坊配置
function acLhgfVoApi:getSubFactoryCfg(fIdx)
	return self:getAcCfg("branch")[fIdx]
end

-- 小工坊的奖励状态 0 不能收集 1 可收集没满 2 奖励满了
function acLhgfVoApi:getSubFactoryStatus(fIdx)
	local subFacCfg =self:getSubFactoryCfg(fIdx)
	local minPT = self:getAcCfg("minu")*60 -- 生产时间下限
	local facInfo = self:getSubProInfo(fIdx)
	local facLv = self:getSubFacLv(fIdx)

	local maxPT = self:getAcCfg("mtime")*60 -- 生产时间上限
	local status = 0
	local proET = self:getProductEndTime()
	local endCountTS = math.min(base.serverTime, proET)

	local showPer = 0
	-- 当前已经生产的时间
	local curPT = math.max(0, endCountTS-facInfo[1])
	if curPT < minPT then
		showPer = math.min(1, curPT/minPT)
	else
		showPer = math.min(1, curPT/maxPT)
		status = curPT >= maxPT and 2 or 1
	end
	return status, showPer
end

-- 当前已经解锁的最高特权
function acLhgfVoApi:getMaxUnlockPri()
	local zgFlag = {0, 0}
	local vo = self:getAcVo()
	if vo and vo.zgFlag then
		zgFlag = vo.zgFlag
	end
	if zgFlag[2] and zgFlag[2] > 0 then
		return 2, vo.v or 0
	else
		return zgFlag[1] or 0
	end
end

-- 总工坊图片
function acLhgfVoApi:getMainBuildPic()
	return "ac_lhgf_mainBuild.png"
end

-- 代币图片
function acLhgfVoApi:getCoinPic()
	return "ac_lhgf_money.png"
end

-- 总工坊某个等级奖励领取状态 0 条件不够 1 可领取 2 已领取
function acLhgfVoApi:getLvRewardFlag(mainLv)
	local vo = self:getAcVo()
	local commonFlag = vo.commonRewardFlag or {}
	local vipFlag = vo.vipRewardFlag or {}
	local curLv = self:getMainLv()
	local maxPri = self:getMaxUnlockPri()
	
	local ret = {0, 0}
	if curLv >= mainLv then
		-- 普通奖励
		if commonFlag["v"..mainLv] and commonFlag["v"..mainLv] > 0 then
			ret[1] = 2
		else
			ret[1] = 1
		end
		-- 特权奖励
		if vipFlag["v"..mainLv] and vipFlag["v"..mainLv] > 0 then
			ret[2] = 2
		else
			if maxPri > 0 then
				ret[2] = 1
			end
		end
	end

	return ret
end

-- 所有可领奖的奖励下标（有奖励就算）
function acLhgfVoApi:getAllRewardCanGet()
	local allCfg = self:getAcCfg("headquarter")
	local lvMax = #allCfg
	local ids = {}
	for i = 1, lvMax, 1 do
		local tempCfg = allCfg[i]
		local flagTb = self:getLvRewardFlag(i)
		if (tempCfg.reward1 and flagTb[1] == 1) or (tempCfg.reward2 and flagTb[2] == 1) then
			table.insert(ids, i)
		end
	end
	return ids
end

-- 总工坊等级
function acLhgfVoApi:getMainLv()
	local vo = self:getAcVo()
	return vo.c
end

-- 工坊代币总生产速率
function acLhgfVoApi:getTotalRate()
	local tatalRate = 0

	-- 大工坊提升
	local mainLv = self:getMainLv()
	local mainUp = 0
	if mainLv > 0 then
		mainUp = self:getAcCfg("headquarter")[mainLv].up
	end

	-- 小工坊
    local subFacNum = #self:getAcCfg("branch")
	local subRateTb = {}

	local vipUp = 0 -- vip特权加成
	local unlockPriIndex = self:getMaxUnlockPri()
	if unlockPriIndex > 0 then
		vipUp = self:getAcCfg("vip")[unlockPriIndex].vup
	end

	for i = 1, subFacNum, 1 do
		local temp = self:getSubFacBaseRate(i)

		tatalRate = tatalRate + (temp+mainUp)*(1+vipUp)

		table.insert(subRateTb, temp)
	end
	
	return tatalRate, subRateTb, vipUp, mainUp
end

-- 小工坊基础生产速率
function acLhgfVoApi:getSubFacBaseRate(fIdx, showLv)
	local facLv
	if showLv and showLv > 0 then
		facLv = showLv
	else
		facLv = self:getSubFacLv(fIdx)
	end

	local rate = self:getAcCfg("branch")[fIdx][facLv].rnum
	return rate
end

-- 某个小工坊的生产总速率（包括总工坊附加的和特权加成）
function acLhgfVoApi:getSubFacRate(fIdx, showLv)
	local vipUp = 0 -- vip特权加成
	local unlockPriIndex = self:getMaxUnlockPri()
	if unlockPriIndex > 0 then
		vipUp = self:getAcCfg("vip")[unlockPriIndex].vup
	end
	local mainLv = self:getMainLv()
	local mainUp = 0
	if mainLv > 0 then
		mainUp = self:getAcCfg("headquarter")[mainLv].up
	end

	local baseValue = self:getSubFacBaseRate(fIdx, showLv)
	return (baseValue+mainUp)*(1+vipUp)
end

-- 礼花工坊当前选择的某个位置的充值奖励
function acLhgfVoApi:getChooseR(posIdx)
	local vo = self:getAcVo()

	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acLhgf_choose".."_"..vo.st.."_"..posIdx
	
	local str = CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)

	local vip2Cfg = self:getAcCfg("vip")[2]
	local rTb2 = FormatItem(vip2Cfg.r, nil, true)
	local rNum2 = #rTb2

	if str == nil or str == "" or tonumber(str) > rNum2 then
		return nil
	else
		return tonumber(str)
	end
end

function acLhgfVoApi:setChooseR(posIdx, rIdx)
    local vo = self:getAcVo()

	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acLhgf_choose".."_"..vo.st.."_"..posIdx

	if rIdx and rIdx > 0 then
		CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, rIdx)
		CCUserDefault:sharedUserDefault():flush()
	end
end

-- 当前选择的奖励信息 {"r"..奖励下标:位置}, {"p"..位置:奖励下标}
function acLhgfVoApi:getChooseMap()
	local vip2Cfg = self:getAcCfg("vip")[2]
	local rTb2 = FormatItem(vip2Cfg.r, nil, true)
	local canChooseNum = vip2Cfg.num

	local map = {}
	local map2 = {}
	if canChooseNum and canChooseNum > 0 then
		for pos = 1, canChooseNum, 1 do
			local rIndex = self:getChooseR(pos)
			if rIndex then
				map["r"..rIndex] = pos
				map2["p"..pos] = rIndex
			end
		end
	end
	return map, map2
end

-- 可选奖励当前能选的奖励信息
function acLhgfVoApi:getChooseRange(posIdx)
	local retTb = {}
	local vip2Cfg = self:getAcCfg("vip")[2]
	local rTb2 = FormatItem(vip2Cfg.r, nil, true)

	local curChooseMap = self:getChooseMap()

	for k, v in pairs(rTb2) do
		if curChooseMap["r"..k] == nil or curChooseMap["r"..k] == posIdx then
			table.insert(retTb, {itemInfo = v, index = k})
		end
	end

	return retTb
end

-- 领小工坊生产奖励
function acLhgfVoApi:getSubFacReward(fIdx, callback)
	local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then

			if sData.data.lhgf then
				self:updateData(sData.data.lhgf)

				if sData.data.lhgf.reward then
					FormatItem2(sData.data.lhgf.reward, true, true)
				end
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:lhgf_collect(fIdx, reqCallback)
end

-- 领大工坊等级奖励
function acLhgfVoApi:getLvReward(mainLv, rType, callback)
	local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then

			if sData.data.lhgf then
				self:updateData(sData.data.lhgf)
			end

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:lhgf_lvReward(mainLv, rType, reqCallback)
end

-- 批量领等级奖励
function acLhgfVoApi:getLvReward_batch(ids, callback)
	local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then

			if sData.data.lhgf then
				self:updateData(sData.data.lhgf)
			end
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:lhgf_lvRewardBatch(ids, reqCallback)
end

-- 领充值奖励
function acLhgfVoApi:getChargeReward(cids, callback)
	local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if sData.data.lhgf then
				self:updateData(sData.data.lhgf)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:lhgf_chargeReward(cids, reqCallback)
end


-- 升级大工坊
function acLhgfVoApi:upMain(callback)
	local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then

			if sData.data.lhgf then
				self:updateData(sData.data.lhgf)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:lhgf_upMain(reqCallback)
end

function acLhgfVoApi:upSub(callback, fIdx, time)
	local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then

			if sData.data.lhgf then
				self:updateData(sData.data.lhgf)
			end
			if callback then
				callback(sData.data)
			end
		end
	end
	socketHelper:lhgf_upSub(fIdx, time, reqCallback)
end

-- 活动主界面
function acLhgfVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhgfDialog"
	local openDialog=acLhgfDialog:new(refreshCallFunc)
	local tabTb ={}
	local titleStr = getlocal("activity_lhgf_title")
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, titleStr, true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 大工坊升级界面
function acLhgfVoApi:showMainFactoryUp(layerNum, upLvCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhgfMainUpDialog"
	local openDialog=acLhgfMainUpDialog:new(upLvCallBack)
	local tabTb ={}
	local titleStr = getlocal("upgradeBuild")
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, titleStr, true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 大工坊等级奖励弹板
function acLhgfVoApi:showMainFactoryRewardSD(layerNum, rewardCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhgfMainRewardSD"
	local td = acLhgfMainRewardSD:new(rewardCallBack)
	local titleStr = getlocal("acFsjnl_taskLvRwd")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 784, noTouch=true}
	td:init(params)
end

-- 当前大工坊总速率构成
function acLhgfVoApi:showTotalRateSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhgfTotalRateSD"
	local td = acLhgfTotalRateSD:new()
	local titleStr = getlocal("ac_lhgf_lbSpeedDetail")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 659, noTouch=true}
	td:init(params)
end

-- 小工坊升级弹板
function acLhgfVoApi:showSubFacUpSD(layerNum, facIdx, callback)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhgfSubUpSD"
	local td = acLhgfSubUpSD:new(callback)
	local titleStr = getlocal("ac_lhgf_lbSubUpTb"..facIdx)
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 774, noTouch=true, facIdx=facIdx}
	td:init(params)
end

-- 特权界面
function acLhgfVoApi:showChargeDialog(layerNum, getRewardCallBack)
	if self:isRewardTime(true) == true then
		do return end
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLhgfChargeDialog"
	local openDialog=acLhgfChargeDialog:new(getRewardCallBack)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end
