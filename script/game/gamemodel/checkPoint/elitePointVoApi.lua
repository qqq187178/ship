-- 精英关卡的接口 (剧情战役)   
-- checkPointVoApi定义的chapter是小关卡  point是大章节   
-- elitePointVoApi定义的chapter为大章节 point为小关卡

elitePointVoApi={
	flag = -1,	-- 是否初始化数据

	refreshFlag = -1, -- 是否刷新数据

	unlockChapterVo = {}, -- 存储已解锁章节的vo

	maxChapterNum = 0, -- 后台传的最大章节数

	pointStarNum = 3,	-- 一个关卡星星最大数量

	pointNum = 3,	-- 一个章节的关卡数量

	chapterDetail = {}, --查看关卡详情数据

    unlockChapterNum = 0, -- 精英关卡已解锁的章节数

    unlockPointNum = 0, -- 精英关卡已解锁的关卡数

  	maxPassPointSid = 0, -- 精英关卡已经通过的最大关卡id

    eliteBattleNum = 0, -- 精英关卡剩余攻击次数

    eliteResetNum = 0, -- 精英关卡已重置次数

    eliteResetTime = 0, -- 精英关卡的重置时间戳
}

function elitePointVoApi:setFlag(flag)
	self.flag=flag
end
function elitePointVoApi:getRefreshFlag()
	return self.refreshFlag
end
function elitePointVoApi:setRefreshFlag(flag)
	self.refreshFlag=flag
end

-- 开启的最大关卡(后台传)
function elitePointVoApi:getMaxNum()
	local maxNum=playerVoApi:getMaxLvByKey("unlockElitepoint")
	local cfgMaxNum=0
    require "luascript/script/config/gameconfig/elitePointCfg"
	for k,v in pairs(elitePointCfg) do
		if v and v.sid and tonumber(v.sid) and tonumber(v.sid)>0 and tonumber(v.sid)<10000 then
			cfgMaxNum=cfgMaxNum+1
		end
	end
	if maxNum and tonumber(maxNum) then
		maxNum=tonumber(maxNum)
		if maxNum>cfgMaxNum then
			maxNum=cfgMaxNum
		end
		return maxNum
	end
	return nil
end

-- 获取开启的最大关卡数
function elitePointVoApi:getMaxChapterNum()
	if self.maxChapterNum==nil or self.maxChapterNum==0 then
		require "luascript/script/config/gameconfig/elitePointCfg"
        for k,v in pairs(elitePointCfg) do
			if v and v.sid and tonumber(v.sid) and tonumber(v.sid)>0 and tonumber(v.sid)<10000 then
				self.maxChapterNum=self.maxChapterNum+1
			end
		end
    end

    -- 开启的最大关卡
    local maxNum=self:getMaxNum()
    if maxNum then
    	self.maxChapterNum=maxNum
    end

	return self.maxChapterNum
end

-- 获取一个章节最大的关卡数
function elitePointVoApi:getPointNum()
	return self.pointNum
end

-- 获取一个关卡最大星星数
function elitePointVoApi:getPointStarNum()
	return self.pointStarNum
end

function elitePointVoApi:getMaxEnergy()
	return 20
end

-- 获取一个章节最大星星数
function elitePointVoApi:getElitePointStarNum()
	local starNum = self:getPointNum()*self:getPointStarNum()
	return starNum
end

-- 获取最大的小关卡数量
function elitePointVoApi:getPointTotalNum()
	local chapterTotalNum = self:getPointNum()*self:getMaxChapterNum()
	return chapterTotalNum
end

-- 清楚数据
function elitePointVoApi:clearData()
	if self.unlockChapterVo~=nil then
		for k,v in pairs(self.unlockChapterVo) do
			v = nil
		end
		self.unlockChapterVo = nil
	end
	self.unlockChapterVo = {} -- 存储已解锁章节的vo
	self.flag = -1
    self.refreshFlag = -1
    self.showUpdateTip = false
    self.passChapterReward = nil
    self.unlockChapterNum = 0 -- 精英关卡已解锁的大章节数
    self.unlockPointNum = 0 -- 精英关卡已解锁的关卡数
    self.maxPassPointSid = 0 -- 精英关卡已经通过的最大关卡数
    self.eliteBattleNum = 0 -- 精英关卡剩余攻击次数
    self.eliteResetNum = 0 -- 精英关卡已重置次数
    self.eliteResetTime = 0 -- 精英关卡的重置时间戳
