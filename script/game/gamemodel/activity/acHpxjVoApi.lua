-- 活动 火炮行军
acHpxjVoApi={
	rankList = nil,
}

function acHpxjVoApi:getAcVo()
	return activityVoApi:getActivityVo("hpxj")
end

function acHpxjVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHpxjVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acHpxjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acHpxjVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHpxjVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHpxjVoApi:canReward()
	return false
end

function acHpxjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHpxjVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st, vo.et
end

function acHpxjVoApi:requestLottery(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.hpxj)
            if callBack then
            	callBack(sData.data.hpxj)
            end
        end
    end
	local ctype = self:getLotteryType()
    socketHelper:hpxj_lottery(requestCallBack,ctype,num)
end

function acHpxjVoApi:requestLotteryLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:hpxj_log(requestCallBack)
end

function acHpxjVoApi:requestTaskRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.hpxj)
			if sData.data.hpxj.reward then
				FormatItem2(sData.data.hpxj.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hpxj_taskRwd(requestCallBack)
end

function acHpxjVoApi:requestBuy(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.hpxj)
			if sData.data.hpxj.reward then
				FormatItem2(sData.data.hpxj.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hpxj_buy(requestCallBack,num)
end

function acHpxjVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHpxjLotteryLogSD"
        local td=acHpxjLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_hpxj_logTitle1"), width=530, height=750, logList=list}
        td:init(params)
    end
	self:requestLotteryLog(showDialog)
end

function acHpxjVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

-- 过载能量条状态 1=正常（积攒）2=过载（消耗）
function acHpxjVoApi:getStatusAndSchedule()
	local status = self:getVoData("energyStatus") == 1 and 2 or 1
	local cur = self:getVoData("energy") or 0
	local max = self:getCfg("needExp")
	if cur > max then
		cur = max
	end
	return status, cur, max
end

function acHpxjVoApi:getPropNum(key)
	local bRet = self:getVoData(key)
	return bRet or 0
end

function acHpxjVoApi:getTaskCurValue(taskId)
	local bRet1, bRet2 = 0, 0
	local data = self:getVoData("task")
	if data and data[taskId] then
		bRet1 = data[taskId][1]
		bRet2 = data[taskId][2]
	end
	return bRet1, bRet2
end

-- 任务状态 1=未完成 2=可领奖 0=已领完
function acHpxjVoApi:getTaskStatus(taskId)
	local bRet = 1
	local okNum, getNum = self:getTaskCurValue(taskId)
	local cfg = self:getCfg("taskList")[taskId]
	if okNum >= cfg.v1 then
		bRet = 2
	end
	if getNum >= cfg.l then
		bRet = 0
	end
	return bRet
end

function acHpxjVoApi:getTaskList()
	local list = G_clone(self:getCfg("taskList"))
	for k, v in pairs(list) do
		v.status = self:getTaskStatus(v.i)
	end
	local function sortHandler(a, b)
		if a and b then
			if a.status == b.status then
				return a.i < b.i
			else
				return a.status > b.status
			end
		end
	end
	table.sort(list, sortHandler)
	return list
end

-- 获取抽奖类型 1=消耗道具 2=过载模式(消耗能量)
function acHpxjVoApi:getLotteryType()
	local status = self:getStatusAndSchedule()
	return status
end

function acHpxjVoApi:showBuyPropSD(layerNum, rCallBack)
	local function selectNumCallBack(selectNum)
		self:requestBuy(rCallBack,selectNum)
	end
	local params = {} -- newSmall的基础参数
	params.layerNum = layerNum
	params.titleStr = getlocal("buy")
	params.width = 540
	params.height = 450
	params.jpgBg = true

	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = selectNumCallBack
	params.dataTb.item = FormatItem(self:getCfg("drawProp"), nil, true)[1]
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
	params.dataTb.selectMax = 99
	params.dataTb.selectMin = 1
	params.dataTb.costItem = { pic = "IconGold.png", num = self:getCfg("gem"), scale = 1}
	
	G_showSelectNumNewSD(params)
end

function acHpxjVoApi:resetTaskData()
	local vo = self:getAcVo()
	vo:resetTask()
end

function acHpxjVoApi:getCurGrid()
	return self:getVoData("curGrid")
end

function acHpxjVoApi:getGridPlaneType(grid)
	local list = self:getCfg("boxList")
	local realGird = (grid - 1) % (#list) + 1
	return list[realGird]
end