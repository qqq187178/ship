--指挥官勋章
medalVoApi=
{
	exp = 0,--经验值
	medalTb=nil,--勋章集合
	medalPosTb = nil,--勋章每个位置装配信息{id1,id2,id3,id4,id5,id6}

	medalFragmentTb = nil,--勋章碎片集合
	medalPropTb = nil,--道具集合

	isHadData = false,--是否已经获取了数据，防止别的地方跳转时没有初始化

	--副本相关start
	fuBenData = nil,--每关的通关次数{s1={1,2,3},s2={1,1,0},关卡id={第一关通关数，第一关通关数，第一关通关数}}
	fuBenDataAc = nil,--活动副本通关次数{1,2,2}
	fuBenTs = nil,--挑战次数相关数据获取时间戳
	buyNum = nil,--当天购买‘挑战次数’次数
	leftNum = nil,--当天剩余可挑战次数
	--end

	medalInfoDialog = nil,
	schBoxInfo = nil,
	require "luascript/script/config/gameconfig/badgeCfg"
}

function medalVoApi:clear()
	self.exp = 0
	self.medalTb=nil
	self.medalPosTb = nil

	self.medalFragmentTb = nil
	self.medalPropTb = nil

	self.isHadData = false

	self.fuBenData = nil
	self.fuBenDataAc = nil
	self.fuBenTs = nil
	self.buyNum = nil
	self.leftNum = nil

	self.medalInfoDialog = nil
	self.schBoxInfo = nil
end

--勋章/纹章系统是否开启：1：开启，0：开关未开，2：等级不够
function medalVoApi:isOpenMedal()
	if base.medalSwitch==0 then
		return 0
	end
	local openLevel=self:getPermitLevel()
	local playerLv=playerVoApi:getPlayerLevel()
	if playerLv<openLevel then
		return 2,openLevel
	end
	return 1
end

--系统开放等级
function medalVoApi:getPermitLevel()
	return badgeCfg.main.unlocklevel
end

--系统显示等级
function medalVoApi:getShowLevel()
	return badgeCfg.main.showlevel
end

function medalVoApi:getNPCDecrease()
	return badgeCfg.main.NPCDecrease
end

--背包最大上限
function medalVoApi:getBagMaxNum()
	return badgeCfg.main.storageLimit
end
--获得勋章配置
function medalVoApi:getMedalCfgByType(mtype)
	if mtype then
		return badgeCfg.itemList[mtype]
	end
	return nil
end

--获得勋章碎片配置
function medalVoApi:getMedalFragmentCfgByType(ftype)
	if ftype then
		return badgeCfg.fragmentList[ftype]
	end
	return nil
end

function medalVoApi:getMedalSuitListForShow()
	local ids = {}
	local maxQuality = 0
	local addFlag
	for k,v in pairs(badgeCfg.suitList) do
		local medalCfgId = v.matchMetal[1]
		local medalCfg = self:getMedalCfgByType(medalCfgId)
		local quality = medalCfg.quality
		addFlag = true
		if quality >= 6 and base.medalSwitch2 == 1 then
			addFlag = false
		end
		if addFlag == true then
			if ids[quality] == nil then
				ids[quality] = {}
			end
			if maxQuality < quality then
				maxQuality = quality
			end
			table.insert(ids[quality], {k,medalCfgId})
		end
	end
	local function sortFunc(a,b)
        if a and b and a[1] and b[1] then
            return tonumber(RemoveFirstChar(a[1]))<tonumber(RemoveFirstChar(b[1]))
        end
    end
	for k,v in pairs(ids) do
		table.sort(v,sortFunc)
		ids[k] = v
	end
	return ids,maxQuality
end
--获得套装配置
function medalVoApi:getMedalSuitCfgByType(suitId)
	if suitId then
		return badgeCfg.suitList[suitId]
	end
	return nil
end

--得到某套装中某位置上勋章id
function medalVoApi:getSuitMatchMetalIdByPos(suitId,pos)
	local cfg = self:getMedalSuitCfgByType(suitId)
	if cfg and pos then
		return cfg.matchMetal[pos]
	end
	return nil
end

--获得细节套装配置
function medalVoApi:getMedalSuitDetailCfgById(sdId)
	if sdId then
		return badgeCfg.detailList[sdId]
	end
	return nil
end

function medalVoApi:getMedalSuitInclude(suitId)
	local cfg = self:getMedalSuitCfgByType(suitId)
	if cfg and cfg.include then
		return cfg.include
	end	
	return nil
end

--获得合成勋章所需碎片数量
function medalVoApi:getComposeCost(fragmentId)
	local cfg = self:getMedalFragmentCfgByType(fragmentId)
	if cfg and cfg.needNum then
		return cfg.needNum
	end
	return 999
end

--获得碎片分解可得勋章经验
function medalVoApi:decomposeGet(fragmentId)
	local cfg = self:getMedalFragmentCfgByType(fragmentId)
	if cfg and cfg.decompose then
		return cfg.decompose
	end
	return 0
end

function medalVoApi:getFubenCfgNum(fubenType)
	if fubenType == 0 then
		return SizeOfTable(badgeCfg.challenge)
	end
	return 1
end

function medalVoApi:getFubenCfgByIndex(index,fubenType)
	if fubenType == 1 then
		return badgeCfg.schallenge
	end

	if index and index > 0 and index <= self:getFubenCfgNum(fubenType) then
		return badgeCfg.challenge[index]
	end
	return nil
end

--获得副本某章节所有关卡奖励集合（显示用）
function medalVoApi:getFubenCfgRewardTb(index,fubenType)
	local chapterCfg = self:getFubenCfgByIndex(index,fubenType)
	if chapterCfg and SizeOfTable(chapterCfg) > 0 then
		local rewardTb = {}
		local len = SizeOfTable(chapterCfg)
		for i=1,len do
			local challengeCfg = chapterCfg[i]
			local challengeReward = {}
			if challengeCfg.pool then
				local poolReward = badgeCfg.reward[challengeCfg.pool].pool
				if poolReward then
					challengeReward=FormatItem(poolReward,false,true)
			    end
			end
			--todo 活动副本需要从活动配置中获取奖池
			if challengeCfg.exp then
				local expReward = FormatItem({badge={{exp=challengeCfg.exp,index=1}}},true,true)
			    table.insert(challengeReward,1,expReward[1])
			end
			rewardTb[i] = challengeReward
		end
		return rewardTb
	end
	return nil
end

--章节索引index 章节中某关卡索引index2
function medalVoApi:getFuBenDetailData(index,index2,fubenType)
	local detailData={}
	local chapterCfg = self:getFubenCfgByIndex(index,fubenType)
	if chapterCfg and index2 and index2 > 0 and index2 <= SizeOfTable(chapterCfg) then
        local challengeCfg = chapterCfg[index2]
        if challengeCfg then
			if challengeCfg.exp then
				detailData.reward=FormatItem({badge={{exp=challengeCfg.exp,index=1}}},true,true)
			end
			if challengeCfg.pool then
				local poolReward = badgeCfg.reward[challengeCfg.pool].pool
				if poolReward then
					detailData.pool=FormatItem(poolReward,false,true)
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
			end
			detailData.tank={{},{},{},{},{},{}}
			if challengeCfg.tank then
				for k,v in pairs(challengeCfg.tank) do
					if v and SizeOfTable(v)>0 then
						local type="o"
						local name,pic,desc,id,noUseIdx,eType,equipId=getItem(v[1],type)
						local num=tonumber(v[2])
						detailData.tank[k]={name=name,num=num,pic=pic,desc=desc,id=id,type=type,key=v[1],eType=eType,equipId=equipId}
					end
				end
			end
		end
	end
	return detailData
end

--获得副本每日初始挑战次数
function medalVoApi:getFuBenInitNum()
	return badgeCfg.main.freeNum
end