end
function elitePointVoApi:formatStoryData(data)
	if self.flag==-1 then
		--"challenge":{"maxsid":175,"info":{ },"star":[46,48,48,48,48,48,48,45,48,46,45]},	
		elitePointVoApi:clearData()
		local totalNum=self:getPointTotalNum()
		local chapterNum=self:getPointNum()
		local starTab=data.star or {}
		local unlockChapter=tonumber(data.maxsid) or 0
		self.unlockPointNum=unlockChapter
		local unlockIndex=math.ceil(unlockChapter/chapterNum)
		if unlockChapter>=totalNum then
			unlockIndex=math.ceil(unlockChapter/chapterNum)
		end
		-- 开启的最大关卡
	    local maxNum=self:getMaxNum()
	    if maxNum then
	    	if unlockIndex>maxNum then
	    		unlockIndex=maxNum
	    	end
	    end
        require "luascript/script/game/gamemodel/checkPoint/elitePointVo"
		for k=1,unlockIndex do
			-- print("formatStoryData unlock",k)
			local starNum=tonumber(starTab[k]) or 0
	        local vo = elitePointVo:new()
			local chapter={}
			if k==1 then
				for i=1,chapterNum do
					if i==1 then
						table.insert(chapter,i,{index=i,isUnlock=true,starNum=0})
					else
						table.insert(chapter,i,{index=i,isUnlock=false,starNum=0})
					end
				end
			end
	        vo:initWithData(k,starNum,true,chapter)
			self.unlockChapterVo[k]=vo
		end
        local function sortSidAsc(a, b)
            return a.sid < b.sid
        end
        table.sort(self.unlockChapterVo,sortSidAsc)
        -- 更新已解锁的章节数
		if self.unlockChapterVo~=nil then
			self.unlockChapterNum = SizeOfTable(self.unlockChapterVo)
		end
		self:setFlag(1)
	end
	-- 更新精英关卡 数据
	self:syncEliteData(data)
end
function elitePointVoApi:formatData(data)
	local totalNum=self:getPointTotalNum()
	local chapterNum=self:getPointNum()

	local unlockNum=self:getUnlockChapterNum()
	if unlockNum==nil then
		unlockNum=0
	end
	local elitePointIndex=unlockNum
	local lastIndex=0
	for k,v in pairs(data) do
		local cIndex=tonumber(k) or tonumber(RemoveFirstChar(k))
		local chapterIndex=cIndex%chapterNum
		if chapterIndex==0 then
			chapterIndex=chapterNum
		end
		if lastIndex<chapterIndex then
			lastIndex=chapterIndex
		end
		elitePointIndex=math.ceil(cIndex/chapterNum)
		local isUnlock=true
		local starNum=tonumber(v.s)
		if self.unlockChapterVo[elitePointIndex] then
			local chapter={index=chapterIndex,isUnlock=isUnlock,starNum=starNum}
			if self.unlockChapterVo[elitePointIndex].chapterTab==nil then
				self.unlockChapterVo[elitePointIndex].chapterTab={}
			end
			self.unlockChapterVo[elitePointIndex].chapterTab[chapterIndex]=chapter
		end
	end
	if self.unlockChapterVo[elitePointIndex] then
		if self.unlockChapterVo[elitePointIndex].chapterTab==nil then
			self.unlockChapterVo[elitePointIndex].chapterTab={}
		end
		for i=1,chapterNum do
			if self.unlockChapterVo[elitePointIndex].chapterTab[i]==nil then
				local chapter1={index=i,isUnlock=false,starNum=0}
				self.unlockChapterVo[elitePointIndex].chapterTab[i]=chapter1
			end
			if (i-1)==lastIndex then
				self.unlockChapterVo[elitePointIndex].chapterTab[i].isUnlock=true
			end
		end
		
        local function sortSidAsc(a, b)
            return a.index < b.index
        end
        table.sort(self.unlockChapterVo[elitePointIndex].chapterTab,sortSidAsc)
	end
	-- 更新已解锁的章节数
	if self.unlockChapterVo~=nil then
		self.unlockChapterNum = SizeOfTable(self.unlockChapterVo)
	end
