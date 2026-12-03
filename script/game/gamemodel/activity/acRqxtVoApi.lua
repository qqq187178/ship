acRqxtVoApi={
	
}

function acRqxtVoApi:getAcVo()
	return activityVoApi:getActivityVo("rqxt")
end

function acRqxtVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRqxtVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRqxtVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acRqxtVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	canReward = self:hasTaskR()
	if canReward == false then
		canReward = self:hasLineR()
	end
	if canReward == false then
		canReward = self:hasBoxR()
	end

	return canReward
end

-- 活动时间的字符串
function acRqxtVoApi:getTimeStr()
	local str1=""
	local vo=self:getAcVo()
	if vo then
		str1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str1
end

-- 活动配置
function acRqxtVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前选择的抽奖次数
-- function acRqxtVoApi:getCacheDrawTime()
-- 	local vo = self:getAcVo()

-- 	local zoneId = base.curZoneID -- 服id
--     local uid = playerVoApi:getUid() --玩家uid
-- 	local cacheKey = zoneId.."@"..uid.."@".."acRqxt_draw".."_"..vo.st
	
-- 	local str = CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)

-- 	if str == nil or str == "" then
-- 		return 1
-- 	else
-- 		return tonumber(str)
-- 	end
-- end

-- function acRqxtVoApi:setCacheDrawTime(time)
--     local vo = self:getAcVo()

-- 	local zoneId = base.curZoneID -- 服id
--     local uid = playerVoApi:getUid() --玩家uid
-- 	local cacheKey = zoneId.."@"..uid.."@".."acRqxt_draw".."_"..vo.st

-- 	if time and time > 0 then
-- 		CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, time)
-- 		CCUserDefault:sharedUserDefault():flush()
-- 	end
-- end

-- 剩余没抽到到的数字的个数
function acRqxtVoApi:getLeftNumCount()
	local vo = self:getAcVo()
	local boxInfo = vo.box or {}
	local count = 0
	if vo.dnums then
		count = #vo.dnums
	end
	local lNum = self:getAcCfg("range")[2] - count
	return lNum
end

-- 跳过动画
function acRqxtVoApi:getJumpEffFlag()
	local vo = self:getAcVo()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acRqxt_jumpEffFlag".."_"..vo.st
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acRqxtVoApi:setJumpEffFlag(flagValue)
	local vo = self:getAcVo()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acRqxt_jumpEffFlag".."_"..vo.st

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end

-- 抽奖道具
function acRqxtVoApi:getDrawProp()
	local vo = self:getAcVo()
	return FormatItem(vo.acCfg.drawProp)[1]
end

function acRqxtVoApi:getDrawPropNum()
	local p = self:getDrawProp()
	local vo = self:getAcVo()
	local num = 0
	if vo and vo[p.key] then
		num = vo[p.key]
	end
	return num
end

-- 所有中奖数字是不是都抽到了
function acRqxtVoApi:checkAllDrawn()
	local flag = true
	local vo = self:getAcVo()
	if vo and vo.box then
		for k, v in pairs(vo.box) do
			if v > 0 then
				flag = false
				do break end
			end
		end
	end
	return flag
end

-- 当前已经激活的行/列数
function acRqxtVoApi:getUnlockInfo()
	local rowTb, columnTb = {}, {}
	local vo=self:getAcVo()
	local boxInfo = vo.box or {}
	local r, c = vo.acCfg.boxNum[1], vo.acCfg.boxNum[2]
	for i = 1, r, 1 do -- 行
		local isActive = true
		for ii = 1, c, 1 do -- 列
			local bIdx = (i-1)*r + ii
			if boxInfo[bIdx] and boxInfo[bIdx] > 0 then
				isActive = false
				do break end
			end
		end
		rowTb[i] = isActive and 1 or 0
	end

	for i = 1, c, 1 do -- 列
		local isActive = true
		for ii = 1,r, 1 do -- 行
			local bIdx = i + (ii - 1)*r
			if boxInfo[bIdx] and boxInfo[bIdx] > 0 then
				isActive = false
				do break end
			end
		end
		columnTb[i] = isActive and 1 or 0
	end
	
	return rowTb, columnTb
end

-- 当前购买的道具数量
function acRqxtVoApi:buyPropNum()
	local vo = self:getAcVo()
	local n = 0
	if vo.c then
		if self:isToday() == false then
            vo.c = 0
        end
		n = vo.c
	end
	return n
end