--获得副本每日最大购买次数
function medalVoApi:getFuBenMaxBuyNum()
	local vip = playerVoApi:getVipLevel()
	if vip and badgeCfg.main.VIPBuy[vip] then
		return badgeCfg.main.VIPBuy[vip]
	end
	return badgeCfg.main.VIPBuy[0]
end

--获得副本每次购买的挑战次数
function medalVoApi:getFuBenEachBuyNum()
	return badgeCfg.main.buyGet
end

--获取副本购买挑战次数花费的钻石
function medalVoApi:getFuBenBuyNumCost()
	local cnum = self:getBuyNum()
    cnum = cnum + 1
    if cnum > SizeOfTable(badgeCfg.main.buyPrice) then
		cnum = SizeOfTable(badgeCfg.main.buyPrice)
	end
	return badgeCfg.main.buyPrice[cnum]
end

--得到副本每一个难度扫荡需要通关次数
function medalVoApi:getFuBenRaidNeedPassNum()
	return badgeCfg.main.fastLimit
end

--战斗力引导 start
--品质所对应加分
function medalVoApi:getQualityScore(quality)
	for k,v in pairs(badgeCfg.main.qList) do
		if v == quality and badgeCfg.main.quality[k] then
			return badgeCfg.main.quality[k]
		end
	end
	return 0
end

--品质所对应最大等级
function medalVoApi:getQualityMaxLv(quality)
	for k,v in pairs(badgeCfg.main.qList) do
		if v == quality and badgeCfg.main.qLevel[k] then
			return badgeCfg.main.qLevel[k]
		end
	end
	return 0
end


--品质所对应最大突破
function medalVoApi:getQualityMaxRank(quality)
	for k,v in pairs(badgeCfg.main.qList) do
		if v == quality and badgeCfg.main.qBtLevel[k] then
			return badgeCfg.main.qBtLevel[k]
		end
	end
	return 0
end

function medalVoApi:getMaxquality()
	return badgeCfg.main.maxquality
end

function medalVoApi:getEquipNum()
	return badgeCfg.main.equipNum
end

function medalVoApi:getSectionRate()
	return badgeCfg.main.sectionRate
end
--战斗力引导 end

--初始化勋章数据 callBack 正常获取结果后回调， notOpenCallBack 功能尚未开启时回调
function medalVoApi:getInitData(callBack,notOpenCallBack,showPrompt)
	local flag, needLv = self:isOpenMedal()
	if flag ~= 1 then
		if notOpenCallBack then
			notOpenCallBack()
		end
		if showPrompt == true and flag == 2 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_openLevel",{needLv}),28)
		end
		do return end
	end

	local function getDataback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	--base 通用逻辑初始化数据
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:medalGetData(getDataback)
end

function medalVoApi:getFuBenInitData(callBack)
	if self:isOpenMedal()~=1 then
		do return end
	end

	local function getDataback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	if sData and sData.data then
        	    if sData.data.schallenge then
	        		self:resetFubenAcData(sData.data.schallenge)
	        	end
	        	if sData.data.challenge then
	        		self:initFuBenData(sData.data.challenge)
	        	end

				if sData.data.info2 then
					self.schBoxInfo = sData.data.info2
				end
		
        	end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:medalGetFubenData(getDataback)
end

function medalVoApi:initData(data)
	if data then
		local getAllData = true
		if data.exp then
			self.exp = tonumber(data.exp)
		else
			getAllData = false
		end
		if data.info then
			--类型{mID={cfgID,lv},mID={m1,10}}
			self.medalTb={}
			require "luascript/script/game/gamemodel/medal/medalVo"
			for k,v in pairs(data.info) do
				local vo = medalVo:new()
				vo:initWithData(k,v)
				self.medalTb[vo.id] = vo
			end
		else
			getAllData = false
		end

		if data.info2 then
			self.schBoxInfo = data.info2
		else
			getAllData = false
		end

		if data.used then
			--类型{mID,mID,mID,mID,mID,mID}--6个位置上装配的勋章ID
			self.medalPosTb = data.used
		else
			getAllData = false
		end
		if data.fragment then
			--类型{fID=100,fID=200}
			self.medalFragmentTb = {}
			require "luascript/script/game/gamemodel/medal/medalFragmentVo"
			for k,v in pairs(data.fragment) do
				if v and tonumber(v) > 0 then
					local vo = medalFragmentVo:new()
					vo:initWithData(k,v)
					self.medalFragmentTb[vo.id] = vo
				end
			end
		else
			getAllData = false
		end
		if data.material or data.expPro or data.box then
			--类型{pID=100,pID=200}
			self.medalPropTb = {}
			require "luascript/script/game/gamemodel/medal/medalPropVo"
			if data.material then
				for k,v in pairs(data.material) do
					local vo = medalPropVo:new()
					vo:initWithData(k,v)
					self.medalPropTb[vo.id] = vo
				end
			end
			if data.expPro then
				for k,v in pairs(data.expPro) do
					local vo = medalPropVo:new()
					vo:initWithData(k,v)
					self.medalPropTb[vo.id] = vo
				end
			end
			if data.box then
				for k,v in pairs(data.box) do
					local vo = medalPropVo:new()
					vo:initWithData(k,v)
					self.medalPropTb[vo.id] = vo
				end
			end
		end
		if data.material == nil or data.expPro == nil or data.box == nil then
			getAllData = false
		end

		if data.challenge then
            self:initFuBenData(data.challenge)
        else
			getAllData = false
		end
		if getAllData == true then
			self.isHadData = true
		end
		eventDispatcher:dispatchEvent("medal.data.refresh")
		eventDispatcher:dispatchEvent("player.sys.tipRefresh",{})
		eventDispatcher:dispatchEvent("player.dialogtab1.refresh",{})
	end
end

-- 徽章副本宝箱进度
function medalVoApi:getFubenBoxSch()
	local sch = 0
	if self.schBoxInfo and self.schBoxInfo.n then
		sch = self.schBoxInfo.n
	end
	return sch
end

-- 徽章副本宝箱领取数据
function medalVoApi:getFubenBoxGetInfo()
	local schBoxInfo = {0, 0, 0, 0, 0, 0}
	if self.schBoxInfo and self.schBoxInfo.box then
		schBoxInfo = self.schBoxInfo.box
	end
	return schBoxInfo
end

-- 徽章副本优化某个宝箱的配置
function medalVoApi:getFubenBoxCfg(bIdx)
	if bIdx then
		return badgeCfg.newBoxList[bIdx]
	else
		return badgeCfg.newBoxList
	end
end

-- 徽章副本宝箱领取状态 -- 0 未达到条件  1 可领取  2 已领取
function medalVoApi:getBoxRFlag(boxIndex)
	local boxData = self:getFubenBoxGetInfo()
    local rFlag = 0
    local allBoxCfg = self:getFubenBoxCfg()
	local curSch = self:getFubenBoxSch()
    if boxData and boxData[boxIndex] then
        local bCfg = allBoxCfg[boxIndex]
        local tInfo = boxData[boxIndex]
        if curSch >= bCfg.need then
            if tInfo <= 0 then -- 可领奖
                rFlag = 1
            else
                rFlag = 2
            end
        else
            rFlag = 0
        end
    end

    return rFlag
end

-- 判断是不是有可以领取的进度宝箱奖励
function medalVoApi:checkHasBoxR()
	local hasR = false
	local bList = self:getFubenBoxCfg()
	for i = 1, #bList, 1 do
		if self:getBoxRFlag(i) == 1 then
			hasR = true
			do break end
		end
	end
	return hasR
end

function medalVoApi:checkIfHadData()
	return self.isHadData
end

function medalVoApi:initFuBenData(challenge)
	if challenge then
		self.fuBenData = challenge.data
		self.buyNum = challenge.buy
		self.leftNum = challenge.n
        self.fuBenTs = challenge.t
    end
