checkPointVoApi={
	refreshFlag=-1,
	unlockCheckPointVo={},
	checkPointNum=0,
	--一个关卡星星数量
	chapterStarNum=3,
    --一个关卡章节的关卡数量
	chapterNum=16,
	unlockChapterNum=1,
	--[[
	--返回数据格式
	data={	-- 关卡
		"maxsid":175,
		"star":[46,48,48,48,48,48,48,45,48,46,45]},
        info={
            s1={	-- 关卡标识
                s=3	-- 过关获得的星星
			},
			s2={s=3},
			...
        }
    }
	]]
	flag=-1,

	techFlag=-1,
	techData={},
	--资源增加百分比，单独拿出来，减少计算
	resAddPercent=0,

	chapterDetail={}, --查看关卡详情数据
    showUpdateTip=false,
    passChapterFlag=false,
    passChapterReward=nil, -- 第一次通过章节的奖励
    passReward = nil,--首次通关奖励
    firstPassedChapterId=nil,--首次通关关卡ID

    unLockCheckNum = 0, -- 普通关卡已解锁的章节数
    allPassedReward = nil,--开关打开时之前所有的通关奖励

    rewardLayer = nil,--奖励
}

function checkPointVoApi:setFlag(flag)
	self.flag=flag
end
function checkPointVoApi:getRefreshFlag()
	return self.refreshFlag
end
function checkPointVoApi:setRefreshFlag(flag)
	self.refreshFlag=flag
end

-- 开启的最大关卡(后台传)
function checkPointVoApi:getMaxNum()
	local maxNum=playerVoApi:getMaxLvByKey("unlockCheckpoint")
	local cfgMaxNum=0
    require "luascript/script/config/gameconfig/checkPointCfg"
	for k,v in pairs(checkPointCfg) do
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

function checkPointVoApi:getCheckPointNum()
	if self.checkPointNum==nil or self.checkPointNum==0 then
		require "luascript/script/config/gameconfig/checkPointCfg"
        for k,v in pairs(checkPointCfg) do
			if v and v.sid and tonumber(v.sid) and tonumber(v.sid)>0 and tonumber(v.sid)<10000 then
				self.checkPointNum=self.checkPointNum+1
			end
		end
    end

    -- 开启的最大关卡
    local maxNum=self:getMaxNum()
    if maxNum then
    	self.checkPointNum=maxNum
    end

	return self.checkPointNum
end
function checkPointVoApi:getChapterNum()
	return self.chapterNum
end
function checkPointVoApi:getChapterStarNum()
	return self.chapterStarNum
end
function checkPointVoApi:getMaxEnergy()
	return 20
end
function checkPointVoApi:getCheckPointStarNum()
	local starNum = self:getChapterNum()*self:getChapterStarNum()
	return starNum
end
function checkPointVoApi:getChapterTotalNum()
	local chapterTotalNum = self:getChapterNum()*self:getCheckPointNum()
	return chapterTotalNum
end

function checkPointVoApi:clearData()
	if self.unlockCheckPointVo~=nil then
		for k,v in pairs(self.unlockCheckPointVo) do
			v=nil
		end
		self.unlockCheckPointVo=nil
	end
	self.unlockCheckPointVo={}
	self.unlockChapterNum=1
    self.refreshFlag=-1
	self.flag=-1
	self.techFlag=-1
	self.techData={}
	self.resAddPercent=0
    self.showUpdateTip=false
    self.passChapterFlag=false
    self.passChapterReward=nil
    self.passReward = nil--首次通关奖励
    self.firstPassedChapterId = nil--攻打的关卡是否已通关
    self.unLockCheckNum = 0 -- 普通关卡已解锁的章节数
    self.allPassedReward = nil
