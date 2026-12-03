acDxwjVoApi={
	
}

function acDxwjVoApi:getAcVo()
	return activityVoApi:getActivityVo("dxwj")
end

function acDxwjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acDxwjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDxwjVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acDxwjVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	-- 有礼包奖励
	if vo and activityVoApi:isStart(vo) == true then
		canReward = self:checkHasSchReward()

	end
	return canReward
end

-- 活动时间的字符串
function acDxwjVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acDxwjVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 开宝箱消耗的道具
function acDxwjVoApi:getCostProp()
	return FormatItem(self:getAcCfg("chisel"))[1]
end

-- 获取道具数量
function acDxwjVoApi:getPropNum(propKey)
    local pNum = 0
	local vo=self:getAcVo()
    if vo and vo[propKey] then
        pNum = vo[propKey]
    end
    return pNum
end

-- 更新道具数量
function acDxwjVoApi:addProp(propKey, addNum)
	local vo=self:getAcVo()
	if vo == nil then
		do return end
	end
	local oldNum = self:getPropNum(propKey)
	if vo[propKey] then
		vo[propKey] = oldNum + addNum
	else
		vo[propKey] = addNum
	end
end

-- 某个进度奖励的领取状态 0 进度不够 1 可领取 2 已领取
function acDxwjVoApi:getBoxStatus(bIdx)
	local vo=self:getAcVo()

	local status = 0
	local boxCfg = self:getSchduleBoxCfg(bIdx)
	local curScore = self:getCurScore()
	local getTb = vo.r or {} -- {b1=1, b3=1, ……} 领取过的箱子

	if getTb["b"..bIdx] == 1 then
		status = 2
	else
		status = curScore >= boxCfg.num and 1 or 0
	end

	return status
end

-- 进度奖励配置
function acDxwjVoApi:getSchduleBoxCfg(bIdx)
	if bIdx then
		return self:getAcCfg("heart")[bIdx]
	else
		return self:getAcCfg("heart")
	end
end

-- 当前积分进度值
function acDxwjVoApi:getCurScore()
	local vo=self:getAcVo()
	return vo.p or 0
end

-- 领下一个进度宝箱需要的进度
function acDxwjVoApi:getNextBoxNeedEnergy()
	local vo=self:getAcVo()
	local allSch = self:getSchduleBoxCfg()
	local curScore = self:getCurScore()
	local maxNeed = allSch[#allSch].num

	local needScore = maxNeed
	for k, v in pairs(allSch) do
		if v.num > curScore then
			needScore = v.num
			do break end
		end
	end
	return needScore, maxNeed
end

-- 是不是有可领取的进度宝箱奖励
function acDxwjVoApi:checkHasSchReward()
	local hasR = false
	local bIdx = 0 -- 第一个可领取的奖励宝箱下标
	local allSch = self:getSchduleBoxCfg()
	for i = 1, #allSch, 1 do
		if self:getBoxStatus(i) == 1 then
			hasR = true
			bIdx = i
			do break end
		end
	end
	return hasR, bIdx
end

-- 抽奖次数
function acDxwjVoApi:getDrawTime()
	return {1, 10}
end

-- 抽奖消耗
function acDxwjVoApi:getDrawCost(drawTime)
	local costOne = self:getAcCfg("price")
	local vo=self:getAcVo()

	local costNum
	local freeDrawTime = 1

	if self:isToday() == false then
		freeDrawTime = 1
	else
		if vo then
			if vo.f == nil then
			else
				freeDrawTime = vo.f
			end
		end
	end

	if drawTime <= 1 then
		costNum = freeDrawTime > 0 and 0 or costOne
	else
		costNum = costOne*drawTime
	end
	return FormatItem({u={gems=costNum}})[1], freeDrawTime
end

-- 宝箱数据
function acDxwjVoApi:getBoxData()
	local vo=self:getAcVo()
	if vo and vo.bx then
		return vo.bx
	else
		return {}
	end
end


-- 当前没开的箱子个数
function acDxwjVoApi:getUnopenBoxNum()
	local boxData = self:getBoxData()
	local num = 0 
	for k, v in pairs(boxData) do
		if v and next(v) then
			num = num + 1
		end
	end
	return num
end

-- 抽奖记录
function acDxwjVoApi:getLog(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.log then
			if callback then
				callback(sData.data.log)
			end
		end
	end
	socketHelper:dxwj_drawLog(reqCallBack)
end

-- 领积分进度奖励
function acDxwjVoApi:scoreReward(rIdx, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if sData.data.dxwj then
				acDxwjVoApi:updateData(sData.data.dxwj)
			end

			if callback then
				callback()
			end

			G_dadian2("ac_dxwj_energyReward_"..rIdx, 1)
		end
	end
	socketHelper:dxwj_receive(rIdx, reqCallBack)
end

-- 开宝箱或删除宝箱 isBuy = 1 购买箱子 nil 删除箱子； bxid -- 宝箱索引
function acDxwjVoApi:openRewardBox(isBuy, bxid, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.dxwj then
			if sData.data.dxwj.reward then
				FormatItem2(sData.data.dxwj.reward, true, true)
			end
			acDxwjVoApi:updateData(sData.data.dxwj)

			if callback then
				callback(sData.data.dxwj)
			end
		end
	end
	socketHelper:dxwj_buy(isBuy, bxid, reqCallBack)
end

-- 抽奖
function acDxwjVoApi:draw(free, num, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.dxwj then
			acDxwjVoApi:updateData(sData.data.dxwj)
			if callback then
				callback(sData.data.dxwj)
			end

			if num > 1 then -- 十连次数
				G_dadian2("ac_dxwj_draw_ten", 1)
			else -- 单抽次数
				G_dadian2("ac_dxwj_draw_one", 1)
			end
		end
	end
	socketHelper:dxwj_draw(free, num, reqCallBack)
end

-- 活动主界面
function acDxwjVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acDxwjDialog"
	local openDialog=acDxwjDialog:new()
	local tabTb ={}
	local titleStr = getlocal("activity_dxwj_title")
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, titleStr, true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 抽奖记录
function acDxwjVoApi:showDrawLog(layerNum)
	local function reqCallFunc(log)
		require "luascript/script/game/scene/gamedialog/activityAndNote/acDxwjDrawLogSD"
		local td = acDxwjDrawLogSD:new(log)
		local titleStr = getlocal("ac_lpbx_record_title")
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
		td:init(params)
	end

	self:getLog(reqCallFunc)
end

-- 奖励预览弹板
function acDxwjVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acDxwjRewardSD"
    local td = acDxwjRewardSD:new()
	local rewardList = {
		self:getAcCfg("a1"),
		self:getAcCfg("b2"),
		self:getAcCfg("b1"),
	}
	local titleTb = {
		getlocal("ac_dxwj_lb_rTitle"),
		getlocal("ac_dxwj_lb_rTitle2"),
		getlocal("ac_dxwj_lb_rTitle1"),
	}
    local initData = {
        layerNum = layerNum,
		width = 540,
		height = 644,
        titleStr = getlocal("ac_dxwj_lb_rTitle"),
        noTouch = true,
		rankList = rewardList,
		titleTb = titleTb
    }
    td:init(initData)
end