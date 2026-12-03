acXzzzVoApi={
	
}

function acXzzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("xzzz")
end

function acXzzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXzzzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXzzzVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acXzzzVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	-- 有抽奖道具

	
	return canReward
end

-- 活动时间的字符串
function acXzzzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acXzzzVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 抽奖道具数量
function acXzzzVoApi:getPropNum()
	local vo=self:getAcVo()
	local pNum = 0
	if vo and vo.p1 then
		pNum = vo.p1
	end
	return pNum
end

-- 抽奖道具的格式化信息
function acXzzzVoApi:getDrawPropInfo()
	local pInfo = FormatItem(self:getAcCfg("drawProp"))[1]
	return pInfo
end

-- 当前已经购买的抽奖道具的数量
function acXzzzVoApi:getCurBuyNum()
	local buyNum = 0
	local vo=self:getAcVo()
	if vo and vo.bt then
		buyNum = vo.bt
	end
	return buyNum
end

-- 选择的奖励信息
function acXzzzVoApi:getCR()
	local cr = {0, 0, 0}
	local vo = self:getAcVo()
	if vo and vo.cr then
		cr = vo.cr
	end
	return cr
end

-- 判断是不是有大奖没有选择
function acXzzzVoApi:checkAllChoose()
	local allChoose = true
	local firstIdx
	local cr = self:getCR()
	for k, v in pairs(cr) do
		if v == nil or v == 0 then
			allChoose = false
			firstIdx = k
			do break end
		end
	end
	return allChoose, firstIdx
end

-- 某个位置当前选择的奖励
function acXzzzVoApi:getChooseRewardByPos(pIdx)
	local rInfo
	local cr = self:getCR()
	if cr and cr[pIdx] > 0 then
		local chooseRange = FormatItem(self:getAcCfg("chooseReward"), nil, true)
		if chooseRange[cr[pIdx]] then
			rInfo = chooseRange[cr[pIdx]]
		end
	end
	return rInfo
end

-- 获取某个位置当前展示的奖励
function acXzzzVoApi:getShowReward(pos)
	local rPool = FormatItem(self:getAcCfg("pool"), nil, true)
	local retItem = rPool[pos]
	-- 道具展示
	local rInfo = rPool[pos]
	-- 大奖
	if rInfo.type == "xzzz" and (rInfo.key == "r1" or rInfo.key == "r2" or rInfo.key == "r3") then
		local idx = tonumber(string.sub(rInfo.key, 2, 2))
		local chooseR = self:getChooseRewardByPos(idx)

		retItem = chooseR
	end

	return retItem
end
-- 每个区域的抽奖次数
function acXzzzVoApi:getAreaDrawNumInfo()
	local areaInfo = {}
	local vo = self:getAcVo()
	if vo and vo.p then
		areaInfo = vo.p
	end
	return areaInfo
end

-- 当前剩余的没抽中的奖励个数
function acXzzzVoApi:getLeftRNum()
	local maxRNum = 0
	local areaCfg = self:getAcCfg("getLimit")
	for k, v in pairs(areaCfg) do
		maxRNum = maxRNum + v
	end

	local getRNum = 0
	local getRInfo = self:getAreaDrawNumInfo()
	for k, v in pairs(getRInfo) do
		getRNum = getRNum + v
	end

	return math.max(0, maxRNum-getRNum)
end

-- 判断某个位置的奖励是不是大奖 pIndex 奖励区域
function acXzzzVoApi:getSuperRFlagByPos(pIndex)
	if self.superRPos then
	else
		self.superRPos = {}
		local pCfg = self:getAcCfg("bigRewardIndex")
		for k, v in pairs(pCfg) do
			self.superRPos["pos_"..v] = 1
		end
	end
	if pIndex then
		return self.superRPos["pos_"..pIndex] 
	end
end

-- 判断所以有奖励是不是都抽完了
function acXzzzVoApi:checkAllGot()
	local allGot = true
	local areaCfg = self:getAcCfg("getLimit")
    local areaInfo = self:getAreaDrawNumInfo()
	for k, v in pairs(areaCfg) do
		if areaInfo[k] < v then
			allGot = false
			do break end
		end
	end
	return allGot
end

-- 奖励扇形总份数
function acXzzzVoApi:getTotalShapeCount()
	local totalNum = 0
	local rateCfg = self:getAcCfg("rRate")
	for k, v in pairs(rateCfg) do
		totalNum = totalNum + v
	end
	return totalNum
end

function acXzzzVoApi:getLotteryNum()
	local vo = self:getAcVo()
	local lotteryNum = 0
	if vo and vo.ln then
		lotteryNum = vo.ln
	end
	return lotteryNum
