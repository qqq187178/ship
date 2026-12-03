acWyhdVoApi={
	
}

function acWyhdVoApi:getAcVo()
	return activityVoApi:getActivityVo("wyhd")
end

function acWyhdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWyhdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acWyhdVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWyhdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWyhdVoApi:canReward()
	return false
end

function acWyhdVoApi:canReward1()
	local vo=self:getAcVo()
	if vo and vo.totalExp and vo.acCfg and vo.lvReGet then
		local curLv = #vo.acCfg.lvRewardList
		for k, v in pairs(vo.acCfg.lvRewardList) do
			if vo.totalExp < v.exp then
				curLv = k - 1
				break
			end
		end
		for i = 1, curLv, 1 do
			if vo.lvReGet[i] == 0 then
				return true
			end
		end
	end
	return false
end

function acWyhdVoApi:canReward2()
	local itemTable = acWyhd2Dialog:getItemListAndRefresh()
	local vo=self:getAcVo()
	local result = true
	for k, v in pairs(itemTable) do
		if vo and v.num1 then
			if bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[1].id) < v.num1 then
				result = false
			end
		end
		if vo and v.num2 then
			if bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[2].id) < v.num2 then
				result = false
			end
		end
		if result == true then
			return true
		end
	end
	return false
end

function acWyhdVoApi:canRewardAll()
	if self:canReward2() == true or self:canReward1() == true or (acWyjzVoApi and acWyjzVoApi:acIsStop() == false and acWyjzVoApi:canReward() == true) or (acJnttVoApi and acJnttVoApi:acIsStop() == false and acJnttVoApi:canReward() == true) or (acSznczflVoApi and acSznczflVoApi:acIsStop() == false and acSznczflVoApi:canReward() == true) or (acZzjx2VoApi and acZzjx2VoApi:acIsStop() == false and acZzjx2VoApi:canReward() == true) or (acPfzmVoApi and acPfzmVoApi:isEnd() == false and acPfzmVoApi:canReward() == true) then
		return true
	end
	return false
end

function acWyhdVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 五一活动Page1
function acWyhdVoApi:showDialog1(layerNum, closeCallFunc)
	local acTitle="activity_wyhd1_title"
	local vo=self:getAcVo()
	if vo and vo.version == 2 then
		acTitle="activity_wyhd1_title_v2"
	elseif vo and vo.version == 3 then
		acTitle="activity_wyhd1_title_v3"
	end
	local openDialog=acWyhd1Dialog:new(closeCallFunc)
	local tabTb = {}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

-- 五一活动Page2
function acWyhdVoApi:showDialog2(layerNum, closeCallFunc)
	local acTitle="activity_wyhd2_title"
	local vo=self:getAcVo()
	if vo and vo.version == 2 then
		acTitle="activity_wyhd2_title_v2"
	end
	if vo and vo.version == 3 then
		acTitle="activity_wyhd2_title_v3"
	end
	local openDialog=acWyhd2Dialog:new(closeCallFunc)
	local tabTb = {}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

--五一活动主动维修(支持多选数量)
function acWyhdVoApi:repair(num,callback,repairCost)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.wyhd then
            	playerVoApi:setGems(playerVoApi:getGems()-repairCost)
	        	self:updateData(sData.data.wyhd)
				if callback then
					callback()
					local vo=self:getAcVo()
				end
	        	if sData.data.wyhd.reward then
	        		FormatItem2(sData.data.wyhd.reward,true,true)
	        	end
	        end
        end
    end
    socketHelper:wyhd_repair(num,getSuccess)
end

--当前可领取阶段奖励是否都已领取完
function acWyhdVoApi:checkIFGetAllLvRe()
	local vo=self:getAcVo()
	if vo and vo.lvReGet then
		local curLv,curExp = self:getCurLvAndExp()
		if curLv > 0 then
			for i=1,curLv do
				if vo.lvReGet[i] and vo.lvReGet[i] == 1 then
				else
					return 0
				end
			end
		end
		return 1
	end
	return -1
