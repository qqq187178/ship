signTotalVoApi={
    showSwitch = 0,
    cfgType = nil,
    signStartTs = nil,
    signEndTs = nil,

    signDays = nil,
    signTs=nil,
    supplementDays = nil,
    bigRewardHadTb = nil,
    isCompensate = nil,
    heFuCompensate = nil,
    beforeHeFuCfg = nil,
    beforeHeFuSignStartTs = nil,
    require "luascript/script/config/gameconfig/ljqdCfg",
}

function signTotalVoApi:initData()
	self.signDays = 0
	self.signTs = 0
	self.supplementDays = 0
	self.bigRewardHadTb = {}

	self.isCompensate = 0
	self.heFuCompensate = 0
	self.beforeHeFuCfg = nil
	self.beforeHeFuSignStartTs = nil
end

function signTotalVoApi:updateData(ljqd)
    if ljqd then--签过到才有liqd数据
        self.signTs = ljqd[2]--上次签到时间

        --合服前的签到开始时间，没有合服时等于签到开始时间，合服后等于合服前原服的签到开始时间
        --ljqd[8] < self.signStartTs 代表合服了,玩家数据需要重置
        self.beforeHeFuSignStartTs = ljqd[8]

        if self.signTs >= self.signStartTs then
            if self.beforeHeFuSignStartTs == nil or math.abs(self.beforeHeFuSignStartTs-self.signStartTs) == 3600 or self.beforeHeFuSignStartTs >= self.signStartTs then
	        	self.signDays = ljqd[1]--已签到天数
		        self.supplementDays = ljqd[3]--已补签天数(与已签到天数不重叠)
		        self.bigRewardHadTb = ljqd[4]--已领取累计签到奖励个数(只能从前往后签)
		    else
		    	self.signTs = 0
		    end
	    end
        self.isCompensate = ljqd[5]--老签到补偿 0未领取 1领取
        self.heFuCompensate = ljqd[6]--合服补偿领取次数(低于合服次数则需要弹合服补偿提示)
        self.beforeHeFuCfg = ljqd[7]--合服前的签到配置(用于发合服补偿)
    end
end

function signTotalVoApi:updateSwitch(signswitch)
	-- {"mergeNum":0,"cfg":1,"signTime":2004364800,"mergeTs":0,"show":1,"timezone":8}
	if signswitch then
		self.showSwitch = signswitch.show or 0--新累计签到开关(1为新,0为老)
		if self.showSwitch == 1 then
			self.cfgType =  signswitch.cfg--当前使用的配置
			self.signStartTs = signswitch.signTime--本轮起始时间
			self.signEndTs = G_getWeeTs(self.signStartTs) + self:getCfgDays() * 86400
            self.heFuTs = signswitch.mergeTs --上次合服时间
            self.heFuNum = signswitch.mergeNum --已合服次数
			self:initData()
		end
	end
end

function signTotalVoApi:getShowSwitch()
	return self.showSwitch
end

function signTotalVoApi:checkIfOpen()
	if self.showSwitch == 1 and base.serverTime >= self.signStartTs then
		return true
	end
	return false
end

function signTotalVoApi:getCfgByType()
	if self.cfgType then
		return ljqdCfg["cfg"..self.cfgType]
	end
	return nil
end

function signTotalVoApi:getCfgDays()
	return ljqdCfg.day
end

function signTotalVoApi:getCfgByDay(dayIndex)
	local cfg = self:getCfgByType()
	if cfg and dayIndex > 0 and dayIndex <= SizeOfTable(cfg.dayList) then
		return cfg.dayList[dayIndex]
	end
	return nil
end

function signTotalVoApi:getBigRewardNum()
	local cfg = self:getCfgByType()
	if cfg then
        return SizeOfTable(cfg.stepList)
	end
	return 0
end
--配置中获得可以获得大奖的最小天数和最大天数
function signTotalVoApi:getDaysCanBigReward()
	local cfg = self:getCfgByType()
	if cfg then
		return cfg.stepList[1].daysNeed, cfg.stepList[SizeOfTable(cfg.stepList)].daysNeed
	end
	return 0,0
end

