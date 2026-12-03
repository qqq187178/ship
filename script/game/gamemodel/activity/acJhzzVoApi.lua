acJhzzVoApi ={}

function  acJhzzVoApi:getAcVo( )
	return activityVoApi:getActivityVo("jhzz")
end

function acJhzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJhzzVoApi:canReward()
	local otherData,maxNums = acJhzzVoApi:getRecGiftTbNoName()
	if self:getFirstRecTime() ==0 or maxNums >0 then
		return true
	end
	local acVo = self:getAcVo()
	if  base.serverTime > acVo.acEt -86400 then
		local rankList = acJhzzVoApi:getRankList()
        local listNum = SizeOfTable(rankList)
        local myUid = playerVoApi:getUid()
        for i=1,listNum do
            if rankList[i][1]==myUid then
                return true
            end
        end
	end
	return false
end

function acJhzzVoApi:getRewardTb( )
	local vo = self:getAcVo()
	if vo and vo.reward then
		return vo.reward,vo.rewardIdxBigTb
	end
	return nil
end

function acJhzzVoApi:getShopByIdIdx(idIdx)
	local shopRewardTb= self:getShopTb( )
	for k,v in pairs(shopRewardTb) do
			if idIdx ==k then
				local unAwardTb = v["reward"]
				award =FormatItem(unAwardTb,false)[1]
				print("award---->",award.name)
				return award
			end
	end
end

function acJhzzVoApi:getUseUpLoveGems(id)---返回接收礼物所需的爱心值
	local vo = self:getAcVo()
	-- print("in ---->getUseUpLoveGems----id>",id)
	for k,v in pairs(vo.reward) do
		for i,j in pairs(v) do
			if id ==vo.rewardIdxBigTb[k][i] then
				return j["l"],FormatItem(j["r"],false)[1]
			end
		end
	end
	print(" error in Use up~~~~~")
	return nil
end

function acJhzzVoApi:getUseUpLoveGemsNoName(idx)
	local vo = self:getAcVo()
	local giftNoNameTb = acJhzzVoApi:getRecGiftTbNoName()
	local formatAwardTb = {}
	local giftAllUseUp = 0
	local curIdx = 1

	for k,v in pairs(giftNoNameTb) do
		if curIdx ==idx then
			for i,j in pairs(vo.reward) do
				for o,p in pairs(j) do
					if o ==k then
						formatAwardTb =FormatItem(p["r"],false)[1]
						giftAllUseUp =p["l"]*v
						return formatAwardTb,giftAllUseUp,v
					end
				end
			end
		end
		curIdx =curIdx+1
	end
end

function acJhzzVoApi:getChooseReward()
	local vo = self:getAcVo()
	if vo and vo.chooseReward then
		return vo.chooseReward
	end
	return{}
end
function acJhzzVoApi:setChooseReward(chooseReward)
	local vo = self:getAcVo()
	if vo and chooseReward then
		vo.chooseReward =chooseReward
	else
		vo.chooseReward ={}
	end
end

function acJhzzVoApi:getChooseRewardIdx()
	local vo = self:getAcVo()
	if vo and vo.chooseRewardIdx then
		return vo.chooseRewardIdx
	end
	return{}
end
function acJhzzVoApi:setChooseRewardIdx(chooseRewardIdx)
	local vo = self:getAcVo()
	if vo and chooseRewardIdx then
		vo.chooseRewardIdx =chooseRewardIdx
	else
		vo.chooseRewardIdx =0
	end
end
function acJhzzVoApi:getWhiSid(giftIdx,rewardIdx)
	local vo = self:getAcVo()
	if vo and vo.rewardIdxBigTb then
		return  vo.rewardIdxBigTb[giftIdx][rewardIdx]
	end
	return nil
end