end

function medalVoApi:resetFubenAcData(schallenge)
	self.fuBenDataAc = schallenge
end

--获得背包里面的所有徽章和碎片，并按套装分类
function medalVoApi:getAllBagTb()
	local mTb = {}
	local hasNum=0

	local function callFun()
		hasNum=0
		if self.medalFragmentTb then
			for k,v in pairs(self.medalFragmentTb) do
				if v and v.id and v:getNum()>0 and v:getCfg().quality<=5 then
					local cfg=v:getCfg()
					local obj={badge={{index=1}}}
					obj.badge[1][v.id]=1
					local rd=FormatItem(obj)[1]
					rd.num=v.num
					rd.fid=v.id
					rd.isTip=v:getCfg().quality>3
					-- rd.vo=v

					if mTb[cfg.quality]==nil then
						mTb[cfg.quality]={}
					end
					if mTb[cfg.quality][cfg.nameClass]==nil then
						mTb[cfg.quality][cfg.nameClass]={}
					end
					hasNum=hasNum+1
					table.insert(mTb[cfg.quality][cfg.nameClass],rd)
				end
			end
		end

		if self.medalTb then
			for k,v in pairs(self.medalTb) do
				if v and v.mtype and v:checkIfPosed()==false and v:getCfg().quality<=5 then
					local cfg=v:getCfg()
					local obj={badge={{index=1}}}
					obj.badge[1][v.mtype]=1
					local rd=FormatItem(obj)[1]
					rd.fid=v.id
					rd.num=1
					rd.isTip=v:getCfg().quality>3

					-- rd.vo=v

					if mTb[cfg.quality]==nil then
						mTb[cfg.quality]={}
					end
					if mTb[cfg.quality][cfg.nameClass]==nil then
						mTb[cfg.quality][cfg.nameClass]={}
					end
					hasNum=hasNum+1
					table.insert(mTb[cfg.quality][cfg.nameClass],rd)
				end
			end
		end
	end

	callFun()

	local function cxxfun()
		callFun()
	end
	if hasNum<1 then
        medalVoApi:getInitData(cxxfun)
    end

    -- for k1,v1 in pairs(mTb) do
    -- 	for k2,v2 in pairs(v1) do
    -- 		for k3,v3 in pairs(v2) do
    -- 			print(#mTb,"...........f......",k1,k2,k3)
    -- 			G_dayin(v3)
    -- 		end
    -- 	end
    -- end
	return mTb,hasNum
end

--获取所有的勋章集合，背包中显示使用
function medalVoApi:getMedalsForBag()
	if self.medalTb then
		local medals = {}
		for k,v in pairs(self.medalTb) do
			if v and v.id then
				table.insert(medals, v)
			end
		end
		local function sortFunc(a,b)
			if a and b then
	            if a:checkIfPosed() == b:checkIfPosed()then
		            if a:getLevel() == b:getLevel() then
		            	return a:getCfgIdToNumber()>b:getCfgIdToNumber()
		            end
		            return a:getLevel()>b:getLevel()
		        end
		        return a:checkIfPosed()
	        end
        end
        table.sort(medals,sortFunc)

        local medals2 = {}
        for i=1,SizeOfTable(medals) do
        	table.insert(medals2, medals[i].id)
        end
		return medals2
	end
	return nil
end

function medalVoApi:getMedalFragmentForBag()
	if self.medalFragmentTb then
		local fragment = {}
		for k,v in pairs(self.medalFragmentTb) do
			if v and v.id and v:getNum() > 0 then
				table.insert(fragment, v)
			end
		end
		local function sortFunc(a,b)
			if a and b then
	            if a:getCfgQuality() == b:getCfgQuality()then
		            return a:getIdToNumber()>b:getIdToNumber()
		        end
		        return a:getCfgQuality() > b:getCfgQuality()
	        end
        end
        table.sort(fragment,sortFunc)

        local fragment2 = {}
        for i=1,SizeOfTable(fragment) do
        	table.insert(fragment2, fragment[i].id)
        end

		return fragment2
	end
	return nil
end

function medalVoApi:getMedalFragmentTb()
	return self.medalFragmentTb
end

function medalVoApi:getMedalPropForBag()
	if self.medalPropTb then
		local prop = {}
		for k,v in pairs(self.medalPropTb) do
			if v and v.id and v:getNum() > 0 then
				table.insert(prop, v)
			end
		end

		local function sortFunc(a,b)
			if a and b then
				local aSortId,aIndex = a:getSortId()
				local bSortId,bIndex = b:getSortId()
	            if aSortId == bSortId then
		            return aIndex>bIndex
		        end
		        return aSortId > bSortId
	        end
        end
        table.sort(prop,sortFunc)

        local prop2 = {}
        for i=1,SizeOfTable(prop) do
        	table.insert(prop2, prop[i].id)
        end

		return prop2
	end
	return nil
end

function medalVoApi:getMedalPropVo(propId)
	if self.medalPropTb and self.medalPropTb[propId] then
		return self.medalPropTb[propId]
	end
	return nil
end

function medalVoApi:getPropItemFormat(propId)
	local propVo = self:getMedalPropVo(propId)
	if propVo then
		local rewardTb = {}
		rewardTb[propId]=propVo:getNum()
		return {badge=rewardTb}
	end
	return nil
end

function medalVoApi:getPropItemFormat2(propId)
	local propVo = self:getMedalPropVo(propId)
	if propVo then
		local rewardTb = {}
		rewardTb[propId]=propVo:getNum()
		return {badge=rewardTb}
	end
	local rewardTb = {}
	rewardTb[propId]=0
	return {badge=rewardTb}
end

--得到可以装配到某位置上的所有的勋章(withPosed  是否包含已经装配的徽章)
function medalVoApi:getMedalsByPos(pos,withPosed)
	if pos then
		pos = tonumber(pos)
	end
	if withPosed == nil then
		withPosed = true
	end
	if self.medalTb and pos then
		local medals
		for k,v in pairs(self.medalTb) do
			if v then
				local posCfg = v:getCfgPos()
				local isPosed = v:checkIfPosed()
				if posCfg and posCfg == pos then
					if isPosed == false or (isPosed == true and withPosed == true) then
						if medals == nil then
						   medals = {}
						end
						table.insert(medals, v)
					end
				end
			end
		end

		if medals then
			local function sortFunc(a,b)
				if a and b then
		            if a:getLevel() == b:getLevel() then
		            	return a:getCfgIdToNumber()>b:getCfgIdToNumber()
		            end
		            return a:getLevel()>b:getLevel()
		        end
	        end
	        table.sort(medals,sortFunc)

	        local medals2 = {}
	        for i=1,SizeOfTable(medals) do
	        	table.insert(medals2, medals[i].id)
	        end
			return medals2
		end

	end
	
	return nil
end

--是否有徽章可装但未装到位置上
function medalVoApi:checkIfMedalCanButNotWear()
	for i=1,6 do
		local medalId = self:getMedalIDByPos(i)
        if medalId == nil or medalId == 0 then--未装
			if self:checkIfHadMedalInPos(i) == true then--有可装
				return true
			end
		end
	end
	return false
end

--是否有可装配到当前位置的徽章
function medalVoApi:checkIfHadMedalInPos(pos)
	if self.medalTb and pos then
		for k,v in pairs(self.medalTb) do
			if v then
				local posCfg = v:getCfgPos()
				if posCfg and posCfg == pos then
					return true
				end
			end
		end
	end
	return false
end

function medalVoApi:getMedalVoById(medalId)
	if self.medalTb and medalId then
		return self.medalTb[medalId]
	end
	return nil
end

function medalVoApi:getMedalFragmentVoById(fragmentId)
	if self.medalFragmentTb and fragmentId then
		return self.medalFragmentTb[fragmentId]
	end
	return nil
end

function medalVoApi:getBagNumForItem(key)
	-- G_dayin(self.medalFragmentTb)
	local vo=self:getMedalFragmentVoById(key)
	return vo and vo.num or 0
end

function medalVoApi:getBagNumForItem2(key)
	-- G_dayin(self.medalPropTb)
	local vo=self:getMedalPropVo(key)
	return vo and vo.num or 0
end

--获得某位置上已装配的勋章ID
function medalVoApi:getMedalIDByPos(pos)
	if self.medalPosTb and pos > 0 and pos <= SizeOfTable(self.medalPosTb) then
		return self.medalPosTb[pos]
	end
	return nil
end


function medalVoApi:getColorByQuality(quality)
	local color=G_attributeColor
	if quality then
	    if tonumber(quality)==1 then
	        color=G_attributeColor
	    elseif tonumber(quality)==2 then
	        color=G_PropertyColor18
	    elseif tonumber(quality)==3 then
	        color=G_PropertyColor19
	    elseif tonumber(quality)==4 then
	        color=G_PropertyColor20
	    elseif tonumber(quality)==5 then
	        color=G_PropertyColor21
	    end
	end
    return color
end

function medalVoApi:getAttrByType(attType)
	local attrStr,pic="",""
	if attType==1 then
		pic="pro_ship_attack.png"
		attrStr=getlocal("tankAtk")
	elseif attType==2 then
		pic="pro_ship_life.png"
		attrStr=getlocal("tankBlood")
	elseif attType==3 then
		pic="skill_01.png"
		attrStr=getlocal("sample_skill_name_101")
	elseif attType==4 then
		pic="skill_02.png"
		attrStr=getlocal("sample_skill_name_102")
	elseif attType==5 then
		pic="skill_03.png"
		attrStr=getlocal("sample_skill_name_103")
	elseif attType==6 then
		pic="skill_04.png"
		attrStr=getlocal("sample_skill_name_104")
	elseif attType==98 then
        pic="pro_ship_attack.png"
		attrStr=getlocal("property_dmgIndirect")
	elseif attType==99 then
        pic="skill_01.png"
		attrStr=getlocal("property_hpTotal")
	end
    return attrStr,pic
end

function medalVoApi:getMedalAttByLvAndRank(medalCfgId,lv,rank)
	local cfg = self:getMedalCfgByType(medalCfgId)
	local result = {0,0,0,0,0,0}
	local rankAdd = 0
	if rank > 0 then
		rank = math.min(rank,SizeOfTable(cfg.btGrow))
		rankAdd = cfg.btGrow[rank] * 0.01
	end

	lv = math.min(lv, cfg.maxLevel)

	for k,v in pairs(cfg.att) do
		local atype = cfg.attType[k]
		if atype then
			result[atype] = (v+ cfg.lvGrow[k] * (lv-1)) * 0.01 * (1 + rankAdd)
		end
	end
	return result
end
--获取装配的勋章的总属性 shipType 船类型（1-战列舰，2-潜艇，4-护卫舰，8-航空母舰)
function medalVoApi:getEquipedAttr(shipType)
	local tb={0,0,0,0,0,0}
	if self.medalPosTb then
		for k,v in pairs(self.medalPosTb) do
			local id=v
			-- print("id~~~~~~",id)
			if id and id~=0 then
				local medalVo = self:getMedalVoById(id)
				if medalVo then
					local attTb = medalVo:getAtt()
					if attTb then
						for kk,vv in pairs(attTb) do
							if vv and vv > 0 then
								if tb[kk]==nil then
									tb[kk]=vv
								else
									tb[kk] = tb[kk] + vv
								end
							end
						end
					end
				end
			end
		end
	end
	if shipType then--显示到舰船的详情面板上时需要加上套装增加的属性
		local suitDTb=self:getSuit()
		for k,v in pairs(suitDTb) do
			if v and type(v) == "table" and v[2] then
				local detailCfg = badgeCfg.detailList[v[2]]
				if detailCfg and detailCfg.type == 1 and (detailCfg.shipType == shipType or detailCfg.shipType == 15) and detailCfg.attType then
					for kk,vv in pairs(detailCfg.attType) do
						tb[vv] = tb[vv] + detailCfg.att[kk] * 0.01
					end
				end
			end
		end
	end
	return tb