end

function elitePointVoApi:getUnlockChapterVo()
    return self.unlockChapterVo
end


function elitePointVoApi:getCfgBySid(sid)
	require "luascript/script/config/gameconfig/elitePointCfg"
    for k,v in pairs(elitePointCfg) do
		if tostring(v.sid)==tostring(sid) then
			return v
		end
	end
	return {}
end

function elitePointVoApi:getElitePointVoBySid(sid)
	local unlockVo=self:getUnlockChapterVo()
	for k,v in pairs(unlockVo) do
		if tostring(v.sid)==tostring(sid) then
			return v
		end
	end
	return {}
end

-- 返回已经解锁的大章节数
function elitePointVoApi:getUnlockChapterNum()
	return self.unlockChapterNum
end

-- 返回已经解锁的小关卡数
function elitePointVoApi:getUnlockPointNum()
	return self.unlockPointNum
end
function elitePointVoApi:getUnlockPointSid()
	return 10000+self.unlockPointNum
end

function elitePointVoApi:getUnlockSid()
	local unlockIndex=1
	local unlockVo=self:getUnlockChapterVo()
	for k,v in pairs(unlockVo) do
		if v and v.isUnlock and v.sid and v.sid>unlockIndex then
			unlockIndex=v.sid
		end
	end
	return unlockIndex
end

function elitePointVoApi:getUnlockChapter(sid,index)
	local cpVo = self:getElitePointVoBySid(sid)
	if cpVo and cpVo.chapterTab then
		for k,v in pairs(cpVo.chapterTab) do
			if tostring(v.index)==tostring(index) then
				return v
			end
		end
	end
	return {}
end

function elitePointVoApi:updateChapter(data)
	if data then
		local index
		for k,v in pairs(data) do
			index=tonumber(RemoveFirstChar(k))
			self:updateOneChapter(index,v.s)
		end
		if (self.unlockPointNum-1)==index then
			-- 解锁后台传过来的最大解锁关卡
			self:updateOneChapter(self.unlockPointNum,0)
		end
		self:setRefreshFlag(0)
	end
end

-- 设置第一次通过章节得到的奖励
function elitePointVoApi:setPassChapterReward(rewardData)
	self.passChapterReward=rewardData
end

-- 获取第一次通过章节得到的奖励
function elitePointVoApi:getPassChapterReward()
	return self.passChapterReward
end

function elitePointVoApi:setShowUpdateTip(isShow)
    self.showUpdateTip=isShow
end
function elitePointVoApi:getShowUpdateTip()
    if self.showUpdateTip then
        return self.showUpdateTip
    end
    return false
end