function acJhzzVoApi:getWhiRewardTb(rewardIdx)
	-- self:setChooseRewardIdx(rewardIdx)
	local rewardTb,rewardIdxBigTb = self:getRewardTb()
	local sendGiftTimesTb = self:getSendGiftTimesTb()
	local rewardFTb = {}
	local lostGemsTbTop = {}
	local inMyGiftTimesTb = {}
	local nums = 0
	for k,v in pairs(rewardTb[rewardIdx]) do
		
		local Iidx = rewardIdxBigTb[rewardIdx][k]
		-- print("k----Iidx--->",k,Iidx)
		local singleReward = FormatItem(v["r"],false)
		local lostGems = v.s
		local curLost = nil
		table.insert(rewardFTb,singleReward[1])
		table.insert(lostGemsTbTop,lostGems)
		if sendGiftTimesTb[Iidx] ==nil then
			curLost=0
		else
			curLost =sendGiftTimesTb[Iidx]
		end
		table.insert(inMyGiftTimesTb,curLost)
		nums = nums+1
	end
	return rewardFTb,nums,lostGemsTbTop,inMyGiftTimesTb
end

function acJhzzVoApi:setWhiPayTb(needTbIdx,needSelectTbIdx)
	local needTb = self:getRewardTb()
	local vo = self:getAcVo()
	if vo and needTbIdx and needSelectTbIdx then
		local allIdx = SizeOfTable(needTb[needTbIdx])+1
		for k,v in pairs(needTb[needTbIdx]) do
			-- print("v.index------>",v.index,allIdx,needSelectTbIdx,allIdx-needSelectTbIdx)
			if allIdx-needSelectTbIdx == tonumber(v.index) then
				-- print("vo.singleGiftAllData.index---->",vo.singleGiftAllData.index,v.index)
				vo.singleGiftAllData = v
			end
		end
	else
		vo.singleGiftAllData ={}
	end
end
function acJhzzVoApi:getWhiPayTb( )
	local vo = self:getAcVo()
	if vo and vo.singleGiftAllData then
		return vo.singleGiftAllData
	end
	return {}
end
function acJhzzVoApi:setSelectIdx(selectIconIdx)
	local vo = self:getAcVo()
	if vo and selectIconIdx then
		vo.selectIconIdx =selectIconIdx
	else
		vo.selectIconIdx =0
	end
end
function acJhzzVoApi:getSelectIdx()
	local vo = self:getAcVo()
	if vo and vo.selectIconIdx then
		return vo.selectIconIdx
	end
	return 0
end

function acJhzzVoApi:setSelectTb(selectTb)
	local vo = self:getAcVo()
	if vo and selectTb then
		vo.selectTb =selectTb
	else
		vo.selectTb ={}
	end
end
function acJhzzVoApi:getSelectTb()
	local vo = self:getAcVo()
	if vo and vo.selectTb then
		return vo.selectTb
	end
	return {}
end

function acJhzzVoApi:setClickTag(clickTag)
	local vo = self:getAcVo()
	if vo and clickTag then
		vo.clickTag =clickTag
	else
		vo.clickTag =0
	end
end
function acJhzzVoApi:getClickTag()
	local vo = self:getAcVo()
	if vo and vo.clickTag then
		return vo.clickTag
	end
	return 0
end

function acJhzzVoApi:setFriendTb(friendTb)
	local temp = {}
	local vo = self:getAcVo()
	for k,v in pairs(friendTb) do
		if tonumber(v.level) >= vo.acCfg.levelLimit then
			table.insert(temp,v)
		end
	end
	if vo and temp then
		vo.friendTb =temp
	else
		vo.friendTb ={}
	end
end
function acJhzzVoApi:getFriendTb()
	local vo = self:getAcVo()
	if vo and vo.friendTb then
		return vo.friendTb
	end
	return {}
end

function acJhzzVoApi:setRecId(recId)
	local vo = self:getAcVo()
	if vo and recId then
		vo.recId =recId
	else
		vo.recId =nil
	end
