acXrzzVoApi={
	
}

function acXrzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("xrzz")
end

function acXrzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXrzzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXrzzVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acXrzzVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	-- 有抽奖道具

	
	return canReward
end

-- 活动时间的字符串
function acXrzzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acXrzzVoApi:getAcCfg(key)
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
function acXrzzVoApi:getPropNum()
	local vo=self:getAcVo()
	local pNum = 0
	if vo and vo.p1 then
		pNum = vo.p1
	end
	return pNum
end

-- 抽奖道具的格式化信息
function acXrzzVoApi:getDrawPropInfo()
	local pInfo = FormatItem(self:getAcCfg("drawProp"))[1]
	return pInfo
end

-- 当前已经购买的抽奖道具的数量
function acXrzzVoApi:getCurBuyNum()
	local buyNum = 0
	local vo=self:getAcVo()
	if vo and vo.bt then
		buyNum = vo.bt
	end
	return buyNum
end

-- 选择的奖励信息
function acXrzzVoApi:getCR()
	local cr = {0, 0, 0}
	local vo = self:getAcVo()
	if vo and vo.cr then
		cr = vo.cr
	end
	return cr
end

function acXrzzVoApi:getCR1()
	local cr1 = 0
	local vo = self:getAcVo()
	if vo and vo.cr1 then
		cr1 = vo.cr1
	end
	return cr1
end

function acXrzzVoApi:getRD()
	local rd = 1
	local vo = self:getAcVo()
	if vo and vo.rd then
		rd = vo.rd
	end
	return rd
end

-- 判断是不是有大奖没有选择
function acXrzzVoApi:checkAllChoose()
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
	local cr1 = self:getCR1()
	if cr1 == nil or cr1 == 0 then
		allChoose = false
		firstIdx = 4
	end	
	return allChoose, firstIdx
end

-- 某个位置当前选择的奖励
function acXrzzVoApi:getChooseRewardByPos(pIdx)
	local rInfo
	if pIdx == 4 then
		return self:getBigChooseRewardByPos()	
	end
	local cr = self:getCR()
	if cr and cr[pIdx] > 0 then
		local chooseRange = FormatItem(self:getAcCfg("chooseReward"), nil, true)
		if chooseRange[cr[pIdx]] then
			rInfo = chooseRange[cr[pIdx]]
		end
	end
	return rInfo
end

function acXrzzVoApi:getBigChooseRewardByPos()
	local rInfo
	local cr1 = self:getCR1()
	if cr1 > 0 then
		local chooseRange = FormatItem(self:getAcCfg("chooseReward1"), nil, true)
		if chooseRange[cr1] then
			rInfo = chooseRange[cr1]
		end
	end
	return rInfo
end

-- 获取某个位置当前展示的奖励
function acXrzzVoApi:getShowReward(pos)
	local rPool = FormatItem(self:getAcCfg("pool"), nil, true)
	local retItem = rPool[pos]
	-- 道具展示
	local rInfo = rPool[pos]
	-- 大奖
	if rInfo.type == "xrzz" and (rInfo.key == "r1" or rInfo.key == "r2" or rInfo.key == "r3" or rInfo.key == "r4" ) then
		local idx = tonumber(string.sub(rInfo.key, 2, 2))
		local chooseR = self:getChooseRewardByPos(idx)

		retItem = chooseR
	end

	return retItem
end
-- 每个区域的抽奖次数
function acXrzzVoApi:getAreaDrawNumInfo()
	local areaInfo = {}
	local vo = self:getAcVo()
	if vo and vo.p then
		areaInfo = vo.p
	end
	return areaInfo
end

-- 当前剩余的没抽中的奖励个数
function acXrzzVoApi:getLeftRNum()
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
function acXrzzVoApi:getSuperRFlagByPos(pIndex)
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
function acXrzzVoApi:checkAllGot()
	local vo = self:getAcVo()
	if vo and vo.a and vo.a == 1 then
		return true
	else
		return false
	end
	-- local allGot = true
	-- local areaCfg = self:getAcCfg("getLimit")
    -- local areaInfo = self:getAreaDrawNumInfo()
	-- for k, v in pairs(areaCfg) do
	-- 	if areaInfo[k] < v then
	-- 		allGot = false
	-- 		do break end
	-- 	end
	-- end
	-- local rd = self:getRD()
	-- local maxRound = self:getAcCfg("maxRound")
	-- return allGot
end

-- 奖励扇形总份数
function acXrzzVoApi:getTotalShapeCount()
	local totalNum = 0
	local rateCfg = self:getAcCfg("rRate")
	for k, v in pairs(rateCfg) do
		totalNum = totalNum + v
	end
	return totalNum
end

function acXrzzVoApi:getLotteryNum()
	local vo = self:getAcVo()
	local lotteryNum = 0
	if vo and vo.ln then
		lotteryNum = vo.ln
	end
	return lotteryNum
end

