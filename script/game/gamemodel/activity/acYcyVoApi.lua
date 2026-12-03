acYcyVoApi={}

function acYcyVoApi:getAcVo()
	return activityVoApi:getActivityVo("ycy")
end

function acYcyVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYcyVoApi:getCfg()
	local vo = self:getAcVo()
	return vo.acCfg
end

function acYcyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acYcyVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acYcyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYcyVoApi:canReward()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		-- 任务奖励
		local taskRewardNum = self:getTaskCanReward()
		if taskRewardNum > 0 then
			do return true end
		end

		local rewardNum1 = self:getCanReward(1)
		local rewardNum2 = self:getCanReward(2)

		if rewardNum1 > 0 then
			do return true end
		end

		if rewardNum2 > 0 then
			do return true end
		end

	end
	return false
end

function acYcyVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYcyVoApi:getOpenDate()
	local vo=self:getAcVo()
	return vo.st,vo.et
end

-- 初始化所有旅游图的点亮完成度
function acYcyVoApi:initPicLightTb()
	local bRet = {}
	local num = 0
	local vo = self:getAcVo()
	local acCfg = self:getCfg()
	if vo and vo.allianceInfo then
		for k,v in pairs(vo.allianceInfo[1]) do
	        local cfg = acCfg.pictureList[k]
	        local colorNum = #cfg.needColor
	        local perTotal = 0
	        local okNum = 0
	        for kk,vv in pairs(cfg.needColor) do
	        	local per = (v[vv]/cfg.cNeedNums)/colorNum
	        	if per>(1/colorNum) then
	        		per = 1/colorNum
	        	end
	        	perTotal = perTotal + per
	        	if v[vv]>=cfg.cNeedNums then
	        		okNum = okNum + 1
	        	end
	        end
	        bRet[k] = tonumber(string.format("%.4f",perTotal))
	        if okNum>=colorNum then
	        	num = num +1
	        	if bRet[k]<1 then
	        		bRet[k] = 1
	        	end
	        end
	    end
	end
	return bRet,num
end

-- 初始化任务数据
function acYcyVoApi:initTaskInfo()
	local list = self:getTaskList()
	local task = self:getTaskData()
	local taskInfo = {}
	for k,v in pairs(list) do
		local num = task[v.index][1]
		local rwd = task[v.index][2]
		taskInfo[v.index] = {}
		taskInfo[v.index].schedule = num%v.value1
		local okTimes = math.floor(num/v.value1)
		okTimes = okTimes>v.limit and v.limit or okTimes
		taskInfo[v.index].completeTimes = okTimes
		if taskInfo[v.index].completeTimes>rwd then
			taskInfo[v.index].status = 0 -- 可领奖
		else
			taskInfo[v.index].status = 1 -- 去完成
		end
		if rwd>=v.limit then -- 领奖次数达到上限，任务完成
			taskInfo[v.index].status = 2
		end
	end
	return taskInfo
end

-- 获取任务数据
function acYcyVoApi:getTaskInfo(idx)
	local vo = self:getAcVo()
	if idx then
		return vo.taskInfo[idx]
	else
		return vo.taskInfo
	end
end

-- 初始化奖励状态
function acYcyVoApi:initRewardStatus()
	local config = self:getCfg()
	local rewardStatus = {{},{}}
	for rType=1,2 do
	    local dataList = G_clone(rType==1 and config.rewardList1 or config.rewardList2)
	    local unlockNum = rType==1 and self:getAllianceLightPic() or self:getMyCostColor()
	    local scheduleNum = rType==1 and self:getMyCostColor() or self:getAllianceLightPic()
	    for k,v in pairs(dataList) do
	    	local status = nil
	        if unlockNum<v.unlockParam then
	            status = 4 -- 未解锁
	        else
	            if rType==2 and self:getAllianceRewardTimes(v.index)>=config.reward2Limit then -- 军团奖励领取次数
	                status = 3 -- 已领完
	            elseif scheduleNum>=v.value then
	                if self:getRewardFlag(rType,v.index)==0 then -- 可领奖
	                    status = 0
	                else
	                    status = 2 -- 已领奖
	                end
	            else
	                status = 1 -- 去完成
	            end
	        end
	        rewardStatus[rType][v.index] = status
	    end
	end
	return rewardStatus
end

-- 获取奖励状态
function acYcyVoApi:getRewardStatus(rType,idx)
	local vo = self:getAcVo()
	if vo.rewardStatus and vo.rewardStatus[rType] then
		if idx then
			return vo.rewardStatus[rType][idx]
		else
			return vo.rewardStatus[rType]
		end
	end
end

-- 可买的颜料礼包数量
function acYcyVoApi:getGiftNum()
	local cfg = self:getCfg()
	return #cfg.giftList
end

function acYcyVoApi:getGiftCfg(idx)
	local cfg = self:getCfg()
	return cfg.giftList[idx]
end

function acYcyVoApi:getTopPosY()
	return G_VisibleSizeHeight-G_is5x(300,220)
end

function acYcyVoApi:getTopH()
	return 275
end

function acYcyVoApi:getContentPosY()
	return self:getTopPosY()-85
end

function acYcyVoApi:getTaskList()
	local cfg = self:getCfg()
	return cfg.taskRewardList
end

function acYcyVoApi:getTaskCfg(taskId)
	local taskCfg = self:getTaskList()
	return taskCfg[taskId]
end

function acYcyVoApi:getTaskData()
	local vo = self:getAcVo()
	return vo.taskSchedule
end