function elitePointVoApi:updateOneChapter(index,star)
	local chapterNum=self:getPointNum()
	local totalNum=self:getPointTotalNum()
	local elitePointIndex=math.ceil(index/chapterNum)
	local chapterIndex=index%chapterNum
	if chapterIndex==0 then
		chapterIndex=chapterNum
	end
	if index<=totalNum then
		if self.unlockChapterVo[elitePointIndex]==nil then
			local chapterTab={}
			for i=1,chapterNum do
				local isUnlock=false
				local starNum=0
				--if i==chapterIndex then
				if i==1 then
					isUnlock=true
					--starNum=star
				end
				local chapter={index=i,isUnlock=isUnlock,starNum=starNum}
				table.insert(chapterTab,i,chapter)
			end
	        local function sortSidAsc(a, b)
	            return a.index < b.index
	        end
	        table.sort(chapterTab,sortSidAsc)
	        require "luascript/script/game/gamemodel/checkPoint/elitePointVo"
            local vo = elitePointVo:new()
	        vo:initWithData(elitePointIndex,0,true,chapterTab)
			self.unlockChapterVo[elitePointIndex]=vo
			
			-- 提示关卡通过第三章
			-- if elitePointIndex>=3 then
				-- chatVoApi:sendSystemMessage(getlocal("chatSystemMessage2",{playerVoApi:getPlayerName(),elitePointIndex}))

                --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("story_unlock_next",{getlocal(elitePointVoApi:getCfgBySid(elitePointIndex).description)}),30)
   --              self:setShowUpdateTip(true)
			-- 	local message={key="chatSystemMessage2",param={playerVoApi:getPlayerName(),elitePointIndex}}
   --              chatVoApi:sendSystemMessage(message)
			-- end
		else
			local cTab=self.unlockChapterVo[elitePointIndex].chapterTab
			if cTab and cTab[chapterIndex] and SizeOfTable(cTab[chapterIndex])>0 then
				local oldStar=cTab[chapterIndex].starNum
				local newStar=star
				self.unlockChapterVo[elitePointIndex].chapterTab[chapterIndex].isUnlock=true
				if newStar>oldStar then
					local diffStar=newStar-oldStar
					self.unlockChapterVo[elitePointIndex].chapterTab[chapterIndex].starNum=newStar
					self.unlockChapterVo[elitePointIndex].starNum=self.unlockChapterVo[elitePointIndex].starNum+diffStar
				end
			else
				if cTab==nil then
					self.unlockChapterVo[elitePointIndex].chapterTab={}
				end
				local chapter={index=chapterIndex,isUnlock=true,starNum=0}
				self.unlockChapterVo[elitePointIndex].chapterTab[chapterIndex]=chapter
			end
		end
	end
	-- 更新已解锁的章节数
	if self.unlockChapterVo~=nil then
		self.unlockChapterNum = SizeOfTable(self.unlockChapterVo)
	end
end

function elitePointVoApi:getStarNum()
	local starNum=0
	local unlockVo=self:getUnlockChapterVo()
	if unlockVo and SizeOfTable(unlockVo)>0 then
		for k,v in pairs(unlockVo) do
			if v and tonumber(v.starNum) then
				starNum=starNum+tonumber(v.starNum)
			end
		end
	end
	return starNum
end


-----关卡科技,奖励
function elitePointVoApi:initTechData()
	self.techData={}
	local rewardCfg=self:getChallengeRewardCfg()
	local techCfg=self:getChallengeTechCfg()
	if rewardCfg then
		for k,v in pairs(rewardCfg) do
			local sid="s"..v.sid
			self.techData[sid]={}
			if v and v.content and v.content[3] and v.content[3].reward then
				local rCfg=v.content[3].reward
				local award=FormatItem(rCfg)
				if award and award[1] and award[1].key then
					local cid=award[1].key
					if cid and techCfg[cid] and techCfg[cid].value then
						local valueTb=techCfg[cid].value
						for m,n in pairs(valueTb) do
							table.insert(self.techData[sid],0)
						end
					end
				end
			end
		end
	end
end

function elitePointVoApi:formatTechData(data)
	local techFlag=self:getTechFlag()
	if techFlag==-1 then
		if data then
			self:initTechData()
			for k,v in pairs(data) do
				if self.techData[k]==nil then
					self.techData[k]={}
				end
				if v and SizeOfTable(v)>0 then
					for m,n in pairs(v) do
						self.techData[k][m]=n
					end
				end
			end
			self:updateResAddPercent()
			self:setTechFlag(1)
		end
	end
end

function elitePointVoApi:getTechData()
	return self.techData
end

function elitePointVoApi:getTechFlag()
	return self.techFlag
end
function elitePointVoApi:setTechFlag(techFlag)
	self.techFlag=techFlag
end

function elitePointVoApi:getChallengeRewardCfg()
	local maxNum=playerVoApi:getMaxLvByKey("unlockElitepoint")
	local cRewardCfg={}
	if maxNum and tonumber(maxNum) then
        require "luascript/script/config/gameconfig/challengeRewardCfg"
		for k,v in pairs(challengeRewardCfg) do
			if tonumber(v.sid)<=tonumber(maxNum) then
				table.insert(cRewardCfg,v)
			end
		end
		local function sortAsc(a, b)
			return tonumber(a.sid) < tonumber(b.sid)
		end
		table.sort(cRewardCfg,sortAsc)
	else
		cRewardCfg=challengeRewardCfg
	end
	return cRewardCfg