end
function acJhzzVoApi:getRecId()
	local vo = self:getAcVo()
	if vo and vo.recId then
		return vo.recId
	end
	return nil
end

function acJhzzVoApi:setTuid(tuid)
	local vo = self:getAcVo()
	if vo and tuid then
		vo.tuid =tuid
	else
		vo.tuid =nil
	end
end
function acJhzzVoApi:getTuid()
	local vo = self:getAcVo()
	if vo and vo.tuid then
		return vo.tuid
	end
	return nil
end

function acJhzzVoApi:setExpendLoveGems(expendLoveGems)
	local vo = self:getAcVo()
	if vo and expendLoveGems then
		vo.expendLoveGems =expendLoveGems
	else
		vo.expendLoveGems =nil
	end
end
function acJhzzVoApi:getExpendLoveGems()
	local vo = self:getAcVo()
	if vo and vo.expendLoveGems then
		return vo.expendLoveGems
	end
	return 0
end
function acJhzzVoApi:setRecNeedLoves(recNeedLoves)--接收某一个礼物所需要的爱心值
	local vo = self:getAcVo()
	if vo and recNeedLoves then
		vo.recNeedLoves =recNeedLoves
	else
		vo.recNeedLoves =nil
	end
end
function acJhzzVoApi:getRecNeedLoves()
	local vo = self:getAcVo()
	if vo and vo.recNeedLoves then
		return vo.recNeedLoves
	end
	return nil
end

function acJhzzVoApi:setSureFriend(SureFriend,idx)
	local vo = self:getAcVo()
	if vo and SureFriend then
		vo.SureFriend =SureFriend
		self:setTuid(SureFriend.uid)
	else
		vo.SureFriend ={}
	end
end
function acJhzzVoApi:getSureFriend()
	local vo = self:getAcVo()
	if vo and vo.SureFriend then
		return vo.SureFriend
	end
	return {}
end
function acJhzzVoApi:getRankReward()
	local vo = self:getAcVo()
	local rankRewardAllIdx = {}
	--G_dayin(vo.rankReward)
	if vo and vo.rankReward then
		for k,v in pairs(vo.rankReward) do
			local award = FormatItem(v.reward,false)[1]
			local pm = nil
			local awardShow = award.name.."x"..award.num
			if v.range[1] ==v.range[2] then
				pm =getlocal("activity_cuikulaxiu_rankToReward",{v.range[1],awardShow})
			else
				pm =getlocal("activity_cuikulaxiu_rankTorankReward",{v.range[1],v.range[2],awardShow})
			end
			table.insert(rankRewardAllIdx,pm)
		end
		return vo.rankReward,SizeOfTable(rankRewardAllIdx),rankRewardAllIdx
	end
	return {}
end

function acJhzzVoApi:setSendGiftTimesTb(sendGiftTimesTb)
	local vo = self:getAcVo()
	if vo and sendGiftTimesTb then
		vo.sendGiftTimesTb =sendGiftTimesTb
	else
		vo.sendGiftTimesTb ={}
	end
end
function acJhzzVoApi:getSendGiftTimesTb()
	local vo = self:getAcVo()
	if vo and vo.sendGiftTimesTb then
		return vo.sendGiftTimesTb
	end
	return {}
end

function acJhzzVoApi:setLoveGems(loveGems)--慷慨值==爱心值
	local vo = self:getAcVo()
	if vo and loveGems then
		vo.loveGems =loveGems
	else
		vo.loveGems =0
	end
end
function acJhzzVoApi:getLoveGems()
	local vo = self:getAcVo()
	if vo and vo.loveGems then
		return vo.loveGems
	end
	return 0
end

function acJhzzVoApi:setSendAllTimes(sendAllTimes)
	local vo = self:getAcVo()
	if vo and sendAllTimes then
		vo.sendAllTimes =sendAllTimes
	else
		vo.sendAllTimes =0
	end