end
function checkPointVoApi:formatStoryData(data)
	if self.flag==-1 then
		--"challenge":{"maxsid":175,"info":{ },"star":[46,48,48,48,48,48,48,45,48,46,45]},	
		checkPointVoApi:clearData()
		local totalNum=self:getChapterTotalNum()
		local chapterNum=self:getChapterNum()
		local starTab=data.star or {}
		local unlockChapter=tonumber(data.maxsid) or 1
		self.unlockChapterNum=unlockChapter+1
		local unlockIndex=math.ceil((unlockChapter+1)/chapterNum)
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
        require "luascript/script/game/gamemodel/checkPoint/checkPointVo"
		for k=1,unlockIndex do
		--for k,v in pairs(starTab) do
			local starNum=tonumber(starTab[k]) or 0
	        local vo = checkPointVo:new()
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
			self.unlockCheckPointVo[k]=vo
	        --table.insert(self.unlockCheckPointVo,k,vo)
		end
        local function sortSidAsc(a, b)
            return a.sid < b.sid
        end
        table.sort(self.unlockCheckPointVo,sortSidAsc)
        -- 更新已解锁的章节数
		if self.unlockCheckPointVo~=nil then
			self.unLockCheckNum = SizeOfTable(self.unlockCheckPointVo)
		end
		self:setFlag(1)
	end
end
function checkPointVoApi:formatData(data)
	local totalNum=self:getChapterTotalNum()
	local chapterNum=self:getChapterNum()

	local unlockNum=self:getUnlockNum()
	if unlockNum==nil or unlockNum==0 then
		unlockNum=1
	end
	local checkPointIndex=unlockNum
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
		checkPointIndex=math.ceil(cIndex/chapterNum)
		local isUnlock=true
		local starNum=tonumber(v.s)
		if self.unlockCheckPointVo[checkPointIndex] then
			local chapter={index=chapterIndex,isUnlock=isUnlock,starNum=starNum}
			if self.unlockCheckPointVo[checkPointIndex].chapterTab==nil then
				self.unlockCheckPointVo[checkPointIndex].chapterTab={}
			end
			self.unlockCheckPointVo[checkPointIndex].chapterTab[chapterIndex]=chapter
			--table.insert(self.unlockCheckPointVo[checkPointIndex].chapterTab,chapterIndex,chapter)
		end
	end
	if self.unlockCheckPointVo[checkPointIndex] then
		if self.unlockCheckPointVo[checkPointIndex].chapterTab==nil then
			self.unlockCheckPointVo[checkPointIndex].chapterTab={}
		end
		for i=1,chapterNum do
			if self.unlockCheckPointVo[checkPointIndex].chapterTab[i]==nil then
				local chapter1={index=i,isUnlock=false,starNum=0}
				self.unlockCheckPointVo[checkPointIndex].chapterTab[i]=chapter1
				--table.insert(self.unlockCheckPointVo[checkPointIndex].chapterTab,i,chapter1)
			end
			if (i-1)==lastIndex then
				self.unlockCheckPointVo[checkPointIndex].chapterTab[i].isUnlock=true
			end
		end
		
        local function sortSidAsc(a, b)
            return a.index < b.index
        end
        table.sort(self.unlockCheckPointVo[checkPointIndex].chapterTab,sortSidAsc)
	end
	-- 更新已解锁的章节数
	if self.unlockCheckPointVo~=nil then
		self.unLockCheckNum = SizeOfTable(self.unlockCheckPointVo)
	end
	--[[
	
	local unlockIndex=math.ceil((num+1)/chapterNum)
	if num>=totalNum then
		unlockIndex=math.ceil(num/chapterNum)
	end
	local showNum=unlockIndex*chapterNum
	local chapterTab={}
	local starTab={}
	for k=1,showNum do
    --for k,v in pairs(data) do
		local checkPointIndex=math.ceil(k/chapterNum)
		if chapterTab[checkPointIndex]==nil then
			chapterTab[checkPointIndex]={}
		end
		if starTab[checkPointIndex]==nil then
			starTab[checkPointIndex]=0
		end
		local chapterIndex=k%chapterNum
		if chapterIndex==0 then
			chapterIndex=chapterNum
		end
		local isUnlock=false
		local starNum=0
		local chapterData=data["s"..tostring(k)]
		if chapterData then
			isUnlock=true
			starNum=chapterData.s
			starTab[checkPointIndex]=starTab[checkPointIndex]+chapterData.s
		end
		if k==(num+1) then
			isUnlock=true
			starNum=0
		end
		local chapter={index=chapterIndex,isUnlock=isUnlock,starNum=starNum}
		table.insert(chapterTab[checkPointIndex],chapterIndex,chapter)
    end
    require "luascript/script/game/gamemodel/checkPoint/checkPointVo"
	for i=1,unlockIndex do
        local function sortSidAsc(a, b)
            return a.index < b.index
        end
        table.sort(chapterTab[i],sortSidAsc)
        local vo = checkPointVo:new()
        vo:initWithData(i,starTab[i],true,chapterTab[i])
        table.insert(self.unlockCheckPointVo,i,vo)
	end
	if self:getRefreshFlag()==-1 then
		self:setRefreshFlag(1)
	elseif self:getRefreshFlag()==1 then
		self:setRefreshFlag(0)
	end
	]]
