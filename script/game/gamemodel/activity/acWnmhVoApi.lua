acWnmhVoApi={
	
}

function acWnmhVoApi:getAcVo()
	return activityVoApi:getActivityVo("wnmh")
end

function acWnmhVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWnmhVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acWnmhVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWnmhVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWnmhVoApi:canReward()
	local hasReward = false
	local vo=self:getAcVo()
	if vo and vo.g then
		local groupData = vo.g
		for i = 1, #groupData do
			local lastGetTime = groupData[i][3];
			if lastGetTime then
				hasReward = not(G_isToday(lastGetTime))
			end
		end
	end
	return hasReward
end

function acWnmhVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 判断某一组奖励复制是否免费
function acWnmhVoApi:isFreeCost(groupIndex)
	local isFree = false
	local vo=self:getAcVo()
	if vo and vo.g and vo.g[groupIndex] then
		local groupData = vo.g[groupIndex]
		if groupData[3] then
			isFree = not(G_isToday(groupData[3]))
		end
	end
	return isFree
end

-- 判断某一组奖励复制是否达到最大次数
function acWnmhVoApi:isGotMaxTime(groupIndex)
	local isMax = false
	local vo=self:getAcVo()
	if vo and vo.g and vo.g[groupIndex] then
		local groupData = vo.g[groupIndex]
		local groupCfg = vo.acCfg.groupList[groupIndex]
		if groupData[1] and groupData[1] >= groupCfg.limit then
			isMax = true
		end
	end
	return isMax
end

-- 获取某一组可以复制的徽章列表
function acWnmhVoApi:getMedalData(groupIndex)
	local vo=self:getAcVo()
	local medalGroupCount = 0 -- 徽章的种类数量
	local medalData = {} -- 徽章的详细数据
	if vo and vo.acCfg then
		local rewardCfg = vo.acCfg.copyRewardList[groupIndex]
		if #rewardCfg > 0 then
			medalGroupCount = #rewardCfg/6 -- 第一个版本是徽章复制，6个为一组
		end

		local function sortFunc(a,b) -- 排序
			if a and b and a.index and b.index then
				return a.index<b.index
			end
		end
		table.sort(rewardCfg,sortFunc)

		for i = 1, medalGroupCount do
			local medalGroupData = {}
			for j = 1, 6 do
				local rewardIndex = (i - 1) * 6 + j
				local medalSingleData = rewardCfg[rewardIndex]
				if medalSingleData and medalSingleData.index == rewardIndex then
					table.insert(medalGroupData,medalSingleData)
				end
			end
			table.insert(medalData,medalGroupData)
		end
		
	end
	return medalGroupCount, medalData
end

-- 请求活动数据
function acWnmhVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wnmh then
            self:updateData(sData.data.wnmh)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:wnmh_refresh(requestCallBack)
end

function acWnmhVoApi:exchangeItem(g, i, callBack)
	local isFree = self:isFreeCost(g)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wnmh then
			self:updateData(sData.data.wnmh)

			--更新徽章的数据
			if sData.data and sData.data.badge and base.medalSwitch == 1 then
				medalVoApi:initData(sData.data.badge)
			end
			if not(isFree) then
				G_dadian2("ac_wnmh_exchange_"..g, 1) -- 打点
			end
			-- 奖励数据需要做下特殊处理（分开正常获得的和额外获得的）
			local awardTb = {}
			if sData.data.wnmh.reward then
				table.insert(awardTb, sData.data.wnmh.reward)
			end
			if sData.data.wnmh.exreward then
				local item=FormatItem(sData.data.wnmh.exreward)[1]
				if item and item.num > 0 then
					table.insert(awardTb, sData.data.wnmh.exreward)
				end
			end
			if sData.data.badge then
				require("luascript/script/game/gamemodel/medal/medalVoApi")
				medalVoApi:initData(sData.data.badge)
			end
			FormatItem2(awardTb,true,true)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:wnmh_exchange(g, i, requestCallBack)
end

-- 道具选择的弹板
function acWnmhVoApi:showRewardSelectDialog(layerNum, sid, closeCallBack)
	local vo = self:getAcVo()
	if vo.version and vo.version == 1 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acWnmhRewardSelectDialog"
		local td=acWnmhRewardSelectDialog:new()
		local dialog=td:init("aD_smallBg.png",CCSizeMake(550,620),false,layerNum,sid,closeCallBack)
		sceneGame:addChild(dialog,layerNum)
	elseif vo.version == 2 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acWnmhRewardSelectDialog_v2"
		local td=acWnmhRewardSelectDialog_v2:new()
		local dialog=td:init("aD_smallBg.png",CCSizeMake(550,620),false,layerNum,sid,closeCallBack)
		sceneGame:addChild(dialog,layerNum)
	elseif vo.version == 3 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acWnmhRewardSelectDialog_v3"
		local td=acWnmhRewardSelectDialog_v3:new()
		local dialog=td:init("aD_smallBg.png",CCSizeMake(550,620),false,layerNum,sid,closeCallBack)
		sceneGame:addChild(dialog,layerNum)
	elseif vo.version >= 4 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acWnmhRewardSelectDialog_v4"
		local td=acWnmhRewardSelectDialog_v4:new()
		local dialog=td:init("newUI_bkg2.png",CCSizeMake(550,620),false,layerNum,sid,closeCallBack)
		sceneGame:addChild(dialog,layerNum)
	end
end