end
function acJhzzVoApi:getSendAllTimes()
	local vo = self:getAcVo()
	if vo and vo.sendAllTimes then
		return vo.sendAllTimes
	end
	return 0
end

function acJhzzVoApi:setChoosePayType(choosePayType)--1  是 用物品抵扣   =0是 用金币代替  3 什么都不是
	local vo = self:getAcVo()
	if vo and choosePayType then
		vo.choosePayType =choosePayType
	else
		vo.choosePayType =3
	end
end
function acJhzzVoApi:getChoosePayType()
	local vo = self:getAcVo()
	if vo and vo.choosePayType then
		return vo.choosePayType
	end
	return 3
end


function acJhzzVoApi:setRecGiftTb(recGiftTb)--有 人名的
	local vo = self:getAcVo()
	if vo and recGiftTb then
		vo.recGiftTb =recGiftTb
	else
		vo.recGiftTb ={}
	end
end
function acJhzzVoApi:getRecGiftTb()
	local vo = self:getAcVo()
	if vo and vo.recGiftTb then
		return vo.recGiftTb
	end
	return {}
end

function acJhzzVoApi:setRewardHas(rewardedhas)--有 人名的
	local vo = self:getAcVo()
	if vo and rewardedhas then
		vo.rewardedhas =rewardedhas
	end
end
function acJhzzVoApi:getRewardHas()
	local vo = self:getAcVo()
	if vo and vo.rewardedhas then
		return vo.rewardedhas
	end
	return nil
end



function acJhzzVoApi:setRecGiftTbNoName(recGiftTbNoName)
	local vo = self:getAcVo()
	if vo and recGiftTbNoName then
		vo.recGiftTbNoName =recGiftTbNoName
	else
		vo.recGiftTbNoName ={}
	end
end
function acJhzzVoApi:getRecGiftTbNoName()
	local vo = self:getAcVo()
	if vo and vo.recGiftTbNoName then
		local giftMaxNum = 0
		for k,v in pairs(vo.recGiftTbNoName) do
			giftMaxNum =giftMaxNum+v
		end
		return vo.recGiftTbNoName,giftMaxNum
	end
	return {}
end

function acJhzzVoApi:getGAndListInTb( )
	-- print("SizeOfTable(vo.gAndListInTb)----->",SizeOfTable(vo.gAndListInTb))
	local vo = self:getAcVo()
	if vo and vo.gAndListInTb and SizeOfTable(vo.gAndListInTb)>0 then
		return vo.gAndListInTb
	end
end

function acJhzzVoApi:setGAndListInTb()--整合g 和list
	local recGiftTbNoName = self:getRecGiftTbNoName()
	local recGiftTb = self:getRecGiftTb()
	local vo = self:getAcVo()
	local noNameTb = {}
	local sortTb = {}
	if vo.gAndListInTb and SizeOfTable(vo.gAndListInTb)>0 then
		vo.gAndListInTb ={}
	end
	if vo and vo.gAndListInTb then
		for k,v in pairs(recGiftTbNoName) do
			table.insert(noNameTb,tonumber(RemoveFirstChar(k)))
		end
		local function sortAsc(a, b)
			return a<b
	    end
		table.sort(noNameTb,sortAsc)

		for k,v in pairs(noNameTb) do
			for m,n in pairs(recGiftTb) do
				-- print("n[1]----v",n[1],v)
				if n[1] =="i"..v then
					local index = m
					table.insert(n,index)
					table.insert(vo.gAndListInTb,n)
				end
			end
		end
	end
end

