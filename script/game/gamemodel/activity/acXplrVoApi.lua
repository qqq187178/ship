acXplrVoApi={}

function acXplrVoApi:getAcVo()
	return activityVoApi:getActivityVo("xplr")
end

function acXplrVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXplrVoApi:canReward()
	local hasR = false
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		if self:getDrawRFlag() == true then
			hasR = true
		end
		if hasR == false then
			hasR = self:checkHasRechargeR()
		end
	end
	return hasR
end

-- 活动配置
function acXplrVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 充值宝箱配置
function acXplrVoApi:getBoxCfg(boxIndex)
	local rList = self:getAcCfg("rankList")
	if boxIndex then
		return rList[boxIndex]
	else
		return rList
	end
end

-- 判断是不是有可领取的累计充值奖励
function acXplrVoApi:checkHasRechargeR()
	local hasR = false
	local rList = self:getBoxCfg()
	for k, v in pairs(rList) do
		if self:getBoxRFlag(k) == 1 then
			hasR = true
			do break end
		end
	end
	return hasR
end

-- 获取抽奖需要消耗的道具
function acXplrVoApi:getCostProp()
	local vo = self:getAcVo()
	return FormatItem(vo.acCfg.drawProp1)[1]
end

-- 获取消耗道具当前的数量
function acXplrVoApi:getCostPropOwnNum()
    local num = 0
	local vo = self:getAcVo()
	local costProp = self:getCostProp()
	if vo and vo[costProp.key] then
		num = vo[costProp.key]
	end
    return num
end

-- 当前累计充值的钻石数量
function acXplrVoApi:getTotalChargeNum()
	local rechargeNum = 0
	local vo = self:getAcVo()
	if vo.recharge then
		rechargeNum = vo.recharge
	end
	return rechargeNum
end

-- 当前抽奖累计次数
function acXplrVoApi:getTotalDrawNum()
	local drawNum = 0
	local vo = self:getAcVo()
	if vo.curDrawNum then
		drawNum = vo.curDrawNum
	end
	return drawNum
end

-- 抽奖进度奖励配置
function acXplrVoApi:getDrawSchCfg(boxIndex)
	local rList = self:getAcCfg("rewardList")
	if boxIndex then
		return rList[boxIndex]
	else
		return rList
	end
end

-- 某个充值进度宝箱奖励的领取状态 0 未达到条件  1 可领取  2 已领取
function acXplrVoApi:getBoxRFlag(boxIndex)
	local rFlag = 0
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) then
		local bCfg = self:getBoxCfg(boxIndex)
		local rechargeNum = self:getTotalChargeNum()
		if rechargeNum >= bCfg.pointNeed then
			rFlag = 1
			if vo.lj then
				for k, v in pairs(vo.lj) do
					if v == boxIndex then
						rFlag = 2
						do break end
					end
				end
			end
		else
			rFlag = 0
		end
	end
	return rFlag
end

-- 判断某个特权是不是已经解锁
function acXplrVoApi:checkPriUnlock(idx)
	local isUnlock = false
	local gotRFlag = 0 -- 0 没达到条件 1 没领取 2 领完了
	local vo = self:getAcVo()
	if vo then
		local curDrawNum = self:getTotalDrawNum()
		for k, v in pairs(vo.acCfg["rewardList"]) do
			if idx == v.privilege and curDrawNum >= v.needNum  then
				if vo.getBoxIdx and vo.getBoxIdx >= k then -- 不领的话不解锁
					isUnlock = true
					gotRFlag = 2
				else
					isUnlock = false
					gotRFlag = 1
				end
				do break end
			end
		end
	end

	return isUnlock, gotRFlag
end

-- 判断是不是有可领取的抽奖进度奖励
function acXplrVoApi:getDrawRFlag()
	local vo = self:getAcVo()
	local drawNum = self:getTotalDrawNum()
	local getBoxIdx = vo.getBoxIdx or 0 -- 上次领到哪个进度宝箱
	local hasR = false
	local canRewardBoxIndex = 0 -- 最多能领达到哪个宝箱的奖励
	local schCfg = self:getDrawSchCfg()
	for k, v in pairs(schCfg) do
		if drawNum >= v.needNum then
			canRewardBoxIndex = canRewardBoxIndex + 1
		end
	end

	if canRewardBoxIndex > 0 and getBoxIdx < canRewardBoxIndex then
		hasR = true
	end

	return hasR, canRewardBoxIndex, getBoxIdx
end

-- 刷新接口
function acXplrVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.xplr then
			self:updateData(sData.data.xplr)
			if callback then
				callback()
			end
		end
	end
	socketHelper:xplr_get(realSwitchSubTab)
end

