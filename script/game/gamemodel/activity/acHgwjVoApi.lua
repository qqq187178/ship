acHgwjVoApi={
	
}

function acHgwjVoApi:getAcVo()
	return activityVoApi:getActivityVo("hgwj")
end

function acHgwjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHgwjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHgwjVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHgwjVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHgwjVoApi:canReward()
	return false
	-- local vo = self:getAcVo()
	-- local hasReward = false
	-- local canGetBoxNum = self:getDailyBoxPro()
	-- for i = 1, #vo.acCfg.scoreRewardList do -- 每日奖励
	-- 	local canGetBoxReward = self:checkCanGetBoxReward(i)
    --     if i <= canGetBoxNum and canGetBoxReward then          
    --         hasReward = true
    --     end
	-- end

	-- if self:checkRankRewardCanGet(1) == 0 or self:checkRankRewardCanGet(2) == 0 then -- 排行奖励
	-- 	hasReward = true
	-- end
	-- return hasReward
end

function acHgwjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHgwjVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 对应玩家等级的需要展示的宝箱奖励列表
function acHgwjVoApi:getScoreRewardList()
	local vo=self:getAcVo()
	local playerLv = vo.lv-- 玩家等级
	local tb = {}
	local group = 1
	if vo and vo.acCfg then
		if vo.acCfg.playerLvList then
			local playerList = vo.acCfg.playerLvList
			for i = 1, #playerList do
				if playerLv >= playerList[i].playerLv[1] and playerLv <= playerList[i].playerLv[2] then
					group = playerList[i].group
					break
				end
			end
		end

		if vo.acCfg.scoreRewardList and vo.acCfg.scoreRewardList[group] then
			tb = vo.acCfg.scoreRewardList[group]
		end
	end

	return tb
end

-- 宝箱进度
function acHgwjVoApi:getDailyBoxPro()
	local vo = self:getAcVo()
	local boxNum = 0-- 积分达到奖励领取要求的宝箱个数
	local scoreRewardListTb = self:getScoreRewardList()
	for i = 1, #scoreRewardListTb do
		local scoreRewardCfg = scoreRewardListTb[i]
		if scoreRewardCfg and vo.s and scoreRewardCfg.score <= vo.s then
			boxNum = boxNum + 1
		end
	end
	return boxNum
end

-- 积分宝箱是否可领取
function acHgwjVoApi:checkCanGetBoxReward(boxIndex)
	local vo = self:getAcVo()
	local canGet = false
	local scoreRewardListTb = self:getScoreRewardList()
	local scoreRewardCfg = scoreRewardListTb[boxIndex]
	if vo.s and scoreRewardCfg.score <= vo.s and self:isDrawn(boxIndex) == false then
		canGet = true
	end
	return canGet
end

-- 判断某个宝箱是否领取过
function acHgwjVoApi:isDrawn(boxIndex)
	local vo=self:getAcVo()
	local hasDrawn = false;
	if vo and vo.r and vo.r[boxIndex] == 1  then
		hasDrawn = true;
	end
	return hasDrawn
end

-- 个人排行名次 返回的是名次，0的话就是没上榜
function acHgwjVoApi:getPersonRankNum()
	local vo=self:getAcVo()
	local rankNum = 0
	if vo.rank1 ~= nil then
		local maxSize = acHgwjVoApi:getMaxRankDataSize(1)
		local len = math.min(maxSize, SizeOfTable(vo.rank1)) 
		for i = 1, len do
			local rankData = vo.rank1[i]
			if rankData[1] == playerVoApi:getUid() then
				rankNum = i
				break
			end
		end
	end
	return rankNum
end

-- 军团排行名次 返回的是名次，0的话就是没上榜
function acHgwjVoApi:getAllianceRankNum()
	-- 军团数据
	local selfAid = 0
	local selfAlliance=allianceVoApi:getSelfAlliance()
	if(selfAlliance~=nil)then
		selfAid=selfAlliance.aid
	else
		selfAid=0
	end

	local vo=self:getAcVo()
	local rankNum = 0
	if vo.rank2 ~= nil then
		local maxSize = acHgwjVoApi:getMaxRankDataSize(2)
		local len = math.min(maxSize, SizeOfTable(vo.rank2)) 
		for i = 1, len do
			local rankData = vo.rank2[i]
			if rankData[1] == selfAid then
				rankNum = i
				break
			end
		end
	end
	return rankNum
end