end

function checkPointVoApi:getUnlockCheckPointVo()
    return self.unlockCheckPointVo
end


function checkPointVoApi:getCfgBySid(sid)
	require "luascript/script/config/gameconfig/checkPointCfg"
    for k,v in pairs(checkPointCfg) do
		if tostring(v.sid)==tostring(sid) then
			return v
		end
	end
	return {}
end

function checkPointVoApi:getCheckPointVoBySid(sid)
	local unlockVo=self:getUnlockCheckPointVo()
	for k,v in pairs(unlockVo) do
		if tostring(v.sid)==tostring(sid) then
			return v
		end
	end
	return {}
end

function checkPointVoApi:getUnlockNum()
	-- local unlockVo=self:getUnlockCheckPointVo()
	-- return SizeOfTable(unlockVo)
	return self.unLockCheckNum
end

function checkPointVoApi:getUnlockChapterNum()
	return self.unlockChapterNum
	--[[
	local num=1
	local unlockVo=self:getUnlockCheckPointVo()
	for k,v in pairs(unlockVo) do

		for m,n in pairs(v.chapterTab) do
			if n.isUnlock==true then
				num=num+1
			end
		end
	end
	return num
	]]
end
function checkPointVoApi:getUnlockChapterSid()
	return 10000+self.unlockChapterNum
end

function checkPointVoApi:getUnlockSid()
	local unlockIndex=1
	local unlockVo=self:getUnlockCheckPointVo()
	for k,v in pairs(unlockVo) do
		if v and v.isUnlock and v.sid and v.sid>unlockIndex then
			unlockIndex=v.sid
		end
	end
	return unlockIndex
end

function checkPointVoApi:getUnlockChapter(sid,index)
	local cpVo = self:getCheckPointVoBySid(sid)
	if cpVo and cpVo.chapterTab then
		for k,v in pairs(cpVo.chapterTab) do
			if tostring(v.index)==tostring(index) then
				return v
			end
		end
	end
	return {}
end

function checkPointVoApi:updateChapter(data)
	if data then
		local index
		for k,v in pairs(data) do
			index=tonumber(RemoveFirstChar(k))
			self:updateOneChapter(index,v.s)
		end
		if self.unlockChapterNum==index then
			self.unlockChapterNum=self.unlockChapterNum+1
			local nextIndex=index+1
			self:updateOneChapter(nextIndex,0)
		end
		self:setRefreshFlag(0)

		G_sendGerEvent("e1000")
	end
end

-- 设置第一次通过章节得到的奖励
function checkPointVoApi:setIsPassedChapter(isPassed)
	self.passChapterFlag=isPassed
end

-- 获取第一次通过章节得到的奖励
function checkPointVoApi:getIsPassedChapter()
	return self.passChapterFlag
end

-- 设置第一次通过章节得到的奖励
function checkPointVoApi:setPassChapterReward(rewardData)
	self.passChapterReward=rewardData
end

-- 获取第一次通过章节得到的奖励
function checkPointVoApi:getPassChapterReward()
	return self.passChapterReward
end


-- 设置第一次通过关卡得到的奖励
function checkPointVoApi:setPassReward(rewardData)
	if rewardData then
		self.passReward=rewardData
	else
		self.passReward = nil
	end
end

-- 获取第一次通过关卡得到的奖励
function checkPointVoApi:getPassReward()
	if self.firstPassedChapterId and self.passReward then
		local chapterCfg = self:getCfgBySid(self.firstPassedChapterId)
		return self.passReward,chapterCfg.extratype
	end
	return nil
end

function checkPointVoApi:setPassFirstChapter(sid)
	if sid and sid > 0 then
		self.firstPassedChapterId = sid + 10000
	end
end

function checkPointVoApi:getPassFirstChapter()
	if self.firstPassedChapterId then
        return self.firstPassedChapterId
    end
    return nil
end

function checkPointVoApi:setShowUpdateTip(isShow)
    self.showUpdateTip=isShow
