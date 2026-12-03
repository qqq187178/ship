acYxzhqVoApi={
	
}

function acYxzhqVoApi:getAcVo()
	return activityVoApi:getActivityVo("yxzhq")
end

function acYxzhqVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYxzhqVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acYxzhqVoApi:clearAll()
end

function acYxzhqVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	return canReward
end

-- 活动配置
function acYxzhqVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end


-- 十倍抽奖选中框的勾选状态 1 没选 2 选了
function acYxzhqVoApi:setMulFlag(flag)
	local vo = self:getAcVo()
	local startT = 0
	if vo and vo.st then
		startT = vo.st
	end

	local key=base.curZoneID.."@"..playerVoApi:getUid().."@yxzhq.drawMul_"..startT
    local valueStr=flag
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

function acYxzhqVoApi:getMulFlag()
	local vo = self:getAcVo()
	local startT = 0
	if vo and vo.st then
		startT = vo.st
	end

	local key=base.curZoneID.."@"..playerVoApi:getUid().."@yxzhq.drawMul_"..startT
	local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
	local useFlag = 1
	if valueStr and valueStr~="" and tonumber(valueStr)==2 then
		useFlag = 2
	end
	return useFlag
end

-- 直购特权解锁状态 flag  0 -- 没解锁 1 -- 解锁了 rFlag  0 -- 充值奖励没领 1 -- 充值奖励领过了
function acYxzhqVoApi:getPriUnlockFlag()
	local vo = self:getAcVo()
	local flag = 0
	local rFlag = vo.v or 0 
	local chargeInfo = vo.zgFlag
	if chargeInfo and chargeInfo[1] == 1 then
		flag = 1
	end
	return flag, rFlag
end

-- 直购配置
function acYxzhqVoApi:getZgCfg()
	return acYxzhqVoApi:getAcCfg("vip")[1]
end

-- 随机转换单次消耗
function acYxzhqVoApi:getDrawCostt()
	local temp = acYxzhqVoApi:getAcCfg("rtrans")
	local priFlag = self:getPriUnlockFlag()
	if priFlag == 1 then
		local zgCfg = self:getZgCfg()
		temp = zgCfg.vcost
	end
	return temp
end

-- 剩余随机抽奖次数
function acYxzhqVoApi:getLeftDrawNum()
	local vo = self:getAcVo()
	local total = self:getAcCfg("slim")
	local useNum = vo.c or 0
	
	return total - useNum, total
end

-- 剩余指定转换次数
function acYxzhqVoApi:getLeftCollectNum()
	local vo = self:getAcVo()
	local cfgTotal = self:getAcCfg("glim")
	local temp = cfgTotal
	local unlockFlag = acYxzhqVoApi:getPriUnlockFlag()
	if unlockFlag == 1 then
		local zgCfg = self:getZgCfg()
		temp = cfgTotal + zgCfg.increase
	end
	local useNum = vo.t or 0
	return temp - useNum, temp
end

-- 抽奖
function acYxzhqVoApi:draw(num, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.yxzhq then
			self:updateData(sData.data.yxzhq)
			if callback then
				callback(sData.data.yxzhq)
			end

			if num > 1 then -- 十连次数
				G_dadian2("ac_yxzhq_draw_ten", 1)
			else -- 单抽次数
				G_dadian2("ac_yxzhq_draw_one", 1)
			end
		end
	end
	socketHelper:yxzhq_draw(num, reqCallBack)
end

-- 指定转换
function acYxzhqVoApi:collect(id, change, num, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.yxzhq then
			self:updateData(sData.data.yxzhq)
			if callback then
				callback(sData.data.yxzhq)
			end

			G_dadian2("ac_yxzhq_cost"..id.."_"..change[1], 1)
			G_dadian2("ac_yxzhq_get"..id.."_"..change[2], 1)
		end
	end
	socketHelper:yxzhq_collect(id, change, num, reqCallBack)
end

-- 抽奖记录
function acYxzhqVoApi:getLog(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.log then
			if callback then
				callback(sData.data.log)
			end
		end
	end
	socketHelper:yxzhq_drawLog(reqCallBack)
end

-- 领直购奖励
function acYxzhqVoApi:getZGReward(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.yxzhq then
				self:updateData(sData.data.yxzhq)
			end

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if callback then
				callback()
			end
			G_dadian2("ac_yxzhq_gift", 1)
		end
	end
	socketHelper:yxzhq_getZGReward(requestCallBack)
end

-- 特权展示界面
function acYxzhqVoApi:showPriDialog(layerNum, getRCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYxzhqPriDialog"
	local openDialog=acYxzhqPriDialog:new(getRCallBack)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 奖励预览弹板
function acYxzhqVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acDxwjRewardSD"
    local td = acDxwjRewardSD:new()
	local rewardList = {
		self:getAcCfg("p1"),
	}
	local titleTb = {
		getlocal("ac_yxzhq_rTitle1"),
	}
	local addDescTb = {
		getlocal("ac_yxzhq_rDesc1"),
	}
    local initData = {
		type="yxzhq",
        layerNum = layerNum,
		width = 540,
		height = 564,
        titleStr = getlocal("super_weapon_challenge_reward_preview"),
        noTouch = true,
		rankList = rewardList,
		titleTb = titleTb,
		addDescTb = addDescTb
    }
    td:init(initData)
end

-- 抽奖记录
function acYxzhqVoApi:showDrawLog(layerNum)
	local function reqCallFunc(log)
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYxzhqDrawLogSD"
		local td = acYxzhqDrawLogSD:new(log)
		local titleStr = getlocal("ac_lpbx_record_title")
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
		td:init(params)
	end
	self:getLog(reqCallFunc)
end