buildingCueMgr={
	-- checkFlagTb={alliance={},alienTech={},heroLottery={},armorMatrix={},alienWeapon={},tender={},warStatue={},boatRace={},warDirector={},aiDirector={}},--检测显示建筑提示的标记（优先级高的初始化后才能检测优先级底的建筑提示是否显示）
}

function buildingCueMgr:init(callBack,noGetFlag)
	require "luascript/script/game/gamemodel/chapterTask/chapterTaskVoApi"
	require "luascript/script/game/gamemodel/ydlb/ydlbVoApi"
	require "luascript/script/game/gamemodel/activity/acHygdVoApi"
	require "luascript/script/game/gamemodel/activity/acFFAcVoApi"
	require "luascript/script/game/gamemodel/activity/acDljjVoApi"
	if noGetFlag == true then
	else
		self:getData(callBack)
	end
end

function buildingCueMgr:syncData(sData)
	if sData and sData.data and sData.data.nbData then

		local nbData = sData.data.nbData

		if nbData.baseskin then
			baseSkinVoApi:initData(nbData.baseskin,true)
		end

		if nbData.basewall then
			baseWallVoApi:initData(nbData.basewall,true)
		end

		-- 欧米伽小队位置信息
		if nbData and nbData.teaminfo then
			-- omegaTeamVoApi:sendLoginPosInfo(nbData.teaminfo)
			omegaTeamVoApi:updatePosInfo(nbData.teaminfo)
		end

		if nbData.chaptertasks then
			chapterTaskVoApi:update(nbData.chaptertasks)
		end

		if nbData.achievementdata then
			achievementVoApi:updateData(nbData.achievementdata)
		end

		if nbData.friendgift then -- 异星科技 送礼
			local tmpData = { data = nbData}
			alienTechVoApi:updateFriendData(tmpData)
		end

		 -- 战争塑像的数据
        if nbData.statue then
        	warStatueVoApi:formatData(nbData.statue)
		end

		-- 协同指挥的数据
		if nbData.coordination then
			coordinationCommandVoApi:initData(sData.data.coordination)
		end

		-- 战争传记
		-- if nbData.memoir then
		-- 	warTaleVoApi:updateData({memoir=nbData.memoir})
		-- end

		if nbData.picstoredata and (nbData.picstoredata.picstore or nbData.picstoredata.picstore2) then
            playerVoApi:resetPicList(nbData.picstoredata.picstore, nbData.picstoredata.picstore2)
        end

        if nbData.alliancerebel then
        	rebelVoApi:initData(nbData.alliancerebel)
        end

        --战术组件同步数据
        if nbData.component and base.tacticalSwitch == 1 then
        	tacticalVoApi:update(nbData.component)
        end

        if nbData.hero then
        	heroVoApi:init(nbData.hero)
        end

        if nbData.equip then
        	heroEquipVoApi:formatData(nbData.equip)
        end

        if nbData.tender then
        	tenderVoApi:formatData(nbData.tender)
        end

        if nbData.warDirector then
        	warDirectorVoApi:initData(nbData.warDirector)
        end

        if nbData.userwardata then
        	local tmpData = { data = nbData.userwardata}
        	dimensionalWarVoApi:initData(tmpData)
        end

		-- 补给舰科技
		if nbData.tendertech then
			tenderTechVoApi:formatData(nbData.tendertech)
        end
        
        if nbData.boatraceInfo then
        	boatRaceVoApi:initData(nbData.boatraceInfo)
        end
        
        if nbData.armor then
        	armorMatrixVoApi:initData(nbData.armor)
        end

        if nbData.plane and base.plane==1 then
        	planeVoApi:initData(nbData)
        end

        --刷新战机过载数据
	    if base.plane==1 and base.plane2==1 and nbData.overload then
	        planeOverLoadVoApi:initData(nbData.overload)
	    end

        if nbData.questionlist then
        	littleHelperVoApi:initQuestions(nbData.questionlist)
        end

        if nbData.eliteShip then
        	eliteShipVoApi:initData(nbData.eliteShip)
        end

        --指挥官徽章数据
        if nbData.badge then
        	medalVoApi:initData(nbData.badge)
        end

        -- 每日捷报
        if nbData.dailynews then
        	local tmpData = { ts = sData.ts, isVote = nbData.dailynews.isVote}
        	tmpData.data = nbData.dailynews
        	dailyNewsVoApi:formatData(tmpData)
        end

        if nbData.domainTech then
        	domainTechVoApi:initData(nbData.domainTech)
	    end

        -- 海域科技 个人联动 同步数据
	    if nbData.personalcore then
	        domainTechVoApi:initData2(nbData.personalcore)
	    end

	    if nbData.areawardata then
	    	local tmpData = { data = nbData.areawardata}
	    	localWarVoApi:initData(tmpData)
	    end

	    -- 军团副本
	    if nbData.achallenge then
	    	allianceFubenVoApi:formatData(nbData.achallenge)
	    end
	    if nbData.plane and base.plane==1 then
			planeVoApi:initData(nbData)
        	-- 战机革新数据
			planeZjgxVoApi:initData(nbData)
	    end

	    if nbData.helplist then
	    	local tmpData = { data = nbData}
	    	allianceHelpVoApi:initData(tmpData)
	    end

	    -- 异星战略同步数据
	    if nbData.alienarms then
	        alienArmsVoApi:formatData(nbData.alienarms)
	    end

	    -- 战舰涂装同步数据
	    if nbData.boatskin then
	        boatSkinVoApi:initData(nbData.boatskin)
	    end

	    -- 配件反应堆同步数据
	    if nbData.reactorinfo then
	        reactorVoApi:initData(nbData.reactorinfo)
	    end

	    -- 军装系统
	    -- if nbData.armyuniform then
	    -- 	armyUniformVoApi:initData(nbData.armyuniform)
	    -- end

		-- 战争飞艇
	    if nbData.userairship then
	    	warAirShipVoApi:initData(nbData.userairship)
	    end

		-- 军阵
		if nbData.junzhen then
			armyFormationVoApi:initData(nbData.junzhen) 
		end

		-- 战舰档案
		if nbData.shiparc then
			shipArcVoApi:initData(nbData.shiparc)
		end

	    -- if nbData.gatherqueues then
	    -- 	fireLandVoApi:initData2(nbData.gatherqueues)
	    -- 	-- 刷新全服队列的行军路线
     --    	attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
	    -- end

	    if nbData.cmps and nbData.cmps.info then
			if #nbData.cmps.info > 0 then
				fightCompensateVoApi:setRewardState(1)
			end
		end

		if nbData.ydlb and nbData.ydlb.version then
			ydlbVoApi:setVersion(nbData.ydlb.version)
		end

		if nbData.ydlb and nbData.ydlb.info and nbData.ydlb.info.deadline then
			if nbData.ydlb.info.deadline > base.serverTime then
				ydlbVoApi:setRewardState(1,nbData.ydlb.info.deadline)
			else
				ydlbVoApi:setRewardState(0)
			end
			if nbData.ydlb.info.getFlag and nbData.ydlb.info.getFlag == 1 then
				ydlbVoApi:setRewardState(0)
			end
			if nbData.ydlb.info.chargeFlag and nbData.ydlb.info.chargeFlag then
				ydlbVoApi:setchargeFlag(nbData.ydlb.info.chargeFlag)
			end
		else
			ydlbVoApi:setRewardState(0)
		end

		if nbData.hygdflag and nbData.hygdflag == 1 then
			acHygdVoApi:setIsShowIcon(true)
			if nbData.hygdSt and nbData.hygdEt then
				acHygdVoApi:setOpentime(nbData.hygdSt,nbData.hygdEt)
			end
		end

		if nbData.stationflag then
			infoStationVoApi:setBuildFlag(nbData.stationflag)
		end

		-- 全军团的集结队列，用于显示军团内部其它集结队列的行军线
		if nbData.armyGatherQueues then
			armyGatherVoApi:setAllianceGatherQueue(nbData.armyGatherQueues)
		end
		if nbData.ylcGatherQueues then
			armyGatherVoApi:setYlcGatherQueue(nbData.ylcGatherQueues)
		end
		if nbData.ybtzGatherQueues then
			armyGatherVoApi:setYbtzGatherQueue(nbData.ybtzGatherQueues)
		end

		-- 跨服军演同步登录时需求的数据
		if nbData.nbCross then
			local crossDrillData = nbData.nbCross
			-- 开始时间戳
			crossDrillVoApi:setStartTime(crossDrillData.time)
			-- 剩余可挑战次数
			crossDrillVoApi:setLeftTimes(crossDrillData.num)
		end

		if nbData.dljj then
			if acFFAcVoApi then
				acFFAcVoApi:formatActivityListData()
			end
			if acDljjVoApi then
				acDljjVoApi:updateData(nbData.dljj)
			end
		end

		if nbData.dormitory then
			dormitoryVoApi:onRefreshData(nbData.dormitory)
		end
		if nbData.dormitoryAttr then
			dormitoryVoApi:initAttr(nbData.dormitoryAttr)
		end

		-- 海域争霸 同步开服配置数据
		if nbData.seawarteamcfg then
			local tmp = {}
			tmp.seawarteamcfg = nbData.seawarteamcfg
			serverSeaWarTeamVoApi:initData(tmp)
		end
		
		-- 军装制作技术
		if nbData.uniformtech then
			armyUniformTechVoApi:initData(nbData.uniformtech)
		end

		-- 军团演习
		if nbData.seadrillwar and seaDrillWarVoApi then
			seaDrillWarVoApi:onRefreshData(nbData.seadrillwar)
		end

		-- 灭世机甲数据
		if nbData.mecha then
			mechaVoApi:initData(nbData.mecha)
			-- 同步到建筑展示机甲id了，刷新一下建筑展示
			mechaVoApi:refreshBuildShowMecha()
		end

		-- 天梯科技
		if nbData.wartech then
			warTechVoApi:initData(nbData.wartech)
		end

		-- 王者之争 同步开服配置数据
		if nbData.kingBattle then
			kingBattleVoApi:initData(nbData.kingBattle)
		end

		-- 战略中心
		if nbData.strategy and strategyCenterVoApi then
			strategyCenterVoApi:initData(nbData)
		end

		-- 舰队编制
		if nbData.shipFormation and shipFormationVoApi then
			shipFormationVoApi:initData(nbData)
		end

        -- 海神雕像
		if nbData.poseidon and poseidonVoApi then
			poseidonVoApi:initData(nbData)
            poseidonVoApi:refreshBuildShowPoseidon()
		end

		-- 船坞改造厂 同步开服配置数据
		if nbData.dockRefit then
			dockRefitVoApi:initData(nbData.dockRefit)
		end

		-- 个人称号系统
		if nbData.roletitle and roleTitleVoApi then
			local tmpData = { data = nbData}
			roleTitleVoApi:initData(tmpData)
		end

		-- 新版贸易护航
		if nbData.tradewar and tradeWarVoApi then
			tradeWarVoApi:initData(nbData.tradewar)
		end

		-- 间谍系统
		if nbData.spyInquiry and spyVoApi then
			spyVoApi:formatData(nbData.spyInquiry)
		end

		-- 负熵
		if nbData.entropy and entropyVoApi then
			entropyVoApi:initData(nbData.entropy)
		end

		-- 传送轨道
		if nbData.basemove and baseMoveVoApi then
			baseMoveVoApi:initData(nbData.basemove)
		end

		-- 深海秘宝
		if nbData.relic and relicVoApi then
			relicVoApi:initData(nbData.relic)
		end

		if nbData.warLand and warLandVoApi then
			warLandVoApi:initData(nbData.warLand, true)
		end
	end