-- function acJhzzVoApi:setIidx( )
-- 	local vo = self:getAcVo()
-- 	if vo and vo.rewardIdxBigTb and vo.iMax then
-- 		local outNums = SizeOfTable(vo.rewardIdxBigTb)
-- 		for k,v in pairs(vo.rewardIdxBigTb[outNums]) do
-- 			print("--------->",tonumber(RemoveFirstChar(v)),vo.iMax,outNums)
-- 			if tonumber(RemoveFirstChar(v))>vo.iMax then
-- 				vo.iMax =tonumber(RemoveFirstChar(v))
-- 			end
-- 		end
-- 	end
-- end

function acJhzzVoApi:setIsNewData(isTrue)--
	local vo = self:getAcVo()
	if vo then
		vo.isNewData =isTrue
	end
end
function acJhzzVoApi:getIsNewData()
	local vo = self:getAcVo()
	return vo.isNewData
end

function acJhzzVoApi:setRefrInSmallDia(refrInSmallDia)--
	local vo = self:getAcVo()
	if vo then
		vo.refrInSmallDia =refrInSmallDia
	end
end
function acJhzzVoApi:getRefrInSmallDia()
	local vo = self:getAcVo()
	return vo.refrInSmallDia
end



function acJhzzVoApi:getMaxPage()
	local otherData,giftMaxNum = self:getRecGiftTbNoName()
	local recList = acJhzzVoApi:getRecGiftTb()
    giftMaxNum = SizeOfTable(recList)
	local pagenum =nil
	if self:getFirstRecTime() ==0 then
		giftMaxNum =giftMaxNum+1
		pagenum = math.ceil(giftMaxNum/11)
	else
		pagenum = math.ceil(giftMaxNum/10)
	end
	return pagenum
end


function acJhzzVoApi:setFirstRecTime(firstT)--第一次领奖标识
	local vo = self:getAcVo()
	if vo and firstT then
		vo.firstT =firstT
	else
		vo.firstT =0
	end
end
function acJhzzVoApi:getFirstRecTime()
	local vo = self:getAcVo()
	if vo and vo.firstT then
		return vo.firstT
	end
	return 0
end

function acJhzzVoApi:setCostType(costType)--消耗类型 只给 配件使用
	local vo = self:getAcVo()
	if vo and costType then
		vo.costType =costType
	else
		vo.costType ="0"
	end
end
function acJhzzVoApi:getCostType()
	local vo = self:getAcVo()
	if vo and vo.costType then
		return vo.costType
	end
	return {}
end

function acJhzzVoApi:setBuyedTimeTb(buy)--购买记录TB
	local vo = self:getAcVo()
	if vo and buy then
		vo.buy =buy
	else
		vo.buy ={}
	end
end

-- 是否是领奖时间
function acJhzzVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acJhzzVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end

function acJhzzVoApi:getBuyedTimeTb()
	local vo = self:getAcVo()
	if vo and vo.buy then
		return vo.buy
	end
	return {}
end

function acJhzzVoApi:setFirstreward(firstreward)--购买记录TB
	local vo = self:getAcVo()
	if vo and firstreward then
		vo.firstreward =firstreward
	else
		vo.firstreward ={}
	end
end
function acJhzzVoApi:getFirstreward()
	local vo = self:getAcVo()
	if vo and vo.acCfg.firstreward then
		return FormatItem(vo.acCfg.firstreward,false)[1]
	end
	return {}
end
function acJhzzVoApi:setCurBuyId(curBuyId)--当前购买商品的id
	local vo = self:getAcVo()
	if vo and curBuyId then
		vo.curBuyId =curBuyId
	else
		vo.curBuyId =nil
	end
end
function acJhzzVoApi:getCurBuyId()
	local vo = self:getAcVo()
	if vo and vo.curBuyId then
		return vo.curcurBuyId
	end
	return nil
end

function acJhzzVoApi:setRankList(rankList)--当前购买商品的id
	local vo = self:getAcVo()
	if vo and rankList then
		vo.rankList =rankList
	else
		vo.rankList ={}
	end
end
function acJhzzVoApi:getRankList()
	local vo = self:getAcVo()
	if vo and vo.rankList then
		return vo.rankList
	end
	return nil
