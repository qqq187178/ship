acLzjsVoApi={
	
}

function acLzjsVoApi:getAcVo()
	return activityVoApi:getActivityVo("lzjs")
end

function acLzjsVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLzjsVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acLzjsVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acLzjsVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()

	return canReward
end

-- 活动时间的字符串
function acLzjsVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et - 86400)
	end
	return str
end

-- 活动配置
function acLzjsVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前配置的外观版本
function acLzjsVoApi:getAppear()
	local appearValue = 1
	local vo=self:getAcVo()
	if vo and vo.appear then
		appearValue = vo.appear
	end
	return appearValue
end

-- 活动的每个阶段的数据
function acLzjsVoApi:getStageData(stageIndex)
	local retInfo = {}
	local vo=self:getAcVo()
	if vo and vo.stageInfo then
		retInfo = vo.stageInfo[stageIndex]
	end
	return retInfo
end

-- 个人排行数据
function acLzjsVoApi:getPersonalRankInfo(stageIndex)
	local stageData = self:getStageData(stageIndex)
	local rankData = {}
	if stageData and stageData[1] then
		rankData = stageData[1]
	end
	return rankData
end

-- 军团排行数据
function acLzjsVoApi:getAllianceRankInfo(stageIndex)
	local stageData = self:getStageData(stageIndex)
	local rankData = {}
	if stageData and stageData[2] then
		rankData = stageData[2]
	end
	return rankData
end

-- 某阶段的自己军团的贡献数据 {排名，贡献值}
function acLzjsVoApi:getAllianceRankData(stageNum)
	local rankInfo
	local stageData = self:getStageData(stageNum)
	if stageData and stageData[4] and stageData[4][2] then
		rankInfo = stageData[4][2]
	end

	return rankInfo
end


-- 某阶段的个人贡献数据 {排名，贡献值}
function acLzjsVoApi:getPersonalRankData(stageNum)
	local rankInfo
	local stageData = self:getStageData(stageNum)
	if stageData and stageData[4] and stageData[4][1] then
		rankInfo = stageData[4][1]
	end

	return rankInfo
end

-- 自己军团的进度
function acLzjsVoApi:getSelfAllianceScore()
	local scoreValue = 0
	local vo=self:getAcVo()
	if vo and vo.adata and vo.adata.d then
		scoreValue = vo.adata.d
	end
	return scoreValue
end

-- 自己的贡献进度
function acLzjsVoApi:getSelfScore()
	local selfScoreValue = 0
	local vo=self:getAcVo()
	if vo and vo.personalScore then
		selfScoreValue = vo.personalScore
	end
	return selfScoreValue
end

-- 自己某个阶段的奖励是不是领取过了
function acLzjsVoApi:checkHasGet(rIndex)
	local hasGot = false
	local curStage = self:getCurStageNum()
	local vo=self:getAcVo()
	if vo and vo.personalGetInfo and vo.personalGetInfo[curStage] then
		for k, v in pairs(vo.personalGetInfo[curStage]) do
			if v == rIndex then
				hasGot = true
				do break end
			end
		end
	end
	return hasGot
end

-- 当前分组的各军团的数据
function acLzjsVoApi:getAllianceGroupData()
	-- {
	-- 	{服务器，军团id，军团名字，军团积分，排名},
	-- }
	local groupInfo = {}
	local vo=self:getAcVo()
	if vo and vo.adata and vo.adata.pk then
		groupInfo = vo.adata.pk
	end
	return groupInfo
end

-- 判断某个进度宝箱奖励是不是可以领取
function acLzjsVoApi:checkBoxRewardCanGet(boxIndex, checkPersonalCondition)
	local canReward = false
	local curStage = self:getCurStageNum()
	local scoreListCfg = self:getAcCfg("rewardList")[curStage]
	local selfCurScore = self:getSelfScore()-- 个人贡献进度
	local rNeedScore = self:getAcCfg("rewardNeedPScore") -- 个人领奖需要的贡献进度
	local allianceScore = self:getSelfAllianceScore() -- 当前军团前进进度

	local function checkReward(index)
		local retValue = false
		local cfgInfo = scoreListCfg[index]
		if checkPersonalCondition == true and rNeedScore > selfCurScore then -- 自己的积分不够
			do return false end
		end

		local hasGot = self:checkHasGet(index) -- 自己领取过了没

		if allianceScore >= cfgInfo.distance and hasGot == false then -- 军团积分够且没有领过这个进度奖励
			if checkPersonalCondition == true and rNeedScore > selfCurScore then  -- 自己进度够
				retValue = true
			elseif checkPersonalCondition ~= true and hasGot == false then
				retValue = true
			end
		end
		return retValue
	end
	if boxIndex then
		canReward = checkReward(boxIndex)
	else
		for k, v in pairs(scoreListCfg) do
			local tempValue = checkReward(k)
			if tempValue == true then
				canReward = true
				do break end
			end
		end
	end
	return canReward