end
function elitePointVoApi:getCRewardCfgBySid(sid)
	local cRewardCfg={}
	if sid then
		local crCfg=self:getChallengeRewardCfg()
		for k,v in pairs(crCfg) do
			if tostring(v.sid)==tostring(sid) then
				cRewardCfg=v
			end
		end
	end
	return cRewardCfg
end
function elitePointVoApi:getChallengeTechCfg()
	local function sortAsc(a, b)
		return tonumber(a.cid) < tonumber(b.cid)
	end
    require "luascript/script/config/gameconfig/challengeTechCfg"
	table.sort(challengeTechCfg,sortAsc)
	return challengeTechCfg
end
function elitePointVoApi:getCRewardCfgByTech(cid,level)
	local rewardCfg=self:getChallengeRewardCfg()
	if rewardCfg then
		for k,v in pairs(rewardCfg) do
			if v and v.content and v.content[3] and v.content[3].reward and v.content[3].star then
				local star=v.content[3].star
				local award=FormatItem(v.content[3].reward,true)
				local item=award[1]
				if item and item.key and item.num then
					if item.key=="c"..cid and item.num==level then
						return v,star
					end
				end
			end
			
		end
	end
	return nil
end

function elitePointVoApi:isShowTech(sid)
	local isShow=false
	local techData=self:getTechData()
	local ssid="s"..sid
	if sid and techData and techData[ssid] then
		for k,v in pairs(techData[ssid]) do
			if tonumber(v)==0 then
				isShow=true
			end
		end
	end
	return isShow
end

function elitePointVoApi:getTechEffectTab(cid)
	local tmpTab={}
	if cid then
		local techCfg=self:getChallengeTechCfg()
		local valueTb=techCfg["c"..cid].value
		local techData=self:getTechData()
		for k,v in pairs(valueTb) do
			local rewardCfg=self:getCRewardCfgByTech(cid,k)
			if rewardCfg then
				local ssid="s"..rewardCfg.sid
				if techData and techData[ssid] and techData[ssid][3] then
					local isReward=techData[ssid][3]
					table.insert(tmpTab,isReward)
				end
			end
		end
	end
	return tmpTab
end

function elitePointVoApi:getTechIsEffect(cid)
	local isEffect=false
	local level=0
	local tmpTab=self:getTechEffectTab(cid)
	if tmpTab and SizeOfTable(tmpTab)>0 then
		for k,v in pairs(tmpTab) do
			if tonumber(v)==1 then
				local isShow=true
				for i=1,k do
					if tmpTab[i]==0 then
						isShow=false
					end
				end
				if isShow==true then
					isEffect=true
					if level<k then
						level=k
					end
				end
			end
		end
	end
	return isEffect,level
end

function elitePointVoApi:setReward(sid,idx)
	local techData=self:getTechData()
	local ssid="s"..sid
	if sid and idx and techData and techData[ssid] then
		self.techData[ssid][idx]=1
		self:updateResAddPercent()
	end
end

--关卡科技加成{资源，攻击，血量，精准，闪避，暴击，装甲}
function elitePointVoApi:getTechAddNum()
	local techAddTab={}
	local techCfg=self:getChallengeTechCfg()
	for k,v in pairs(techCfg) do
		local isEffect,level=self:getTechIsEffect(tonumber(v.cid))
		if isEffect==true and v.value and v.value[level] then
			techAddTab[tonumber(v.cid)]=tonumber(v.value[level])
		else
			techAddTab[tonumber(v.cid)]=0
		end
	end
	return techAddTab
end

function elitePointVoApi:getResAddPercent()
	return self.resAddPercent
end
function elitePointVoApi:updateResAddPercent()
	local techAddTab=self:getTechAddNum()
    if techAddTab and techAddTab[1] then
        local addPercent=techAddTab[1] or 0
        self.resAddPercent=addPercent
    end
end