-- 任务数据
function acRqxtVoApi:getTaskList()
	local vo = self:getAcVo()
	local bRet1, bRet2, bRet3 = {}, {}, {}
	local total = vo.l or 0 -- 累计次数
	local tr = vo.tr or 0 -- 已领奖励的最新下标
	local cfg = self:getAcCfg("taskList")
	local tCfg = G_clone(cfg)
	for k, v in pairs(tCfg) do
		v.curSch = math.min(v.l, total)
		v.isGot = 0
		v.i = k
		if tr >= k then -- 领过的
			v.isGot = 1
			table.insert(bRet3, v)
		elseif total >= v.l then
			table.insert(bRet1, v)
		else
			table.insert(bRet2, v)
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


function acRqxtVoApi:checkTaskCanReward(taskIdx)
	local cfg = self:getAcCfg("taskList")[taskIdx]
	local vo = self:getAcVo()
	local total = vo.l or 0 -- 累计次数
	local tr = vo.tr or 0 -- 已领奖励的最新下标
	if total >= cfg.l and tr < taskIdx then
		return true
	end
	return false
end

-- 是不是有可领取的任务奖励
function acRqxtVoApi:hasTaskR()
	local hasR = false
	local tData = self:getTaskList()
	for k, v in pairs(tData) do
		local tIndex = v.i
		if self:checkTaskCanReward(tIndex) == true then
			hasR = true
			do break end
		end
	end
	return hasR
end

-- 是不是进过游戏
function acRqxtVoApi:getEnterFlag()
	local vo = self:getAcVo()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acRqxt_enterAcFlag".."_"..vo.st
	
	local ret = 0
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	if str == nil or str == "" then
	else
		ret = tonumber(str)
	end
	return ret
end

function acRqxtVoApi:setEnterFlag(flagValue)
	local vo = self:getAcVo()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acRqxt_enterAcFlag".."_"..vo.st

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end

-- 当前已经成功连线的次数
function acRqxtVoApi:getLineNum()
	local num = 0
	local vo = self:getAcVo()
	if vo.coor then
		for k, v in pairs(vo.coor) do
			for kk, vv in pairs(v) do
				if vv == 1 then
					num = num + 1
				end
			end
		end
    end
	return num
end

-- 是不是有连线奖励
function acRqxtVoApi:hasLineR()
    local vo = self:getAcVo()
    local cr_row, cr_col = {}, {}
    local coor_row, coor_col = {}, {}
    if vo.cr then
        cr_row, cr_col = vo.cr[1] or {}, vo.cr[2] or {}
    end
    if vo.coor then
        coor_row, coor_col = vo.coor[1] or {}, vo.coor[2] or {}
    end
    local hasRowReward = false
	for k, v in pairs(coor_row) do
		if v == 1 and (cr_row[k] == nil or cr_row[k] == 0) then
			hasRowReward = true
			do break end
		end
	end
    local hasColReward = false
	for k, v in pairs(coor_col) do
		if v == 1 and (cr_col[k] == nil or cr_col[k] == 0) then
			hasColReward = true
			do break end
		end
	end

	if hasRowReward or hasColReward then
		return true
	end
	return false
end

-- 连线奖励是不是都领完了
function acRqxtVoApi:checkGetAllLineReward()
	local vo = self:getAcVo()
    local cr_row, cr_col = {}, {}
    if vo.cr then
        cr_row, cr_col = vo.cr[1] or {}, vo.cr[2] or {}
    end
	local flag = true
	for k, v in pairs(cr_row) do
		if v == 0 then
			flag = false
			do break end
		end
	end
	for k, v in pairs(cr_col) do
		if v == 0 then
			flag = false
			do break end
		end
	end

	if #cr_row == 0 or #cr_col == 0 then
		flag = false
	end

	return flag
end

-- 是不是有宝箱奖励
function acRqxtVoApi:hasBoxR()
	local vo = self:getAcVo()

	local rTb, cTb = self:getUnlockInfo()
    local totalNum = 0
    for k, v in pairs(rTb) do
        totalNum = totalNum + (v == 1 and 1 or 0)
    end
    for k, v in pairs(cTb) do
        totalNum = totalNum + (v == 1 and 1 or 0)
    end
    local lNum = vo.acCfg.lNum
	if totalNum >= lNum and vo.r ~= 1 then
        return true
	end
	return false
end
-- 本轮所有抽到的数字，未抽到的数字
function acRqxtVoApi:getNumInfo()
	local vo = self:getAcVo()
	local tb1, tb2 = {}, {}
	if vo then
		tb1 = vo.dnums -- 抽到的

		local maxNum = self:getAcCfg("range")[2]
		for i = 1, maxNum, 1 do
			if vo.map2["n"..i] == 1 then
			else
				table.insert(tb2, i)
			end
		end
		local function sortFunc(a, b)
            return a < b
        end
        table.sort(tb1, sortFunc)
	end
	return tb1, tb2
