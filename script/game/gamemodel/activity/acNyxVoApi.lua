acNyxVoApi={
	name="nyx"
}

function acNyxVoApi:getAcVo()
	return activityVoApi:getActivityVo(self.name)
end

function acNyxVoApi:getName()
	return self.name
end

function acNyxVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acNyxVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self:setRefreshTs()
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

--是否需要重新请求活动数据
function acNyxVoApi:checkIfNeedRefreshAcData()
	if self.refreshTs == nil then
		return true
	end
	if base.serverTime > G_getWeeTs(self.refreshTs) + 86400 then
		return true
	end
	return false
end

function acNyxVoApi:setRefreshTs()
	self.refreshTs =  base.serverTime
end

--玩家购买成功后重新请求数据
function acNyxVoApi:resetRefreshTs()
	self.refreshTs = nil
end

function acNyxVoApi:canReward()
	if self:checkIfCanGetDailyReward() == true then
		return true
	end

	if self:checkIfCanGetReward() == true then
		return true
	end
	return false
end

function acNyxVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acNyxVoApi:getRewardCfgSize()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList then
		return SizeOfTable(vo.acCfg.rewardList)
	end
	return 0
end

--累计充值奖励
function acNyxVoApi:getRewardCfgByIndex(rIndex)
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList then
		return vo.acCfg.rewardList[rIndex]
	end
	return nil
end

--每天充值奖励
function acNyxVoApi:getDailyRewardCfg()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.dailyReward then
		return FormatItem(vo.acCfg.dailyReward,nil,true)
	end
	return nil
end

function acNyxVoApi:getSupplementCost()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.signCost then
		if vo.signNum+1 <= SizeOfTable(vo.acCfg.signCost) then
			return vo.acCfg.signCost[vo.signNum+1]
		end
		return vo.acCfg.signCost[SizeOfTable(vo.acCfg.signCost)]
	end
	return 9999999
end

function acNyxVoApi:getRechargeCfg()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.charge then
		return vo.acCfg.charge
	end
	return 99999
end

--获得累计充值天数
function acNyxVoApi:getTotalRechargeDays()
	local vo = self:getAcVo()
	if vo and vo.rechargeDays then
		return vo.rechargeDays
	end
	return 0
end

--今天是否充值
function acNyxVoApi:isRechargedToday()
	local vo = self:getAcVo()
	if vo and vo.lastRechargeTs and vo.lastRechargeTs > 0 then
		return G_getWeeTs(base.serverTime) == G_getWeeTs(vo.lastRechargeTs)
	end
	return false
end

--补签次数
function acNyxVoApi:getSignNum()
	local vo = self:getAcVo()
	if vo and vo.signNum then
		return vo.signNum
	end
	return 0
end

--某累计充值奖励（元宵）奖励领取情况
function acNyxVoApi:getTotalRewardStatus(rIndex)
	local vo = self:getAcVo()
	if vo then
        if vo.rewardTb and vo.rewardTb[rIndex] == 1 then
            return 3,false--已领取,不可补签
        elseif vo.acCfg then
            local cfg = vo.acCfg.rewardList[rIndex]
            if cfg then
                if vo.rechargeDays >= cfg.counts then
	                return 2,false--待领取,不可补签
	            else
	            	--活动已开启时间
	            	local startDays = self:getStartDays()
	            	if (startDays > cfg.counts) or (startDays == cfg.counts and self:isRechargedToday() == true) then
		            	return 1,true--未完成，可补签
		            end
	            end
            end
        end
	end
	return 1,false--未完成,不可补签
end

--是否有累计充值奖励待领取
function acNyxVoApi:checkIfCanGetReward()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList and vo.rechargeDays and vo.rechargeDays > 0 then
		for k,v in pairs(vo.acCfg.rewardList) do
			--满足条件且未领取
			if v and vo.rechargeDays >= v.counts and (vo.rewardTb == nil or vo.rewardTb[i] == 0) then
				return true
			end
		end

	end
	return false
end


function acNyxVoApi:checkIfCanGetDailyReward()
	local vo = self:getAcVo()
	if vo and vo.dailyReTb then
		if vo.dailyReTb[1] > vo.dailyReTb[2] then
			return true,vo.dailyReTb
		end
	end
	return false
end


--活动开始天数
function acNyxVoApi:getStartDays()
	local vo=self:getAcVo()
	if vo then
		return math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st))/86400) + 1
    end
    return 0
end

--活动持续时间
function acNyxVoApi:getAcDays()
	local vo=self:getAcVo()
	if vo then
		return math.floor((G_getWeeTs(vo.et) - G_getWeeTs(vo.st))/86400) + 1
    end
    return 0
end