function signTotalVoApi:getBigRewardCfgByIndex(bigIndex)
	local cfg = self:getCfgByType()
	if cfg and bigIndex > 0 and bigIndex <= SizeOfTable(cfg.stepList) then
        return cfg.stepList[bigIndex]
	end
	return nil
end


function signTotalVoApi:getLastTime()
	if self.signEndTs and base.serverTime < self.signEndTs then
	    -- return G_getCountdownTimeStr(self.signEndTs - base.serverTime)
	    -- return GetTimeForItemStrState(self.signEndTs - base.serverTime)
	    local time = self.signEndTs - base.serverTime
	    if time >= (3600*24) then
		    return getlocal("signDayNum",{math.floor(time/(3600*24))}).."  "..GetTimeStrForFleetSlot(time%(3600*24))
		end
		return GetTimeStrForFleetSlot(time)
	end
	return 0
end
--总签到天数
function signTotalVoApi:getSignTotalDays()
	return self.signDays + self.supplementDays
end

function signTotalVoApi:getSignDayPer()
	-- local days = self:getCfgDays()
 --    if days > 0 then
	-- 	return math.min(math.floor(self:getSignTotalDays()/days * 100),100)
	-- end
	-- return 0

	
	local cfg = self:getCfgByType()
	if cfg and cfg.stepList then
		local len = SizeOfTable(cfg.stepList)

		local day = self:getSignTotalDays()
		if day <= cfg.stepList[1].daysNeed then
			return 0
		end
		if len > 1 then
			local perSingle = 100 / (len-1)
			local per = 0
			local need = 0
			for i=2,len do
				need = cfg.stepList[i].daysNeed
				if day >= need then
					per = per + perSingle
				else
                    per = per +  (perSingle /(need - cfg.stepList[i-1].daysNeed)) * (day-cfg.stepList[i-1].daysNeed)
				    break
				end
			end
			return per
		end
		return math.min(math.floor(day/cfg.stepList[1].daysNeed * 100),100)
	end
	return 0
end

--可补签天数
function signTotalVoApi:getSupplementDays()
	return math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(self.signStartTs))/86400) + 1 - self:getTodayDayIndex()
end

function signTotalVoApi:checkIfGetBigReward(bigIndex)
	if self.bigRewardHadTb and self.bigRewardHadTb[bigIndex] and self.bigRewardHadTb[bigIndex] == 1 then
		return true
	end
	return false
end

function signTotalVoApi:checkIfCanGetBigReward(bigIndex)
	local bigCfg = self:getBigRewardCfgByIndex(bigIndex)
	if self:getSignTotalDays() >= bigCfg.daysNeed then
		return true
	end
	return false
end

--当天签到第几天
function signTotalVoApi:getTodayDayIndex()
	local totalDays = self:getSignTotalDays()
	if self:isTodaySign() == true then
		return totalDays
	end
	return totalDays + 1
end

--当天是否签到
function signTotalVoApi:isTodaySign()
	if self.signTs > 0 then
		if G_getWeeTs(self.signTs) == G_getWeeTs(base.serverTime) then
			return true
		end
	end
	return false
end

function signTotalVoApi:isCanBigReward()
	local cfg = self:getCfgByType()
	if cfg and cfg.stepList then
		for k,v in pairs(cfg.stepList) do
			if self:getSignTotalDays() >= v.daysNeed and self:checkIfGetBigReward(k) == false then
                do return true end
			end 
		end
    end
	return false
end

function signTotalVoApi:getSupplementCost()
	local cfg = self:getCfgByType()
	if cfg and cfg.repairPrice then
		if self.supplementDays+1 <= SizeOfTable(cfg.repairPrice) then
			return cfg.repairPrice[self.supplementDays+1]
		end
		return cfg.repairPrice[SizeOfTable(cfg.repairPrice)]
	end
	return 9999999
end

function signTotalVoApi:tick()
	if self.showSwitch == 1 and base.serverTime >= self.signEndTs then
		while (base.serverTime >= self.signEndTs) do
			self.signStartTs = self.signEndTs
			self.signEndTs = self.signEndTs + self:getCfgDays() * 86400
		end
		self.signDays = 0
		self.supplementDays = 0
		self.bigRewardHadTb = {}

		self.cfgType = ljqdCfg.maxCountX
		eventDispatcher:dispatchEvent("signTotal.refresh")
	end