end
function checkPointVoApi:getShowUpdateTip()
    if self.showUpdateTip then
        return self.showUpdateTip
    end
    return false
end

function checkPointVoApi:updateOneChapter(index,star)
	local chapterNum=self:getChapterNum()
	local totalNum=self:getChapterTotalNum()
	local checkPointIndex=math.ceil(index/chapterNum)
	local chapterIndex=index%chapterNum
	if chapterIndex==0 then
		chapterIndex=chapterNum
	end
	if index<=totalNum then
		if self.unlockCheckPointVo[checkPointIndex]==nil then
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
	        require "luascript/script/game/gamemodel/checkPoint/checkPointVo"
            local vo = checkPointVo:new()
	        vo:initWithData(checkPointIndex,0,true,chapterTab)
			self.unlockCheckPointVo[checkPointIndex]=vo
			
			if checkPointIndex>=3 then
				-- chatVoApi:sendSystemMessage(getlocal("chatSystemMessage2",{playerVoApi:getPlayerName(),checkPointIndex}))

                --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("story_unlock_next",{getlocal(checkPointVoApi:getCfgBySid(checkPointIndex).description)}),30)
                self:setShowUpdateTip(true)
				local message={key="chatSystemMessage2",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),checkPointIndex}}
                chatVoApi:sendSystemMessage(message)
			end
		else
			local cTab=self.unlockCheckPointVo[checkPointIndex].chapterTab
			if cTab and cTab[chapterIndex] and SizeOfTable(cTab[chapterIndex])>0 then
				local oldStar=cTab[chapterIndex].starNum
				local newStar=star
				self.unlockCheckPointVo[checkPointIndex].chapterTab[chapterIndex].isUnlock=true
				if newStar>oldStar then
					local diffStar=newStar-oldStar
					self.unlockCheckPointVo[checkPointIndex].chapterTab[chapterIndex].starNum=newStar
					self.unlockCheckPointVo[checkPointIndex].starNum=self.unlockCheckPointVo[checkPointIndex].starNum+diffStar
				end
			else
				if cTab==nil then
					self.unlockCheckPointVo[checkPointIndex].chapterTab={}
				end
				local chapter={index=chapterIndex,isUnlock=true,starNum=0}
				self.unlockCheckPointVo[checkPointIndex].chapterTab[chapterIndex]=chapter
				--table.insert(self.unlockCheckPointVo[nextCheckPointIndex].chapterTab,nextChapterIndex,chapter)
			end
		end
	end
	-- 更新已解锁的章节数
	if self.unlockCheckPointVo~=nil then
		self.unLockCheckNum = SizeOfTable(self.unlockCheckPointVo)
	end
end

function checkPointVoApi:getStarNum()
	local starNum=0
	local unlockVo=self:getUnlockCheckPointVo()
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
function checkPointVoApi:initTechData()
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

function checkPointVoApi:formatTechData(data)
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
			if data.passreward then
				self:setAllPassedReward(data.passreward)
			end
		end
	end
end

function checkPointVoApi:getTechData()
	return self.techData
end

function checkPointVoApi:getTechFlag()
	return self.techFlag
end
function checkPointVoApi:setTechFlag(techFlag)
	self.techFlag=techFlag
end


function checkPointVoApi:getAllPassedReward()
	return self.allPassedReward
end
function checkPointVoApi:setAllPassedReward(reward)
	self.allPassedReward=reward
end

function checkPointVoApi:getChallengeRewardCfg()
	local maxNum=playerVoApi:getMaxLvByKey("unlockCheckpoint")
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
function checkPointVoApi:getCRewardCfgBySid(sid)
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
function checkPointVoApi:getChallengeTechCfg()
	-- local function sortAsc(a, b)
	-- 	return tonumber(a.cid) < tonumber(b.cid)
	-- end
    require "luascript/script/config/gameconfig/challengeTechCfg"
	-- table.sort(challengeTechCfg,sortAsc)
	return challengeTechCfg
end
function checkPointVoApi:getCRewardCfgByTech(cid,level)
	local rewardCfg=self:getChallengeRewardCfg()
	if rewardCfg then
		for k,v in pairs(rewardCfg) do
			if v and v.content and v.content[3] and v.content[3].reward and v.content[3].star then
				local star=v.content[3].star
				-- local award=FormatItem(v.content[3].reward,true)
				-- local item=award[1]
				-- if item and item.key and item.num then
				-- 	if item.key=="c"..cid and item.num==level then
				-- 		return v,star
				-- 	end
				-- end
				if v.content[3].reward.c and cid and level and v.content[3].reward.c["c"..cid] and v.content[3].reward.c["c"..cid]==level then
					return v,star
				end
			end
			
		end
	end
	return nil
