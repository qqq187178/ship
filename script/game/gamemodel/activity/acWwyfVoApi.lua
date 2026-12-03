acWwyfVoApi={
}

function acWwyfVoApi:getAcVo()
	return activityVoApi:getActivityVo("wwyf")
end

function acWwyfVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acWwyfVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWwyfVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acWwyfVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acWwyfVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWwyfVoApi:afterRecharge(addMoney)
	local addMoney = tonumber(addMoney) or 0
	if addMoney > 0 then
        local acVo = self:getAcVo()
	    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
		    acVo.payTotalNum=acVo.payTotalNum+addMoney
			activityVoApi:updateShowState(acVo)
			acVo:resetData()
			acVo.stateChanged = true -- 强制更新数据
		end
	end
	local acVo = self:getAcVo()
end

function acWwyfVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWwyfVoApi:requestInit(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wwyf then
			self:updata(sData.data.wwyf)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:wwyf_refresh(requestCallBack)
end

function acWwyfVoApi:requestReward(callBack,i)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wwyf then
			self:updata(sData.data.wwyf)
			FormatItem2(sData.data.wwyf.reward, true, true)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:wwyf_careerreward(i, requestCallBack)
end

function acWwyfVoApi:showWwyfDialog(layerNum)
	local function cb()
		local acVo = self:getAcVo()
		local openDialog = acWwyfDialog:new()
		-- if acVo and acVo.version and (acVo.version == 5 or acVo.version == 6 )then
		-- 	openDialog = acWwyfDialogFullSrc:new()
		-- else
		-- 	openDialog = acWwyfDialog:new()
		-- end
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("activity_wwyf_title"), true, layerNum + 1)
		sceneGame:addChild(vd, layerNum + 1)
	end
	acWwyfVoApi:requestInit(cb)
end

function acWwyfVoApi:getWordParam(idx)
	local bRet = {}
	local vo = self:getAcVo()
	if vo and vo.ca and vo.ca[idx] then
		local data = vo.ca[idx]
		if idx == 1 then
			local tab = os.date("*t", data[1] or 0)
			bRet = {tab.year, tab.month, tab.day}
		elseif idx == 2 then
			bRet[1] = 0
			for k, v in pairs(data) do
				bRet[1] = bRet[1] + v
			end
		elseif idx == 3 then
			bRet[1] = 0
			for k, v in pairs(data) do
				bRet[1] = bRet[1] + 1
			end
		elseif idx == 4 or idx == 5 or idx == 6 then
			bRet[1] = FormatNumber(data[1] or 0)
		end
	end
	return bRet
end

function acWwyfVoApi:checkHasFreeReward()
	local vo = self:getAcVo()
	if vo and vo.c and vo.c > 0 then
		return false
	end
	return true
end

function acWwyfVoApi:getFreeReward()
	local vo = self:getAcVo()
	if vo and vo.careerList and vo.careerList[1] and vo.careerList[1].r then
		return FormatItem(vo.careerList[1].r, nil, true)
	end
end

-- 直购奖励状态  0=未购买 1=未领奖 2=已领奖
function acWwyfVoApi:getBuyRewardStatus()
	local bRet = 0
	local vo = self:getAcVo()
	if vo and vo.c and vo.c > 0 then
		if vo.c == 2 then
			bRet = 2
		else
			if vo.zgFlag == 1 then
				bRet = 1
			end
		end
	end
	return bRet
end

function acWwyfVoApi:getBuyReward()
	local vo = self:getAcVo()
	if vo and vo.giftList and vo.giftList[1] and vo.giftList[1].r then
		return FormatItem(vo.giftList[1].r, nil, true)
	end
end

function acWwyfVoApi:getBuyCfg()
	local bRet1, bRet2 = nil, nil
	local vo = self:getAcVo()
	if vo and vo.giftList and vo.giftList[1] then
		bRet1 = vo.giftList[1].rg
		bRet2 = vo.giftList[1].vp
	end
	return bRet1, bRet2
end