end


function acJhzzVoApi:getShopTb( )--商店
	local vo = self:getAcVo()
	if vo and vo.shop then
		return vo.shop
	end
	return {}
end

function acJhzzVoApi:getTopSendTime( )
	local num = 0
	local vo = self:getAcVo()
	if vo and vo.acCfg.daysend then
		num = num + vo.acCfg.daysend
	end
	if vo and vo.addlimit then
		num = num + vo.addlimit
	end
	return num
end

function acJhzzVoApi:getRankPoint( )
	local vo = self:getAcVo()
	if vo and vo.acCfg.rankPoint then
		return vo.acCfg.rankPoint
	end
end

function acJhzzVoApi:setlastTime(lastTime)
	local vo = self:getAcVo()
	if vo and lastTime then
		vo.lastTime =lastTime
	end
end
function acJhzzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end
function acJhzzVoApi:setCurrType( isCurr)
	local vo = self:getAcVo()

	if vo  then
		vo.isCurr =isCurr
	end
end
function acJhzzVoApi:getCurrType()
	local acVo = self:getAcVo()
	return acVo.isCurr
end
function acJhzzVoApi:setCurrTime( currTime)
	local vo = self:getAcVo()
	if vo and currTime then
		vo.currTime =currTime
	end
end
function acJhzzVoApi:getCurrTime()
	local acVo = self:getAcVo()
	if acVo and acVo.currTime then
		return acVo.currTime
	end
	return nil
end
function acJhzzVoApi:getConditiongems( )
	local vo = self:getAcVo()
	if vo and vo.acCfg.conditiongems then
		return vo.acCfg.conditiongems 
	end
end
function acJhzzVoApi:isRefreshAllServerData( )--------------
	local currTime = self:getCurrTime()
	local isCurr = self:getCurrType()
	-- print("isCurr---currTime---->",isCurr)
	if isCurr ==false then
		if currTime+300 < base.serverTime then
			self:setCurrType(true)
			return true
		else
			return false
		end
	end
end

function acJhzzVoApi:getRewardTimeStr( )
	local vo  = self:getAcVo()
	local reTimeStr = activityVoApi:getActivityRewardTimeStr(vo.acEt-86400,60,86400)
	return reTimeStr
end

function acJhzzVoApi:getAllGiftToChat(noNeedFirst)--you_get_title
    local recGiftTb= acJhzzVoApi:getGAndListInTb( )
    local recGiftTbNoName = acJhzzVoApi:getRecGiftTbNoName()
    local rewardTb,rewardIdxBigTb = acJhzzVoApi:getRewardTb()
    local showTb = {}
    local singleTb = {}
        for k,v in pairs(recGiftTbNoName) do
            for m,n in pairs(rewardTb) do
                for i,j in pairs(n) do
                    if rewardIdxBigTb[m][i] ==k then
                         singleTb =FormatItem(j["r"],false)[1]
                         singleTb.num =singleTb.num*v
                         -- print("singleTb.name--->",singleTb.name)
                         table.insert(showTb,singleTb)
                     end
                end
            end
        end
        if self:getFirstRecTime() ==0 and noNeedFirst ==nil then
        	local formatRewardTb =self:getFirstreward()
        	table.insert(showTb,formatRewardTb)
        end
        return showTb
end

function acJhzzVoApi:getDailyGiftProp()
	local vo = self:getAcVo()
    return FormatItem(vo.acCfg.activeProp,nil,true)[1]
end

function acJhzzVoApi:getProNum(key)
    local vo = self:getAcVo()
    if vo and vo[key] then
        return vo[key]
    else
        return 0
    end
end

function acJhzzVoApi:requestUseItem(num,callBack)
    local function jhzzUseItemCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jhzz then
            self:updateData(sData.data.jhzz)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:jhzz_useItem(num,jhzzUseItemCallBack)
end