-- 军团或个人排行的配置最大数据量（积分低于最低名次积分是就是没上榜）
function acHgwjVoApi:getMaxRankDataSize(type)
	local acVo = acHgwjVoApi:getAcVo()
	local rankCfg = acVo.acCfg["rank"..type.."RewardList"]
	local maxSize = rankCfg[#rankCfg].rank[2]  -- 排行数据的最大个数
	return maxSize
end

-- 判断排行奖励是否可领取 type = 1 -- 个人； type = 2 -- 军团
function acHgwjVoApi:checkRankRewardCanGet(type)
	local acVo = self:getAcVo()
	-- 军团数据
	local selfAid = 0
	local selfAlliance=allianceVoApi:getSelfAlliance()
	if(selfAlliance~=nil)then
		selfAid=selfAlliance.aid
	else
		selfAid=0
	end

	local canGetRet = 0
	if base.serverTime >= self:getRankRewardTime() then
		if type == 1 then
			if self:getPersonRankNum() == 0 then
				canGetRet = 4 -- 个人未上榜
			elseif acVo.rr[1] == 1 then
				canGetRet = 7 -- 个人奖励已领取
			end
		elseif type == 2 then
			if selfAid == 0 then
				canGetRet = 6 -- 没加军团
			elseif self:getAllianceRankNum() == 0 then
				canGetRet = 5 -- 军团没上榜
			elseif playerVoApi:getPlayerLevel() < acVo.acCfg.rank2RewardLvLimit then
				canGetRet = 3 -- 玩家等级不够
			elseif acVo.allianceRewardTimes >= acVo.acCfg.rank2RewardNums then
				canGetRet = 2
			elseif acVo.rr[2] == 1 then
				canGetRet = 7 -- 军团奖励已领取
			end
		end
	else
		canGetRet = 1 --  没到领奖时间
	end
	return canGetRet
end

-- 获取排行奖励的最早领取时间
function acHgwjVoApi:getRankRewardTime()
	local acVo = self:getAcVo()
	return acVo.acEt - 86400
end

-- 请求活动数据
function acHgwjVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hgwj then
            self:updateData(sData.data.hgwj)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:hgwj_refresh(requestCallBack)
end

-- 从前一天过度到后一天时重新获取数据
function acHgwjVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if acVo.acCfg and acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() >= acVo.acCfg.levelLimit then
			acVo.refreshTs = base.serverTime + 86400
			self:requestInitData()	
		end
	end
end

-- 领取每日宝箱奖励
function acHgwjVoApi:getBoxReward(i, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hgwj then
			self:updateData(sData.data.hgwj)
			G_dadian2("ac_hgwj_getBoxReward_"..i, 1) -- 打点
			if sData.data.hgwj.reward then
				FormatItem2(sData.data.hgwj.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:hgwj_getBoxReward(i, requestCallBack)
end

-- 获取排行榜排行数据
function acHgwjVoApi:getRankData(type, callBack, refreshFlag)
	local acVo = self:getAcVo()
	local rankData = {}
	if acVo ~= nil and acVo["rank"..type] and refreshFlag ~= true then
		if callBack then
			callBack(type, acVo["rank"..type])
		end
	elseif (acVo ~= nil and acVo["rank"..type] == nil) or refreshFlag == true then
		local function requestCallBack(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true and sData.data.hgwj then
				-- 个人排行和军团排行数据后端用的是一个字段，把他拆开
				sData.data.hgwj["rank"..type] = sData.data.hgwj.rank
				self:updateData(sData.data.hgwj)
				if callBack then
					callBack(type, sData.data.hgwj["rank"..type])
				end
			end
		end
		socketHelper:hgwj_getRankData(type, requestCallBack)
	end
end

-- 获取排行榜奖励
function acHgwjVoApi:getRankReward(type, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hgwj then
			self:updateData(sData.data.hgwj)
			if sData.data.hgwj.reward then
				FormatItem2(sData.data.hgwj.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
	end
	socketHelper:hgwj_getRankReward(type, requestCallBack)
end

-- 打开排行榜界面   个人：type = 1；军团：type = 2
function acHgwjVoApi:openRankInfoDialog(layerNum, type, rankData)
	local vo=self:getAcVo()
	-- 是否可领取排行奖励
	local canGetReward = self:checkRankRewardCanGet(type)
	local titlestr = ""
	local btnStr = ""
	local tipStr = ""
	if type == 1 then
		titlestr = getlocal("allianceDomain_main_rebel_personRank")
	elseif type == 2 then
		titlestr = getlocal("invader_alliance_rank")
	end
	if canGetReward == 1 then -- 未开启
		btnStr = getlocal("dailyAnswer_tab1_question_title1")
		tipStr = getlocal("ac_Hfdz_task_tab2_lb7")
	elseif canGetReward == 2 then -- 军团奖励领取达到上限
		btnStr = getlocal("newGiftsReward")
		tipStr = getlocal("ac_jtzg_lab13")
	elseif canGetReward == 3 then -- 玩家等级不够（军团奖励的）
		btnStr = getlocal("newGiftsReward")
		tipStr = getlocal("ac_hgwj_lb7", {vo.acCfg.rank2RewardLvLimit})
	elseif canGetReward == 4 then -- 个人未上榜
		btnStr = getlocal("dimensionalWar_out_of_rank")
		tipStr = getlocal("dimensionalWar_out_of_rank")
	elseif canGetReward == 5 then -- 军团未上榜
		btnStr = getlocal("dimensionalWar_out_of_rank")
		tipStr = getlocal("ac_Hfdz_task_tab2_lb4")
	elseif canGetReward == 6 then -- 尚未加入军团
		btnStr = getlocal("newGiftsReward")
		tipStr = getlocal("ac_tzjw_sub1_tip3")
	elseif canGetReward == 7 then -- 排名奖励已领取
		btnStr = getlocal("activity_hadReward")
		tipStr = getlocal("ac_nyx_reward_desc1_3")
	elseif canGetReward == 0 then
		btnStr = getlocal("newGiftsReward")
	end
	local function sureFun()
		if canGetReward ~= 0 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
			do return end
		else
			self:getRankReward(type)
			do return end
		end

	end

	require "luascript/script/game/scene/gamedialog/activityAndNote/acHgwjRankInfoDialog"
	local sd = acHgwjRankInfoDialog:new()
	sd:init(layerNum+1,titlestr,rankData,btnStr,sureFun,type,canGetReward)
end

-- 打开宝箱奖励预览界面
function acHgwjVoApi:openBoxRewardPreviewDialog(tag, reward, layerNum, btnStr, callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acHgwjBoxRewardPreviewDialog"
	local td=acHgwjBoxRewardPreviewDialog:new()
	local award = FormatItem(reward,nil,true)
    local dialog=td:init("aD_smallBg.png",CCSizeMake(550,350),false,layerNum,award,btnStr,tag,callBack)
    sceneGame:addChild(dialog,layerNum)
end