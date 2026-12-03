acNszbVoApi={
	name="nszb",
}

function acNszbVoApi:getAcVo()
	return activityVoApi:getActivityVo("nszb")
end

function acNszbVoApi:getName()
	return self.name
end

function acNszbVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acNszbVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self:setRefreshTs()
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end


--是否需要重新请求活动数据
function acNszbVoApi:checkIfNeedRefreshAcData()
	if self.refreshTs == nil then
		return true
	end
	if base.serverTime > G_getWeeTs(self.refreshTs) + 86400 then
		return true
	end
	return false
end

function acNszbVoApi:setRefreshTs()
	self.refreshTs =  base.serverTime
end

--玩家购买成功后重新请求数据
function acNszbVoApi:resetRefreshTs()
	self.refreshTs = nil
end

--外观显示
function acNszbVoApi:getVersion()
	local vo=self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

--需要充值钻石
function acNszbVoApi:getNeedCharge()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.needCharge
	end
	return nil
end

----充值达到指定钻石可获得积分倍率
function acNszbVoApi:getScoreUpByIndex(index)
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.scoreUp[index]
	end
	return 1
end

--获得积分奖励配置（展示用）
function acNszbVoApi:getRewardListCfgForShow()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		local showList = {}
		for k,v in pairs(vo.acCfg.rewardList) do
			showList[v.order] = k
		end
		return showList
	end
	return {}
end

--获得积分奖励配置
function acNszbVoApi:getRewardCfgByIndex(rIndex)
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.rewardList[rIndex]
	end
	return {}
end

--获得商店配置(展示用)
function acNszbVoApi:getShopListCfgForShow()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		local showList = {}
		local limitFlagTb = {}--1还有购买次数 0 已购买完
		for k,v in pairs(vo.acCfg.shopList) do
			showList[v.order] = k
			if  vo.shopData and vo.shopData[k] and vo.shopData[k] >= v.limit then
				limitFlagTb[k] = {0,v.order}
			else
				limitFlagTb[k] = {1,v.order}
			end
		end
		local function sortFunc(a,b)
			if limitFlagTb[a][1] ~= limitFlagTb[b][1] then
	            return limitFlagTb[a][1]>limitFlagTb[b][1]
	        end
	        return limitFlagTb[a][2] < limitFlagTb[b][2] 
        end
        table.sort(showList,sortFunc)

        limitFlagTb = nil
		return showList
	end
	return {}
end

--获得商店配置
function acNszbVoApi:getShopCfgByIndex(sIndex)
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.shopList[sIndex]
	end
	return {}
end

--所得积分数
function acNszbVoApi:getPointNum()
	local vo=self:getAcVo()
	if vo and vo.point then
        return vo.point
	end
	return 0
end

--是否已领取某积分奖励（特殊奖励，积分达到指定数量可领取）
function acNszbVoApi:isHadPointRewardByIndex(rIndex)
	local vo=self:getAcVo()
	if vo and vo.pointReward and vo.pointReward[rIndex] and vo.pointReward[rIndex] == 1 then
        return true
	end
	return false
end

--活动期间的总充值额度
function acNszbVoApi:getTotalRecharge()
	local vo=self:getAcVo()
	if vo and vo.totalRecharge then
        return vo.totalRecharge
	end
	return 0
end

function acNszbVoApi:getPointRebate()
	local rebate = 1
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		local len = SizeOfTable(vo.acCfg.needCharge)
	    for i=1,len do
			if vo.totalRecharge >= vo.acCfg.needCharge[i] then
	            rebate = vo.acCfg.scoreUp[i]
	        end
	    end
	end
	return rebate
end

function acNszbVoApi:getChargePercent()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		local chargeValue = vo.totalRecharge
		local len = SizeOfTable(vo.acCfg.needCharge)
		local percent = 0
	    local singlePercent = 100/len
	    local charge,perCharge = 0,0
	    for i=1,len do
	    	charge = vo.acCfg.needCharge[i]
			if chargeValue >= charge then
	            percent = percent + singlePercent
	        else
	            if i == 1 then
	                perCharge = 0
	            else
	                perCharge = vo.acCfg.needCharge[i-1]
	            end
	            if chargeValue > perCharge then
	                percent = percent + singlePercent * ((chargeValue - perCharge)/(charge - perCharge))
	            end
	        end
	    end
        return percent
	end
	return 0
