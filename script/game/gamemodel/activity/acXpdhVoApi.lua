acXpdhVoApi={
	name="xpdh",
}

function acXpdhVoApi:getAcVo()
	return activityVoApi:getActivityVo("xpdh")
end

function acXpdhVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
	vo.stateChanged = true
end

function acXpdhVoApi:getVersion()
	local vo = self:getAcVo()
	local idx = 1
	if vo and vo.cfgIdx then
		idx = vo.cfgIdx 
	end
	if vo and vo.version  then
		return vo.version,idx
	end
	return 1
end

function acXpdhVoApi:getTypes()
	local vo=self:getAcVo()
	return vo.acCfg.types
end

function acXpdhVoApi:getGemMaxNum()
	local vo=self:getAcVo()
	return vo.acCfg.max
end

--获得可分解配置
function acXpdhVoApi:getResolveListCfg()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		return vo.acCfg.resolveList
	end
end

function acXpdhVoApi:getResolveListCfgForShow()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local cfg =  vo.acCfg.resolveList
		local showList = {}
		local rewardItem
		local hadNum
		local num
		for i=1,SizeOfTable(cfg) do
			rewardItem = FormatItem(cfg[i].r)[1]
	        if self:getTypes() == 2 then
	            hadNum = alienTechVoApi:getAlienResByType(rewardItem.key)
	        else
	            hadNum = bagVoApi:getItemNumId(rewardItem.id)
	        end
			num = acXpdhVoApi:getResolveTimesById(cfg[i].index)

			showList[i] = cfg[i]
			if true then--有分解次数 num < cfg[i].count
				if hadNum >= rewardItem.num then--有可分解道具
					showList[i].index2 = 2
				else
                    showList[i].index2 = 1
				end
			else
				showList[i].index2 = 0
			end
		end
		local function sortFunc(a,b)
            if a and b then
            	if a.index2 == b.index2 then
	                return a.index<b.index
	            end
	            return a.index2 > b.index2
            end
        end
        table.sort(showList,sortFunc)
        return showList
	end
	return nil
end

--获得可合成配置
function acXpdhVoApi:getExchangeListCfg()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		return vo.acCfg.exchangeList
	end
	return {}
end

function acXpdhVoApi:getExchangeListCfgForShow()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local cfg =  vo.acCfg.exchangeList
		local showList = {}
		local num
		local spItem = self:getSpecialPropCfg()
		local pNum=bagVoApi:getItemNumId(spItem.id)
		for i=1,SizeOfTable(cfg) do
			num = acXpdhVoApi:getExchangeTimesById(cfg[i].index)
			showList[i] = cfg[i]
			if num < cfg[i].count then--合成次数
				if pNum and pNum>=cfg[i].num then--有可合成道具
					showList[i].index2 = 2
				else
                    showList[i].index2 = 1
				end
			else
				showList[i].index2 = 0
			end
		end
		local function sortFunc(a,b)
            if a and b then
            	if a.index2 == b.index2 then
	                return a.index<b.index
	            end
	            return a.index2 > b.index2
            end
        end
        table.sort(showList,sortFunc)
        return showList
	end
	return nil
end



function acXpdhVoApi:getSpecialPropCfg()
	local vo=self:getAcVo()
	if vo then
		return FormatItem(vo.acCfg.specialProp)[1]
	end
	return nil
end

function acXpdhVoApi:getResolveTimesById(cfgIndex)
	local vo=self:getAcVo()
	if vo.resolveTb and vo.resolveTb[cfgIndex] then
		return tonumber(vo.resolveTb[cfgIndex])
	end
	return 0
end

function acXpdhVoApi:getExchangeTimesById(cfgIndex)
	local vo=self:getAcVo()
	if vo.exchangeTb and vo.exchangeTb[cfgIndex] then
		return tonumber(vo.exchangeTb[cfgIndex])
	end
	return 0
end


function acXpdhVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.acCfg and activityVoApi:isStart(vo) == true then
		local num,re
		local num2
		re = FormatItem(vo.acCfg.specialProp)[1]
		if re then
			num2 = bagVoApi:getItemNumId(re.id)
		    if num2 > 0 then
				for k,v in pairs(vo.acCfg.exchangeList) do
					if v then
						local flag = self:getCheckTb(v.index)
					    if flag and flag == 0 and num2 >= v.num then--可合成
							if v.count and v.count > 0 then
								if vo.exchangeTb and vo.exchangeTb[v.index] then
									num = tonumber(vo.exchangeTb[v.index])
								else
									num = 0
								end
								if num < v.count then
									do return true end
								end
							else
								do return true end
							end
						end
					end
				end
			end
		end

		for k,v in pairs(vo.acCfg.resolveList) do
			re = FormatItem(v.r)[1]
			if re then
				if self:getTypes() == 2 then
					num2 = alienTechVoApi:getAlienResByType(re.key)
				else
					num2 = bagVoApi:getItemNumId(re.id)
				end
				if num2 >= re.num then--可分解
					if v.count and v.count > 0 then
						if vo.resolveTb and vo.resolveTb[v.index] then
							num = tonumber(vo.resolveTb[v.index])
						else
							num = 0
						end
						if num < v.count then
							do return true end
						end
					else
						do return true end
					end
				end
			end
		end
	end
    return false
end


-- 重新获取数据
function acXpdhVoApi:refreshData(callBack)
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local function requestBackFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xpdh then
                self:updateData(sData.data.xpdh)
                if callBack then
                	callBack()
                end
            end
        end
		socketHelper:xpdh_refresh(requestBackFun)
	end
end

function acXpdhVoApi:getCheckTb(idx)
	local vo=self:getAcVo()
	if vo and vo.et then
		local cacheKey="ac_xpdh_check"..playerVoApi:getUid()..vo.et
		return CCUserDefault:sharedUserDefault():getIntegerForKey(cacheKey..idx)
	end
	return 0
end

function acXpdhVoApi:setCheckTb(idx,flag)
	local vo=self:getAcVo()
	if vo and vo.et then
		local cacheKey="ac_xpdh_check"..playerVoApi:getUid()..vo.et
		CCUserDefault:sharedUserDefault():setIntegerForKey(cacheKey..idx,flag)
	end
end