end

function acXzzzVoApi:getCRMap(rPos)
	local mapData = {}
	local cr = self:getCR()
	for k, v in pairs(cr) do
		if v and v ~= 0 then
			mapData["p_"..k] = v
		end
	end
	return mapData
end


-- 获取某个位置当前可选择的奖励范围
function acXzzzVoApi:getRewardCanSelect(rPos)
	local retTable = {}
	local rCfg = self:getAcCfg("chooseReward")
	local rTb = FormatItem(rCfg, nil, true)

	local crMap = self:getCR()
	local curSelectIndex = nil

	for k, v in pairs(rTb) do -- 所有的奖励
		local beChoose
		for kk, vv in pairs(crMap) do -- 已经被选择的奖励
			if k == vv then -- 奖励已经被选择了
				beChoose = true
				if rPos == kk then
					table.insert(retTable, {itemInfo=v, index=k})
					curSelectIndex = vv
				else -- 被其他的位置选择了

				end
				do break end
			else
				beChoose = false
			end
		end
		if beChoose == false then
			table.insert(retTable, {itemInfo=v, index=k})
		end
	end

	return retTable, curSelectIndex
end

-- 刷新
function acXzzzVoApi:refrshData(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xzzz then
				self:updateData(sData.data.xzzz)
			end
			
			if callback then
				callback()
			end
		end
	end
	socketHelper:xzzz_refresh(requestCallBack)
end

-- 选择奖励
function acXzzzVoApi:chooseR(idx, ridx, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			self:updateData(sData.data.xzzz)

			if callback then
				callback()
			end		
			-- 打点 选择奖励
			G_dadian2("ac_xzzz_chooseR_"..idx.."_"..ridx, 1)
		end
	end
	socketHelper:xzzz_choose(idx, ridx, requestCallBack)
end

-- 抽奖
function acXzzzVoApi:draw(num, callback)
	-- 所有奖励都抽完了
	if self:checkAllGot() == true then
		G_showTipsDialog(getlocal("ac_xzzz_lb_acFinish"))
		do return end
	end

	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback(sData.data.xzzz)
			end

			if sData.data.xzzz.reward then
				FormatItem2(sData.data.xzzz.reward, true, false)
			end

			-- 打点 抽奖
			G_dadian2("ac_xzzz_draw_"..num, 1)
		end
	end
	socketHelper:xzzz_lottery(num, requestCallBack)
end

-- 买道具
function acXzzzVoApi:buyProp(num, callback)
	-- 所有奖励都抽完了
	if self:checkAllGot() == true then
		G_showTipsDialog(getlocal("ac_xzzz_lb_acFinish"))
		do return end
	end
	
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xzzz.reward then
				FormatItem2(sData.data.xzzz.reward, true, true)
			end
			self:updateData(sData.data.xzzz)
			if callback then
				callback()
			end
			-- 刷新钻石数量
			local eachPrice = self:getAcCfg("gem")
			playerVoApi:setGems(playerVoApi:getGems() - (num*eachPrice))
			-- 打点 买道具
			G_dadian2("ac_xzzz_buyItem", num)
		end
	end
	socketHelper:xzzz_buy(num, requestCallBack)
end

-- 选择大奖弹板
function acXzzzVoApi:showSelectRSD(layerNum, rPos, reqCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXzzzRewardSelectSD"
	local titleStr = getlocal("ac_concharge_lab2")
	local rTb, curSelectIndex = self:getRewardCanSelect(rPos)
	local td = acXzzzRewardSelectSD:new()
	local function confirmCallBack(tag)

		local rInfo = rTb[tag]
		-- 二次确认
		local function secondConfirm()
			local function reqCallFunc()
				if reqCallBack then
					reqCallBack(tag)
				end
			end
			self:chooseR(rPos, tag, reqCallFunc)
		end

		secondConfirm()
	end
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 525, dataTb={confirmFun=confirmCallBack, curIdx=nil, rTb=rTb, curIdx=curSelectIndex}}
	td:init(params)
end

-- 形象展示弹板
function acXzzzVoApi:showImageSD(layerNum, iid)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXzzzImageSD"
	local titleStr = getlocal("player_army_tabLb")
	local cfg = armyUniformCfg.imageList[iid]
	if cfg and cfg.unlockProp then
		local propTb = FormatItem(cfg.unlockProp,nil,true)
		if propTb and propTb[1] then
			titleStr = getlocal(propTb[1].name)
		end
	end
	local td = acXzzzImageSD:new(iid)
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 720, dataTb={}}
	td:init(params)
end