end

function acRqxtVoApi:getRefreshTime()
	local vo = self:getAcVo()
	local time = 0
	if vo.rf then
		if self:isToday() == false then
            time = 0
		else
			time = vo.rf
        end
	end
	return time
end

-- 刷新接口
function acRqxtVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.rqxt then
			self:updateData(sData.data.rqxt)
			if callback then
				callback()
			end
		end
	end
	socketHelper:rqxt_get(realSwitchSubTab)
end

-- 买道具
function acRqxtVoApi:buyProp(callBack,num)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.rqxt and sData.data.reward then

            FormatItem2(sData.data.reward, true, true)
			self:updateData(sData.data.rqxt)
            
			if callBack then
                callBack()
            end
        end
	end
    socketHelper:rqxt_buy(num,realSwitchSubTab)
end

-- 抽奖
function acRqxtVoApi:lottery(num, callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.reward then
            FormatItem2(sData.data.reward, true, true)
		end
		if sData.data.rqxt then
            self:updateData(sData.data.rqxt)
            if callBack then
                callBack(sData.data.rqxt.rnums)
            end
        end
	end
    socketHelper:rqxt_lottery(num,realSwitchSubTab)
end

-- 领连线奖励
function acRqxtVoApi:takeLineReward(callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.rqxt and sData.data.reward then
            -- FormatItem2(sData.data.reward, true, true)
			if sData.data.reward then
				local rTb = FormatItem(sData.data.reward)

				for k, v in pairs(rTb) do
					if v.type == "h" and v.eType=="h" then
						G_refreshHeroData(v)
					else
						G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
					end
				end

				G_showRewardTip(rTb,true)
			end

			self:updateData(sData.data.rqxt)
			local vo = self:getAcVo()
			if vo.r == 1 and self:checkGetAllLineReward() == true then
				local function func1()
					if callBack then
						callBack(true)
					end
				end
				self:refreshGrid(func1)
			else
				if callBack then
					callBack()
				end
			end
        end
	end
    socketHelper:rqxt_lineReward(realSwitchSubTab)
end

-- 刷新格子
function acRqxtVoApi:refreshGrid(callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.rqxt then
			self:updateData(sData.data.rqxt)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:rqxt_refreshGrid(realSwitchSubTab)
end

-- 总连线奖励
function acRqxtVoApi:takeTopReward(callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.rqxt and sData.data.reward then
            FormatItem2(sData.data.reward, true, true)
			self:updateData(sData.data.rqxt)

			local vo = self:getAcVo()
			if vo.r == 1 and self:checkGetAllLineReward() == true then
				local function func1()
					if callBack then
						callBack(true)
					end
				end
				self:refreshGrid(func1)
			else
				if callBack then
					callBack()
				end
			end
        end
	end
    socketHelper:rqxt_getTopReward(realSwitchSubTab)
end

-- 抽奖记录
function acRqxtVoApi:requestLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.log then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:rqxt_rLog(requestCallBack)
end

-- 任务奖励
function acRqxtVoApi:takeTaskReward(callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.rqxt and sData.data.reward then
            FormatItem2(sData.data.reward, true, true)
			self:updateData(sData.data.rqxt)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:rqxt_getTaskReward(realSwitchSubTab)
end

-- 进度奖励弹板
function acRqxtVoApi:showSchTaskSD(layerNum, callFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acRqxtSchTaskSD"
    local td = acRqxtSchTaskSD:new(callFunc)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_jscs_lb16"), width = 540, height = 869, noTouch=true}
    td:init(params)
end

-- 抽奖记录
function acRqxtVoApi:showLogSD(data, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acRqxtLogSD"
    local td = acRqxtLogSD:new(data)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_log"), width = 540, height = 610}
    td:init(params)
end

-- 奖励预览
function acRqxtVoApi:showRewardSD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acRqxtRewardSD"
    local td = acRqxtRewardSD:new()
    local titleStr = getlocal("ac_ryml_tab1")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 720, noTouch=true}
    td:init(params)
end

-- 数字
function acRqxtVoApi:showNumberDetailSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acRqxtNumberDetailSD"
    local td = acRqxtNumberDetailSD:new()
    local titleStr = getlocal("ac_rqxt_lb_number")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, noTouch=true}
    td:init(params)
end