function acYcyVoApi:getTaskName(taskId,params)
	local cfg = self:getTaskCfg(taskId)
	table.insert(params,FormatNumber(cfg.value1))
	table.insert(params,FormatNumber(cfg.value2))
	if cfg.type=="sc" then
		table.insert(params,getlocal("alienArms_shipColor"..cfg.value3))
	elseif cfg.type=="gs" then
		params[1] = params[2]
	else
		table.insert(params,cfg.value3)
	end
	return getlocal("acYcy_taskName_"..cfg.type,params)
end

-- 获取当前拥有的颜料
function acYcyVoApi:getColorPropNum()
	local vo = self:getAcVo()
	local colorPropNum = vo.ycy_p1 or 0
	if vo and vo.version then
		if vo.version == 2 and vo.ycy_p2 then
			colorPropNum = vo.ycy_p2
		elseif vo.version == 5 and vo.ycy_p3 then
			colorPropNum = vo.ycy_p3
        elseif vo.version == 6 and vo.ycy_p4 then
			colorPropNum = vo.ycy_p4
		elseif vo.version == 4 and vo.acCfg then
			local colorItem = FormatItem(vo.acCfg.acPropC)[1]
			if colorItem.type == "p" then
				colorPropNum = bagVoApi:getItemNumId(colorItem.id)
			elseif colorItem.type == "ycy" then
				colorPropNum = vo["ycy_"..colorItem.key]
			end
		elseif vo.version == 7 and vo.ycy_p5 then
			colorPropNum = vo.ycy_p5
		end
	end
	return colorPropNum
end

-- 获取个人总消耗
function acYcyVoApi:getMyCostColor()
	local vo = self:getAcVo()
	return vo.myColorUse or 0
end

-- 获取军团点亮图片数量
function acYcyVoApi:getAllianceLightPic()
	local vo = self:getAcVo()
	return vo.lightPicNum or 0
end

-- 奖励领取标识
function acYcyVoApi:getRewardFlag(rwdType,idx)
	local vo = self:getAcVo()
	if rwdType==1 then
		return vo.pRewardFlag[idx] or 0
	else
		return vo.aRewardFlag[idx] or 0
	end
end

-- 获取军团奖励领取人数
function acYcyVoApi:getAllianceRewardTimes(idx)
	local vo = self:getAcVo()
	return vo.aRewardGetNum[idx] or 0
end

-- 获取旅游图上色进度
function acYcyVoApi:getTravelColorSchedule(idx)
	local vo = self:getAcVo()
	return vo.picLightTb[idx] or 0
end

-- 获取旅游图一个颜色的进度
function acYcyVoApi:getTravelOneColorPercent(picIdx,colorIdx)
	local vo = self:getAcVo()
	local acCfg = self:getCfg()
	local picCfg = acCfg.pictureList[picIdx]
	local needNum = picCfg.cNeedNums
	local per = string.format("%.4f",vo.allianceInfo[1][picIdx][colorIdx]/needNum)
	return tonumber(per)
end

-- 检查军团
function acYcyVoApi:checkHasAlliance()
	if allianceVoApi:isHasAlliance()==false then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
		return false
	end
	return true
end

-- 是否有任务可以领奖
function acYcyVoApi:getTaskCanReward()
	local list = self:getTaskInfo()
	local num = 0
	if list ~= nil then
		for k,v in pairs(list) do
			if v.status==0 then
				num = num + 1
			end
		end
	end
	return num
end

-- 是否有个人或军团奖励可以领取
function acYcyVoApi:getCanReward(rType)
	local list = self:getRewardStatus(rType)
	local num = 0
	if list ~= nil then
		for k,v in pairs(list) do
			if v==0 then
				num = num + 1
			end
		end
	end
	return num
end

-- 上色之前判断是否有效
function acYcyVoApi:checkAddColorValid()
	local vo = self:getAcVo()
	local config = self:getCfg()
	if vo.joinActiveNum>=config.memberLimit and vo.myJoinFlag~=1 then
		return false
	else
		return true
	end
end

function acYcyVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ycy then
            self:updateData(sData.data.ycy)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:ycy_refresh(requestCallBack)
end

function acYcyVoApi:showAddColorSmallDialog(layerNum,parent,callBack,travelId)
    local vo=self:getAcVo()
    if vo.version == 6 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyAddColorSD_v6"
		local td=acYcyAddColorSD_v6:new()
		local dataTb = {
			callBack = callBack,
			travelId = travelId,
		}
		local initData = {layerNum = layerNum, titleStr = getlocal("acYcy_v6_img_title" ..travelId), width = 536, height = 708, dataTb=dataTb}
		td:init(initData)
    else
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyAddColorSD"
        local td=acYcyAddColorSD:new()
        td:init(layerNum,parent,callBack,travelId)
    end
end

function acYcyVoApi:showRankSmallDialog(layerNum,parent)
	if self:checkHasAlliance()==false then
		do return end
	end
    local function showDialog(list)
    	require "luascript/script/game/scene/gamedialog/activityAndNote/acYcyRankSD"
	    local td=acYcyRankSD:new()
	    td:init(layerNum,parent,list)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ycy then
            showDialog(sData.data.ycy.rank)
        end
    end
    socketHelper:ycy_rank(requestCallBack)
end

function acYcyVoApi:showDialog(layerNum,refreshCallFunc)
	local vo=self:getAcVo()
	local acTitle = zdyhdzVoApi:getAcNameByKey("ycy")
	if acTitle == nil then
		acTitle="acYcy_title_v"..vo.version
	end
	local openDialog=acYcyDialog:new(0,refreshCallFunc)
	local tabTb = {getlocal("acYcy_tab1_v"..vo.version),getlocal("acYcy_tab2_v"..vo.version),getlocal("acYcy_tab3_v"..vo.version)}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acYcyVoApi:getViewVersion()
	local vo=self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end 