end

function acWyhdVoApi:getCurLvAndExp()
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.lvRewardList then
		local curExp = vo.totalExp
		local curLv = 0
		local len = SizeOfTable(vo.acCfg.lvRewardList)
		for i=1,len do
			if curExp >= vo.acCfg.lvRewardList[i].exp then
				curLv = vo.acCfg.lvRewardList[i].lv
			else
				break
			end
		end
		return curLv,curExp
	end
	return 0,0
end

--获取某阶段完成奖励的领取状态 2 已领取  1可领取 0 不可领取
function acWyhdVoApi:getLvReStateByLv(lv)
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		if vo.lvReGet and vo.lvReGet[lv] and vo.lvReGet[lv] == 1 then
			return 2
		end
        local curLv,curExp = self:getCurLvAndExp()
		if curLv >= lv then
			return 1
		end
	end
	return 0
end

--一键领取维修阶段奖励
function acWyhdVoApi:getAllLvReward(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.wyhd then
	        	self:updateData(sData.data.wyhd)
	        	if sData.data.wyhd.reward then
					local rewardItem = {}
					for k, v in pairs(sData.data.wyhd.reward) do --后端wyhd字段会返回空表格 处理一下
						if k == "wyhd" and v == nil then
						else
							rewardItem[k] = v
						end
					end
	        		FormatItem2(rewardItem,true,true)
			    end
			end
        	if callback then
        		callback()
        	end
        end
    end
    socketHelper:wyhd_getAllLvReward(getSuccess)
end

--捐献（1次性全部进行捐献）
function acWyhdVoApi:donate(hadNum,id,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.wyhd then
	        	self:updateData(sData.data.wyhd)
	        	if sData.data.wyhd.reward then
	        		FormatItem2(sData.data.wyhd.reward,true,true)
					bagVoApi:useItemNumId(id,hadNum)
	        	end
	        end
        	if callback then
        		callback()
        	end
        end
    end
    socketHelper:wyhd_donate(getSuccess)
end

--贡献榜
function acWyhdVoApi:getRankData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.wyhd then
	        	self:updateData(sData.data.wyhd)
	        	if sData.data.wyhd.rank then
	        		if callback then
		        		callback(sData.data.wyhd.rank)
		        	end
		        end
	        end
        end
    end
    socketHelper:wyhd_getRank(getSuccess)
end

function acWyhdVoApi:getCheckTb(idx)
	local vo=self:getAcVo()
	if vo and vo.et then
		local cacheKey="ac_wyhd_check"..playerVoApi:getUid()..vo.et
		return CCUserDefault:sharedUserDefault():getIntegerForKey(cacheKey..idx)
	end
	return 0
end

function acWyhdVoApi:setCheckTb(idx,flag)
	local vo=self:getAcVo()
	if vo and vo.et then
		local cacheKey="ac_wyhd_check"..playerVoApi:getUid()..vo.et
		CCUserDefault:sharedUserDefault():setIntegerForKey(cacheKey..idx,flag)
		CCUserDefault:sharedUserDefault():flush()
	end
end

--商店兑换(支持多选兑换数量)
function acWyhdVoApi:exchange(exchangeIndex,exchangeNum,callback)
	local vo=self:getAcVo()
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.wyhd then
	        	self:updateData(sData.data.wyhd)
	        	if sData.data.wyhd.reward then
		        	FormatItem2(sData.data.wyhd.reward,true,true)
					if vo.acCfg.shopList[exchangeIndex].num1 ~= nil then
						bagVoApi:useItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[1].id,exchangeNum*vo.acCfg.shopList[exchangeIndex].num1)
					end
					if vo.acCfg.shopList[exchangeIndex].num2 ~= nil then
						bagVoApi:useItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[2].id,exchangeNum*vo.acCfg.shopList[exchangeIndex].num2)
					end
			    end
			end
        	if callback then
        		callback()
        	end
        end
    end
    socketHelper:wyhd_exchange(exchangeIndex,exchangeNum,getSuccess)
end