end

--返回已装配的徽章中某套装需求数量
function medalVoApi:getMedalPosedNumBySuitType(suitType)
	local posedNum = 0
	if suitType and self.medalPosTb then
        for k,v in pairs(self.medalPosTb) do
        	if v and v ~= 0 then
	        	local medalVo = self:getMedalVoById(v)
	        	if medalVo and medalVo.mtype then
		        	local medalCfg = self:getMedalCfgByType(medalVo.mtype)
		        	if medalCfg and medalCfg.suitType and medalCfg.suitType == suitType then
                        posedNum = posedNum + 1
		        	end
		        end
	        end
        end
	end
	return posedNum
end

function medalVoApi:getSuit()
	local suitTb = {}
	if self.medalPosTb then
        for k,v in pairs(self.medalPosTb) do
        	if v and v ~= 0 then
	        	local medalVo = self:getMedalVoById(v)
	        	if medalVo and medalVo.mtype then
		        	local medalCfg = self:getMedalCfgByType(medalVo.mtype)
		        	if medalCfg and medalCfg.suitType then
                        if suitTb[medalCfg.suitType] == nil then
                        	suitTb[medalCfg.suitType] = 1
                        else
                        	suitTb[medalCfg.suitType] = suitTb[medalCfg.suitType] + 1
                        end
		        	end
		        end
	        end
        end
	end
	local suitDTb = {}
	for k,v in pairs(suitTb) do
		if v and v > 0 then
			local suitCfg = badgeCfg.suitList[k]
			if suitCfg and suitCfg.include then
				for kk,vv in pairs(suitCfg.include) do
					local detailCfg = badgeCfg.detailList[vv]
					if detailCfg and v >= detailCfg.needNum then
                        table.insert(suitDTb,{k,vv})
					end
				end
			end
		end
	end

	return suitDTb
	-- return {{"s1","ss1"},{"s1","ss2"},{"s1","ss3"}}
end

--获得套装中增加内矿资源产出速度的值
function medalVoApi:getSuitValueForProduceSpeed()
	local value = 0
	local medalSuit = self:getSuit()
	if medalSuit then
		for k,v in pairs(medalSuit) do
		    if v and type(v) == "table" and v[2] then
			    local suitDcfg = self:getMedalSuitDetailCfgById(v[2])
			    if suitDcfg and suitDcfg.type == 2 then
			        value=value+suitDcfg.att*0.01
			    end
		    end
		end
	end
	return value
end

--获得徽章的强度
function medalVoApi:getMedalStrong(medalCfgId, medalLv, medalRank)
	if medalCfgId then
		local medalCfg = self:getMedalCfgByType(medalCfgId)
		if medalCfg then
			local rankAdd = 0
			if medalRank and medalRank > 0 and medalRank <= SizeOfTable(medalCfg.btGrow) then
				rankAdd = medalCfg.btGrow[medalRank] * 0.01
			end
            local strong = medalCfg.baseStr
            local attStrong = 0
            if medalCfg.attType then
            	for i=1,SizeOfTable(medalCfg.attType) do
            		local typeIndex = medalCfg.attType[i]
            		if typeIndex then
            			if typeIndex == 1 or typeIndex == 2 then
                            attStrong = attStrong + (medalCfg.att[i] + medalCfg.lvGrow[i] * (medalLv-1)) * 0.01 * (1+rankAdd) * 1000
            			elseif typeIndex ==3 or typeIndex == 4 or typeIndex == 5 or typeIndex == 6 then
                            attStrong = attStrong + (medalCfg.att[i] + medalCfg.lvGrow[i] * (medalLv-1))* 0.01 * (1+rankAdd) * 1600
            			end
            		end
            	end
            end
            return math.floor(strong+attStrong)
		end
	end
	return 0