end 

-- 活动道具数量
function acLzjsVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo[key] then
		itemNum = vo[key]
	end
	return itemNum
end

-- 活动当前是那个阶段
function acLzjsVoApi:getCurStageNum()
	local stageNum = 1 -- 哪个阶段
	local stageLeftTime = 0 -- 当前阶段的剩余时间
	local perStageTime = self:getAcCfg("stageDays") * 86400
	local totalStages = self:getAcCfg("stages")
	local realStageNum = 1
	local vo=self:getAcVo()
	if vo then
		local acSt = vo.st
		local acOpenTime = base.serverTime - vo.st
		realStageNum = math.ceil(acOpenTime/perStageTime)
		stageNum = math.min(realStageNum, totalStages)

		stageLeftTime = math.max(0, vo.st + stageNum * perStageTime - base.serverTime)
	end
	return stageNum, stageLeftTime, realStageNum, totalStages
end

-- 获取某个阶段的开启、结束时间
function acLzjsVoApi:getTimeRangeByStage(stageIndex)
	local stageSt, stageEt
	local vo=self:getAcVo()
	local perStageTime = self:getAcCfg("stageDays") * 86400

	if vo and vo.st then
		stageSt = vo.st + (stageIndex-1)*perStageTime
		stageEt = vo.st + stageIndex*perStageTime - 1
	end

	return stageSt, stageEt
end

-- 阶段奖励的配置
function acLzjsVoApi:getStageRewardCfg()
	local acStageNum = self:getCurStageNum()
	local stageCfg = self:getAcCfg("rankShowList")
	local cfgData
	if acStageNum and stageCfg[acStageNum] then
		cfgData = stageCfg[acStageNum]
	end
	return cfgData
end

-- 某个礼盒的配置
function acLzjsVoApi:getGiftCfg(giftIndex)
	if giftIndex ~= nil then
		return self:getAcCfg("shopList")[giftIndex]
	else
		return self:getAcCfg("shopList")
	end
end

-- 某个礼盒的当前购买数据
function acLzjsVoApi:getGiftBuyNumById(giftIndex)
	local buyNum = 0
	local vo=self:getAcVo()
	if vo and vo.giftBuyRecord and vo.giftBuyRecord[giftIndex] then
		buyNum = vo.giftBuyRecord[giftIndex]
	end
	return buyNum
end

-- 判断某个礼盒购买次数是不是达到了上限
function acLzjsVoApi:checkGetBuyLimit(giftIndex)
	local giftCfg = self:getGiftCfg(giftIndex)
	local buyLimit = giftCfg.buyLimit
	local curBuyNum = self:getGiftBuyNumById(giftIndex)
	local getLimit = false
	if buyLimit and curBuyNum >= buyLimit then -- 到上限了
		getLimit = true
	end
	return buyLimit, getLimit, curBuyNum
end

-- 判断某个礼盒是不是可以购买
function acLzjsVoApi:checkCanBuyByGiftId(giftIndex)
	local giftCfg = acLzjsVoApi:getGiftCfg(giftIndex)
	local buyLimit = giftCfg.limit
	local curBuyNum = self:getGiftBuyNumById(giftIndex)
	local canBuy = false
	-- 当前购买次数大于0
	if curBuyNum > 0 and curBuyNum < buyLimit then
		canBuy = true
	end
	return canBuy
end

-- 结算弹板展示的标志
function acLzjsVoApi:setResultShowFlag(stage, flag)
	local vo = self:getAcVo()
	local startT = 0
	if vo and vo.st then
		startT = vo.st
	end

	local key=base.curZoneID.."@"..playerVoApi:getUid().."@lzjs.resultShow"..stage.."_"..startT
    local valueStr=1
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

