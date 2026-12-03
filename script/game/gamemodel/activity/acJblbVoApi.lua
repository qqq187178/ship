acJblbVoApi={
	name="jblb",
	acTb=nil,--活动列表，支持同时开放多个活动
}

function acJblbVoApi:getAllAc()
	return self.acTb
end

function acJblbVoApi:clear()
	self.acTb = nil
end

function acJblbVoApi:getAllAcSize()
	if self.acTb then
		return SizeOfTable(self.acTb)
	end
	return 0
end

function acJblbVoApi:getAcVo(acId)
	if self.acTb and acId then
		for k,v in pairs(self.acTb) do
			if v and v.acId ~= nil and v.acId==tonumber(acId) then
				return v
			end
		end
	end
	return nil
end

function acJblbVoApi:removeVo(acId)
	if self.acTb then --后端没有返回活动数据就表示活动可能结束了
		for k,v in pairs(self.acTb) do
			if v and v.acId == tonumber(acId) then
				table.remove(self.acTb,k)
			end
		end
	end
end

function acJblbVoApi:getTimeStr(acId)
	local str=""
	local vo=self:getAcVo(acId)
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acJblbVoApi:updateData(data)
	if data then
		if self.acTb == nil then
			self.acTb = {}
		end
		for k,v in pairs(data) do
			local acId = tonumber(k)
			local vo = self:getAcVo(acId)
			if vo == nil then
				vo = acJblbVo:new()
	    	    vo:init(self.name.."_"..acId)
				table.insert(self.acTb, vo)
			end
	    	vo:updateData(v)
	    	vo.canRewardFlag = self:checkIfCanReward(vo.acId)
	    	vo.stateChanged = true
		end
	end
end

--刷新某活动数据
function acJblbVoApi:updateOneAcData(data,acId)
	local vo = self:getAcVo(acId)
	if vo then
		if data[tostring(acId)] then
			vo:updateData(data[tostring(acId)])
			vo.canRewardFlag = self:checkIfCanReward(vo.acId)
			vo.stateChanged = true
		else
            self:removeVo(vo.acId)
		end
	end
end

function acJblbVoApi:setRefreshFlag()
	if self.acTb then
		for k,v in pairs(self.acTb) do
			if v and (v.acType == 1 or v.acType == 3) then
				v.refreshFlag = true
				vo.canRewardFlag = self:checkIfCanReward(vo.acId)
				vo.stateChanged = true
			end
		end
	end
end

function acJblbVoApi:canReward(acId)
	return self:checkIfCanReward(acId)
end

function acJblbVoApi:checkIfCanReward(acId)
	local vo = self:getAcVo(acId)
	if vo and activityVoApi:isStart(vo) == true then
		--1 玩家充值指定钻石才可领取  2 玩家消耗指定钻石才可购买  3 直购礼包
		if vo.acType == 1 then
			if vo.rewardList and vo.rewardStatus then
				for k,v in pairs(vo.rewardList) do
					local status = vo.rewardStatus[k]
					if status and status[1] >= v.cost and status[2] == 0 then--充值达到条件且未领取
						return true
					end
				end
			end
		elseif  vo.acType == 2 then
			return false
		elseif vo.acType == 3 then
			if vo.rewardList and vo.rewardStatus then
				for k,v in pairs(vo.rewardList) do
					local status = vo.rewardStatus[k]
					if status and status[1] > 0 and status[2] < status[1] then--充值达到条件且未领取
						return true
					end
				end
			end
		end
	end
	return false
end

--活动是否开放给当前玩家
function acJblbVoApi:checkIsOpened(acId)
	local vo = self:getAcVo(acId)
	if vo then
		if vo.levelLimit and playerVoApi:getPlayerLevel() < vo.levelLimit then
			return false
		end
		if vo.vipLimit and playerVoApi:getVipLevel()< vo.vipLimit then
			return false
		end
		if vo.uidTb then
			local uid=playerVoApi:getUid()
			for k,v in pairs(vo.uidTb) do
				if v and tonumber(v) == uid then
					return true
				end
			end
			return false
		end
        return true
	end
	return false
end