end

function medalVoApi:getMedalStrongByMedalTb(medalTb)
	if medalTb and type(medalTb) == "table" then
		local strong = 0
		local suitTb = {}
		for i=1,SizeOfTable(medalTb) do
			if medalTb and medalTb[i] and medalTb[i]~= 0 and medalTb[i] ~= "" then
				local myArr=Split(medalTb[i],"-")
				mCfgId = myArr[1]
				mLevel = tonumber(myArr[2])
				mRank=tonumber(myArr[3])
				strong = strong + self:getMedalStrong(mCfgId, mLevel, mRank)
                
                --计算套装
				local medalCfg = self:getMedalCfgByType(mCfgId)
	        	if medalCfg and medalCfg.suitType then
                    if suitTb[medalCfg.suitType] == nil then
                    	suitTb[medalCfg.suitType] = 1
                    else
                    	suitTb[medalCfg.suitType] = suitTb[medalCfg.suitType] + 1
                    end
	        	end
			end
		end

		local suitDTb = {}
		for k,v in pairs(suitTb) do
			if v and v > 0 then
				local suitCfg = badgeCfg.suitList[k]
				if suitCfg and suitCfg.include then
					for kk,vv in pairs(suitCfg.include) do
						local detailCfg = badgeCfg.detailList[vv]
						if detailCfg and v >= detailCfg.needNum then
		                    strong = strong + detailCfg.strength
						end
					end
				end
			end
		end

		return strong
	end
	return 0
end

function medalVoApi:getUserMedalStrong()
	local posTb = {}
	if self.medalPosTb then
        for i=1,SizeOfTable(self.medalPosTb) do
        	local str = ""
        	local medalId = self.medalPosTb[i]
        	if medalId and medalId ~= "" and medalId ~= 0 then
        		local medalVo = self:getMedalVoById(medalId)
        		if medalVo then
        			str = medalVo:getCfgId().."-"..medalVo:getLevel().."-"..medalVo:getRank()
        		end
            end
            posTb[i] = str
        end
	end
	return self:getMedalStrongByMedalTb(posTb)
end

function medalVoApi:checkIfGetByCfgId(medalType)
	if self.medalTb then
		for k,v in pairs(self.medalTb) do
			if v and v:getCfgId() == medalType then
				do return true end
			end
		end
	end
	return false
end

----获取玩家所得徽章图标 
function medalVoApi:getMedalIcon(medalId,clickIconCallBack,withBg,withPosedIcon,withPos)
	local medalVo = self:getMedalVoById(medalId)
    if medalVo then
    	local function showInfoHandler(idx)
			if clickIconCallBack then
				clickIconCallBack(idx)
			end
		end
		local iconBg = self:getMedalCfgIcon(medalVo.mtype,showInfoHandler,withBg)
        local bgMoveSpace = 0
        if withBg == true then
        	bgMoveSpace = 10
        end
        local lvStr = G_LV()..medalVo:getLevel().."/"..medalVo:getCfgMaxLevel()
        local lvLb = GetTTFLabelWrap(lvStr,G_getLS(18,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)--icon:getContentSize().width
	    lvLb:setAnchorPoint(ccp(0.5,0))
	    lvLb:setPosition(ccp(iconBg:getContentSize().width/2,bgMoveSpace))
	    iconBg:addChild(lvLb)
	    lvLb:setTag(1)

	    local rank = medalVo:getRank()--徽章突破等级
	    if rank > 0 then
	    	local starSize = 18
	    	local startX = (iconBg:getContentSize().width - rank * starSize)/2 + starSize/2
	    	local startY = iconBg:getContentSize().height-(starSize-2)/2 - bgMoveSpace
	    	for i=1,rank do
	    		local starSp=CCSprite:createWithSpriteFrameName("battle_result_star.png")
			    if starSp then
			    	starSp:setScale((starSize-2)/starSp:getContentSize().width)
				    starSp:setAnchorPoint(ccp(0.5,0.5))
				    starSp:setPosition(startX + (i - 1) * starSize,startY)
				    iconBg:addChild(starSp)
				end
	    	end
		end

	    
	    if medalVo:checkIfPosed() == true and withPosedIcon == true then
            --添加已装配图标
            local maxSp = CCSprite:createWithSpriteFrameName("medal_equipedIcon.png")
            -- maxSp:setScale(0.5)
		    maxSp:setAnchorPoint(ccp(0.5,0.5))
		    maxSp:setPosition(iconBg:getContentSize().width-5-bgMoveSpace,iconBg:getContentSize().height-5-bgMoveSpace)
		    iconBg:addChild(maxSp)
	    end    

	    if medalVo:checkIfCanEvolution() == true then
	    	local breakCost = medalVo:getBreakCost()
            breakCost = FormatItem(breakCost)
            local isEnought = true
            for k,v in pairs(breakCost) do
                local hadNum = 0
                if v.eType == "mf" then
                    local fragmentVo = self:getMedalFragmentVoById(v.key)
                    if fragmentVo then
                        hadNum = fragmentVo:getNum()
                    end
                elseif v.eType == "mp" then
                    local propVo = self:getMedalPropVo(v.key)
                    if propVo then
                        hadNum = propVo:getNum()
                    end
                end

                if hadNum < v.num then
                    isEnought = false
                    break
                end
            end
            if isEnought == true then
	            --添加可突破图标
	            local numBgSp = CCSprite:createWithSpriteFrameName("NumBg.png")
			    numBgSp:setAnchorPoint(ccp(1,1))
			    iconBg:addChild(numBgSp)
	            numBgSp:setPosition(iconBg:getContentSize().width-bgMoveSpace,iconBg:getContentSize().height-bgMoveSpace)
            end
	    end

	    if withPos and withPos == true then
	    	local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..medalVo:getCfgPos()..".png")
	    	if posIcon then
		        posIcon:setAnchorPoint(ccp(0,1))
		        posIcon:setPosition(0,iconBg:getContentSize().height)
		        posIcon:setScale(0.9)
		        iconBg:addChild(posIcon)
			end
		end
	    return iconBg
	end
    return LuaCCSprite:createWithSpriteFrameName("medal_pos_box.png",function()end)
end

--获取徽章配置图标
function medalVoApi:getMedalCfgIcon(medalCfgId,clickIconCallBack,withBg,withPos)
	local function showInfoHandler(hd,fn,idx)
		if clickIconCallBack then
			clickIconCallBack(idx)
		end
	end
    local medalCfg = self:getMedalCfgByType(medalCfgId)
    local iconBg = LuaCCSprite:createWithSpriteFrameName("medal_icon_quality"..medalCfg.quality..".png",showInfoHandler)
    
    local posPic = "medal_icon_pos"..medalCfg.part.."_color"..medalCfg.quality..".png"
    local posAdd=CCSprite:createWithSpriteFrameName(posPic)
    posAdd:setAnchorPoint(ccp(0.5,0.5))
    posAdd:setPosition(getCenterPoint(iconBg))
    iconBg:addChild(posAdd)

    local icon=CCSprite:createWithSpriteFrameName("medal_icon_"..medalCfg.nameClass..".png")
    icon:setScale(0.8)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(getCenterPoint(iconBg))
    iconBg:addChild(icon)

    if withBg and withBg == true then
    	local posBox = CCSprite:createWithSpriteFrameName("medal_pos_box.png")
    	posBox:addChild(iconBg)
    	iconBg:setPosition(getCenterPoint(posBox))
    	return posBox
    end

    if withPos and withPos == true then
    	local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..medalCfg.part..".png")
    	if posIcon then
	        posIcon:setAnchorPoint(ccp(0,1))
	        posIcon:setPosition(0,iconBg:getContentSize().height)
	        posIcon:setScale(0.9)
	        iconBg:addChild(posIcon)
		end
	end
    return iconBg