function acLzjsVoApi:getResultShowFlag(stage)
	local vo = self:getAcVo()
	local startT = 0
	if vo and vo.st then
		startT = vo.st
	end

	local key=base.curZoneID.."@"..playerVoApi:getUid().."@lzjs.resultShow"..stage.."_"..startT
	local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
	local retFlag = 0
	if valueStr and valueStr~="" and tonumber(valueStr)==1 then
		retFlag = 1
	end
	return retFlag
end

-- 某个阶段自己军团的排名
function acLzjsVoApi:getSelfAllianceRankNum(stageNum)
	local rankNum
	local rankInfo = self:getAllianceRankData(stageNum)
	local rankNeed = acLzjsVoApi:getAcCfg("aRankDistanceLimit")
	if rankInfo and rankInfo[4] and rankInfo[3] and rankInfo[3] >= rankNeed then
		rankNum = rankInfo[4]
	end
	return rankNum
end

-- 刷新接口
function acLzjsVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.lzjs then
			self:updateData(sData.data.lzjs)
			if callback then
				callback()
			end
		end
	end
	socketHelper:lzjs_refresh(realSwitchSubTab)
end

-- 获取排行数据
function acLzjsVoApi:requestRankData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.lzjs then
			self:updateData(sData.data.lzjs)
			if callback then
				callback()
			end
		end
	end
	socketHelper:lzjs_getRank(realSwitchSubTab)
end

-- 领取进度宝箱
function acLzjsVoApi:getBoxReward(boxIndex, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data.lzjs then
				self:updateData(sData.data.lzjs)
			end

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callback then
				callback()
			end

			-- 打点
			local curStage = self:getCurStageNum()
			G_dadian2("ac_lzjs_sceduleBox_"..curStage.."_"..boxIndex, 1)

		end
	end
	socketHelper:lzjs_getBoxReward(boxIndex, realSwitchSubTab)
end

-- 使用活动道具 zid 哪个服  daid 对方军团id （如果是对己方军团使用的话不需要这两个参数）
function acLzjsVoApi:useAcProp(itemIndex, callback, useNum, zid, daid)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data.lzjs then
				self:updateData(sData.data.lzjs)
			end

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callback then
				callback()
			end

			-- 打点
			G_dadian2("ac_lzjs_useItem_"..itemIndex, 1)

		end
	end
	socketHelper:lzjs_useItem(itemIndex, useNum, realSwitchSubTab, zid, daid)
end

-- 钻石购买道具
function acLzjsVoApi:buyProp(shopIndex, buyNum, callback)
	local giftCfg = self:getGiftCfg(shopIndex)
	local propInfo = FormatItem(giftCfg.r)[1]

	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acLzjsVoApi:updateData(sData.data.lzjs)

			-- 奖励提示
			local rewardInfo={}
			local rewardNum = propInfo.num*buyNum
			rewardInfo[propInfo.type]={}
			rewardInfo[propInfo.type][propInfo.key]=rewardNum
			FormatItem2(rewardInfo, true, true)

			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_lzjs_buyProp_"..shopIndex, buyNum)
		end
	end
	socketHelper:lzjs_buyProp(shopIndex, buyNum, requestCallBack)
end

-- 打开主界面
function acLzjsVoApi:showDialog(layerNum, refreshCallFunc)
	local acTitle = "activity_lzjs_title"
	local acVersion = self:getAppear()
	if acVersion > 1 then
		acTitle = "activity_lzjsv2_title"
	end
	local openDialog=acLzjsDialog:new()
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 排行榜界面
function acLzjsVoApi:showRankDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsRankDialog"
	local openDialog=acLzjsRankDialog:new()
	-- 个人排行 军团排行
	local tabTb ={getlocal("serverWarLocal_against_rank_tab3"), getlocal("serverWarLocal_against_rank_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("mainRank"), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 排行奖励预览弹板
function acLzjsVoApi:showRankRewardSD(stageNum, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsRankRewardSD"
	local td = acLzjsRankRewardSD:new()
	local titleStr = getlocal("ac_lzjs_lb_rankRewardTitle"..stageNum)
	local vo = self:getAcVo()
	if vo.acCfg.stages <= 1 then
		titleStr = getlocal("oceanExpedition_reward_tab_1")
	end
	local tabArr = {getlocal("serverWarLocal_against_rank_tab3"), getlocal("serverWarLocal_against_rank_tab2")}
	local params = {layerNum = layerNum, titleStr = titleStr, width = 550, height = 570, dataTb={stageNum=stageNum,tabArr=tabArr}}
	td:init(params)
end

-- 结算通知界面
function acLzjsVoApi:showResultNoticeDialog(layerNum, lastStageNum)
	local openDialog
	local acVersion = self:getAppear()
	if acVersion == 1 then -- 国内
		require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsResultShowDialog_CN"
		openDialog=acLzjsResultShowDialog_CN:new(lastStageNum)
	elseif acVersion == 3 then --2023 端午
		require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsResultShowDialog_CN_v3"
		openDialog=acLzjsResultShowDialog_CN_v3:new(lastStageNum)
	else 
		-- 德国
		require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsResultShowDialog_GE"
		openDialog=acLzjsResultShowDialog_GE:new(lastStageNum)
	end
	
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, " ", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 道具信息弹板
function acLzjsVoApi:showItemInfoSD(layerNum, itemIndex)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsItemInfoSD"
	local td = acLzjsItemInfoSD:new()
	local itemCfgData = self:getAcCfg("propList")[itemIndex]
    local itemInfo = FormatItem(itemCfgData.prop, nil, true)[1]
	local params = {layerNum = layerNum, titleStr = itemInfo.name, width = 540, height = 510, dataTb={cfgInfo=itemCfgData, itemInfo=itemInfo}}
	td:init(params)
end

-- 道具获取途径的弹板
function acLzjsVoApi:showPropGetWaysSD(layerNum, titleStr, acType, wayTb, callFunc)
	-- require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsGetPropSD"
	-- local td = acLzjsGetPropSD:new()
	-- local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 340, dataTb={acType=acType, wayTb=wayTb, showAcIcon=false, bgStr="ac_lzjs_cellBg_"}}
	-- td:init(params)

	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
	local td = acFhjtbGetDiceSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType, wayTb=wayTb, lzjsCallFunc=callFunc}}
	td:init(params)
end

-- 奖励预览弹板
function acLzjsVoApi:showRPreviewSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsRPreviewSD"
	local td = acLzjsRPreviewSD:new()
	local titleStr = getlocal("ac_lzjs_lb_rewardTitle")
	local tabArr = {getlocal("ac_lzjs_lb_rewardTab1"), getlocal("ac_lzjs_lb_rewardTab2"), getlocal("ac_lzjs_lb_rewardTab3")}
	local vo = self:getAcVo()
	if vo.acCfg.stages <= 1 then
		tabArr = {getlocal("ac_lzjs_lb_rewardTab1")}
	end
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 800, dataTb={tabArr=tabArr}}
	td:init(params)