end

--初始化建筑提示引导所需要的数据
function buildingCueMgr:getData(callBack)

	local function requestCallBack3(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
			self:syncData(sData)

			if mainUI then
		        mainUI:updateGuideGirlFlicker()
			end

			if base.playIntegrateSwitch == 1 then
	            eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
	        end

			if callBack then
				callBack()
			end
		end
	end

	local function requestCallBack2(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then

        	self:syncData(sData)

        	socketHelper:getAllNeedModuleData3(requestCallBack3, {})
        end
	end

	local function requestCallBack(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then

        	self:syncData(sData)

        	socketHelper:getAllNeedModuleData2(requestCallBack2, {})
        end
	end
	local paramTb = {}
	-- 航海锦标赛需要传参数
	if boatRaceVoApi:isOpen() == true then
		paramTb["boatRace"] = boatRaceVoApi:getBoatRaceRequestParams()
	end
	socketHelper:getAllNeedModuleData(requestCallBack, paramTb)
end

function buildingCueMgr:cueHandler(bid,cueId,callback)
    if G_checkClickEnable()==false then
        do
            return
        end
    else
        base.setWaitTime=G_getCurDeviceMillTime()
    end	
    --移动矿点时退出移动
    if buildingVoApi:getMovingBuildId() then
    	mainUI:hideMoveUi()
    end
	if bid==11 then --异星科技
		if cueId==1 then --领取礼物
			alienTechVoApi:acceptAllGiftHandler()
		elseif cueId==2 then --赠送礼物
			alienTechVoApi:sendAllGift()
		end
	elseif bid==15 then
		if cueId==1 then --军团协助
			allianceHelpVoApi:helpAllOhterHandler()
		elseif cueId==2 then --军团福利
			-- G_goToDialog2("allianceActive",nil,true,1)
			allianceVoApi:getAllActiveRewards()
		elseif cueId==3 then --军团副本
			G_goAllianceFunctionDialog("alliance_duplicate")
		elseif cueId==4 then --军团申请
			G_goToDialog2("alliance",nil,true,1,3)
		elseif cueId==5 then --叛军详情
			G_goAllianceFunctionDialog("alliance_rebel_detail")
		elseif cueId==6 then --军团事件
			G_goAllianceFunctionDialog("alliance_scene_event_title")
		elseif cueId==7 then -- 军团礼物
			allianceGiftVoApi:showMainDialog(3)
		elseif cueId==8 then -- 军团礼物
			armyGatherVoApi:showListDialog(3)
		end
	elseif bid==12 then
		if cueId==2 then
			--装备探索
	        G_goToDialog("hy",3,true)
		end
	elseif bid==101 then
		local function showDialog()
			if cueId == 1 then -- 可装配
				accessoryVoApi:showAccessoryDialog(sceneGame, 3)
			elseif cueId == 2 then -- 可合成
				accessoryVoApi:showBagDialog(3)
			end
		end

		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				if sData and sData.data and sData.data.accessory then
					accessoryVoApi:onRefreshData(sData.data.accessory)
					showDialog()
				end
			end
	
		end

		if cueId then
			if cueId == 2 then
				socketHelper:getAllAccesory(onRequestEnd,false)
			else
				showDialog()
			end
		end
	elseif bid==18 then
		if cueId==1 then
			planeZjgxVoApi:showMainDialog(3)
		end
    elseif bid==105 then
    	if cueId==1 then
            G_goToDialog2("armorMatrix",3,true,1)
    	elseif cueId==2 then
            G_goToDialog2("armorMatrix",3,true,2)
    	end
    elseif bid==104 then
    	if cueId==1 then
			if tradeWarVoApi:checkOpen() == true then
				tradeWarVoApi:showMainDialog(3)
			else
				alienWeaponTradeVoApi:showTradeQueueSmallDialog(3)
			end
    	elseif cueId==2 then
    		tacticalVoApi:showMainDialog(3,0,1)
    	elseif cueId==3 then
    		tacticalVoApi:showMainDialog(3,0,2)
    	elseif cueId==4 then
    		tacticalVoApi:showMainDialog(3,1)
    	elseif cueId==5 then
    		zjtzVoApi:showMainDialog(3)
    	end
    elseif bid==107 then
    	tenderVoApi:gotoDialogForCue(cueId,3)
    elseif bid==108 then
    	warStatueVoApi:showWarStatueDialog(3)
    elseif bid==110 then
    	warDirectorVoApi:gotoDialogForCue(cueId,3)
    elseif bid==111 then
    	AITroopsFleetVoApi:showDialog(3)
	elseif bid==113 then -- 塔防挂机奖励收集弹板
		TDSelectChapterVoApi:showRewardCollectSD(3)
	elseif bid==115 then
		local tabIndex = 0
    	if cueId==2 then -- 幸运探宝
    		tabIndex = 1
    	elseif cueId==3 then -- 火线补给免费刷新
    		tabIndex = 0
		elseif cueId==1 then -- 限时兑换
    		tabIndex = 0
		end
		supplyShopVoApi:showMainDialog(3, tabIndex)
	elseif bid==118 then
    	infoStationVoApi:showMainDialog(3)
    elseif bid==120 then
    	dormitoryVoApi:showMainDialog(3)
    elseif bid==122 then
    	if cueId == 1 then
	    	local flag, mechaId = mechaVoApi:checkHasPartCanCompose()
	    	mechaVoApi:showComposeDialog(3, mechaId)
	    elseif cueId == 2 then
	    	mechaVoApi:showControlDialog(3)
	    end
	elseif bid==125 then
		if cueId == 3 then	--编制阵型主界面
			shipFormationVoApi:showMainDialog(3,"planMain")
		else
			shipFormationVoApi:showMainDialog(3,"bssc")
		end
	end
end

-- bid: 对应homeCfgNew的type 建筑类型 不是建筑id
function buildingCueMgr:getBuildCueStep(bid,cueId)
	local flag,step
	if buildingCueCfg and buildingCueCfg[bid] then
		if bid==15 then --军团数据
			local myAlliance=allianceVoApi:getSelfAlliance()
			if myAlliance then
				flag,step=self:getAllianceCueStep(cueId)		
			end	
		else --其他玩家个人数据

			if bid==11 then -- 异星大厦
		       	if base.alien==1 and base.richMineOpen==1 then
                    local playerLv=playerVoApi:getPlayerLevel()
	                if playerLv>=alienTechCfg.openlevel then
						flag,step=self:getAlienTechCueStep(cueId)
	                end
                end
			elseif bid==12 then -- 军事学院
				if base.heroSwitch==1 and playerVoApi:getPlayerLevel()>=20 then
					flag,step=self:getHeroLotteryCueStep(cueId)
				end
			elseif bid==101 then -- 配件车间
				if accessoryVoApi:checkFuncOpen() == true and playerVoApi:getPlayerLevel() >= 8 then
					flag,step=self:getAccessoryCueStep(cueId)
				end
			elseif bid==16 then -- 作战中心
				flag,step=self:getArenaTotalCueStep(cueId)
			elseif bid==18 then -- 航空基地
				if planeZjgxVoApi:isSkillTreeSystemOpen() == true then
					flag,step=self:getPlaneZjgxCueStep(cueId)
				end
			elseif bid==105 then
				if base.armor == 1 then
					local limitLv = armorMatrixVoApi:getPermitLevel()
					if limitLv and playerVoApi:getPlayerLevel()>= limitLv then
                        flag,step=self:getArmorMatrixCueStep(cueId)
					end
				end
			elseif bid==104 then
				if base.alienWeaponSwitch==1 or tacticalVoApi:isOpen() == 1 then
					flag,step=self:getAlienWeaponCueStep(cueId)
				end
			elseif bid==107 then
				if tenderVoApi:tenderIsOpen()==true then
					flag,step=self:getTenderCueStep(cueId)
				end
			elseif bid==109 then
				if boatRaceVoApi:isOpen()==true then
					flag,step=self:getBoatRaceCueStep(cueId)
				end
			elseif bid==108 then
				if warStatueVoApi:isWarStatueOpened()==0 then
					flag,step=self:getWarStatueCueStep(cueId)
				end
			elseif bid==110 then
				if warDirectorVoApi:isOpen()==true then
					flag,step=self:getWarDirectorCueStep(cueId)
				end
			elseif bid==111 then
				if AITroopsFleetVoApi:isOpen()==1 then
					flag,step=self:getAICueStep(cueId)
				end
			elseif bid==113 then
				if base.towerDefence == 1 then
					flag,step=self:getTDCueStep(cueId)
				end
			elseif bid==115 then
				if supplyShopVoApi:checkSwitchOpen() then
					flag,step=self:getSupplyShiopCueStep(cueId)
				end
			elseif bid==118 then
				if infoStationVoApi:isOpen() then
					flag,step=self:getInfoStationCueStep(cueId)
				end
			elseif bid==120 then
				if dormitoryVoApi:isOpen() then
					flag,step=self:getDormitoryCueStep(cueId)
				end
			elseif bid==122 then
				if mechaVoApi:checkOpen() then
					flag,step=self:getMechaCueStep(cueId)
				end
			elseif bid==125 then
				if shipFormationVoApi:isOpen2() then
					flag,step=self:getShipFormationCueStep(cueId)
				end
			elseif bid==128 then -- 地库 神秘码头
				if dockRefitVoApi:checkOpen() == true then
					flag,step=self:getDockRefitCueStep(cueId)
				end
				
			end
		end
	end
	return flag,step
end

-- 军团建筑是否需要显示功能图标
function buildingCueMgr:getAllianceCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[15]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then --军团协助
				local helplist=allianceHelpVoApi:getList(1)
				if helplist and SizeOfTable(helplist)>0 then
					enable=true
				end
			elseif cid==2 then --军团福利
				local rewardlist=allianceVoApi:getCanReward()
				-- 有奖励可领取，并且不是第一天加入军团
				if rewardlist and SizeOfTable(rewardlist)>0 and G_isToday(allianceVoApi:getJoinTime())==false then
					enable=true
				end
			elseif cid==3 then --军团副本
				local rewardCount,availableCount=allianceFubenVoApi:getFunbenRewards()
				if availableCount and availableCount>0 then
					enable=true
				end
			elseif cid==4 then --军团申请
				local applylist=allianceApplicantVoApi:getApplicantTab()
				local selfAlliance = allianceVoApi:getSelfAlliance()
				if applylist and SizeOfTable(applylist)>0 and selfAlliance and tonumber(selfAlliance.role)>0 then
					enable=true
				end
			elseif cid==5 then --叛军详情
				local rebellist=rebelVoApi:getRebelList(1)
				if rebellist and SizeOfTable(rebellist)>0 then
					enable=true
				end
			elseif cid==6 then --军团事件
				local eventNum=allianceVoApi:getUnReadEventNum()
				if eventNum and eventNum>0 then
					enable=true
				end
			elseif cid==7 then --军团礼物
				local rewardFlag=allianceGiftVoApi:getRewardFlag()
				local giftNum=allianceGiftVoApi:getGiftRewardNum()
				if rewardFlag == 1 or giftNum > 0 then
					enable=true
				end
			elseif cid==8 then --军团集结
				local showFlag=armyGatherVoApi:getCurFlag()
				if showFlag == true then
					enable=true
				end
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.alliance[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 判断异星大厦是否有赠送或领取异星资源
function buildingCueMgr:getAlienTechCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[11]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if alienTechVoApi:getGiftRequestFlag()==true then
				if cid==1 then --领取
					local uidTb=alienTechVoApi:acceptAllUidTb()
					if SizeOfTable(uidTb)>0 then
						enable=true
					end
				elseif cid==2 then --赠送
					local uidTb=alienTechVoApi:sendAllUidTb()
					if SizeOfTable(uidTb)>0 then
						enable=true
					end
				end
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.alienTech[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 判断军事学院是否有免费抽奖
function buildingCueMgr:getHeroLotteryCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[12]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 and heroVoApi:isFreeAdvancedLottery()==0 then -- 领取
				if playerVoApi:getPlayerLevel()>=20 then
					enable=true
				end
			elseif cid==2 and base.he == 1 then
				local equipOpenLv=base.heroEquipOpenLv or 30
		        if playerVoApi:getPlayerLevel()>= equipOpenLv and heroEquipVoApi:checkIfHasFreeLottery()==true then
					enable=true
				end
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.heroLottery[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 判断战机革新是否有空闲的研究队列
function buildingCueMgr:getPlaneZjgxCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[18]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if planeZjgxVoApi:isSkillTreeSystemOpen() then
				local studyList = planeZjgxVoApi:getStudyList()
				if studyList then
				else -- 研究队列空闲
					enable=true
					-- 所有技能都满级了
					local zjgxSkillcfg=planeZjgxVoApi:getNewSkillCfg("skill")
					for k, v in pairs(zjgxSkillcfg) do
						if planeZjgxVoApi:checkGetMaxLv(k) == false then
							enable=true
							do break end
						end
					end
				end
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.heroLottery[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 判断海兵方阵是否有免费抽奖
function buildingCueMgr:getArmorMatrixCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[105]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 领取
				local _,freeFlag1,freeNum1,lastTime1=armorMatrixVoApi:getRecruitCost(1,1)
		        if freeNum1 > 0 then
					enable=true
				end
			elseif cid==2 then
				local _,freeFlag2,freeNum2,lastTime2=armorMatrixVoApi:getRecruitCost(2,1)
		        if freeNum2 > 0 then
					enable=true
				end
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.armorMatrix[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 判断海兵方阵是否有免费抽奖
function buildingCueMgr:getAlienWeaponCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[104]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			local showId--组件位或芯片id
			if cid==1 then -- 领取
				if tradeWarVoApi:checkOpen() == true then
					if tradeWarVoApi:getPersonTradeCanRewardNum() > 0 then
						return true
					end
				else
					if alienWeaponTradeVoApi:getTradingTaskNum() > 0 or tacticalVoApi:getLotteryInfo() then
						enable=true
					end
				end
			else
				if cid==2 then -- 有悬赏任务可领奖励
					enable,showId = tacticalVoApi:hasTacticalCanUp()
				elseif cid == 3 then
					enable,showId = tacticalVoApi:hasTacticalCanUpStar()
				elseif cid == 4 then
					enable,showId = tacticalVoApi:hasTacticalChipCanUp()
				elseif cid == 5 then
					enable,showId = zjtzVoApi:showBuildingTips()
				end
			end
			return enable,showId
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.alienWeapon[v.id] then
				local showId
				if cueId then
					if v.id<=cueId then
						flag,showId=getcue(v.id)
					end
				else
					flag,showId=getcue(v.id)
				end
				if flag==true then
					if v.id == 1 or v.id==5 then
						step=v
						do break end
					else
                        if type(showId) == "number" then
							v.pic = "tactical_pos_"..showId
						else
	                        v.pic = "tactical_chip_"..showId
						end
						step=v
						do break end
					end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 获取大洋牛仔建筑头顶图标
function buildingCueMgr:getBoatRaceCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[109]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 当前正在下注期间
				enable = boatRaceVoApi:checkShowBetPrompt()
			elseif cid==2 then -- 当前正在比赛期间
				enable = boatRaceVoApi:checkShowRacePrompt()
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.boatRace[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 获取补给舰建筑头顶图标
function buildingCueMgr:getTenderCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[107]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 有悬赏任务可领奖励
				enable = tenderVoApi:checkTaskHasCanReward()
			elseif cid==2 then -- 补给舰生产完未领取
				enable = tenderTechVoApi:getIsHaveCanRecieve()
			elseif cid==3 then -- 补给品生产完成未领取
				enable = tenderVoApi:checkProduceHasCanReward()
			elseif cid==4 then -- 悬赏任务栏已满
				enable = tenderVoApi:checkTaskSlotFull()
			elseif cid==5 then -- 当前正在使用的补给品
				if tenderVoApi:getUsedPropData()~=nil then
					enable = true
				end
			elseif cid==6 then -- 有可解锁生产的补给品
				if tenderVoApi:checkHasCanUnlock() ~= nil then
					enable = true
				end
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.tender[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					if v.id==5 then
						local buffData = tenderVoApi:getUsedPropData()
						buffData = tenderVoApi:getPropCfg(buffData[1])
						v.pic = buffData.icon
					elseif v.id == 6 then
						-- 可解锁的补给品图标
						local tenderPropId, unlockProp = tenderVoApi:checkHasCanUnlock()
						if tenderPropId and unlockProp then
							v.pic = unlockProp.pic
						end
					end
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 获取战争塑像建筑头顶图标
function buildingCueMgr:getWarStatueCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[108]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 有悬赏任务可领奖励
				enable = warStatueVoApi:hasHeroCanActivate()
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.warStatue[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 获取战争指挥部建筑头顶图标
function buildingCueMgr:getWarDirectorCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[110]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 每周一星领奖
				enable = warDirectorVoApi:checkWeekStarCanReward()
			elseif cid==2 then -- 技能需要修理
				enable = warDirectorVoApi:checkHasSkillNeedRepair()
			elseif cid==3 then -- 有技能可以升级
				enable = warDirectorVoApi:checkHasSkillCanLevelUp()
			elseif cid==4 then -- 建筑可以升级
				enable = warDirectorVoApi:checkBuildCanUpgrade()
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.warDirector[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 获取AI建筑头顶图标
function buildingCueMgr:getAICueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[111]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then  -- 当有AI部队宝箱生产完成可领取时，建筑顶部有宝箱图标
				enable = AITroopsFleetVoApi:hasBox()
			elseif cid==2 then -- 当可的领取AI经验满时，建筑顶部有经验图标；
				enable = AITroopsFleetVoApi:hasExp()
			elseif cid==3 then -- 当AI部队有可强化、升级、突破等操作时，建筑顶部有向上的箭头提示；
				enable = AITroopsFleetVoApi:hasUp()
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.aiDirector[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 获取塔防建筑头顶图标
function buildingCueMgr:getTDCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[113]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then  -- 有可以收集的挂机奖励
				enable = TDSelectChapterVoApi:checkHasHookReward()
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.aiDirector[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

-- 获取配件车间建筑头顶图标
function buildingCueMgr:getAccessoryCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[101]
	if cueCfg then
		local function getcue(cid)
			-- cid 1 可装配的空余的配件   2 有可组装的配件
			if cid == 1 then
				local isShow = false
				for i1 = 1, 4 do
					for i2 = 1, 8 do
						isShow = accessoryVoApi:getLocalBuildBubbleFlag(cid, i1, i2)
						if isShow == true then
							do break end
						end
					end
					if isShow == true then
						do break end
					end
				end
				return isShow
			else
				return accessoryVoApi:getLocalBuildBubbleFlag(cid)
			end
		end
		for k,v in pairs(cueCfg) do
			if cueId then
				if v.id<=cueId then
					flag=getcue(v.id)
				end
			else
				flag=getcue(v.id)
			end
			if flag==true then
				step=v
				do break end
			end
		end
	end
	return flag,step
end

-- 获取火线补给建筑头顶图标
function buildingCueMgr:getSupplyShiopCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[115]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==2 then -- 幸运探宝
				enable = supplyShopVoApi:checkHasReward(2)
			elseif cid==3 then -- 火线补给刷新
				enable = supplyShopVoApi:checkHasReward(1)
			elseif cid==1 then -- 限时兑换
				if acXsdhVoApi ~= nil  and acXsdhVoApi:isEnd() == false and acXsdhVoApi:getAcVo().acCfg.levelLimit <= playerVoApi:getPlayerLevel() then
					local vo = acXsdhVoApi:getAcVo()
					if vo.qp == 0 or  vo.qp == nil then
						enable = true
					end
				end
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			-- if self.checkFlagTb.warDirector[v.id] then
				if cueId then
					if v.id<=cueId then
						flag=getcue(v.id)
					end
				else
					flag=getcue(v.id)
				end
				if flag==true then
					step=v
					do break end
				end
			-- else
			-- 	do break end
			-- end
		end
	end
	return flag,step
end

function buildingCueMgr:getInfoStationCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[118]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 新的一批情报刷新
				enable = infoStationVoApi:getBuildFlag()==1
			elseif cid==2 then -- 有未完成的情报
				enable = infoStationVoApi:getBuildFlag()==2
			end

			return enable
		end
		for k,v in pairs(cueCfg) do
			if cueId then
				if v.id<=cueId then
					flag=getcue(v.id)
				end
			else
				flag=getcue(v.id)
			end
			if flag==true then
				step=v
				do break end
			end
		end
	end
	return flag,step
end

function buildingCueMgr:getDormitoryCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[120]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then 
				enable = dormitoryVoApi:dispatchDone() or dormitoryVoApi:checkDispatchBoxCanOpen()
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			if cueId then
				if v.id<=cueId then
					flag=getcue(v.id)
				end
			else
				flag=getcue(v.id)
			end
			if flag==true then
				step=v
				do break end
			end
		end
	end
	return flag,step
end

function buildingCueMgr:getMechaCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[122]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 查看所有机甲是否可以组装了
				enable = mechaVoApi:checkHasPartCanCompose()
			elseif cid==2 then -- 查看控制室是否可以升级
				enable = mechaVoApi:checkControlOpen() and mechaVoApi:checkControlCanUpgrade()
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			if cueId then
				if v.id<=cueId then
					flag=getcue(v.id)
				end
			else
				flag=getcue(v.id)
			end
			if flag==true then
				step=v
				do break end
			end
		end
	end
	return flag,step
end

function buildingCueMgr:getShipFormationCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[125]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then     -- 可以开始生产会议
				enable = shipFormationVoApi:isShowProduceBuildIcon(3)
			elseif cid==2 then -- 部署令会议结束完成
				enable = shipFormationVoApi:isShowProduceBuildIcon(4,1)
			elseif cid==3 then -- 自动卸载掉的宝石
				enable = shipFormationVoApi:isShowGemTips()
			elseif cid==4 then -- 编制令会议结束完成
				enable = shipFormationVoApi:isShowProduceBuildIcon(4,2)
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			if cueId then
				if v.id<=cueId then
					flag=getcue(v.id)
				end
			else
				flag=getcue(v.id)
			end
			if flag==true then
				step=v
				do break end
			end
		end
	end
	return flag,step
end

function buildingCueMgr:getDockRefitCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[128]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 是否初次解锁船坞建筑
				enable = dockRefitVoApi:checkBuildFirstUnlock()
			elseif cid==2 then -- 是否有可以合成的武器
				enable = dockRefitVoApi:checkHasWeaponCanCompose()
			elseif cid==3 then -- 是否有免费抽奖或者宝箱奖励可领
				enable = dockRefitVoApi:checkLotteryCanFreeAndReward()
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			if cueId then
				if v.id<=cueId then
					flag=getcue(v.id)
				end
			else
				flag=getcue(v.id)
			end
			if flag==true then
				step=v
				do break end
			end
		end
	end
	return flag,step
end

function buildingCueMgr:getArenaTotalCueStep(cueId)
	local flag,step
	local cueCfg=buildingCueCfg[16]
	if cueCfg then
		local function getcue(cid)
			local enable=false
			if cid==1 then -- 周一显示海底蓝洞
				if blueCaveVoApi:checkOpen() == true then
					enable = blueCaveVoApi:checkBuildTipEveryWeek()
				end
			elseif cid==2 then -- 狭路相逢领奖提示
				if narrowBattleVoApi:checkOpen() == true then
					enable = narrowBattleVoApi:checkCanReward()
				end
			end
			return enable
		end
		for k,v in pairs(cueCfg) do
			if cueId then
				if v.id<=cueId then
					flag=getcue(v.id)
				end
			else
				flag=getcue(v.id)
			end
			if flag==true then
				step=v
				do break end
			end
		end
	end
	return flag,step
end

function buildingCueMgr:clear()
	-- self.checkFlagTb={alliance={},alienTech={},heroLottery={},armorMatrix={},alienWeapon={},tender={},warStatue={},boatRace={},warDirector={},aiDirector={}}
end