end

----获取玩家徽章图标 
function medalVoApi:getMedalIconWithData(medalCfgId,medalLv,medalRank,clickIconCallBack,withBg)
	local medalCfg = self:getMedalCfgByType(medalCfgId)
    if medalCfg then
    	local function showInfoHandler(idx)
			if clickIconCallBack then
				clickIconCallBack(idx)
			end
		end
		local iconBg = self:getMedalCfgIcon(medalCfgId,showInfoHandler,withBg)

        if medalLv then
	        local lvStr = G_LV()..medalLv.."/"..medalCfg.maxLevel
	        local lvLb = GetTTFLabelWrap(lvStr,G_getLS(18,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)--icon:getContentSize().width
		    lvLb:setAnchorPoint(ccp(0.5,0))
		    if withBg then
		    	lvLb:setPosition(ccp(iconBg:getContentSize().width/2,10))
		    else
			    lvLb:setPosition(ccp(iconBg:getContentSize().width/2,0))
			end
		    iconBg:addChild(lvLb)
		    lvLb:setTag(1)
		end

	    if medalRank > 0 then
	    	local startX = (iconBg:getContentSize().width - medalRank * 20)/2+10
	    	for i=1,medalRank do
	    		local starSp=CCSprite:createWithSpriteFrameName("battle_result_star.png")
			    if starSp then
			    	starSp:setScale(0.2)
				    starSp:setAnchorPoint(ccp(0.5,0.5))
				    starSp:setPosition(startX + (i - 1) * 20,iconBg:getContentSize().height-15)
				    iconBg:addChild(starSp)
				end
	    	end
		end
	    return iconBg
	end
    return CCSprite:createWithSpriteFrameName("medal_pos_box.png")
end

function medalVoApi:getMedalFragmentIcon(fragmentId,isShowNum,clickIconCallBack)
	local fragmentCfg = self:getMedalFragmentCfgByType(fragmentId)
	if fragmentCfg == nil then
		do return nil end
	end
	local function showInfoHandler(idx)
		if clickIconCallBack then
			clickIconCallBack(idx)
		end
	end
    local icon = self:getMedalCfgIcon(fragmentCfg.metal,showInfoHandler)

    if icon then
	    local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
	    fragmentSp:setAnchorPoint(ccp(1,1))
	    fragmentSp:setPosition(ccp(icon:getContentSize().width+2,icon:getContentSize().height+4))
	    icon:addChild(fragmentSp)
	    local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..fragmentCfg.part..".png")
		if posIcon then
	        posIcon:setAnchorPoint(ccp(0,1))
	        posIcon:setPosition(0,icon:getContentSize().height)
	        posIcon:setScale(0.9)
	        icon:addChild(posIcon)
		end
	end

    if isShowNum == nil then
    	isShowNum = true
    end
    if isShowNum == true and icon then
		if self.medalFragmentTb and self.medalFragmentTb[fragmentId] then
			local fragmentVo = self.medalFragmentTb[fragmentId]
			local hadNum = fragmentVo:getNum()
	        local numLb = GetTTFLabel("x"..FormatNumber(hadNum),G_t5)
		    numLb:setAnchorPoint(ccp(1,0))
		    numLb:setPosition(ccp(icon:getContentSize().width,0))
		    icon:addChild(numLb)

		    --添加可合成图标
		    if hadNum >= fragmentCfg.needNum and self:checkIfGetByCfgId(fragmentCfg.metal) == false then
		        local hcSp = CCSprite:createWithSpriteFrameName("NumBg.png")
			    hcSp:setAnchorPoint(ccp(1,1))
			    icon:addChild(hcSp)
		        hcSp:setPosition(icon:getContentSize().width,icon:getContentSize().height)
		    end
	    end
	end
    return icon
end


function medalVoApi:getMedalPropIcon(propId,isShowNum,clickIconCallBack,bkgImg)
	local function showInfoHandler(hd,fn,idx)
		if clickIconCallBack then
			clickIconCallBack(idx)
		end
	end
	local iconBg = GetBgIcon("medal_prop_"..propId..".png",showInfoHandler,bkgImg,80,100)
	if isShowNum == nil then
    	isShowNum = true
    end
	if isShowNum == true and iconBg then
		if self.medalPropTb and self.medalPropTb[propId] then
			local propVo = self.medalPropTb[propId]
	        local numLb = GetTTFLabel("x"..FormatNumber(propVo:getNum()),18)
		    numLb:setAnchorPoint(ccp(1,0))
		    numLb:setPosition(ccp(iconBg:getContentSize().width,0))
		    iconBg:addChild(numLb)
	    end
	end
	return iconBg,iconSp
end


function medalVoApi:getMedalName(medalId)
	local medalVo = self:getMedalVoById(medalId)
	if medalVo then
		local medalCfgId = medalVo:getCfgId()
	    return self:getMedalNameByType(medalCfgId)
	end
	return ""
end

function medalVoApi:getMedalNameByType(medalCfgId)
	local medalCfg = self:getMedalCfgByType(medalCfgId)
	if medalCfg then
		return getlocal("medal_name_class"..medalCfg.nameClass).." "..getlocal("medal_name_part"..medalCfg.part)
	end
	return ""
end

function medalVoApi:getMedalFragmentName(fragmentId)
	local fragmentCfg = self:getMedalFragmentCfgByType(fragmentId)
	if fragmentCfg and fragmentCfg.metal then
		local medalName = self:getMedalNameByType(fragmentCfg.metal)
		return getlocal("medal_name_mf",{medalName})
	end
	return ""
end

function medalVoApi:getMedalFragmentDesc(fragmentId)
	local fragmentCfg = self:getMedalFragmentCfgByType(fragmentId)
	if fragmentCfg and fragmentCfg.metal then
		local medalName = self:getMedalNameByType(fragmentCfg.metal)
		return getlocal("medal_Desc_mf",{medalName})
	end
	return ""
end

function medalVoApi:getMedalSuitName(suitId,suitDId)
	if suitId then
		local suitCfg = self:getMedalSuitCfgByType(suitId)
		if suitCfg and suitCfg.nameClass then
			local suitName = getlocal("medal_name_class"..suitCfg.nameClass)
			if suitDId then
				local suitDCfg = self:getMedalSuitDetailCfgById(suitDId)
				if suitDCfg then
					return getlocal("medal_suit_nameWithNum",{suitName,suitDCfg.needNum})
				end
			end
			return suitName
		end
	end
	return ""
end

function medalVoApi:getMedalSuitDesc(suitDId)
	local suitDCfg = self:getMedalSuitDetailCfgById(suitDId)
	if suitDCfg then
		if suitDCfg.type == 2 then--增加内矿资源产出速度
            return getlocal("medal_suit_desc_type"..suitDCfg.type,{suitDCfg.att.."%%"})
        else
			local attStrTb = {}
			if suitDCfg.type == 1 then--在任何条件下增加战斗属性
				local nameStr
				if(suitDCfg.shipType==1)then
			        nameStr=getlocal("tanke")
			    elseif(suitDCfg.shipType==2)then
			        nameStr=getlocal("jianjiche")
			    elseif(suitDCfg.shipType==4)then
			        nameStr=getlocal("zixinghuopao")
			    elseif(suitDCfg.shipType==8)then
					nameStr=getlocal("huojianche")
				else
					nameStr=getlocal("medal_suit_toAll")
			    end
			    if nameStr then
					table.insert(attStrTb,nameStr)
				end
			end

			local attrStr
			local attLen = SizeOfTable(suitDCfg.attType)
			for i=1,attLen do
				attrStr = self:getAttrByType(suitDCfg.attType[i])
				if attrStr and suitDCfg.att[i] then
					table.insert(attStrTb,attrStr)
					table.insert(attStrTb,suitDCfg.att[i].."%%")
				end
			end
			return getlocal("medal_suit_desc_type"..suitDCfg.type.."_"..attLen,attStrTb)
		end
	end
	return ""