end

--获得商店购买次数 todo
function acNszbVoApi:getShopTimesByIndex(sIndex)
	local vo=self:getAcVo()
	if vo and vo.shopData and vo.shopData[sIndex] then
		return tonumber(vo.shopData[sIndex])
	end
	return 0
end

function acNszbVoApi:canReward()
	-- local vo=self:getAcVo()
	-- if vo and vo.acCfg then
	-- 	for k,v in pairs(vo.acCfg.rewardList) do
	-- 		if v and vo.point >= v.needScore then
	-- 			if vo.pointReward and vo.pointReward[k] and vo.pointReward[rIndex] == 1 then
 --                   --已经领取
	-- 			else
	-- 				return true
	-- 			end
	-- 		end
	-- 	end
	-- end
    return false
end

-- 重新获取数据
function acNszbVoApi:refreshData(callBack)
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local function requestBackFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.nszb then
                self:updateData(sData.data.nszb)
                if callBack then
                	callBack()
                end
            end
        end
		socketHelper:nszb_refresh(requestBackFun)
	end
end


-- 领取积分奖励
function acNszbVoApi:getPointReward(rIndex,callBack)
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local function requestBackFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.nszb then
                self:updateData(sData.data.nszb)
                if sData.data.nszb.reward then
                	FormatItem2(sData.data.nszb.reward,true,true)
                    end
                if callBack then
                	callBack()
                end
            end
        end
		socketHelper:nszb_getReward(rIndex,requestBackFun)
	end
end


--购买商店物品
function acNszbVoApi:buyShop(sIndex,num,callBack)
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local point = self:getPointNum()
		local function requestBackFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.nszb then
                self:updateData(sData.data.nszb)
                local point2 = self:getPointNum()
                if sData.data.nszb.reward then
                	local reward = FormatItem(sData.data.nszb.reward,nil,true)
                	for k,v in pairs(reward) do
                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                    end
                	if point2 > point then
                		table.insert(reward,1,{num=point2 - point,name=getlocal("ac_nszb_point_name"),pic="acNszb_pointIcon.png"})
                	end
                    G_showRewardTip(reward,true)
                end
                if callBack then
                	callBack()
                end
            end
        end
		socketHelper:nszb_buy(sIndex,num,requestBackFun)
	end
end


--积分兑换奖励展示小面板
function acNszbVoApi:showRewardSDialog(rIndex,layerNum,callBack)
	local itemCfg = self:getRewardCfgByIndex(rIndex)
	if itemCfg then
		local showReward = FormatItem(itemCfg.r,nil,true)
		if showReward then
			local btnStr
			local btnEnabled
	        if self:isHadPointRewardByIndex(rIndex) == true then
				btnStr = getlocal("activity_hadReward")
				btnEnabled = false
			else
				if self:getPointNum() >= itemCfg.needScore then 
					btnStr = getlocal("daily_scene_get")
					btnEnabled = true
				else
					btnStr = getlocal("confirm")
					btnEnabled = true
				end
	        end
			local function getCallBack()
				if callBack then
					callBack()
				end
			end
			local function backFun()
		        if self:getPointNum() >= itemCfg.needScore and self:isHadPointRewardByIndex(rIndex) == false then
		            self:getPointReward(rIndex,getCallBack)
		        end
			end
			require "luascript/script/game/scene/gamedialog/activityAndNote/acNszbRewardSDialog"
			local rewardS=acNszbRewardSDialog:new()
			rewardS:init(getlocal("ac_nszb_reward_detail_title"),"",showReward,itemCfg.needScore,btnStr,backFun,btnEnabled,layerNum)
		end
	end
end

function acNszbVoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_nszb_"..type
    events[oneKey] = {type=2, value = num}
    G_dadian(events)
end

function acNszbVoApi:dispose()
end