--累计奖励展示小面板
function acNyxVoApi:showTotalRewardSDialog(rIndex,layerNum,clickCallBack)
	local cfg = self:getRewardCfgByIndex(rIndex)
	if cfg then
		local showReward = FormatItem(cfg.r,nil,true)
		local status,supplementFlag = self:getTotalRewardStatus(rIndex)
		local btnStr,desStr
		local btnEnabled
        if status == 2 then
            btnStr = getlocal("daily_scene_get")
            desStr = getlocal("ac_nyx_reward_desc1_2",{cfg.counts})
            btnEnabled = true
        elseif status == 3 then
			btnStr = getlocal("activity_hadReward")
			desStr = getlocal("ac_nyx_reward_desc1_3")
			btnEnabled = false
		else
			if supplementFlag == true then
				btnStr = getlocal("signTotal_supplementBtn")
			else
				btnStr = getlocal("confirm")
			end
			btnEnabled = true
			desStr = getlocal("ac_nyx_reward_desc1_1",{cfg.counts})
        end

		local function getCallBack()
			if clickCallBack then
				clickCallBack()
			end
		end
		local function backFun()
			local status2,supplementFlag2 = self:getTotalRewardStatus(rIndex)
			if status2 == status and supplementFlag2 == supplementFlag then
				--保证数据未发生变化，如果跨天就不能执行操作，比如昨天是补签跨天后就变成签到
		        if status == 2 then
		        	local function gotoGetReward()
		        		self:getReward(rIndex,getCallBack)
		        	end
		        	local flag = true
		        	for k,v in pairs(showReward) do
		        		if v and v.type == "p" and v.id and propCfg["p"..v.id] and propCfg["p"..v.id].useGetRebate then
		        			if G_checkIfHadRebateProp(propCfg["p"..v.id].useGetRebate[1]) == true then
			        			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoGetReward,getlocal("dialog_title_prompt"),getlocal("ac_nyx_rebate_hadTipForGet"),nil,layerNum)
			        		    flag = false
			        		end
		        		end
		        	end
		        	if flag == true then
			            self:getReward(rIndex,getCallBack)
			        end
		        elseif supplementFlag == true then
			        local costGems = self:getSupplementCost()
			        if costGems>playerVoApi:getGems() then --金币不足
			            GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),layerNum,costGems)
			        else
			        	local function supplementBack()
			        		playerVoApi:setGems(playerVoApi:getGems()-costGems)
			        		getCallBack()
			        	end
				        local function gotoSupplement()
				            self:sign(supplementBack)
				        end 
			            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoSupplement,getlocal("dialog_title_prompt"),getlocal("signTotal_supplement_remind",{costGems}),nil,layerNum)
				    end
		        end
		    end
		end
		require "luascript/script/game/scene/gamedialog/activityAndNote/acNyxRewardSDialog"
		local rewardS=acNyxRewardSDialog:new()
		local titleStr = getlocal("ac_nyx_reward_title1")
		local vo = self:getAcVo()
		if vo.version and vo.version > 1 then
			titleStr = getlocal("ac_nyx_reward_title1_v2")
		end
		rewardS:init(titleStr,desStr,showReward,btnStr,backFun,btnEnabled,layerNum)
	end
end


--充值奖励展示小面板
function acNyxVoApi:showDailyRewardSDialog(layerNum,clickCallBack)
	local showReward = self:getDailyRewardCfg()
	if showReward then
		local btnStr,desStr
		local flag,dailyReTb = self:checkIfCanGetDailyReward()
        if flag == true then
			btnStr = getlocal("daily_scene_get")
			local days2 = self:getAcDays()--活动持续天数
			desStr = getlocal("ac_nyx_reward_desc2_1",{dailyReTb[1],dailyReTb[1]-dailyReTb[2],days2})
		else
			btnStr = getlocal("confirm")
			local gold = self:getRechargeCfg()
			desStr = getlocal("ac_nyx_reward_desc2_2",{gold})
        end
		local function getCallBack()
			if clickCallBack then
				clickCallBack()
			end
		end
		local function backFun()
	        if self:checkIfCanGetDailyReward() == true then
	            self:getDailyReward(getCallBack)
	        end
		end
		require "luascript/script/game/scene/gamedialog/activityAndNote/acNyxRewardSDialog"
		local rewardS=acNyxRewardSDialog:new()
		rewardS:init(getlocal("ac_nyx_reward_title2"),desStr,showReward,btnStr,backFun,true,layerNum)
	end
end

function acNyxVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.nyx then
		        self:updateData(sData.data.nyx)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:nyx_refresh(getSuccess)
end

--领取累计充值奖励（元宵奖励）
function acNyxVoApi:getReward(rIndex,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.nyx then
		        self:updateData(sData.data.nyx)
		        if sData.data.nyx.reward then
		        	-- FormatItem2(sData.data.nyx.reward,true,true)
		        	local reward=FormatItem(sData.data.nyx.reward)
                    for k,v in pairs(reward) do
                        if v.type == "p" and v.id and propCfg["p"..v.id] and propCfg["p"..v.id].useGetRebate then
                            local flag,propId = G_checkIfHadRebateProp(propCfg["p"..v.id].useGetRebate[1])
                            -- print("~~~~~~flag: ", flag, propId)
                            if flag == true and propId then--移除旧的道具
                            	local id = (tonumber(propId) or tonumber(RemoveFirstChar(propId)))
                            	local num = bagVoApi:getItemNumId(id)
                            	-- print("~~~~~~~num: ", num)
                            	bagVoApi:useItemNumId(id,num)
                            end
	                    end
	                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                    end
                    G_showRewardTip(reward,true)
		        end
		        self:daDian(rIndex,1)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:nyx_getReward(rIndex,getSuccess)
end


--领取累计充值奖励（元宵奖励）
function acNyxVoApi:getDailyReward(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.nyx then
		        self:updateData(sData.data.nyx)
		        if sData.data.nyx.reward then
		        	FormatItem2(sData.data.nyx.reward,true,true)
		        end
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:nyx_getDailyReward(getSuccess)
end

--补签
function acNyxVoApi:sign(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.nyx then
		        self:updateData(sData.data.nyx)
		        if sData.data.nyx.reward then
		        	FormatItem2(sData.data.nyx.reward,true,true)
		        end
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:nyx_sign(getSuccess)
end

function acNyxVoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_nyx_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

function acNyxVoApi:dispose()
end