function elitePointVoApi:formatChapterDetail(sid,data)
	if data and SizeOfTable(data)>0 then
		local detailData={}
		if data.reward then
			detailData.reward=FormatItem(data.reward,false,true)
		end
		if data.pool then
			detailData.pool=FormatItem(data.pool,false,true)
			for k,v in pairs(detailData.pool) do
				if v and v.key and propCfg[v.key] and propCfg[v.key].sortId then
					detailData.pool[k].sortId=tonumber(propCfg[v.key].sortId)
				end
			end
			local function sortAsc(a, b)
				if a and b and a.sortId and b.sortId then
					return a.sortId < b.sortId
				end
	        end
	        table.sort(detailData.pool,sortAsc)
		end
		detailData.tank={{},{},{},{},{},{}}
		if data.tank then
			for k,v in pairs(data.tank) do
				if v and SizeOfTable(v)>0 then
					local type="o"
					local name,pic,desc,id,noUseIdx,eType,equipId=getItem(v[1],type)
					local num=tonumber(v[2])
					detailData.tank[k]={name=name,num=num,pic=pic,desc=desc,id=id,type=type,key=v[1],eType=eType,equipId=equipId}
				end
			end
		end
		if self.chapterDetail==nil then
			self.chapterDetail={}
		end
		self.chapterDetail[sid]=detailData
	end
end
function elitePointVoApi:getChapterDetail(sid)
	if sid and self.chapterDetail and self.chapterDetail[sid] then
		return self.chapterDetail[sid]
	end
	return nil
end

function elitePointVoApi:clearChapterDetail()
	self.chapterDetail={}
end

-- 精英关卡的开关判断
function elitePointVoApi:getElitePointSwitch()
	if base.heroSwitch==1 and base.elitePointSwitch==1 then
		return true
	else
		return false
	end
end

-- 设置精英关卡可攻击次数
function elitePointVoApi:setEliteBattleNum(value)
	if value==nil then
		do return end
	end
	self.eliteBattleNum = tonumber(value)
end

-- 获取精英关卡可攻击次数
function elitePointVoApi:getEliteBattleNum()
	return self.eliteBattleNum
end

-- 设置精英关卡已重置次数
function elitePointVoApi:setEliteResetNum(value)
	if value==nil then
		do return end
	end
	self.eliteResetNum = tonumber(value)
end

-- 获取精英关卡已重置次数
function elitePointVoApi:getEliteResetNum()
	return self.eliteResetNum
end

-- 设置精英关卡重置时间戳
function elitePointVoApi:setEliteResetTime(value)
	if value==nil then
		do return end
	end
	self.eliteResetTime = tonumber(value)
end

-- 获取精英关卡重置时间戳
function elitePointVoApi:getEliteResetTime()
	return self.eliteResetTime
end

-- 获取购买攻打次数需要的钻石数量
function elitePointVoApi:getNeedGemForBuy()
	-- 读配置
	if elitePointCfg and elitePointCfg.commonCfg then
		local index = elitePointVoApi:getEliteResetNum()+1
		local resetGems = tonumber(elitePointCfg.commonCfg.resetGems[index])
		--print("getNeedGemForBuy",index,resetGems)
		return resetGems
	end
	return 0
end

-- 获取通关的最大关卡ID（小关卡数）
function elitePointVoApi:getMaxPassPointSid()
	return self.maxPassPointSid
end

-- 设置精英关卡重置时间戳
function elitePointVoApi:setMaxPassPointSid(value)
	if value==nil then
		do return end
	end
	self.maxPassPointSid = tonumber(value)
end

