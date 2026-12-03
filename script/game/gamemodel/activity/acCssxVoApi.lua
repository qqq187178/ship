-- 活动 擦拭神像
acCssxVoApi={
}

function acCssxVoApi:getAcVo()
	return activityVoApi:getActivityVo("cssx")
end

function acCssxVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCssxVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acCssxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acCssxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acCssxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCssxVoApi:canReward()
	return self:checkTaskCanReward()
end

function acCssxVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCssxVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st,vo.et
end

function acCssxVoApi:checkIsDisplayStatus()
	local st, et = self:getActiveDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acCssxVoApi:requestGet(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.cssx then
			self:updateData(sData.data.cssx)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:cssx_get(requestCallBack)
end

function acCssxVoApi:requestRefreshRole(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.cssx then
			self:updateData(sData.data.cssx)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:cssx_refreshRole(requestCallBack)
end

function acCssxVoApi:requestLottery(callBack,all,free)
	local oldRoleList = G_clone(self:getVoData("role"))
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.cssx then
			self:updateData(sData.data.cssx)
			local targetIdx = 0
			if all ~= 1 then -- 不是全部擦拭
				local newRoleList = self:getVoData("role")
				targetIdx = self:getLotteryTargetIdx(newRoleList, oldRoleList) or 0
			end
            if callBack then
            	callBack(targetIdx, sData.data.cssx.reward)
            end
        end
    end
    socketHelper:cssx_lottery(requestCallBack,all,free)
end

function acCssxVoApi:requestTaskReward(callBack,tid)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateData(sData.data.cssx)
			if sData.data.cssx and sData.data.cssx.reward then
				FormatItem2(sData.data.cssx.reward, false, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:cssx_receiveTask(requestCallBack,tid)
end

function acCssxVoApi:requestLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:cssx_lotteryLog(requestCallBack)
end

function acCssxVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCssxLogSD"
        local td=acCssxLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_cssx_logTitle"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:requestLog(showDialog)
end

function acCssxVoApi:showRwdDisplaySD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acCssxRwdDisplaySD"
    local td=acCssxRwdDisplaySD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=530, height=530}
    td:init(params)
end


function acCssxVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

function acCssxVoApi:getRoleData(idx)
	local data = self:getVoData("role")
	if data and data[idx] then
		local bRet = {}
		bRet.rType = data[idx][1] or 1
		bRet.awd = FormatItem(data[idx][2], nil, true)
		if #bRet.awd < 1 then
			bRet.status = 0 -- 未擦拭
		else
			bRet.status = 1 -- 已擦拭
		end
		return bRet
	end
end

-- 还有几个未擦拭的神像
function acCssxVoApi:getLeftLotteryNum()
	local bRet = 0
	for i = 1, self:getCfg("maxNum"), 1 do
		local vo = self:getRoleData(i)
		if vo and vo.status == 0 then
			bRet = bRet + 1
		end
	end
	return bRet
end

function acCssxVoApi:getTaskCfg(idx)
	if idx then
		return self:getCfg("taskList")[idx]
	else
		return self:getCfg("taskList")
	end
end

-- 全部擦拭需要的抽奖道具数量
function acCssxVoApi:getAllLotteryNeedPropNum()
	local leftNum = self:getLeftLotteryNum()
	local cfg = self:getCfg("costNum")
	return cfg[leftNum] or cfg[#cfg]
end

function acCssxVoApi:getTaskVo(taskIdx)
	local list = self:getVoData("task")
	if list and list[taskIdx] then
		return list[taskIdx]
	end
end

-- 任务状态 0=未完成 1=可领取 2=已领取完
function acCssxVoApi:getTaskStatus(taskIdx)
	local cfg = self:getTaskCfg(taskIdx)
	if cfg then
		local vo = self:getTaskVo(taskIdx)
		if vo then
			local completeNum = vo[1] or 0
			local rwdNum = vo[2] or 0
			local canNum = math.floor(completeNum/cfg.para) - rwdNum
			if cfg.limit > 0 then
				if rwdNum >= cfg.limit then
					return 2
				elseif canNum > 0 then
					return 1
				end
			else
				if canNum > 0 then
					return 1
				end
			end
		end
	end
	return 0
end

function acCssxVoApi:getLotteryItem()
    return FormatItem(self:getCfg("drawProp"))[1]
end

function acCssxVoApi:getPropNum(key)
    return self:getVoData(key) or 0
end

function acCssxVoApi:checkHasFree()
    if self:getVoData("free") == 0 then
        return true
    else
        return false
    end
end

function acCssxVoApi:getTaskList()
	local bRet = G_clone(self:getCfg("taskList"))
	for k, v in pairs(bRet) do
		local status = self:getTaskStatus(v.index)
		if status == 1 then
			v.status = 0
		elseif status == 0 then
			v.status = 1
		else
			v.status = 2
		end
	end
	local function sortHandler(a,b)
        if a and b then
			if a.status == b.status then
				return a.index < b.index
			else
				return a.status < b.status
			end
        end
        return false
    end
    table.sort(bRet, sortHandler)
	return bRet
end

-- 获取此次擦拭的神像idx
function acCssxVoApi:getLotteryTargetIdx(newData,oldData)
	if newData then
		for k, v in pairs(newData) do
			if v[2] and SizeOfTable(v[2]) > 0 then -- 新数据已擦拭
				local vv = oldData[k]
				if vv and vv[2] and SizeOfTable(vv[2]) <= 0 then -- 旧数据未擦拭，找到了
					return k
				end
			end
		end
		-- 新数据全是未擦拭，说明上一次是最后一次，需要去旧数据里面找到唯一一个未擦拭的
		if oldData then
			local tb = self:getNotLotteryRoleIdx(oldData)
			-- 只有一个就对了
			if #tb == 1 then
				return tb[1]
			end
		end
	end
end

-- 未擦拭的神像idx列表
function acCssxVoApi:getNotLotteryRoleIdx(roleData)
	local bRet = {}
	if roleData then
		for k, v in pairs(roleData) do
			if v[2] and SizeOfTable(v[2]) <= 0 then -- 未擦拭
				table.insert(bRet, k)
			end
		end
	end
	return bRet
end

function acCssxVoApi:checkTaskCanReward()
	local bRet = G_clone(self:getCfg("taskList"))
	for k, v in pairs(bRet) do
		if self:getTaskStatus(v.index) == 1 then
			return true
		end
	end
	return false
end