end

function checkPointVoApi:isShowTech(sid)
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

function checkPointVoApi:getTechEffectTab(cid)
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

function checkPointVoApi:getTechIsEffect(cid)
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

function checkPointVoApi:setReward(sid,idx)
	local techData=self:getTechData()
	local ssid="s"..sid
	if sid and idx and techData and techData[ssid] then
		self.techData[ssid][idx]=1
		self:updateResAddPercent()
	end
end

--关卡科技加成{资源，攻击，血量，精准，闪避，暴击，装甲}
function checkPointVoApi:getTechAddNum()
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

function checkPointVoApi:getResAddPercent()
	return self.resAddPercent
end
function checkPointVoApi:updateResAddPercent()
	local techAddTab=self:getTechAddNum()
    if techAddTab and techAddTab[1] then
        local addPercent=techAddTab[1] or 0
        self.resAddPercent=addPercent
    end
end




function checkPointVoApi:formatChapterDetail(sid,data)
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
function checkPointVoApi:getChapterDetail(sid)
	if sid and self.chapterDetail and self.chapterDetail[sid] then
		return self.chapterDetail[sid]
	end
	return nil
end

function checkPointVoApi:clearChapterDetail()
	self.chapterDetail={}
end

-- 获取某一章节的总星星数
function checkPointVoApi:getOneChapterStarNum(sid)
	local starNum=0
	local chapterVo=self:getCheckPointVoBySid(sid)
	if chapterVo~=nil then
		starNum = chapterVo.starNum
	end
	return starNum
end