function acXrzzVoApi:getCRMap(rPos)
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
function acXrzzVoApi:getRewardCanSelect(rPos)
	local retTable = {}
	local crMap = self:getCR()

	local rCfg = self:getAcCfg("chooseReward")
	if rPos == 4 then
		rCfg = self:getAcCfg("chooseReward1")
		crMap= {[1] = self:getCR1()}
	end

	local rTb = FormatItem(rCfg, nil, true)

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
function acXrzzVoApi:refrshData(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xrzz then
				self:updateData(sData.data.xrzz)
			end
			
			if callback then
				callback()
			end
		end
	end
	socketHelper:xrzz_refresh(requestCallBack)
end

-- 选择奖励
function acXrzzVoApi:chooseR(idx, ridx, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			self:updateData(sData.data.xrzz)

			if callback then
				callback()
			end		
			-- 打点 选择奖励
			G_dadian2("ac_xrzz_chooseR_"..idx.."_"..ridx, 1)
		end
	end
	socketHelper:xrzz_choose(idx, ridx, requestCallBack)
end

-- 抽奖
function acXrzzVoApi:draw(num, callback)
	-- 所有奖励都抽完了
	if self:checkAllGot() == true then
		G_showTipsDialog(getlocal("ac_xrzz_lb_acFinish"))
		do return end
	end

	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback(sData.data.xrzz)
			end

			if sData.data.xrzz.reward then
				FormatItem2(sData.data.xrzz.reward, true, false)
			end

			-- 打点 抽奖
			G_dadian2("ac_xrzz_draw_"..num, 1)
		end
	end
	socketHelper:xrzz_lottery(num, requestCallBack)
end

-- 买道具
function acXrzzVoApi:buyProp(num, callback)
	-- 所有奖励都抽完了
	if self:checkAllGot() == true then
		G_showTipsDialog(getlocal("ac_xrzz_lb_acFinish"))
		do return end
	end
	
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xrzz.reward then
				FormatItem2(sData.data.xrzz.reward, true, true)
			end
			self:updateData(sData.data.xrzz)
			if callback then
				callback()
			end
			-- 刷新钻石数量
			local eachPrice = self:getAcCfg("gem")
			playerVoApi:setGems(playerVoApi:getGems() - (num*eachPrice))
			-- 打点 买道具
			G_dadian2("ac_xrzz_buyItem", num)
		end
	end
	socketHelper:xrzz_buy(num, requestCallBack)
end

-- 选择大奖弹板
function acXrzzVoApi:showSelectRSD(layerNum, rPos, reqCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXzzzRewardSelectSD"
	local titleStr = getlocal("ac_zzjx2_lb5")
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
function acXrzzVoApi:showImageSD(layerNum, iid)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXzzzImageSD"
	local titleStr = getlocal("player_army_tabLb")
	local cfg = armyUniformCfg.imageList[iid]
	if cfg and cfg.unlockProp then
		local propTb = FormatItem(cfg.unlockProp,nil,true)
		if propTb and propTb[1] then
			titleStr = propTb[1].name
		end
	end
	local td = acXzzzImageSD:new(iid)
	local params = {layerNum = layerNum, titleStr = titleStr, width = 576, height = 829, dataTb={}}
	td:init(params)
end


--购买 国外的用这个买
function acXrzzVoApi:buy(packId, cost, callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret and sData.data and sData.data.xrzz then
			self:updateData(sData.data.xrzz)
			playerVoApi:setGems(playerVoApi:getGems() - cost)
            if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if callback then
				callback()
			end
		end
    end	
	socketHelper:acXrzz_buy(packId, socketCallback)
end

function acXrzzVoApi:getZGRewardState(gid)-- 0未购买 1已购买
	local vo = self:getAcVo()
	local cfg = self:getAcCfg()
    
	if vo.gift and vo.gift["i" ..gid] then
		if vo.gift["i" ..gid] == 1 then
			return 1,vo.gift["i" ..gid]
		end
	end
	return 0,0
end

function acXrzzVoApi:isOpen()
    local vo = self:getAcVo()
	local cfg = self:getAcCfg()
    local startTime = vo.st
    local endTime = vo.et
    if cfg and startTime and endTime and 
        base.serverTime >= startTime and 
        base.serverTime < endTime then

        local limitLv = cfg.levelLimit
        local level = playerVoApi:getPlayerLevel()
        if level >= limitLv then 
            return true
        else --等级不够
            return false, limitLv
        end
    end
	return false
end

function acXrzzVoApi:getShowGiftIndex()
	local cfg = self:getAcCfg()
	local index = SizeOfTable(cfg.giftList)
	for key, value in pairs(cfg.giftList) do
		local state = acXrzzVoApi:getZGRewardState(value.price[1])
		if state == 0 and key < index then
			index = key
		end
	end
	return index
end

function acXrzzVoApi:showDialog(layerNum)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

    local function realSwitchSubTab()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acXrzzDialog"
		local openDialog=acXrzzDialog:new()
		local acTitle =  getlocal('activity_xrzz_title')
		local tabTb = {}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum,nil,nil,1);
		sceneGame:addChild(vd,layerNum + 1)
    end
    self:refrshData(realSwitchSubTab)
end