-- 同步精英关卡的数据：攻击次数，购买次数，购买时间戳，解锁小关卡
function elitePointVoApi:syncEliteData(data)
	-- 更新精英关卡 购买次数
    if data.resetnum~=nil then
        elitePointVoApi:setEliteResetNum(data.resetnum)
    end
    -- 更新精英关卡 攻击次数
    if data.pernum~=nil then
        elitePointVoApi:setEliteBattleNum(data.pernum)
    end
    -- 更新精英关卡 购买时间
    if data.reset_at~=nil then
        elitePointVoApi:setEliteResetTime(data.reset_at)
    end
    -- 更新解锁小关卡数
    if data.maxsid~=nil then
    	self.unlockPointNum = tonumber(data.maxsid)
    end
    -- 更新通关的最大关卡ID（小关卡，不是大章节）
    if data.currsid~=nil then
    	self:setMaxPassPointSid(data.currsid)
    end

    -- print("syncEliteData 解锁",self.unlockPointNum)
    ----------------根据解锁的小关卡数判断是否有新章节解锁---------------
    if self.unlockPointNum>0 then
	    -- 一个章节里面小关卡的数量
	    local pointNum = self:getPointNum()
	    -- 章节index
	    local chapterIndex = math.ceil(self.unlockPointNum/pointNum)
	    -- 如果为空，则说明新解锁了一个章节，初始化章节数据
	    if self.unlockChapterVo[chapterIndex]==nil then
	    	print("解锁新章节",chapterIndex)
	    	local starNum = 0
	        local vo = elitePointVo:new()
			local chapter={}
	        vo:initWithData(chapterIndex,starNum,true,chapter)
			self.unlockChapterVo[chapterIndex]=vo
			-- 排序章节
	        local function sortSidAsc(a,b)
	            return a.sid<b.sid
	        end
	        table.sort(self.unlockChapterVo,sortSidAsc)
	        -- 更新已解锁的章节数
			if self.unlockChapterVo~=nil then
				self.unlockChapterNum = SizeOfTable(self.unlockChapterVo)
			end
			-- 需要刷新剧情战役页签界面的tableview，显示新解锁的章节
			local elitePointTab = storyScene:getEliteTab()
			if elitePointTab~=nil then
				elitePointTab:refresh()
			end
		end
	end
end

-- 请求刷新精英关卡的数据
function elitePointVoApi:refreshEliteData()
	if self:getElitePointSwitch()==false then
		do return end
	end
    local function refreshCallBack(fn,data)
    	local ret,sData = base:checkServerData(data)
    	if ret==true then
    		local schallengeData=sData.data.schallenge
	        self:syncEliteData(schallengeData)
      	end
    end
    socketHelper:schallengeBuyElite(playerVoApi:getUid(),nil,refreshCallBack)
end

-- 判断精英关卡sid章节解锁的标记
function elitePointVoApi:getChapterUnlockFlag(sid)
	local flag1,flag2,flag3,flag4 = 0,0,0,0
	local chapterCfg = self:getCfgBySid(sid)
	if chapterCfg~=nil then
		-- 需要玩家等级
		local playerNeedLv = tonumber(chapterCfg.unlock.ulvl)
		if base.armor == 1 then
			playerNeedLv = tonumber(chapterCfg.unlock2.ulvl)
		end
		if playerNeedLv<=playerVoApi:getPlayerLevel() then
			flag1 = playerNeedLv
		else
			flag1 = 0-playerNeedLv
		end
		-- print("需要玩家等级",playerNeedLv)
		-- 需要改装车间等级
		local buildNeedLv = tonumber(chapterCfg.unlock.tankdiy)
		if base.armor == 1 then
			buildNeedLv = tonumber(chapterCfg.unlock2.tankdiy)
		end
		local buildVo = buildingVoApi:getBuildiingVoByBId(13)
		if buildVo and buildNeedLv<=buildVo.level then
			flag2 = buildNeedLv
		else
			flag2 = 0-buildNeedLv
		end
		-- print("需要改装等级",buildNeedLv)
	end
	-- 需要相同等级的普通关卡获得48星
	local chapterStarNum = checkPointVoApi:getOneChapterStarNum(sid) -- 某一章节的总星星数
	if chapterStarNum==(checkPointVoApi:getChapterNum()*checkPointVoApi:getChapterStarNum()) then
		flag3 = 1
	end
	-- print("已解锁普通关卡数",chapterStarNum,(checkPointVoApi:getChapterNum()*checkPointVoApi:getChapterStarNum()))
	local elitePointUnlock = elitePointVoApi:getMaxPassPointSid()
	local needChapterNum = ((tonumber(sid)-1)*elitePointVoApi:getPointNum())
	-- 解锁章节需要大于等于
	if elitePointUnlock>=needChapterNum then
		flag4 = 1
	end
	-- print("已解锁精英关卡数",elitePointUnlock,((tonumber(sid)-1)*elitePointVoApi:getPointNum()))
	local retTb = {}
	table.insert(retTb,flag1)
	table.insert(retTb,flag2)
	table.insert(retTb,flag3)
	table.insert(retTb,flag4)
	return retTb
end







