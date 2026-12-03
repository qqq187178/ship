acXwlkVoApi={}

function acXwlkVoApi:getAcVo()
	return activityVoApi:getActivityVo("xwlk")
end

function acXwlkVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXwlkVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acXwlkVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acXwlkVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acXwlkVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXwlkVoApi:canReward()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true and self:checkIsDisplayStatus() == false then
		local flag = self:canChargeReward()
		if flag == true then
			return flag
		end
		flag = self:canTaskReward()
		if flag == true then
			return flag
		end
	end
	return false
end

function acXwlkVoApi:canChargeReward()
	if self:checkIsDisplayStatus() == true then
		return false
	end
	local cfg = self:getCfg("topUpList")
	for k,v in pairs(cfg) do
		if self:getStarStatus(v.index) == 1 then
			return true
		end
	end
	return false
end

function acXwlkVoApi:canTaskReward()
	if self:checkIsDisplayStatus() == true then
		return false
	end
	local cfg = self:getCfg("taskList")
	for k,v in pairs(cfg) do
		if self:getTaskStatus(v.index) == 1 then
			return true
		end
	end
	return false
end

function acXwlkVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXwlkVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st,vo.et-86400
end

function acXwlkVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return vo.et-86400,vo.et
end

function acXwlkVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acXwlkVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xwlk then
            self:updateData(sData.data.xwlk)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acXwlk_Init(requestCallBack)
end

function acXwlkVoApi:requestChargeRwd(callBack,idx)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
			if sData.data and sData.data.xwlk then
				self:updateData(sData.data.xwlk)
				if sData.data.xwlk.reward then
					FormatItem2(sData.data.xwlk.reward,true,true)
				end
				G_dadian2("acXwlk_charge_index_"..idx, 1)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acXwlk_Reward(requestCallBack,idx)
end

function acXwlkVoApi:requestRankList(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
			if sData.data.xwlk then
				self:updateData(sData.data.xwlk)
			end
            if callBack then
            	callBack(sData.data)
            end
        end
    end
	socketHelper:acXwlk_RankList(requestCallBack)
end

function acXwlkVoApi:showChargeRewardSD(layerNum,parent,callBack,travelId)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyAddColorSD"
    local td=acYcyAddColorSD:new()
    td:init(layerNum,parent,callBack,travelId)
end

function acXwlkVoApi:showRankRewardSD(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXwlkRankRewardSD"
	local td = acXwlkRankRewardSD:new()
	local params = {layerNum = layerNum, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
	td:init(params)
end

function acXwlkVoApi:showDialog(layerNum,refreshCallFunc)
	local vo=self:getAcVo()
	local acTitle="acYcy_title_v"..vo.version
	local openDialog=acYcyDialog:new(0,refreshCallFunc)
	local tabTb = {getlocal("acYcy_tab1_v"..vo.version),getlocal("acYcy_tab2_v"..vo.version),getlocal("acYcy_tab3_v"..vo.version)}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acXwlkVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

-- 累充星星状态 0=未达到 1=已达到未领取 2=已领取
function acXwlkVoApi:getStarStatus(idx)
	local chargeNum = self:getVoData("chargeNum") or 0
	local cfg = self:getCfg("topUpList")[idx]
	if cfg and cfg.topUp <= chargeNum then
		local topUpList = self:getVoData("topUpList")
		if topUpList and topUpList[idx] == 1 then
			return 2
		else
			return 1
		end
	end
	return 0
end

-- 商店货品状态 0=还能买 1=已购完
function acXwlkVoApi:getShopStatus(idx)
	local list = self:getVoData("shopList")
	if list and list[idx] then
		local buyNum = list[idx] or 0
		local cfg = self:getCfg("shopList")[idx]
		if cfg.limit and cfg.limit > 0 then
			if cfg.limit > buyNum then
				return 0, cfg.limit - buyNum
			else
				return 1, 0
			end
		else
			return 0,9999999
		end
	end
	return 1, 0
end

function acXwlkVoApi:getShopLeftNum(idx)
	local _, leftNum = self:getShopStatus(idx)
	return leftNum
end

function acXwlkVoApi:getTaskSchedule(idx)
	local list = self:getVoData("taskList")
	if list and list[idx] then
		return list[idx][1]
	end
	return 0
end

-- 任务状态 0=未完成 1=可领取 2=已领取完
function acXwlkVoApi:getTaskStatus(idx)
	local list = self:getVoData("taskList")
	if list and list[idx] then
		local taskData = list[idx]
		local cfg = self:getCfg("taskList")[idx]
		if cfg.limit then
			if taskData[2] < cfg.limit then
				if taskData[1] >= cfg.value then
					return 1, cfg.limit - taskData[2]
				else
					return 0, cfg.limit - taskData[2]
				end
			else
				return 2, 0
			end
		else
			if taskData[2] > 0 then
				return 2
			else
				if taskData[1] >= cfg.value then
					return 1
				end
			end
		end
	end
	return 0
end