end

--得到总经验值
function medalVoApi:getTotalExp()
	if self.exp then
		return self.exp
	end
	return 0
end

--得到徽章经验值时，前端手动增加对应经验值
function medalVoApi:addTotalExp(num)
	if self.exp and num then
		self.exp = self.exp + num
	else
		return
	end
end

--升级到下一等级所需经验
function medalVoApi:getNextLvNeedExp(quality,nextLv)
	if quality and nextLv and nextLv > 0 then
		local expCostCfg = badgeCfg.expCost[quality]
		if expCostCfg and nextLv <= SizeOfTable(expCostCfg) then
			return expCostCfg[nextLv]
		end
	end
	return 99999999
end

--获得勋章分解后返还的资源
function medalVoApi:getMedalDecomposeReward(medalId)
	if medalId then
		local rewardTb = {}
		local medalVo = self:getMedalVoById(medalId)
		local cfg = self:getMedalCfgByType(medalVo.mtype)
		if cfg.fragment then--合成消耗碎片
			local fragmentCfg = self:getMedalFragmentCfgByType(cfg.fragment)
			rewardTb[cfg.fragment] = math.floor(fragmentCfg.needNum * badgeCfg.main.decomposeRate[1])

		end
		if badgeCfg.expCost[cfg.quality] then--升级消耗经验
			local lv = medalVo:getLevel()
			local costExp = 0--升级到当前等级总共消耗的经验
			for i=1,lv do
				costExp = costExp + badgeCfg.expCost[cfg.quality][i]
			end
			if costExp > 0 then
				rewardTb.exp = math.floor(costExp * badgeCfg.main.decomposeRate[2])
			end
		end
		local rank = medalVo:getRank()
		if rank > 0 then--突破消耗碎片和道具
			local rankCost = {}
			for i=1,rank do
				if cfg.btCost[i] then
					for k,v in pairs(cfg.btCost[i]) do
						if rankCost[k] then
							rankCost[k] = rankCost[k] + v
						else
							rankCost[k] = v
						end
					end
				end
			end
			for k,v in pairs(rankCost) do
				local costType=string.sub(k,1,2)
				if costType =="mf" then
					local fragmentNum = math.floor(v * badgeCfg.main.decomposeRate[3])
					if rewardTb[k] then
						rewardTb[k] = rewardTb[k] + fragmentNum
					else
						rewardTb[k] = fragmentNum
					end
				elseif costType == "mp" then
					rewardTb[k] = math.floor(v * badgeCfg.main.decomposeRate[4])
				end
			end
		end
		return {badge=rewardTb}
		-- return {badge={exp=100,mf1=100,mp1=10,mp2=10,mp3=10,mp4=10,mp5=10,mp6=10}}--勋章奖励配置格式，exp经验 mf碎片 mp道具 mw勋章
	end
	return nil
end

function medalVoApi:getFuBenIsActive(index)
	if index and index > 0 and index <= SizeOfTable(badgeCfg.main.week) then
		local acTb = badgeCfg.main.week[index]
		local week=G_getFormatWeekDay(base.serverTime)
		if week == acTb[1] or week == acTb[2] then
			return true
		end
	end
	return false
end

--获得当前激活的章节下标
function medalVoApi:getFuBenActiveChapterIndex()
	local len = self:getFubenCfgNum(0)
	for i=1,len do
		if self:getFuBenIsActive(i) == true then
			return i
		end
	end
	return nil
end

function medalVoApi:getFuBenActiveStr(index)
	-- print("~~~~~~~`getFuBenActiveStr: ", index, type(index)=="number")
    if index and index > 0 and index <= SizeOfTable(badgeCfg.main.week) then
		local acTb = badgeCfg.main.week[index]
		local str1 = getlocal("week_day_"..acTb[1])
		local str2 = getlocal("week_day_"..acTb[2])
		if acTb[1] ~= acTb[2] then
			return getlocal("willOpenTime_ger2",{str1,str2})
		else
			return getlocal("willOpenTime_ger1",{str1})
		end
	end
	return ""
end

--得到某关卡某难度等级的通关数  chapterIndex 章节id  challengeIndex第几关
function medalVoApi:getFuBenPassNum(chapterIndex,challengeIndex)
	if self.fuBenData and self.fuBenData["c"..chapterIndex] then
		local fData = self.fuBenData["c"..chapterIndex]
		if fData and type(fData) == "table" and challengeIndex <= SizeOfTable(fData) then
			return fData[challengeIndex]
		end
	end
	return 0
end

--得到某关卡某难度等级的通关数  chapterIndex 章节id(现在没用，因为只有一章 chapterIndex = 1)  challengeIndex第几关
function medalVoApi:getFuBenForAcPassNum(chapterIndex,challengeIndex)
	if self.fuBenDataAc and self.fuBenDataAc[challengeIndex] then
		return self.fuBenDataAc[challengeIndex]
	end
	return 0
end

--每日0点重置关卡挑战次数和购买次数
function medalVoApi:checkIfResetFuBen()
	if self.fuBenTs then
		local zeroTime=G_getWeeTs(base.serverTime)
        if self.fuBenTs < zeroTime then--跨天，挑战次数充值
        	self.fuBenTs = base.serverTime
        	self.buyNum = 0
        	self.leftNum = self:getFuBenInitNum()
        end
    end
end

--获取当天剩余可挑战次数
function medalVoApi:getLeftFuBenNum()
	self:checkIfResetFuBen()
	if self.leftNum then
        return self.leftNum
	end
	return 0
end

--获取已购买挑战次数
function medalVoApi:getBuyNum()
	self:checkIfResetFuBen()
	if self.buyNum then
		return self.buyNum
	end
	return 0
end

