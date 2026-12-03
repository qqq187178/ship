acDlsjlVoApi={
    signTs = 0,
    signDays = 0,
	supplementDays = 0,
}

function acDlsjlVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("dlsjl")
    return self.vo
end

-- function acDlsjlVoApi:updateData(data)
--     local vo = self:getAcVo()
--     vo:updateData(data)
--     activityVoApi:updateShowState(vo)
-- end

function acDlsjlVoApi:initData()
	self.signDays = 0
	self.signTs = 0
	self.supplementDays = 0
	self.bigRewardHadTb = {}
    self.bigRewardHadTb = {}
    self.bigRewardTb = {}
end

function acDlsjlVoApi:canReward()
    local canReward = false
	local vo = self:getAcVo()

	if activityVoApi:isStart(vo) == false then
		do return false end
	end

    canReward = not self:isTodaySign()

	if canReward == false then
        for k, v in pairs(self.vo.acCfg.stepList) do
            local state = self:getBigRewardState(k)
            if state == 2 then
                canReward = true
                break
            end
        end
	end

	return canReward
end

function acDlsjlVoApi:updateData(dlsjl)
    if dlsjl then             --签过到才有liqd数据
        self.signTs = dlsjl[2]--上次签到时间
        self.signDays = dlsjl[1] or 0--已签到天数
        self.supplementDays = dlsjl[3]--已补签天数(与已签到天数不重叠)
        self.bigRewardHadTb = dlsjl[4]
        self.bigRewardTb = dlsjl[5]
    end
end

function acDlsjlVoApi:getBigRewardState(idx)
    -- 状态定义: 1=未完成 2=可领取 3=已领取
    local nk =  G_table_valueByKey(self.bigRewardHadTb,idx)
    if self.bigRewardHadTb and nk then
        return 3,nk -- 已领取状态
    end
    
    local bigCfg = self:getBigRewardCfgByIndex(idx)
    if bigCfg == nil then
        return 1 -- 配置不存在时默认未完成
    end
    
    local totalDays = self:getSignTotalDays()
    if totalDays >= bigCfg.d then
        return 2 -- 可领取状态
    end
    
    return 1 -- 未完成状态
end

function acDlsjlVoApi:getBigRewardPic(idx)
    if self.bigRewardTb and self.bigRewardTb[idx] then
        return FormatItem(self.bigRewardTb[idx],nil,true)[1]
    end
end

function acDlsjlVoApi:getSignState(day)
    -- 状态定义：0 未到时间 1=可签到 2=可补签 3=已签到 
    local currentDay = self:getTodayDayIndex()
    
    -- 已签到判断
    if day <= self.signDays + self.supplementDays then
        return 3
    end
    
    -- 当天未签判断
    if day == currentDay then
        return self:isTodaySign() and 3 or 1
    end
    
    local supplementDays = self:getSupplementDays()
    if day <= currentDay + supplementDays then
        if supplementDays > 0 and day > self.signDays then
            return 2
        end
    end
    
    -- 默认不可操作状态
    return 0
end

function acDlsjlVoApi:checkIfOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acDlsjlVoApi:getAcCfg(key)
    local vo = self:getAcVo()
    if vo and vo.acCfg then
        if key then
            return vo.acCfg[key]
        else
            return vo.acCfg
        end
    end
    return nil
end

function acDlsjlVoApi:getCfgDays()
    local dayList = self:getAcCfg("dayList")
	return SizeOfTable(dayList)
end

function acDlsjlVoApi:getCfgByDay(dayIndex)
	local cfg = self:getAcCfg()
	if cfg and dayIndex > 0 and dayIndex <= SizeOfTable(cfg.dayList) then
		return cfg.dayList[dayIndex]
	end
	return nil
end

function acDlsjlVoApi:getBigRewardNum()
	local cfg = self:getAcCfg()
	if cfg then
        return SizeOfTable(cfg.stepList)
	end
	return 0
end