--获得某一关卡的首次通关奖励,extratype是否弹出特定获取界面
function checkPointVoApi:showGetReward(reward,extratype,layerNum,afterCallBack,buffItem)
    local layer = CCLayer:create()
    sceneGame:addChild(layer,layerNum)
    self.rewardLayer = layer

    local function callback()
     
    end
    local sceneSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),callback)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    sceneSp:setContentSize(rect)
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum)*20-1)
    layer:addChild(sceneSp,1)


    local function showReward()
        local mIcon
        if reward then
	        mIcon=G_getItemIcon(reward,100,false,layerNum)
	    elseif buffItem then
	    	mIcon=G_getItemIcon(buffItem,100,false,layerNum)
	    end
        if mIcon then
            local function callback3()
                local lightSp1 = CCSprite:createWithSpriteFrameName("story_passLight1.png")
                lightSp1:setAnchorPoint(ccp(0.5,0.5))
                lightSp1:setPosition(ccp(320+7,G_VisibleSizeHeight/2+100))
                layer:addChild(lightSp1,2)

                local lightSp2 = CCSprite:createWithSpriteFrameName("story_passLight2.png")
                lightSp2:setAnchorPoint(ccp(0.5,0.5))
                lightSp2:setPosition(ccp(320+7,G_VisibleSizeHeight/2+100))
                layer:addChild(lightSp2,3)

                local particleS = CCParticleSystemQuad:create("public/optimize/story_pass.plist")
		        particleS:setScale(1.5)
		        particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
		        layer:addChild(particleS,4)

                local rotate = CCRotateBy:create(3,360)
		        local repeatForever1 = CCRepeatForever:create(rotate)
		        local reverseBy1 = rotate:reverse()
		        local repeatForever2 = CCRepeatForever:create(reverseBy1)

		        lightSp1:runAction(repeatForever1)
		        lightSp2:runAction(repeatForever2)
                
                local descBg = CCSprite:createWithSpriteFrameName("optimize_panel2TitleBg.png")
                descBg:setPosition(ccp(320,G_VisibleSizeHeight/2+300))
                layer:addChild(descBg,6)

                local descStr,getStr,leftBtnStr
                if reward then
                	descStr=getlocal("you_get_title")
                	getStr=reward.name.."x"..reward.num
                	leftBtnStr=getlocal("story_stayChapter")
                elseif buffItem then
	                descStr=getlocal("story_getNewBuffDesc")
	                getStr=getlocal(buffItem.name,{buffItem.num})
	                leftBtnStr=getlocal("story_gotoNext")
	            end
                

                local titleFontSize,titleFontColor = 22,ccc3(182,247,255)
                local lb=GetTTFLabelWrap(descStr,titleFontSize,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                lb:setAnchorPoint(ccp(0.5,0))
                lb:setColor(titleFontColor)
                descBg:addChild(lb)
                lb:setPosition(ccp(descBg:getContentSize().width/2,10))
                
                local getContentBg = CCSprite:createWithSpriteFrameName("optimize_blackAlphaBar.png")
                getContentBg:setPosition(ccp(320,G_VisibleSizeHeight/2-100))
                layer:addChild(getContentBg,7)

                local getFontSize,getFontColor = 20,ccc3(140,221,255)
                local getContentLb=GetTTFLabel(getStr,getFontSize)
                getContentLb:setPosition(getCenterPoint(getContentBg))
                getContentLb:setColor(getFontColor)
                getContentBg:addChild(getContentLb)

                

                local theMenu = CCMenu:create()
                local function stayChapter( ... )
                    self:removeRewardLayer()
                    if afterCallBack then
                    	afterCallBack()
                    end
                end

                local leftItem=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",stayChapter,nil,leftBtnStr,25,nil,8)
                theMenu:addChild(leftItem)

                if extratype then
	                local gotoStr
	                if extratype == 1 then--1——资源类，跳转至主基地；
	                	gotoStr = getlocal("story_gotoBase")
	                elseif extratype == 2 then--2——荣誉勋章，跳转至技能升级界面；
	                	gotoStr = getlocal("fight_fail_tip_14")
	                elseif extratype == 3 then--3——统帅书，跳转至角色信息；
	                	gotoStr = getlocal("fight_fail_tip_13")
	                elseif extratype == 4 then--4——装甲矩阵，跳转至矩阵界面；
	                	gotoStr = getlocal("story_gotoEquip")
	                elseif extratype == 5 then--5——配件，跳转至配件界面；
	                	gotoStr = getlocal("activity_heartOfIron_goto")
	                end
	                local function gotoFun( ... )
	                    self:removeRewardLayer()
	                    if afterCallBack then
	                    	afterCallBack(true)
	                    end
	                    if extratype == 1 then--1——资源类，跳转至主基地；
	                    	G_closeAllCommonDialog()
		                elseif extratype == 2 then--2——荣誉勋章，跳转至技能升级界面；
		                	G_goToDialog("playerSkill",3,true)
		                elseif extratype == 3 then--3——统帅书，跳转至角色信息；
		                	G_goToDialog("playerInfo",3,true)
		                	newGuidMgr:toNextAfterDone()
		                elseif extratype == 4 then--4——装甲矩阵，跳转至矩阵界面；
		                	G_goToDialog2("armorMatrix",layerNum+1,true)
		                elseif extratype == 5 then--5——配件，跳转至配件界面；
		                	G_goToDialog("au",layerNum+1,true)
		                end
	                end

	                local rightItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",gotoFun,nil,gotoStr,25,nil,8)
	                theMenu:addChild(rightItem)
	            end
	            theMenu:alignItemsHorizontallyWithPadding(50)
	            theMenu:setTouchPriority(-(layerNum)*20-2)
                theMenu:setAnchorPoint(ccp(1,0.5))
                theMenu:setPosition(ccp(320,G_VisibleSizeHeight/2-200))
                layer:addChild(theMenu,8)
            end
            mIcon:setScale(0)
            mIcon:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
            layer:addChild(mIcon,5)
            local ccScaleTo = CCScaleTo:create(0.6,150/mIcon:getContentSize().width)
            local ccScaleTo1 = CCScaleTo:create(0.1,(150+100)/mIcon:getContentSize().width)
            local ccScaleTo2 = CCScaleTo:create(0.1,150/mIcon:getContentSize().width)
            local callFunc3=CCCallFunc:create(callback3)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            local seq=CCSequence:create(acArr)
            mIcon:runAction(seq)
            newGuidMgr:toNextAfterDone()
        end
    end

    local callFunc=CCCallFunc:create(showReward)
    local delay=CCDelayTime:create(0.2)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)
end

function checkPointVoApi:removeRewardLayer()
	if self.rewardLayer then
		self.rewardLayer:removeAllChildrenWithCleanup(true)
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
	end
end

