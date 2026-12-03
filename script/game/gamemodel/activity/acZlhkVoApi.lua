acZlhkVoApi={}

function acZlhkVoApi:getAcVo()
	return activityVoApi:getActivityVo("zlhk")
end

function acZlhkVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	end
	return str
end

function acZlhkVoApi:getRewardTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.et-86400, vo.et)
	end
	return str
end


function acZlhkVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

--是否在排行榜领奖时间
function acZlhkVoApi:checkIsRankRewardTime()
	local vo = self:getAcVo()
	if vo and base.serverTime > vo.et - 86400 and base.serverTime < vo.et then
		return true
	end
	return false
end

function acZlhkVoApi:canReward()
	local vo = self:getAcVo()
	if vo and base.serverTime > vo.st then
		if base.serverTime > vo.et - 86400 and base.serverTime < vo.et then--领奖时间
            if vo.hadRankReward == false and vo.myRank and vo.myRank <= vo.cfg.section2[SizeOfTable(vo.cfg.section2)][2] then
            	-- print("~~~~~~~~~~canReward: 1")
            	return true
            elseif vo.hadAllianceRankReward == false and vo.myAllianceRank and vo.myAllianceRank <= vo.cfg.section[SizeOfTable(vo.cfg.section)][2] and vo.allianceHadRewardNum and vo.allianceHadRewardNum < vo.cfg.rGetLimit then
                -- print("~~~~~~~~~~canReward: 2")
                return true
            end
		elseif vo.gemCost and vo.gemCost >= vo.cfg.costNeed then
			if vo.rewardTimes and vo.rewardTimes > 0 then
			    if vo.gemCost - vo.rewardTimes * vo.cfg.costNeed >= vo.cfg.costNeed then
					-- print("~~~~~~~~~~canReward: 3")
					return true
				end
			else
				-- print("~~~~~~~~~~canReward: 4")
				return true
			end
		end
	end
	return false
end

function acZlhkVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

--获取:已消费钻石,领奖所需钻石,未领奖钻石，领奖进度
function acZlhkVoApi:getGemCostParmas()
	local vo=self:getAcVo()
	if vo then
        local param = {}
        param[1] = vo.gemCost or 0
        param[2] = vo.cfg.costNeed
        if vo.rewardTimes and vo.rewardTimes > 0 then
	        param[3] = vo.gemCost - vo.rewardTimes * vo.cfg.costNeed 
	    else
	    	param[3] = vo.gemCost or 0
	    end
	    param[4] = (param[3]/vo.cfg.costNeed) * 100
		return param
	end
	return nil
end

function acZlhkVoApi:getCostGift()
	local vo=self:getAcVo()
	if vo then
		return vo.cfg.costGift
	end
	return nil
end

function acZlhkVoApi:getShopList()
	local vo=self:getAcVo()
	if vo then
		return vo.cfg.shopList
	end
	return nil
end

function acZlhkVoApi:getRankListCfg(rankType)
	local vo=self:getAcVo()
	if vo and vo.cfg then
		if rankType == 1 then
			return vo.cfg.rankList2
		else
			return vo.cfg.rankList1
		end
	end
	return nil
end

function acZlhkVoApi:getRankNumLimit(rankType)
	local vo=self:getAcVo()
	if vo and vo.cfg then
		if rankType == 1 then
			return vo.cfg.rNumLimit2
		else
			return vo.cfg.rNumLimit
		end
	end
	return nil
end

function acZlhkVoApi:getRewardGetLimit()
	local vo=self:getAcVo()
	if vo and vo.cfg then
		return vo.cfg.rGetLimit
	end
	return 99999
end

function acZlhkVoApi:getRankAreaByIndex(rankType,index)
	local vo=self:getAcVo()
	if vo and vo.cfg then
		if rankType == 1 then
			return vo.cfg.section2[index]
		else
			return vo.cfg.section[index]
		end
	end
	return nil
end

--获得道具的当前可购买数量
function acZlhkVoApi:getShopItemBuyNum(shopIndex)
	local vo=self:getAcVo()
	if vo and vo.buyTb then
		return vo.buyTb[shopIndex] or 0
	end
	return 0
end

function acZlhkVoApi:getRankRewardState(rankType)
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		if base.serverTime > vo.et-86400 then
			if rankType == 1 then
			    if vo.hadRankReward == true then
					return 2--已领取个人排行奖励
				end
				if vo.myRank and vo.myRank > 0 and vo.myRank <= vo.cfg.section2[SizeOfTable(vo.cfg.section2)][2] then
					return 1--可领取奖励
				end
			elseif rankType == 2 then
			    if vo.hadAllianceRankReward == true then
					return 2--已领取军团排行奖励
				end
				if vo.myAllianceRank and vo.myAllianceRank > 0 and vo.myAllianceRank <= vo.cfg.section[SizeOfTable(vo.cfg.section)][2] then
					return 1--可领取奖励
				end
			end
		end
	end
	return 0