-- 抽奖
function acXplrVoApi:draw(drawTimes, callback, gemNum)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			-- if sData.data.xplr.reward then
			-- 	FormatItem2(sData.data.xplr.reward, true, true)
			-- end
			if sData.data.xplr then
				self:updateData(sData.data.xplr)
			end
			if gemNum and gemNum > 0 then
				playerVoApi:setGems(playerVoApi:getGems()-gemNum)
			end
			if callback then
				callback(sData)
			end

			G_dadian2("ac_xplr_draw", drawTimes)
		end
	end
	local useGem = 0
	if gemNum and gemNum > 0 then
		useGem = 1
	end
	socketHelper:xplr_draw(drawTimes, useGem, realSwitchSubTab)
end

-- 选择奖池
function acXplrVoApi:chooseR(coreIdx, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xplr then
				self:updateData(sData.data.xplr)
			end

			if callback then
				callback()
			end

			G_dadian2("ac_xplr_sel_"..coreIdx, 1)
		end
	end
	socketHelper:xplr_select(coreIdx, realSwitchSubTab)
end

-- 领充值进度宝箱奖励
function acXplrVoApi:getRechargeReward(callback, boxIndex)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xplr.reward then
				FormatItem2(sData.data.xplr.reward, true, true)
			end
			if sData.data.xplr then
				self:updateData(sData.data.xplr)
			end

			if callback then
				callback()
			end

			G_dadian2("ac_xplr_rechargeR_"..boxIndex, 1)
		end
	end
	socketHelper:xplr_getRechargeR(boxIndex, realSwitchSubTab)
end

-- 领抽奖进度奖励
function acXplrVoApi:getDrawReward(callback, boxIndex)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xplr.reward then
				FormatItem2(sData.data.xplr.reward, true, true)
			end
			if sData.data.xplr then
				self:updateData(sData.data.xplr)
			end

			if callback then
				callback()
			end

			G_dadian2("ac_xplr_drawR_"..boxIndex, 1)
		end
	end
	socketHelper:xplr_getDrawR(boxIndex, realSwitchSubTab)
end

-- 抽奖记录
function acXplrVoApi:getLog(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xplr then
				self:updateData(sData.data.xplr)
			end
			if sData.data.log then
				if callback then
					callback(sData.data.log)
				end
			end
		end
	end
	socketHelper:xplr_log(realSwitchSubTab)
end

-- 选择核心的弹板
function acXplrVoApi:showSelectRSD(layerNum, reqCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXplrSelectSD"
	local vo = self:getAcVo()
	local titleStr = getlocal("dailyAnswer_tab1_btn")
	local curSelectIndex = vo.chooseIdx
	local td = acXplrSelectSD:new()
	local function confirmCallBack(tag)
		-- 二次确认
		local function secondConfirm()
			local function reqCallFunc()
				if reqCallBack then
					reqCallBack(tag)
				end
			end
			self:chooseR(tag, reqCallFunc)
		end
		secondConfirm()
	end
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 432, dataTb={confirmFun=confirmCallBack, curIdx=curSelectIndex}}
	td:init(params)
end

-- 活动主界面
function acXplrVoApi:showDialog(layerNum, closeCallFunc)
	local verStr = ""
	local vo = self:getAcVo()
	if vo and vo.appear > 1 then
		verStr = "_v"..vo.appear
	end
	local acTitle="activity_xplr_title"..verStr

	require "luascript/script/game/scene/gamedialog/activityAndNote/acXplrDialog"
	local openDialog=acXplrDialog:new(closeCallFunc)
	local tabTb = {}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

-- 排行榜奖励预览
function acXplrVoApi:showRewardDialog(params)
	-- 奖励数据
	local vo = self:getAcVo()
	local rTb = {}
	for k, v in pairs(vo.acCfg["rewardList"]) do
		local rtb = {}
		-- 特权
		local priIdx = v.privilege
		if priIdx > 0 then
			local showInfo = {xplr={}}
			showInfo.xplr["pr"..priIdx] = 0
			table.insert(rtb, FormatItem(showInfo)[1])
		end
		
		-- 正常奖励
		local temp2 = FormatItem(v.r, nil, true)
		for k, v in pairs(temp2) do
			table.insert(rtb, v)
		end

		local temData = {rank={v.index}, r=rtb, needNum=v.needNum}
		table.insert(rTb, temData)
	end
	-- 标题tb
	local titleTb={getlocal("ac_bbw_rank1"), getlocal("ac_bbw_rank2"), getlocal("ac_bbw_rank3"), getlocal("ac_bbw_rank4"), getlocal("ac_ftyx_lottery_record_reward_num4"), getlocal("ac_ftyx_lottery_record_reward_num5"),getlocal("acYylm_commonReward")}

    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
    local td = acFtyxRankRewardDialog:new()
	local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_jjhd_award"),
        noTouch = true,
        type = "xplr",
		rankList = rTb,
		noFormatR = true,
		iconInterval = 20,
    }
    td:init(initData)
end