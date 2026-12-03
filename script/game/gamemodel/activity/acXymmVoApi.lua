-- 活动 幸运密码
acXymmVoApi={
}

function acXymmVoApi:getAcVo()
	return activityVoApi:getActivityVo("xymm")
end

function acXymmVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXymmVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acXymmVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acXymmVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acXymmVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXymmVoApi:canReward()
	return false
end

function acXymmVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXymmVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st,vo.et-86400
end

function acXymmVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acXymmVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acXymmVoApi:requestGet(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xymm then
			self:updateData(sData.data.xymm)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acXymm_get(requestCallBack)
end

function acXymmVoApi:requestLottery(callBack,i)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xymm then
			self:updateData(sData.data.xymm)
            if callBack then
            	callBack(sData.data.reward)
            end
        end
    end
	socketHelper:acXymm_lottery(requestCallBack,i)
end

function acXymmVoApi:requestRefresh(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xymm then
			self:updateData(sData.data.xymm)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acXymm_refresh(requestCallBack)
end

function acXymmVoApi:requestGetLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
	socketHelper:acXymm_getLog(requestCallBack)
end

function acXymmVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXymmLogSD"
        local td=acXymmLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("acXymm_recordLog"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:requestGetLog(showDialog)
end

function acXymmVoApi:showRwdDisplaySD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acXymmRwdDisplaySD"
    local td=acXymmRwdDisplaySD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=530, height=530}
    td:init(params)
end

function acXymmVoApi:getLuckyNumber()
	local vo=self:getAcVo()
	if vo and vo.luckyNum then
		return vo.luckyNum
	end
	return 0
end

-- 将目标数拆分成单个数字
function acXymmVoApi:getNumberTb(num)
	local bRet = {}
	if num >= 10 then
		bRet[1] = math.floor(num / 10)
		bRet[2] = num % 10
	else
		bRet[1] = num
	end
	return bRet
end

function acXymmVoApi:getCardList()
	local bRet = {}
	for i = 1, acXymmVoApi:getCfg("cardNum"), 1 do
		bRet[i] = acXymmVoApi:getCardInfo(i)
	end
	return bRet
end

function acXymmVoApi:getCardInfo(cIdx)
	local bRet = {}
	bRet.status = 2 -- 未翻开
	local vo = self:getAcVo()
	if vo and vo.linfo and vo.linfo["i"..cIdx] then
		local data = vo.linfo["i"..cIdx]
		if data and next(data) then
			bRet.status = 1
			bRet.num = data[1]
			bRet.rwd = FormatItem(data[2], nil, true)[1] -- 普通奖励
			bRet.flag = 0 -- 0=普通 1=双倍 2=幸运 3=额外
			if data[3] and next(data[3]) then
				bRet.flag = data[3][1]
			elseif self:getDoubleCard() == bRet.num then
				bRet.flag = 1
			end
			if bRet.flag == 1 then
				self:setDoubleCard(bRet.num)
			end
		end
	end
	return bRet
end

function acXymmVoApi:setDoubleCard(number)
	local vo = self:getAcVo()
	if vo then
		vo:setDoubleCardNumber(number)
	end
end

function acXymmVoApi:getDoubleCard()
	local vo = self:getAcVo()
	if vo then
		return vo:getDoubleCardNumber()
	end
end

function acXymmVoApi:getCardStatus(cIdx)
	local cardInfo = self:getCardInfo(cIdx)
	if cardInfo then
		return cardInfo.status or 1
	else
		return 2
	end
end

function acXymmVoApi:checkHasFree()
	local vo=self:getAcVo()
	if vo then
		if vo.free == 0 then
			return true
		end
		if G_isToday(vo.time) == false then
			return true
		end
	end
	return false
end

-- 未翻牌的数量
function acXymmVoApi:getUnUseCardNum()
	local bRet = self:getCfg("cardNum")
	local vo = self:getAcVo()
	local useList = {}
	if vo and vo.linfo then
		for k, v in pairs(vo.linfo) do
			if v[1] then
				bRet = bRet - 1
				table.insert(useList, tonumber(RemoveFirstChar(k)))
			end
		end
	end
	return bRet, useList
end

-- 一键翻牌需要的钻石
function acXymmVoApi:oneKeyNeedGemNum()
	local bRet = 0
	if acXymmVoApi:checkHasFree() == false then
		bRet = self:getUnUseCardNum() * self:getCfg("costGem")
	end
	return bRet
end

-- 格式化日志数据
function acXymmVoApi:formatLogData(data)
	local bRet = {}
	for k, v in pairs(data) do
		local vo = {}
		vo.time = v[1]
		vo.lotteryNum = v[2]
		vo.rwd = {}
		local specialRwd = {}
		for kk, vv in pairs(v[3]) do
			-- 普通奖励
			table.insert(vo.rwd,FormatItem(vv[1], nil, true)[1])
			if vv[2] and vv[2][2] then -- 额外奖励
				local item = FormatItem(vv[2][2], nil, true)[1]
				item.acXymmFlag = vv[2][1] == 1 and 3 or vv[2][1]
				table.insert(specialRwd,item)
			end
		end
		if next(specialRwd) then
			for m, n in pairs(specialRwd) do
				table.insert(vo.rwd,n)
			end
		end
		vo.rwdNum = #vo.rwd
		table.insert(bRet,vo)
	end
	return bRet
end

function acXymmVoApi:resetCardData()
	if self:getUnUseCardNum() < 1 then
		local vo = self:getAcVo()
		if vo and vo.linfoReset then
			vo:linfoReset()
		end
	end
end