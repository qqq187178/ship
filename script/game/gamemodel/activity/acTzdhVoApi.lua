acTzdhVoApi = {
	name="tzdh"
}

function acTzdhVoApi:getAcVo()
	return activityVoApi:getActivityVo(self.name)
end

function acTzdhVoApi:getName()
	return self.name
end

function acTzdhVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acTzdhVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self:setRefreshTs()
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

--是否需要重新请求活动数据
function acTzdhVoApi:checkIfNeedRefreshAcData()
	if self.refreshTs == nil then
		return true
	end
	if base.serverTime > G_getWeeTs(self.refreshTs) + 86400 then
		return true
	end
	return false
end

function acTzdhVoApi:setRefreshTs()
	self.refreshTs =  base.serverTime
end

--玩家购买成功后重新请求数据
function acTzdhVoApi:resetRefreshTs()
	self.refreshTs = nil
end

function acTzdhVoApi:getExchangeCostProp()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return FormatItem(vo.acCfg.exProp)[1]
	end
	return nil
end

function acTzdhVoApi:getExchangeCfg()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.dailyReward
	end
	return nil
end

function acTzdhVoApi:getExchangeCfgByOrder(order)
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		for k,v in pairs(vo.acCfg.dailyReward) do
			if v.order == order then
				return v
			end
		end
	end
	return nil
end

function acTzdhVoApi:getLotteryCostProp()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return FormatItem(vo.acCfg.propCost)[1]
	end
	return nil
end

function acTzdhVoApi:getLotteryNumsForBigReward()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.nums
	end
	return 9999
end

function acTzdhVoApi:getLotteryBigReward()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return  FormatItem(vo.acCfg.exReward)[1]
	end
	return nil
end

--抽奖奖池，显示用
function acTzdhVoApi:getPoolCfg()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		local rewardTb = FormatItem(vo.acCfg.pool,nil,true)
		for k,v in pairs(vo.acCfg.reward3) do
			if v.r then
				local tb = FormatItem(v.r,nil,true)
				for i=1,SizeOfTable(tb) do
					if tb[i] and tb[i].num > 0 then
						table.insert(rewardTb,tb[i])
					end
				end
			end
		end
		return rewardTb
	end
	return nil
end

--抽奖次数以及对应消耗的钻石数  lotteryIndex 1 单抽  2 多抽
function acTzdhVoApi:getLotteryTimesAndCost(lotteryIndex)
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		if lotteryIndex == 1 then
			if (vo.freeTs == 0 or G_isToday(vo.freeTs) == false) then
				return 1,0
			end
			return 1,vo.acCfg.cost
		elseif lotteryIndex == 2 then
			return vo.acCfg.mul,vo.acCfg.mulCost
		end
	end
	return 0
end

function acTzdhVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acTzdhVoApi:getPropNum()
	local vo = self:getAcVo()
	if vo and vo.version and vo.version >1 then
		if vo.p3Num then
			return vo.p3Num
		end
		if vo.version == 3 and vo.p4Num then
			return vo.p4Num
		end
		if vo.version == 4 and vo.p5Num then
			return vo.p5Num
		end
		if vo.version == 5 and vo.p6Num then
			return vo.p6Num
		end
	else
		if vo.p2Num then
			return vo.p2Num
		end
	end
	return 0
end

--玩家当前累计充值领奖所在档位
function acTzdhVoApi:getCurTotalRechargeMinAndMax()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		local minGems,maxGems = 0,0
		local getReward
		local cfg = vo.acCfg.chargeReward[math.min(vo.rechargeGet+1,SizeOfTable(vo.acCfg.chargeReward))]
		maxGems = cfg.gems
		getReward = FormatItem(cfg.r,nil,true)
		if vo.rechargeGet > 0 then
			local perCfg = vo.acCfg.chargeReward[math.min(vo.rechargeGet,SizeOfTable(vo.acCfg.chargeReward)-1)]
			minGems = perCfg.gems
		end
		return minGems,maxGems,vo.rechargeGet>=cfg.order,getReward,cfg.order
		--当前档位最小所需钻石、最大所需钻石、是否已领取奖励、可领奖励
	end
	return nil,nil,nil,nil
end

--玩家累计充值金额
function acTzdhVoApi:getTotalRecharge()
	local vo = self:getAcVo()
	if vo and vo.totalRecharge then
		return vo.totalRecharge
	end
	return 0
end

function acTzdhVoApi:getLotteryNum()
	local vo = self:getAcVo()
	if vo and vo.lotteryNum then
		return vo.lotteryNum
	end
	return 0
end

function acTzdhVoApi:getSkinGetNum(order)
	local vo = self:getAcVo()
	if vo and vo.skinGetTb and vo.skinGetTb["i"..order] then
		if vo.version and vo.version>1 then
			local num = FormatItem(self:getExchangeCfgByOrder(order).r)[1].num
			return vo.skinGetTb["i"..order]*num
		else
			return vo.skinGetTb["i"..order]
		end
	end
	return 0
end

function acTzdhVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.rechargeGet then
		local num,cost = self:getLotteryTimesAndCost(1)
		if cost == 0 then
			return true
		end
		local recharge = self:getTotalRecharge()
		local minGems,maxGems,hadReward = self:getCurTotalRechargeMinAndMax()
		if recharge >= maxGems and hadReward == false then
			return true
		end

		local cfg = self:getExchangeCfg()
		local item = acTzdhVoApi:getExchangeCostProp()
	    local hadNum = bagVoApi:getItemNumId(item.id)
		for k,v in pairs(cfg) do
			if v and hadNum >= v.cost then
				return true
			end
		end
	end
	return false
end


--奖励展示小面板
function acTzdhVoApi:showRewardSDialog(layerNum,clickCallBack)
	local vo = self:getAcVo()
	local recharge = self:getTotalRecharge()
	local minGems,maxGems,hadReward,rewardCfg,rechargeOrder = self:getCurTotalRechargeMinAndMax()
	if rewardCfg then
		local btnStr,desStr
        if recharge >= maxGems and hadReward == false then
			btnStr = getlocal("daily_scene_get")
			-- desStr = getlocal("ac_nyx_reward_desc2_1",{dailyReTb[1],dailyReTb[1]-dailyReTb[2],days2})
		else
			btnStr = getlocal("confirm")
			-- local gold = self:getRechargeCfg()
			-- desStr = getlocal("ac_nyx_reward_desc2_2",{gold})
        end
		local function getCallBack()
			if clickCallBack then
				clickCallBack()
			end
		end
		local function backFun()
	        if recharge >= maxGems and hadReward == false then
	            self:getReward(rechargeOrder,getCallBack)
	        end
		end
		require "luascript/script/game/scene/gamedialog/activityAndNote/acNyxRewardSDialog"
		local rewardS=acNyxRewardSDialog:new()
		local str = "ac_tzdh_rechargeRewardTitle"
		if vo and vo.version and vo.version>1 then
			str = "ac_tzdh_rechargeRewardTitle_v"..vo.version
		end
		rewardS:init(getlocal(str),desStr,rewardCfg,btnStr,backFun,true,layerNum)
	end
end

function acTzdhVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.tzdh then
		        self:updateData(sData.data.tzdh)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:tzdh_refresh(getSuccess)
end

--领取累计充值奖励
function acTzdhVoApi:getReward(rechargeOrder,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.tzdh then
		        self:updateData(sData.data.tzdh)
		        if sData.data.tzdh.reward then
		        	FormatItem2(sData.data.tzdh.reward,true,true)
		        end
		        self:daDian("recharge_"..rechargeOrder,1)
		        if callback ~= nil then
		        	callback()
		        end
		    end
        end
    end
    G_showLoginLoading()
    socketHelper:tzdh_getReward(getSuccess)
end


--抽奖(lotteryNum抽奖次数   costType用钻石还是道具   costNum花费钻石或道具数量)
function acTzdhVoApi:lottery(lotteryNum,costType,costNum,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.tzdh then
		        self:updateData(sData.data.tzdh)
		        if costNum > 0 and lotteryNum == 1 then
		        	self:daDian("one",lotteryNum)
                end
                self:daDian("total",lotteryNum)
		        if callback ~= nil then
		        	callback(sData.data.tzdh)
		        end
		    end
        end
    end
    G_showLoginLoading()
    socketHelper:tzdh_lottery(lotteryNum,costType,costNum,getSuccess)
end


--兑换涂装
function acTzdhVoApi:exchangeSkin(eIndex,callback)
	local vo = self:getAcVo()
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.tzdh then
		        self:updateData(sData.data.tzdh)
		        if sData.data.tzdh.reward then
		        	if vo and vo.version and vo.version == 2 then
		        	-- 	local item=FormatItem(sData.data.tzdh.reward)
		        	-- 	local reward = {}
		         --        for k,v in pairs(item) do
		         --            table.insert(reward,v)
		         --            if v.type == "h" then
		         --                heroVoApi:addSoul(v.key,v.num)
		         --            elseif v.type == "aw" or v.type == "af" then
		         --            	print("kkkkkkkkkkk",v.type,v.id,v.num)
		         --            	alienWeaponVoApi:addWeaponOrFragment(v.id,v.num)
		         --            else
		         --                G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
		         --            end
		         --        end
		        	-- else
		        	-- 	FormatItem2(sData.data.tzdh.reward,nil,true)
		        	-- end
						FormatItem2(sData.data.tzdh.reward,true,true)
					elseif vo.version == 4 then
						local award = FormatItem(sData.data.tzdh.reward, true)
                        for k, v in pairs(award) do
                            if v.type == "h" and v.eType == "s" then
                                heroVoApi:addSoul(v.key, v.num)
                            else
								G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), nil, true)
                            end
                        end
                        G_showRewardTip(award, true)
		        	else
		        		FormatItem2(sData.data.tzdh.reward,nil,true)
		        	end
		        end
		        self:daDian("i"..eIndex,1)
		        if callback ~= nil then
		        	callback()
		        end
		    end
        end
    end
    G_showLoginLoading()
    socketHelper:tzdh_exchange("i"..eIndex,getSuccess)
end

function acTzdhVoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_tzdh_"..type
    events[oneKey] = {type=2, value = num}
    G_dadian(events)
end

function acTzdhVoApi:dispose()
end