end

-- 买礼盒的弹板
function acLzjsVoApi:showPropBuySD(layerNum, closeCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acLzjsPropBuySD"
	local td = acLzjsPropBuySD:new()
	local appearValue = self:getAppear()
	local titleStr = getlocal("ac_lzjsv"..appearValue.."_lb_propBuyTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 480, closeCallBack=closeCallFunc}
	td:init(params)
end

--任务状态 1未完成 2 已完成未领取 3已领取
function acLzjsVoApi:getTaskState(id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local cfg = vo.acCfg.taskList[id]
    if not cfg then
        return 1
    end
	if not vo.task[id] then
		return 1
	end
	local pro = vo.task[id][2]
    if pro > 0 then
        return 3
    end
    local max = cfg.value
    local cur = vo.task[id][1]
    if cur < max then
        return 1
    else
        return 2
    end
end

--获得排序后的数据列表 
function acLzjsVoApi:getSortData()
	local vo = self:getAcVo()
    local temp = {}
    for key, value in pairs(vo.acCfg.taskList) do
        temp[value.index] = value
		local state = self:getTaskState(value.index)
        if state == 1 then
            temp[value.index].sort = 200
        elseif state == 2 then
            temp[value.index].sort = 300
        elseif state == 3 then
            temp[value.index].sort = 100
        end
    end
    table.sort(temp,function(t1,t2)
        if t1.sort > t2.sort then
            return t1.sort > t2.sort
        elseif t1.sort == t2.sort then
            return t1.index < t2.index
        end
    end)
    return temp
end