--弹出勋章主界面
function medalVoApi:showMedalDialog(layerNum)
	local function showDialog()	
	    require "luascript/script/game/scene/gamedialog/medal/medalDialog"
		local td=medalDialog:new()
		local tbArr={}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("medal_system"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	if self.isHadData == true then
		showDialog()
	else
		medalVoApi:getInitData(showDialog)
	end
end

--弹出勋章详情界面
function medalVoApi:showMedalInfoDialog(medalId,layerNum)
	if self.medalInfoDialog then
		self.medalInfoDialog:close()
		self.medalInfoDialog = nil
	end
    require "luascript/script/game/scene/gamedialog/medal/medalInfoDialog"
	local td=medalInfoDialog:new(medalId)
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("medal_system"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
	self.medalInfoDialog = td
end

--弹出某位置勋章展示界面
function medalVoApi:showMedalPosDialog(pos,layerNum)
    require "luascript/script/game/scene/gamedialog/medal/medalPosDialog"
	local td=medalPosDialog:new(pos)
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("medal_pos_title",{getlocal("medal_name_part"..pos)}),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--弹出背包展示界面
function medalVoApi:showMedalBagDialog(firstPage,layerNum)
	if firstPage == nil then
		firstPage = 0
	end
    require "luascript/script/game/scene/gamedialog/medal/medalBagDialog"
	local td=medalBagDialog:new(firstPage)
	local tbArr={getlocal("medal_bag1"),getlocal("fragment"),getlocal("accessory_material")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("medal_bag"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--弹出副本展示界面
function medalVoApi:showMedalFuBenDialog(layerNum,gotoTabNum)
	local function showDialog()
	    require "luascript/script/game/scene/gamedialog/medal/medalFubenDialog"
		local td=medalFubenDialog:new()
		local tbArr={getlocal("medal_fuben1"),getlocal("medal_fuben2")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("medal_system"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
		if gotoTabNum then
			td:tabClick(1)
		end
	end
	medalVoApi:getFuBenInitData(showDialog)
end

--勋章副本奖励展示小面板
function medalVoApi:showFubenRewardSmallDialog(chapterIndex,challengeIndex,fubenType,layerNum)
	require "luascript/script/game/scene/gamedialog/medal/medalFuBenRewardSDialog"
	local rewardS=medalFuBenRewardSDialog:new()
	rewardS:init(chapterIndex,challengeIndex,fubenType,layerNum)
end

--勋章升级或强化小面板
function medalVoApi:showMedalUpgradeSmallDialog(medalId,layerNum)
	require "luascript/script/game/scene/gamedialog/medal/medalUpgradeSDialog"
	local upgradeS=medalUpgradeSDialog:new()
	upgradeS:init(medalId,layerNum)
end

--分解小面板
function medalVoApi:showMedalDecomposeSmallDialog(medalId,layerNum)
	require "luascript/script/game/scene/gamedialog/medal/medalDecomposeSDialog"
	local decomposeS=medalDecomposeSDialog:new()
	decomposeS:init(medalId,layerNum)
end

--勋章碎片小面板
function medalVoApi:showMedalFragmentSmallDialog(fragmentId,layerNum)
	require "luascript/script/game/scene/gamedialog/medal/medalFragmentSDialog"
	local decomposeS=medalFragmentSDialog:new()
	decomposeS:init(fragmentId,layerNum)
end

--勋章碎片详情面板小面板
function medalVoApi:showMedalFragmentInfoDialog(item,layerNum)
	require "luascript/script/game/scene/gamedialog/medal/medalFragmentInfoDialog"
	local infoS=medalFragmentInfoDialog:new()
	infoS:init(item,layerNum)
end

--徽章套装图鉴小面板
function medalVoApi:showMedalSuitSmallDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/medal/medalSuitSDialog"
	local decomposeS=medalSuitSDialog:new()
	decomposeS:init(layerNum)
end

--弹出套装详情界面
function medalVoApi:showMedalSuitInfoDialog(suitId,layerNum)
    require "luascript/script/game/scene/gamedialog/medal/medalSuitInfoSDialog"
	local suitInfoD=medalSuitInfoSDialog:new()
	suitInfoD:init(suitId,layerNum)
end

-- 批量分解的面板
function medalVoApi:showBulkSaleDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/medal/medalBulkSaleDialog"
    local smallDialog=medalBulkSaleDialog:new()
    smallDialog:init(layerNum)
    return smallDialog
end

--装配勋章 medalId 勋章ID
function medalVoApi:wearMedal(medalId,callBack)
	local medalVo = medalVoApi:getMedalVoById(medalId)
    if medalVo == nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_noOrLostTip"),30)
        do return end
    end
	local function wearback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	--base 里通用逻辑刷新数据
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip5"),30)
            if self.medalInfoDialog then
            	self.medalInfoDialog:close()
            	self.medalInfoDialog = nil
            end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:wearMedal(medalId,wearback)
end

--卸下勋章
function medalVoApi:takeOffMedal(medalId,callback)
	local medalVo = medalVoApi:getMedalVoById(medalId)
    if medalVo == nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_noOrLostTip"),30)
        do return end
    end
    
    if medalVo:checkIfPosed() == false then--尚未装配，无需卸下
    	do return end
    end

	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip7"),30)
			if self.medalInfoDialog then
            	self.medalInfoDialog:close()
            	self.medalInfoDialog = nil
            end
			if callback then
				callback()
			end
        end
	end
	socketHelper:takeOffMedal(medalId,onRequestEnd)
end

--升级勋章
function medalVoApi:upgradeMedal(medalId,upgradeTimes,callBack)
	local medalVo = medalVoApi:getMedalVoById(medalId)
    if medalVo == nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_noOrLostTip"),30)
        do return end
    end
	local function upgradeback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_upgrade_success"),30)
            if self.medalInfoDialog then
            	self.medalInfoDialog:update()
            end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:medalDoUpgrade(medalId,upgradeTimes,upgradeback)
end

--突破勋章
function medalVoApi:breakThroughMedal(medalId,callBack)
	local medalVo = medalVoApi:getMedalVoById(medalId)
    if medalVo == nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_noOrLostTip"),30)
        do return end
    end
	local function breakThroughback(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_evolution_success"),30)
            if self.medalInfoDialog then
            	self.medalInfoDialog:update()
            end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:medalDoBreakThrough(medalId,breakThroughback)
end

--勋章分解
function medalVoApi:decomposeMedal(medalIds,callBack)
	for k,v in pairs(medalIds) do
		if v then
			local medalVo = medalVoApi:getMedalVoById(v)
		    if medalVo == nil then
		        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_noOrLostTip"),30)
		        do return end
		    end
		end
	end
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_sale_ok"),30)
            if sData.data and sData.data.reward then
            	local rewardTb = FormatItem(sData.data.reward)
            	for k,v in pairs(rewardTb) do
            		if v.type ~= "badge" then
	                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
	                end
                end
                G_showRewardTip(rewardTb,true)
            end
            if self.medalInfoDialog then
            	self.medalInfoDialog:close()
            	self.medalInfoDialog = nil
            end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:decomposeMedal(medalIds,onRequestEnd)
end


--勋章碎片合成
function medalVoApi:composeMedal(fragmentId,composeNum,callBack)
	if self.medalTb and  SizeOfTable(self.medalTb) >= medalVoApi:getBagMaxNum() then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_bagFull"),30)
        do return end
    end
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_composeSuccess"),30)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:composeMedal(fragmentId,composeNum,onRequestEnd)
end

--勋章碎片分解
function medalVoApi:decomposeMedalFragment(fragmentId,num,callBack)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_prop_sale_ok"),30)
            if sData.data and sData.data.reward then
            	local rewardTb = FormatItem(sData.data.reward)
            	for k,v in pairs(rewardTb) do
            		if v.type ~= "badge" then
	                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
	                end
                end
                G_showRewardTip(rewardTb,true)
            end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:decomposeMedalFragment(fragmentId,num,onRequestEnd)
end

--购买副本挑战次数
function medalVoApi:buyFuBenNum(callback)
	local useGems = medalVoApi:getFuBenBuyNumCost()
	if playerVoApi:getGems() >= useGems then
		local function onRequestEnd(fn,data)
			local ret,sData =base:checkServerData(data)
	        if ret==true and sData then
	            playerVoApi:setGems(playerVoApi:getGems()-useGems)
	            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)            
	            if callback then
	            	callback()
	            end
	        end
	    end
	    socketHelper:buyMedalFuBenNum(onRequestEnd)
	end
end

--购买副本挑战次数
function medalVoApi:useProp(propId,callback)
	local propVo = self:getMedalPropVo(propId)
	if propVo and propVo:getNum() > 0 then
		local function onRequestEnd(fn,data)
			local ret,sData =base:checkServerData(data)
	        if ret==true and sData then
	        	if sData.data and sData.data.reward then
	        		local rewardTb = FormatItem(sData.data.reward)
	                G_showRewardTip(rewardTb,true)
	            end
	            if callback then
	            	callback()
	            end
	        end
	    end
	    socketHelper:useMedalProp(propId,propVo:getNum(),onRequestEnd)
	end
end

--得到可以装配到某位置上的所有的勋章(withPosed  是否包含已经装配的徽章)
function medalVoApi:getMedalsByType(mtype)
	local medals = {}
	if self.medalTb then
		for k,v in pairs(self.medalTb) do
			if v and G_checkIsSameString(v:getCfgId(),mtype) then
				table.insert(medals, v)
			end
		end

		local function sortFunc(a,b)
			if a and b then
	            if a:getLevel() == b:getLevel() then
	            	return a:getCfgIdToNumber()>b:getCfgIdToNumber()
	            end
	            return a:getLevel()>b:getLevel()
	        end
        end
        table.sort(medals,sortFunc)
	end
	return medals
end