--配置中获得可以获得大奖的最小天数和最大天数
function acDlsjlVoApi:getDaysCanBigReward()
	local cfg = self:getAcCfg()
	if cfg then
		return cfg.stepList[1].d, cfg.stepList[SizeOfTable(cfg.stepList)].d
	end
	return 0,0
end

function acDlsjlVoApi:getBigRewardCfgByIndex(bigIndex)
	local cfg = self:getAcCfg()
	if cfg and bigIndex > 0 and bigIndex <= SizeOfTable(cfg.stepList) then
        return cfg.stepList[bigIndex]
	end
	return nil
end


function acDlsjlVoApi:getLastTime()
	if self.vo.et and base.serverTime < self.vo.et then
	    local time = self.vo.et - base.serverTime
	    if time >= (3600*24) then
		    return getlocal("signDayNum",{math.floor(time/(3600*24))}).."  "..GetTimeStrForFleetSlot(time%(3600*24))
		end
		return GetTimeStrForFleetSlot(time)
	end
	return 0
end
--总签到天数
function acDlsjlVoApi:getSignTotalDays()
	return self.signDays + self.supplementDays
end

function acDlsjlVoApi:getSignDayPer()
	-- local days = self:getCfgDays()
 --    if days > 0 then
	-- 	return math.min(math.floor(self:getSignTotalDays()/days * 100),100)
	-- end
	-- return 0

	
	local cfg = self:getAcCfg()
	if cfg and cfg.stepList then
		local len = SizeOfTable(cfg.stepList)

		local day = self:getSignTotalDays()
		if day <= cfg.stepList[1].d then
			return 0
		end
		if len > 1 then
			local perSingle = 100 / (len-1)
			local per = 0
			local need = 0
			for i=2,len do
				need = cfg.stepList[i].d
				if day >= need then
					per = per + perSingle
				else
                    per = per +  (perSingle /(need - cfg.stepList[i-1].d)) * (day-cfg.stepList[i-1].d)
				    break
				end
			end
			return per
		end
		return math.min(math.floor(day/cfg.stepList[1].d * 100),100)
	end
	return 0
end

--可补签天数
function acDlsjlVoApi:getSupplementDays()
    local timeDay = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(self.vo.st))/86400) + 1
    local dayList = self:getAcCfg("dayList")
    timeDay = math.min(timeDay,SizeOfTable(dayList))
	return timeDay - self:getTodayDayIndex()
end

function acDlsjlVoApi:getBigRewardCfg(bigIndex)
	if self.bigRewardHadTb and self.bigRewardHadTb[bigIndex] and self.bigRewardHadTb[bigIndex] == 1 then
		return true
	end
	return false
end

function acDlsjlVoApi:checkIfCanGetBigReward(bigIndex)
	local bigCfg = self:getBigRewardCfgByIndex(bigIndex)
	if self:getSignTotalDays() >= bigCfg.d then
		return true
	end
	return false
end

--当天签到第几天
function acDlsjlVoApi:getTodayDayIndex()
	local totalDays = self:getSignTotalDays()
	if self:isTodaySign() == true then
		return totalDays
	end
	return totalDays + 1
end

--当天是否签到
function acDlsjlVoApi:isTodaySign()
	if self.signTs > 0 then
		if G_getWeeTs(self.signTs) == G_getWeeTs(base.serverTime) then
			return true
		end
	end
	return false
end

function acDlsjlVoApi:isCanBigReward()
	local cfg = self:getAcCfg()
	if cfg and cfg.stepList then
		for k,v in pairs(cfg.stepList) do
			if self:getSignTotalDays() >= v.d and self:checkIfGetBigReward(k) == false then
                do return true end
			end 
		end
    end
	return false
end

function acDlsjlVoApi:isDone()
	local totalDay = acDlsjlVoApi:getSignTotalDays()
    local dayList = self:getAcCfg("dayList")
    if totalDay >= SizeOfTable(dayList) then
        return true
    end
    return false
end

