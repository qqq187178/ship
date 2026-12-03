-- 活动 元宵城堡
acYxcbVoApi={
	rankList = nil,
	buildRwdLogList = {},
}

function acYxcbVoApi:getAcVo()
	return activityVoApi:getActivityVo("yxcb")
end

function acYxcbVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYxcbVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acYxcbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acYxcbVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acYxcbVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYxcbVoApi:canReward()
	if self:checkBoxCanReward() == true then
		return true
	end
	if self:checkLightCanReward() == true then
		return true
	end
	return false
end

function acYxcbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYxcbVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st, G_getWeeTs(vo.et-40000)
end

function acYxcbVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acYxcbVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acYxcbVoApi:getVersion()
	return self:getVoData("version") or 1
end

function acYxcbVoApi:requestOpen(callBack,id,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.yxcb then
			self:updateData(sData.data.yxcb)
			if sData.data.reward then
				local tmp = FormatItem(sData.data.reward, nil, true)
				for k, v in pairs(tmp) do
					if v.type == "yxcb" then
						table.remove(tmp, k)
						do break end
					end
				end
				for k, v in pairs(tmp) do
					if v.type == "yxcb" then
						table.remove(tmp, k)
						do break end
					end
				end
				FormatItem2(tmp, false, true, nil, nil, nil, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:yxcb_open(requestCallBack,id,num)
end

function acYxcbVoApi:requestBoxRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.yxcb then
			self:updateData(sData.data.yxcb)
			if sData.data.reward then
				FormatItem2(sData.data.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:yxcb_lantern(requestCallBack)
end

function acYxcbVoApi:requestLightRwd(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.yxcb then
			self:updateData(sData.data.yxcb)
			if sData.data.reward then
				FormatItem2(sData.data.reward,false,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:yxcb_exchange(requestCallBack,num)
end

function acYxcbVoApi:requestBuildData(callBack,buildInfo)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then

			if sData.data.yxcb and sData.data.yxcb.landInfo then
				local tmp = sData.data.yxcb.landInfo
				self:updageWorldBaseVoData(tmp.x, tmp.y, tmp)
			end

			if sData.data.rlog then
				self:syncBuildRwdLog(buildInfo.x, buildInfo.y, sData.data.rlog)
			end

            if callBack then
            	callBack(sData.data)
            end
        end
    end
	socketHelper:yxcb_getBuildData(requestCallBack,{buildInfo.x, buildInfo.y},buildInfo.yxcbLandInfo.det)
end

function acYxcbVoApi:requestBuildRwd(callBack,buildInfo)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data.yxcb then
				self:updateData(sData.data.yxcb)
			end
			if sData.data.rlog then
				self:syncBuildRwdLog(buildInfo.x, buildInfo.y, sData.data.rlog)
			end
			if sData.data.reward then
				FormatItem2(sData.data.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:yxcb_receive(requestCallBack,{buildInfo.x, buildInfo.y},buildInfo.yxcbLandInfo.det)
end

function acYxcbVoApi:showDialog(layerNum, closeCallFunc, titleKey)
	local acTitle=zdyhdzVoApi:getAcNameByKey("xycb")
	local vo=self:getAcVo()
	local openDialog=acYxcbDialog:new(closeCallFunc)
	if titleKey and titleKey ~= "" then
		acTitle = titleKey
	end

	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum)
	sceneGame:addChild(vd,layerNum+1)
end

function acYxcbVoApi:showBuildInfoSD(layerNum,parent,islandInfo,buildData)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acYxcbBuildInfoSD"
	local td=acYxcbBuildInfoSD:new()
	local params = {layerNum=layerNum, parent=parent, width=508, height=495, bkg="nnsImage_bg4.png", bkgRect=CCRect(268, 50, 1, 1), buildData=buildData, island=islandInfo}
	td:init(params)
end

function acYxcbVoApi:showBuildRwdLogSD(layerNum,parent,buildData)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYxcbBuildRwdLogSD"
	local td=acYxcbBuildRwdLogSD:new()
	local params = {layerNum=layerNum, parent=parent, width=530, height=640, titleStr=getlocal("plat_war_reward_detail"), buildData=buildData}
	td:init(params)
end

function acYxcbVoApi:showBoxRwdSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYxcbBoxRewardSD"
        local td=acYxcbBoxRewardSD:new()
        local params = {layerNum=layerNum, parent=parent, width=530, height=640, titleStr=getlocal("acYxcb_boxRwd")}
        td:init(params)
    end
	showDialog()
end

function acYxcbVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

-- 进度宝箱的进度
function acYxcbVoApi:getBoxSchedule()
	local item = FormatItem(self:getCfg("upProp"), nil, true)[1]
	local exp = self:getVoData(item.key) or 0
	local cfg = self:getCfg("upRewardList")
	local cur, max = 0, 0
	local lv = 0 -- 当前可领取的等级
	for k, v in pairs(cfg) do
		if exp >= v.n then
			lv = v.lv
		end
	end
	if lv == #cfg then -- 满级
		cur = cfg[#cfg].n
		max = cfg[#cfg].n
	elseif lv == 0 then
		cur = exp
		max = cfg[1].n
	else
		cur = exp - cfg[lv].n
		max = cfg[lv+1].n - cfg[lv].n
	end
	return cur, max, lv
end

-- 获取灯笼的进度
function acYxcbVoApi:getLightSchedule()
	local cur = self:getLightBoxScoreNum()
	local propKey, max = self:getLightBoxKeyAndNeed()
	return cur, max
end

function acYxcbVoApi:getLightBoxScoreNum()
	local item = self:getLightBoxItem()
    return self:getVoData(item.key) or 0
end

function acYxcbVoApi:getLightBoxIdx()
	return self:getVoData("gid") or 0
end

-- 当前可领取宝箱的id
function acYxcbVoApi:getLightBoxKeyAndNeed()
	local idx = self:getLightBoxIdx()
	local cfg = self:getCfg("boxLoading")
    local boxKey = cfg[1][idx + 1] or cfg[1][1]
    local needScore = cfg[2][idx + 1] or cfg[2][1]
    return boxKey, needScore
end

function acYxcbVoApi:getLightBoxItem()
    return FormatItem(self:getCfg("progressProp"),nil,true)[1]
end

function acYxcbVoApi:checkLightBoxCanOpen()
    local boxKey, needScore = self:getDispatchCurBox()
    if self:getLightBoxScoreNum() >= needScore then
        return true
    end
    return false
end

-- 宝箱奖励领到多少级了
function acYxcbVoApi:getBoxRwdGetLv()
	return self:getVoData("idx") or 0
end

function acYxcbVoApi:getBoxRewardList()
	local bRet = {}
	local cfg = self:getCfg("upRewardList")
	local _, __, curLv = self:getBoxSchedule()
	local hasRwdLv = self:getBoxRwdGetLv()
	for k, v in pairs(cfg) do
		local tmp = G_clone(v)
		if tmp.lv <= curLv and tmp.lv > hasRwdLv then
			tmp.status = 2 -- 可领奖
		elseif tmp.lv <= hasRwdLv then
			tmp.status = 0 -- 已领奖
		else
			tmp.status = 1 -- 进行中
		end
		table.insert(bRet, tmp)
	end
	local function sortFunc(a, b)
		if a and b then
			if a.status and b.status then
				if a.status == b.status then
					return a.lv < b.lv
				end
				return a.status > b.status
			else
				return a.lv < b.lv
			end
		end
		return false
	end
	table.sort(bRet, sortFunc)
	return bRet
end

function acYxcbVoApi:getLightRwdItem()
	local key = self:getLightBoxKeyAndNeed()
	local tb = {p={{[key]=1, index=1}}}
	return FormatItem(tb, nil, true)[1]
end

function acYxcbVoApi:checkBoxCanReward()
	local _, __, curLv = self:getBoxSchedule()
	local hasRwdLv = self:getBoxRwdGetLv()
	return curLv > hasRwdLv
end

function acYxcbVoApi:checkLightCanReward()
	local cur, max = self:getLightSchedule()
	return cur >= max
end

-- 通知全服玩家刷新地图数据
function acYxcbVoApi:chatToAllServerChangeMap(x,y)
	local aid = nil
	if allianceVoApi:checkIsHasAlliance() == true then
		aid = playerVoApi:getPlayerAid()
	end
	local buildPropItem = FormatItem(acYxcbVoApi:getCfg("bulidProp"), nil, true)[1]
	local message=getlocal("acYxcb_createSend",{x,y,buildPropItem.name})
	local params = playerVoApi:getPlayerDataForChatMsg(3,2,message)
	params.yxcbCreateLand = {x,y}
	chatVoApi:sendUpdateMessage(210, {x=x,y=y,sender=playerVoApi:getUid(),senderName=playerVoApi:getPlayerName(),aid=aid, yxcbParams=params})
end

function acYxcbVoApi:chatUpdateMap(params)
	if params then
		-- 如果是同一个军团的，则在聊天加一条消息
		if params.x and params.y and params.aid and playerVoApi:getPlayerAid() and G_checkIsSameNumber(params.aid, playerVoApi:getPlayerAid()) == true then
			local channelType = tonumber(params.aid) + 1
			chatVoApi:addChat(channelType,params.sender,params.senderName,0,"",params.yxcbParams)
		end
		-- 自己就不用刷新地图了
		if params.sender and G_checkIsSameNumber(params.sender, playerVoApi:getUid()) == false then
			if params.x and params.y and worldBaseVoApi:checkHasMapData(params.x,params.y) == true then
				worldBaseVoApi:addMapObj(params.x, params.y, G_landType_acYxcb)
			end
		end
	end
end

function acYxcbVoApi:addBuildStatusIcon(baseSp)
	local buildIconSp = tolua.cast(baseSp:getChildByTag(70779), "CCSprite")
	if buildIconSp == nil then
		G_addSp(baseSp, ccp(G_getW(baseSp)/2, G_getH(baseSp)+20), "acYxcb_mapStatusIcon_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=100})
	end
end

function acYxcbVoApi:changeBuildStatusIcon(baseSp)
	local buildIconSp = tolua.cast(baseSp:getChildByTag(70779), "CCSprite")
	if buildIconSp ~= nil then
		buildIconSp:removeFromParentAndCleanup(true)
	end
	local buildIconSp = tolua.cast(baseSp:getChildByTag(70780), "CCSprite")
	if buildIconSp == nil then
		G_addSp(baseSp, ccp(G_getW(baseSp)/2, G_getH(baseSp)+20), "acYxcb_mapStatusIcon_2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=100})
	end
end

function acYxcbVoApi:syncBuildRwdLog(x, y, logData)
	self.buildRwdLogList[x.."_"..y] = logData
end

function acYxcbVoApi:getBuildRwdLog(x, y)
	return self.buildRwdLogList[x.."_"..y]
end

function acYxcbVoApi:checkBuildRwdComplete(x, y)
	local logData = self:getBuildRwdLog(x, y)
	if logData then
		if #logData >= self:getCfg("rewardLimit") then
			return true
		end
	end
	return false
end

function acYxcbVoApi:getBuildStatus(buildData, x, y)
	local status = 0 -- 已结束
	if buildData then
		if buildData.zet and buildData.zet > base.serverTime then
			status = 1 -- 建造中
		elseif buildData.det and buildData.det > base.serverTime then
			if self:checkBuildRwdComplete(x, y) == false then
				status = 2 -- 领奖中
			end
		end
	end
	return status
end

-- 检测自己是否已经领过这个城堡的奖励
function acYxcbVoApi:checkBuildMineHasRwd(logData)
	if logData then
		for k, v in pairs(logData) do
			if G_checkIsSameNumber(v[1], playerVoApi:getUid()) then
				return true
			end
		end
	end
	return false
end

-- 更新世界地图上的元宵城堡数据
function acYxcbVoApi:updageWorldBaseVoData(x, y, data)
	local baseVo = worldBaseVoApi:getBaseVo(x, y)
	if baseVo and baseVo.yxcbLandInfo then
		if data.det then
			baseVo.yxcbLandInfo.det = data.det
		end
		if data.zet then
			baseVo.yxcbLandInfo.zet = data.zet
		end
		if data.hl then
			baseVo.yxcbLandInfo.hl = data.hl
		end
	end
end

-- 还有没有城堡奖励领取次数
function acYxcbVoApi:checkHasBuildRwdTimes()
	local num = self:getVoData("buildRwdNum") or 0
	return num < self:getCfg("personLimt")
end

-- 还有没有帮助建造城堡次数
function acYxcbVoApi:checkHasBuildHelpTimes()
	local num = self:getVoData("buildHelpNum") or 0
	return num < self:getCfg("helpTimes")
end

function acYxcbVoApi:clickBuildHandler(layerNum, parent, islandInfo)
	local function rCallBack(data)

		local buildData = nil
		if data and data.yxcb and data.yxcb.landInfo then
			buildData = data.yxcb.landInfo
		end
		if buildData == nil then
			G_showSureSD(getlocal("acYxcb_buildIsOver"))
			if worldScene then
				worldScene:refreshShow()
			end
			do return end
		end

		local status = self:getBuildStatus(buildData, islandInfo.x, islandInfo.y)

		if status == 1 then -- 建造中
			self:showBuildInfoSD(layerNum,parent,islandInfo,buildData)
		elseif status == 2 then -- 领奖中
			if data.rlog and self:checkBuildMineHasRwd(data.rlog) == false then -- 没领过奖，先领奖
				local function showDialog()
					self:showBuildRwdLogSD(layerNum, parent, buildData)
				end
				if self:checkHasBuildRwdTimes() == true then
					self:requestBuildRwd(showDialog,islandInfo)
				else
					G_showTipsDialog(getlocal("acYxcb_noRwdTimes"))
					self:showBuildRwdLogSD(layerNum, parent, buildData)
				end
			else
				self:showBuildRwdLogSD(layerNum, parent, buildData)
			end
		else
			G_showSureSD(getlocal("acYxcb_buildIsOver"))
			if worldScene then
				worldScene:refreshShow()
			end
			do return end
		end
    end
	self:requestBuildData(rCallBack, islandInfo)
end