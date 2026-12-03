acKxdlljVoApi={
}

function acKxdlljVoApi:getAcVo()
	return activityVoApi:getActivityVo("kxdllj")
end

function acKxdlljVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acKxdlljVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acKxdlljVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acKxdlljVoApi:canReward()
	local canReward = false
	local vo=self:getAcVo()
	if vo then
		if self:isToday() == false then -- 可领取每日奖励
			canReward = true
		elseif self:checkSelectRewardCanGet() == true then -- 可领取可选奖励
			canReward = true
		end
	end
	return canReward
end

function acKxdlljVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acKxdlljVoApi:showMainDialog(layerNum)
	local permitLevel = self:getPermitLevel()
	if playerVoApi:getPlayerLevel() < permitLevel then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{permitLevel}),28)
        do return end
	end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acKxdlljDialog"
	local openDialog=acKxdlljDialog:new()
	local titleName = ""
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,titleName,true,layerNum);
    openDialog:initDialog(layerNum)
	sceneGame:addChild(vd,layerNum)
end

function acKxdlljVoApi:showDialog(layerNum)
	local permitLevel = self:getPermitLevel()
	if playerVoApi:getPlayerLevel() < permitLevel then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{permitLevel}),28)
        do return end
	end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acKxdlljDialog"
	local openDialog=acKxdlljDialog:new()
	local titleName = ""
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,titleName,true,layerNum);
    openDialog:initDialog(layerNum)
	sceneGame:addChild(vd,layerNum)
end

-- 等级限制
function acKxdlljVoApi:getPermitLevel()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.levelLimit
	end
end

-- 活动结束时间
function acKxdlljVoApi:getAcEndTime()
	local vo = self:getAcVo()
	if vo then 
		return vo.et
	end
end

-- 获取某一天的奖励配置
function acKxdlljVoApi:getRewards(day)
	local vo = self:getAcVo()
	local rewardData
	if vo then 
		for k,v in pairs(vo.acCfg.dailyReward) do
			if v.days==day then
				rewardData = v.r1
			end
		end
	end
    return rewardData
end

-- 获取宝箱的奖励配置
function acKxdlljVoApi:getBoxRewards(index)
	local vo = self:getAcVo()
	local rewardData
	if vo and vo.acCfg then 
		return FormatItem(vo.acCfg.optionalReward[index],nil,true)[1]
	end
    
end

-- 获取可选奖励中内政官的配置
function acKxdlljVoApi:getHeroRewards()
	local vo = self:getAcVo()
	local rewardHeroData = {}
	if vo then 
		for k,v in pairs(vo.acCfg.optionalReward) do
			local award=FormatItem(v,nil,true)
			for k,v in pairs(award) do
				local awardInfo = award[1]
				local fId = awardInfo.key

				for k,v in pairs(ministerCfg.ministerList) do
					if v.fid == fId then
						table.insert(rewardHeroData, v)
					end
				end				
			end
		end
	end
    return rewardHeroData
end

-- 判断是否可领取每日奖励
function acKxdlljVoApi:checkDailyRewardCanGet(day)
	local vo = self:getAcVo()
	local canGetDailyReward = false
	if vo then
		if day <= vo.p then
			canGetDailyReward = false
		elseif day == (vo.p + 1) and self:isToday() == false then
			canGetDailyReward = true
		elseif day > (vo.p + 1) then
			canGetDailyReward = false
		end
	end
	return canGetDailyReward
end

--判断某天奖励是否已经领取过
function acKxdlljVoApi:checkCanGet(day)
	local vo = self:getAcVo()
	local hasGotReward = false
	if vo and vo.p then
		if day <= vo.p then
			hasGotReward = true
		else
			hasGotReward = false
		end
	end
	return hasGotReward
end

-- 判断是否可领取可选奖励
function acKxdlljVoApi:checkSelectRewardCanGet()
	local canReward = false
	local vo=self:getAcVo()
	if vo then
		if vo.p == SizeOfTable(vo.acCfg.dailyReward) and vo.r == 0 then
			canReward = true
		end
	end
	return canReward
end

-- 获取后端活动数据
function acKxdlljVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.kxdllj then
				self:updateData(sData.data.kxdllj)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
	end

    G_showLoginLoading()
    -- 调接口
	socketHelper:kxdllj_refresh(getSuccess)
end

-- 领取每日奖励
function acKxdlljVoApi:getDailyReward(callback, dayIndex)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.kxdllj then
				self:updateData(sData.data.kxdllj)
				G_dadian2("ac_kxdllj_get_"..dayIndex, 1) -- 打点
				if sData.data.kxdllj.reward then
					FormatItem2(sData.data.kxdllj.reward,true,true)
				end
			end
		    if callback ~= nil then
	        	callback()
	        end
		end
	end
    -- 调接口
	socketHelper:kxdllj_getDailyReward(getSuccess)
end

--领取可选奖励
function acKxdlljVoApi:getSelectReward(callback, i,layerNum)
	local isHave = false 
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData and sData.data and sData.data.kxdllj then
				self:updateData(sData.data.kxdllj)
				G_dadian2("ac_kxdllj_getMinisterHero_"..i, 1) -- 打点
				if sData.data.kxdllj.reward and isHave == false then
					FormatItem2(sData.data.kxdllj.reward,true,true)
				end
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
	end
    -- 调接口
	local function surecallBack()
		socketHelper:kxdllj_getSelectReward(getSuccess, i)
	end
	local vo = acKxdlljVoApi:getAcVo()
	if vo and vo.version == 2 then
		local award=FormatItem(vo.acCfg.optionalReward[i],nil,true)
		if award[1].isOnly ~= nil and award[1].isOnly == 1 then
			if  bagVoApi:getItemNumId(award[1].id) >= 1 then 
				isHave = true 
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),surecallBack,getlocal("dialog_title_prompt"),getlocal("ac_kxdllj_lb7_v2"),nil,layerNum+1)
			else
				socketHelper:kxdllj_getSelectReward(getSuccess, i)
			end
		else
			socketHelper:kxdllj_getSelectReward(getSuccess, i)
		end
	else
		socketHelper:kxdllj_getSelectReward(getSuccess, i)
	end
end

function acKxdlljVoApi:getVersion()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.version
	end
	return 1
end