end
--累计签到
function signTotalVoApi:sign(callback)
	local function onRequestEnd(fn,data)
		local ret,sData =base:checkServerData(data)
        if ret==true and sData then
        	if sData.data then
        		if sData.data.signswitch then
        			self:updateSwitch(sData.data.signswitch)
        		end

        		if sData.data.ljqd then
        			self:updateData(sData.data.ljqd)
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
    socketHelper:signTotalToSign(onRequestEnd)
end

--领取累计奖励
function signTotalVoApi:getBigReward(bigIndex,callback)
	local function onRequestEnd(fn,data)
		local ret,sData =base:checkServerData(data)
        if ret==true and sData then
        	if sData.data then
        		if sData.data.signswitch then
        			self:updateSwitch(sData.data.signswitch)
        		end

        		if sData.data.ljqd then
        			self:updateData(sData.data.ljqd)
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
    socketHelper:signTotalGetBigReward(bigIndex,onRequestEnd)
end

--补签
function signTotalVoApi:supplement(callback)
	local costGems = signTotalVoApi:getSupplementCost()
	if self:getSupplementDays() > 0 and playerVoApi:getGems() >= costGems then
		local function onRequestEnd(fn,data)
			local ret,sData =base:checkServerData(data)
	        if ret==true and sData then
	        	if sData.data then
	        		playerVoApi:setGems(playerVoApi:getGems()-costGems)
	        		
	        		if sData.data.signswitch then
	        			self:updateSwitch(sData.data.signswitch)
	        		end

	        		if sData.data.ljqd then
	        			self:updateData(sData.data.ljqd)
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
	    socketHelper:signTotalSupplement(onRequestEnd)
	end
end

--是否需要领取合服奖励
function signTotalVoApi:checkIfHadHeFuReward()
	if self.beforeHeFuCfg and ljqdCfg["cfg"..self.beforeHeFuCfg] and self.heFuNum > self.heFuCompensate and playerVoApi:getRegdate() < self.heFuTs  then
		return true
	end
	return false
end

function signTotalVoApi:getHeFuRewardCfg()
	if self.beforeHeFuCfg then
		return ljqdCfg["cfg"..self.beforeHeFuCfg].mergeGive
	end
	return nil
end

--领取合服奖励
function signTotalVoApi:getHeFuReward(callback)
	local function onRequestEnd(fn,data)
		local ret,sData =base:checkServerData(data)
        if ret==true and sData then
        	if sData.data then
        		if sData.data.signswitch then
        			self:updateSwitch(sData.data.signswitch)
        		end

        		if sData.data.ljqd then
        			self:updateData(sData.data.ljqd)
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
    socketHelper:signTotalGetHeFuReward(onRequestEnd)
end

function signTotalVoApi:showHeFuSDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/signTotal/signTotalHFSDialog"
	local decomposeS=signTotalHFSDialog:new()
	decomposeS:init(layerNum)
	return decomposeS
end


function signTotalVoApi:showRewardSDialog(bigIndex,layerNum,callback)
	require "luascript/script/game/scene/gamedialog/signTotal/signTotalShowRewardDialog"
	local rewardS=signTotalShowRewardDialog:new(bigIndex,callback)
	rewardS:init(layerNum)
	return rewardS
end

-- 签到主界面
function signTotalVoApi:showDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/signTotal/signTotalDialog"
    local nd = signTotalDialog:new()
    local tbArr={}
    local vd = nd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("signTitle"),true,layerNum);
    sceneGame:addChild(vd,layerNum);
end

function signTotalVoApi:clear()
	self.showSwitch = 0
    self.cfgType = nil
    self.signStartTs = nil
    self.signEndTs = nil

    self.signDays = nil
    self.signTs=nil
    self.supplementDays = nil
    self.bigRewardHadTb = nil

    self.isCompensate = nil
    self.heFuCompensate = nil
    self.beforeHeFuCfg = nil

    self = nil
end