function acDlsjlVoApi:getSupplementCost()
	local cfg = self:getAcCfg()
	if cfg and cfg.repairPrice then
		if self.supplementDays+1 <= SizeOfTable(cfg.repairPrice) then
			return cfg.repairPrice[self.supplementDays+1]
		end
		return cfg.repairPrice[SizeOfTable(cfg.repairPrice)]
	end
	return 9999999
end

--累计签到
function acDlsjlVoApi:sign(callback)
	local function onRequestEnd(fn,data)
		local ret,sData =base:checkServerData(data)
        if ret==true and sData then
        	if sData.data then

        		if sData.data.dlsjl then
        			self:updateData(sData.data.dlsjl.sign)
        		end

        	    if sData.data.reward then
	        		local award = FormatItem(sData.data.reward)
	        		for k,v in pairs(award) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
	                G_showRewardTip(award,true)
	            end
            end
            if callback then
            	callback()
            end
        end
    end
    socketHelper:dlsjl_sign(onRequestEnd)
end

--领取累计奖励
function acDlsjlVoApi:getBigReward(bigIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData =base:checkServerData(data)
        if ret==true and sData then
        	if sData.data then
        		if sData.data.dlsjl then
        			self:updateData(sData.data.dlsjl.sign)
        		end

        	    if sData.data.reward then
	        		-- local award = FormatItem(sData.data.reward)
	        		-- for k,v in pairs(award) do
                    --     G_addPlayerAward(v.type,v.key,v.id,v.num)
                    -- end
	                -- G_showRewardTip(award,true)
                    if callback then
                        callback(sData.data.reward)
                    end
	            end
            end
        end
    end
    socketHelper:dlsjl_reward(bigIndex,onRequestEnd)
end

--补签
function acDlsjlVoApi:supplement(callback)
	local costGems = acDlsjlVoApi:getSupplementCost()
	if self:getSupplementDays() > 0 and playerVoApi:getGems() >= costGems then
		local function onRequestEnd(fn,data)
			local ret,sData =base:checkServerData(data)
	        if ret==true and sData then
	        	if sData.data then
	        		playerVoApi:setGems(playerVoApi:getGems()-costGems)
	        		if sData.data.dlsjl then
	        			self:updateData(sData.data.dlsjl.sign)
	        		end

	        	    if sData.data.reward then
		        		local award = FormatItem(sData.data.reward)
		        		for k,v in pairs(award) do
	                        G_addPlayerAward(v.type,v.key,v.id,v.num)
	                    end
		                G_showRewardTip(award,true)
		            end
	            end
	            if callback then
	            	callback()
	            end
	        end
	    end
	    socketHelper:dlsjl_recheck(onRequestEnd)
	end
end

function acDlsjlVoApi:getDayListData()
    local temp1 = {}
    local dayList = self:getAcCfg("dayList")
    local function sortFunc(data)
		local sub = 1
		local idx = 1
		for key, value in ipairs(data) do		--组装成5个一组
			if not temp1[sub] then
				temp1[sub] = {}
			end
            local data = G_clone(value)
            data.index = key
			table.insert(temp1[sub],data)
			idx = idx + 1
			if idx > 5 then
				idx = 1
				sub = sub + 1
			end
		end
	end
	sortFunc(dayList)
	return temp1
end


function acDlsjlVoApi:showRewardSDialog(bigIndex,layerNum,callback)
	require "luascript/script/game/scene/gamedialog/signTotal/signTotalShowRewardDialog"
	local rewardS=signTotalShowRewardDialog:new(bigIndex,callback)
	rewardS:init(layerNum)
	return rewardS
end

-- 签到主界面
function acDlsjlVoApi:showDialog(layerNum)
    -- require "luascript/script/game/scene/gamedialog/signTotal/signTotalDialog"
    -- local nd = signTotalDialog:new()
    -- local tbArr={}
    -- local vd = nd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("signTitle"),true,layerNum);
    -- sceneGame:addChild(vd,layerNum);
end

function acDlsjlVoApi:clear()
    self.signDays = nil
    self.signTs=nil
    self.supplementDays = nil
    self.bigRewardHadTb = nil
    self = nil
end