end


function acZlhkVoApi:getScoreLimit()
	local vo = self:getAcVo()
	if vo and vo.cfg then
		return vo.cfg.rLimit2
	end
	return 0
end

function acZlhkVoApi:getAllianceRankLimit()
	local vo = self:getAcVo()
	if vo and vo.cfg then
		return vo.cfg.rLimit
	end
	return 0
end

function acZlhkVoApi:getScoreCfg()
	local vo = self:getAcVo()
	if vo and vo.cfg then
		return vo.cfg.score
	end
	return 0
end

-- 从前一天过度到后一天时重新获取数据
function acZlhkVoApi:refresh()
	-- local vo = self:getAcVo()
	-- if vo ~= nil then
	-- 	vo.refreshTs = G_getWeeTs(base.serverTime)+86400+60
	-- 	local function getSuccess()
	-- 		activityVoApi:updateShowState(vo)
	-- 		vo.stateChanged = true
	-- 	end
	-- 	self:getAcData(getSuccess)		
	-- end
end

function acZlhkVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.zlhk then
		        self:updateData(sData.data.zlhk)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:zlhk_refresh(getSuccess)
end

function acZlhkVoApi:buy(buyIndex,buyNum,callback)
	local vo = self:getAcVo()
	if vo and vo.cfg then
		local costGems = vo.cfg.shopList[buyIndex].value * buyNum
		local function buySuccess(fn,data)
			local ret,sData=base:checkServerData(data)
			G_cancleLoginLoading()
	        if ret==true then
	        	playerVoApi:setGems(playerVoApi:getGems()-costGems)
	        	if sData and sData.data then
	        	    if sData.data.zlhk then
				        self:updateData(sData.data.zlhk)
				    end
				    if sData.data.r then
	                    local reward=FormatItem(sData.data.r)
	                    for k,v in pairs(reward) do
	                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
	                    end
	                    G_showRewardTip(reward,true)
				    end
			    end
			    G_dadian2("ac_zlhk_buy_"..buyIndex,buyNum)
			    
			    if callback ~= nil then
		        	callback()
		        end
	        end
	    end
	    G_showLoginLoading()
	    socketHelper:zlhk_buy(buyIndex,buyNum,buySuccess)
	end
end

function acZlhkVoApi:getGemReward(callback)
	local params = self:getGemCostParmas()
    if params and params[3] >= params[2] then
    	local num = math.floor(params[3]/params[2])
		local function getSuccess(fn,data)
			local ret,sData=base:checkServerData(data)
			G_cancleLoginLoading()
	        if ret==true then
	        	if sData and sData.data then
	        	    if sData.data.zlhk then
				        self:updateData(sData.data.zlhk)
				    end
				    if sData.data.r then
	                    local reward=FormatItem(sData.data.r)
	                    for k,v in pairs(reward) do
	                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
	                    end
	                    G_showRewardTip(reward,true)
				    end
			    end
			    G_dadian2("ac_zlhk_gem",num)
			    if callback ~= nil then
		        	callback()
		        end
	        end
	    end
	    G_showLoginLoading()
	    socketHelper:zlhk_getCostReward(num,getSuccess)
	end
end

function acZlhkVoApi:getRankData(rankType,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.zlhk  then
			    if callback ~= nil then
			    	if sData.data.zlhk.srank then--个人排行榜
			        	callback(sData.data.zlhk.srank,sData.data.zlhk.score)
			        elseif sData.data.zlhk.arank then--军团排行榜  rdnum 已经领奖人数 (军团领奖有人数限制)
			        	local vo = self:getAcVo()
			        	if vo then
			        		vo.allianceHadRewardNum = sData.data.zlhk.rdnum
			        		activityVoApi:updateShowState(vo)
							vo.stateChanged = true
			        	end
			        	callback(sData.data.zlhk.arank,sData.data.zlhk.score,sData.data.zlhk.rdnum)
                    end
		        end
		    end
        end
    end
    local cmd
    if rankType == 1 then
    	cmd = "active.zlhk.serverRank"
    else
    	cmd = "active.zlhk.allianceRank"
    end
    G_showLoginLoading()
    socketHelper:zlhk_getRank(cmd,getSuccess)
end

function acZlhkVoApi:getRankReward(rankType,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data then
        	    if sData.data.zlhk then
			        self:updateData(sData.data.zlhk)
			        if sData.data.zlhk.r then
	                    local reward=FormatItem(sData.data.zlhk.r)
	                    for k,v in pairs(reward) do
	                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
	                    end
	                    G_showRewardTip(reward,true)
				    end
			    end
		    end
		    G_dadian2("ac_zlhk_rank"..rankType,1)
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    local cmd
    if rankType == 1 then
    	cmd = "active.zlhk.person"
    else
    	cmd = "active.zlhk.alliance"
    end
    G_showLoginLoading()
    socketHelper:zlhk_getRank(cmd,getSuccess)
end

function acZlhkVoApi:dispose()
end