function acJblbVoApi:getVersion(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.version then
		return vo.version
	end
	return 1
end

--活动类型 1 玩家充值指定钻石才可领取  2 玩家消耗指定钻石才可购买  3 ai自动生成，玩家消耗钻石购买
function acJblbVoApi:getAcType(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.acType then
		return vo.acType
	end
	return 1
end

--入口图标和baner图片index
function acJblbVoApi:getEnterIndex(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.enterIcon then
		return vo.enterIcon
	end
	return 1
end

--lbBg显示图片index
function acJblbVoApi:getLbBgIndex(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.lbBg then
		return vo.lbBg
	end
	return 1
end

function acJblbVoApi:getGiftIndex(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.gift then
		return vo.gift
	end
	return 1
end

function acJblbVoApi:getAcTitle(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.acTitle then
		return G_getMsgByLanguage(vo.acTitle)
	end
	return getlocal("ac_jblb_title")
end


function acJblbVoApi:getDescStr(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.acDesc then
		return G_getMsgByLanguage(vo.acDesc)
	end
	return getlocal("ac_jblb_desc")--默认（支持配置）
end

function acJblbVoApi:getRewardCfgSize(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.rewardList then
		return SizeOfTable(vo.rewardList)
	end
	return 0
end

function acJblbVoApi:getRewardItemTbForShow(acId)
	local vo = self:getAcVo(acId)
	if vo and vo.rewardList then
		local showTb = {}
		local flag--可以购买 1可购买 0 售完或已领取  2可领取
		local status
		for k,v in pairs(vo.rewardList) do
			status = vo.rewardStatus[k]
			flag = 1
			if acType == 1 then
	            if status[1] >= v.cost then
	                if status[2] == 0 then--未领取
	                    flag = 2
	                else
	                    flag = 0
	                end
	            else
	                flag = 1
	            end
	        elseif acType == 2 then
	            if v.limit == nil or v.limit == 0 or (v.limit and v.limit > 0 and status[1] < v.limit) then
	                flag = 1
	            else
	                flag = 0
	            end
	        elseif acType == 3 then
	            if status[1] > 0 then--已购买
	                if status[2] < status[1] then--未领取
	                    flag = 2
	                else
	                    flag = 0
	                end
	            else
	                flag = 1
	            end
	        end
			table.insert(showTb,{v.itemIndex,flag})
		end
		if SizeOfTable(showTb) > 1 then
			local function sortFunc(a,b)
	            if a[2] ~= b[2] then
	                return a[2] > b[2]
	            end
	            return a[1]<b[1]
	        end
	        table.sort(showTb,sortFunc)
	    end
	    return showTb
	end
	return {}
end

--奖励配置
function acJblbVoApi:getRewardItemByIndex(acId,itemIndex)
	local acType = acJblbVoApi:getAcType(acId)
	if acType==3 and itemIndex>6 then
		itemIndex=itemIndex-6
	end
	local vo = self:getAcVo(acId)
	if vo and vo.rewardList and vo.rewardList[itemIndex] then
		return vo.rewardList[itemIndex]
	end
	return nil
end

--奖励领取/购买状态 {直购:购买次数 钻石购买:购买次数 累充:累计充值钻石数,直购:领取次数 钻石购买:没用 累充:领取次数}
function acJblbVoApi:getRewardStatusByIndex(acId,itemIndex)
	local acType = acJblbVoApi:getAcType(acId)
	if acType==3 and itemIndex>6 then
		itemIndex=itemIndex-6
	end
	local vo = self:getAcVo(acId)
	if vo and vo.rewardStatus and vo.rewardStatus[itemIndex] then
		return vo.rewardStatus[itemIndex]
	end
	return {0,0}
end


function acJblbVoApi:getAcData(acId,callback)
	local vo = self:getAcVo(acId)
	if vo and activityVoApi:isStart(vo) == true then
		if self:checkIsOpened(acId) == true then
			local function refreshSuccess(fn,data)
				local ret,sData=base:checkServerData(data)
				G_cancleLoginLoading()
		        if ret==true then
		        	if sData and sData.data and sData.data.jblb then
		        		self:updateOneAcData(sData.data.jblb,acId)
				    end
				    if callback ~= nil then
			        	callback()
			        end
			    elseif sData.ret == -1977 then
			    	self:removeVo(vo.acId)
		        end
		    end
		    G_showLoginLoading()
		    socketHelper:jblb_refreshData(acId,refreshSuccess)
		end
	end
end

--购买 acId活动id  itemIndex配置Index callback回调
function acJblbVoApi:buyGift(acId,itemIndex,itemNum,callback)
	if itemNum == nil then
		itemNum = 1
	end
	local vo = self:getAcVo(acId)
	if vo and activityVoApi:isStart(vo) == true then 
		if self:checkIsOpened(acId) == true then
			local item = acJblbVoApi:getRewardItemByIndex(acId,itemIndex)--奖励配置
		    if item then
		    	local needGemsNum = item.cost
				local function getSuccess(fn,data)
					local ret,sData=base:checkServerData(data)
					G_cancleLoginLoading()
			        if ret==true then
			        	if sData and sData.data then
			        		playerVoApi:setGems(playerVoApi:getGems()-needGemsNum)
			        	    if sData.data.jblb then
						        self:updateOneAcData(sData.data.jblb,acId)
						    end
					        if sData.data.reward then
					        	FormatItem2(sData.data.reward,true,true)
					        end
					        self:daDian(acId,"buy",itemIndex,1)
					        if item.limit and item.limit > 0 then
						        local status = self:getRewardStatusByIndex(acId,itemIndex)
						        if status[1] == item.limit then
						        	self:daDian(acId,"buyMax",itemIndex,1)
						        end
						    end
					    end
					    if callback ~= nil then
				        	callback()
				        end
				    elseif sData.ret == -1977 then
				    	self:removeVo(vo.acId)
			        end
			    end
			    G_showLoginLoading()
			    socketHelper:jblb_getGift(acId,itemIndex,itemNum,getSuccess)
			end
		end
	end
end

--领取 acId活动id  itemIndex配置Index callback回调
function acJblbVoApi:getReward(acId,itemIndex,callback)
	local vo = self:getAcVo(acId)
	if vo and activityVoApi:isStart(vo) == true then 
		if self:checkIsOpened(acId) == true then
			local function getSuccess(fn,data)
				local ret,sData=base:checkServerData(data)
				G_cancleLoginLoading()
		        if ret==true then
		        	if sData and sData.data then
		        	    if sData.data.jblb then
					        self:updateOneAcData(sData.data.jblb,acId)
					    end
				        if sData.data.reward then
				        	FormatItem2(sData.data.reward,true,true)
				        end
				        self:daDian(acId,"get",itemIndex,1)
				    end
				    if callback ~= nil then
			        	callback()
			        end
			    elseif sData.ret == -1977 then
			    	self:removeVo(vo.acId)
		        end
		    end
		    G_showLoginLoading()
		    socketHelper:jblb_getGift(acId,itemIndex,nil,getSuccess)
		end
	end
end

function acJblbVoApi:daDian(acId,type,itemIndex,num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_jblb_"..acId.."_"..type.."_"..itemIndex
    events[oneKey] = {type=2, value=num}
    G_dadian(events)
end

function acJblbVoApi:dispose()
end