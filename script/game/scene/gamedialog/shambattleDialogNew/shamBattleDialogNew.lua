-- 军事演习主界面
shamBattleDialogNew = commonDialog:new()

function shamBattleDialogNew:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.normalHeight=107

	G_ap("public/defenceEnemy/defenceEnemyImage")
	G_ap("public/shamBattleNewImages/shamBattleNewImages")

    return nc
end

function shamBattleDialogNew:initTableView()
	if self.panelLineBg then
		self.panelLineBg:setOpacity(0)
	end
	-- 最下面的大背景
	local sy = G_SH-80
	local botBg = G_addSp_noPlist(self.bgLayer, "public/shamBattleNewImages/shamBattle_main_contentBg.jpg", ccp(G_SW*0.5, sy), {anchorCcp=ccp(0.5,1), childNum=1})
	botBg:setScaleY(sy/G_getH(botBg))

	local topH = G_is5x(262, 200)
	
	-- 排行数据TV
	-- local rankTvY = G_SH - 80 - topH
	-- local tvBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, sy), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, topH), {anchorCcp=ccp(0.5, 1), childNum=2, opacity = 120})

	local function callBackRank(...)
        return self:rankTvHandler(...)
    end
    local hdRank = LuaEventHandler:createHandler(callBackRank)

	self.rankTvHeight = sy
    self.tvRank=LuaCCTableView:createWithEventHandler(hdRank,CCSizeMake(G_SW, sy),nil)
    self.tvRank:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tvRank:setPosition(ccp(0, 0))
	self.tvRank:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(self.tvRank, 2)
    self.tvRank:setMaxDisToBottomOrTop(0)


	-- 请求排行数据
    self:refreshRank()

	-- 各种功能按钮
	local botH = self:initBottomBtn()

	-- 个人挑战信息
	local selfInfoH = self:initSelfInfo(botH)

	-- 换一批按钮
	local btnH = self:initRefreshBtn(selfInfoH + botH)

	self.attacklist=arenaVoApi:getAttacklist()

	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	local tvY = botH + selfInfoH + btnH + 5
	local tvHeight = G_SH - 80 - topH - tvY
	self.tvHeight = tvHeight
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40, tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(0, tvY))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    self:judgeCd()
end

-- 排行榜前三名
function shamBattleDialogNew:initRankCell(cell,idx,cellH)
	local rankList = arenaVoApi:getArenaVo().ranklist or {}
	local scaleValue = G_is5x(262, 200)/262
	local dataTb = {
		-- 亚军
		{iconBg = "shamBattle_main_playerBg_2.png", rankData=rankList[2], rankNum=2, iconSize = 90, pos=ccp(G_SW/2 - 185, cellH)},
		-- 冠军
		{iconBg = "shamBattle_main_playerBg_1.png", rankData=rankList[1], rankNum=1, iconSize = 100, pos=ccp(G_SW/2, cellH)},
		-- 季军
		{iconBg = "shamBattle_main_playerBg_3.png", rankData=rankList[3], rankNum=3, iconSize = 90, pos=ccp(G_SW/2 + 185, cellH)},
	}

	for i = 1, 3 do
		local value = dataTb[i]
		local rankData = value.rankData
		-- 背景
		local bgSp = G_addSp(self.bgLayer, value.pos, value.iconBg, {scale=scaleValue, anchorCcp=ccp(0.5, 1), childNum=2})

		-- 第几名
		G_addLb(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp) - 15), getlocal("rankOne", {value.rankNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})

		if rankData then
			-- 玩家头像
			local headId = rankData[5] or 1
			local photoBoxTb = playerVoApi:getPicOther()
			local apic, bpic
			apic = rankData[6] or ""
			bpic = rankData[7] or ""
			local photoSp = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil)
			photoSp:setScale(value.iconSize/G_getW(photoSp))
			photoSp:setAnchorPoint(ccp(0.5, 1))
			photoSp:setPosition(ccp(G_getW(bgSp)/2, G_getH(bgSp) - 45))
			bgSp:addChild(photoSp, 1)

			-- 玩家名字
			local nameStr = G_getShowNameForGm(rankData[1], rankData[2])
			if rankData[1]<=450 then
				nameStr=arenaVoApi:getNpcNameById(rankData[1])
			end
			local nameLb = G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, photoSp:getPositionY() - value.iconSize - 10), nameStr, G_getLS(20,16), G_getW(bgSp), {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})
		end
	end
end

function shamBattleDialogNew:rankTvHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
	   return 1
   elseif fn=="tableCellSizeForIndex" then
	   local tmpSize
	   tmpSize = CCSizeMake(G_SW, self.rankTvHeight)
	   return  tmpSize
   elseif fn=="tableCellAtIndex" then
	   local cell=CCTableViewCell:new()
	   cell:autorelease() 
	   
	   self:initRankCell(cell,idx,self.rankTvHeight)

	   return cell
    elseif fn=="ccTouchBegan" then
        self.isMovedRank=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMovedRank=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

-- 个人信息
function shamBattleDialogNew:initSelfInfo(bgY)
	local lbX = 160
	local lbInterval = 12
	local bgWidth = 480
	local bgHeight = G_is5x(150, 130)
    local backSprie1 = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, bgY + 5), "shamBattle_infoBg.png", CCRect(10, 10, 1, 1), CCSizeMake(bgWidth, bgHeight - 10), {anchorCcp=ccp(0.5, 0), childNum=2})
	local fontSize = G_getLS(20, 16)
	-- 头像
	local headId = playerVoApi:getPic()
	local photoBoxTb = playerVoApi:getPicOther()
	local picBox, picAdd
	if photoBoxTb then 
		picBox = photoBoxTb[1]
		picAdd = photoBoxTb[2]
	end
	local photoSp = playerVoApi:getPlayerPhotoSpGroup(headId,{picBox,picAdd},"Icon_BG.png",nil)
	photoSp:setScale(95/G_getW(photoSp))
	photoSp:setAnchorPoint(ccp(0,0.5))
	photoSp:setPosition(ccp(30, bgHeight/2))
	backSprie1:addChild(photoSp, 1)

	-- 排名
	local lbY = bgHeight - 20
	local rankLb = GetTTFLabel(getlocal("shanBattle_rank",{arenaVoApi:getRanking()}),fontSize)
	backSprie1:addChild(rankLb)
	rankLb:setAnchorPoint(ccp(0, 1))
	rankLb:setPosition(lbX, lbY)
	self.rankLb=rankLb

	-- 连胜
	local lianshengLb = GetTTFLabelWrap(getlocal("arena_straightTimes",{arenaVoApi:getArenaVo().victory}),fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	backSprie1:addChild(lianshengLb)
	lianshengLb:setAnchorPoint(ccp(0, 1))
	lianshengLb:setPosition(lbX + G_getW(rankLb) + 30, lbY)
	self.lianshengLb=lianshengLb
	lbY = lbY - G_getH(lianshengLb) - lbInterval

	-- 战斗力
	local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{FormatNumber(playerVoApi:getPlayerPower())}),fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	backSprie1:addChild(powerLb)
	powerLb:setAnchorPoint(ccp(0, 1))
	powerLb:setPosition(lbX, lbY)
	self.powerLb=powerLb
	lbY = lbY - G_getH(powerLb) - lbInterval

	-- 挑战次数
	local challengeLb = GetTTFLabel(getlocal("elite_battle_count",{""}),fontSize)
	backSprie1:addChild(challengeLb)
	challengeLb:setAnchorPoint(ccp(0, 1))
	challengeLb:setPosition(lbX, lbY)

	local maxCount = arenaVoApi:getAttack_num()
	local leftCount = arenaVoApi:getAttack_num() - arenaVoApi:getAttack_count()
	local numStr = leftCount.."/"..maxCount
	local numLb=GetTTFLabel(numStr,fontSize)
    numLb:setAnchorPoint(ccp(0, 1))
    numLb:setPosition(ccp(lbX + G_getW(challengeLb)+5, lbY))
    backSprie1:addChild(numLb)
    self.numLb=numLb

    self:refreshNumLb()

	return bgHeight
end

-- 底下的功能按钮（舰队、商店、奖励、排行、战报）
function shamBattleDialogNew:initBottomBtn()
	local botH = G_is5x(160, 100)
	-- 1部队 2商店 3奖励 4排名 5战报
	local functionTb={}
	local function callback1(tag)
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end

		if tag==1 then -- 设置部队
			arenaVoApi:showShamBattleFleetDialog(self.layerNum+1)
		elseif tag==2 and base.he == 1 then -- 商店
			arenaVoApi:showShamBattleShopDialog(self.layerNum+1)
		elseif tag==3 then -- 个人积分奖励
			local function callFunc()
			end
			arenaVoApi:showNewShamBattleRewardSD(self.layerNum+1, callFunc)
		elseif tag==4 then -- 排行榜
			arenaVoApi:showNewShamBattleRankSD(self.layerNum+1)
		elseif tag==5 then -- 战报
			arenaVoApi:showShamBattleReportSD(self.layerNum+1, self)
		end

	end

	local fleetTb = {key="fleet",bName1="shamBattle_main_iconFleet.png",bName2="shamBattle_main_iconFleet.png",btnLb="mainFleet",callback=callback1,tag=1}
	local shopTb = {key="shop",bName1="shamBattle_main_iconShop.png",bName2="shamBattle_main_iconShop.png",btnLb="market",callback=callback1,tag=2}
	local rankTb = {key="reward",bName1="shamBattle_main_iconReward.png",bName2="shamBattle_main_iconReward.png",btnLb="award",callback=callback1,tag=3}
	local rewardTb = {key="rank",bName1="shamBattle_main_iconRank.png",bName2="shamBattle_main_iconRank.png",btnLb="mainRank",callback=callback1,tag=4}
	local reportTb = {key="report",bName1="shamBattle_main_iconReport.png",bName2="shamBattle_main_iconReport.png",btnLb="allianceWar_battleReport",callback=callback1,tag=5}
	table.insert(functionTb,fleetTb)
    if base.he == 1 then
    	table.insert(functionTb,shopTb)
    end
	table.insert(functionTb,rankTb)
	table.insert(functionTb,rewardTb)
	table.insert(functionTb,reportTb)

	local funcNum = SizeOfTable(functionTb)
	local iconInterval = 20
	local sx = 30
	local iconW = (G_SW - sx * 2 - iconInterval * (funcNum - 1))/funcNum
	local lbY = 10
	local iconY = 40
	local iconH = botH - iconY -- 图标高度
	for i=1, funcNum do
		local iconX = sx + iconW/2 + (i - 1) * (iconW + iconInterval)
		local tb = functionTb[i]
		
		-- 按钮文字
		local nameLb = G_addWrapLb(self.bgLayer, ccp(iconX, iconY), getlocal(tb.btnLb), G_getLS(20,16), iconW + 10, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})

		-- 按钮
		local menuItem = GetButtonItem(tb.bName1,tb.bName2,tb.bName2,tb.callback,tb.tag,nil,0)
		menuItem:setAnchorPoint(ccp(0.5, 0))
		menuItem:setScale(math.min(1, iconH/G_getH(menuItem)))
		local menu=CCMenu:createWithItem(menuItem)
		menu:setTouchPriority(-(self.layerNum-1)*20-5)
		menu:setPosition(ccp(iconX, iconY))
		self.bgLayer:addChild(menu,2)


		local tipPos = ccp(G_getW(menuItem) - 20, G_getH(menuItem) - 15)
		local anchorCcp = ccp(0, 0)
		if tb.key=="reward" then
			local tipSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
			tipSp:setAnchorPoint(anchorCcp)
			tipSp:setPosition(tipPos)
			menuItem:addChild(tipSp)
			self.RewardTip = tipSp
		end

		if tb.key=="report" then
			local tipSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
			tipSp:setAnchorPoint(anchorCcp)
			tipSp:setPosition(tipPos)
			menuItem:addChild(tipSp)
			self.tipSp = tipSp
		end
	end
	self:refreshTip()
	return botH
end

function shamBattleDialogNew:initRefreshBtn(btnBeginY)
	local btnH = 80
	local btnY = btnBeginY + btnH/2
    local function addnum()
    	if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

		local gold = arenaVoApi:goldForAnotherBatch()
		local cost=playerVoApi:getGems()-gold
        if cost<0 then
            local function jumpGemDlg()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1)
            return
        end

        local function callback()
            local function anotherBatch(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self:refresh()
                end
            end
            socketHelper:shamBattleRefreshAttaklist(anotherBatch)
        end
		

        if gold==0 then
            callback()
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callback,getlocal("dialog_title_prompt"),getlocal("shanBattle_anotherBatch_tip",{gold}),nil,self.layerNum+1)
        end

    end
    -- 换一批
    local addItem=GetButtonItem("newUI_btn2.png","newUI_btn2.png","newUI_btn2.png",addnum,nil,getlocal("shanBattle_anotherBatch"), G_getLS(20, 18))
    addItem:setAnchorPoint(ccp(0.5, 0.5))
	local addMenu=CCMenu:createWithItem(addItem);
    addMenu:setPosition(ccp(G_SW/2, btnY))
    addMenu:setTouchPriority((-(self.layerNum-1)*20-4));
    self.bgLayer:addChild(addMenu, 2)
    self.addMenu=addMenu


	local lbBeginX = G_SW/2 + G_getW(addItem)/2 + 10
    local textSize = G_getLS(20, 18)
    self.cdLb = GetTTFLabel(getlocal("shanBattle_acCD"),textSize);
    self.cdLb:setAnchorPoint(ccp(0,0.5));
    self.cdLb:setPosition(ccp(lbBeginX, btnY));
    self.bgLayer:addChild(self.cdLb,2);

    local cdTime=arenaVoApi:getCDTime()
    local timestr=G_getTimeStr(cdTime,1)
    self.cdTimeLb = GetTTFLabel(timestr,textSize);
    self.cdTimeLb:setAnchorPoint(ccp(0,0.5));
    self.cdTimeLb:setPosition(ccp(lbBeginX + G_getW(self.cdLb) + 5, btnY));
    self.bgLayer:addChild(self.cdTimeLb,3)

    local function accelerate()
        local function accelerateNum()
            local cdTime=arenaVoApi:getCDTime()
            local costGold=arenaCfg.getGoldByTime(cdTime)
            local function accelerateCallback(fn,data)
                if base:checkServerData(data)==true then
                    local gem=playerVoApi:getGems()-costGold
                    playerVoApi:setGems(gem)
                end
            end

            socketHelper:militaryBuy(1,accelerateCallback)
        end
        local cdTime=arenaVoApi:getCDTime()
        local costGold=arenaCfg.getGoldByTime(cdTime)

        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),accelerateNum,getlocal("dialog_title_prompt"),getlocal("arena_buyAccelerate",{costGold}),nil,self.layerNum+1)
        
    end
    local accelerateItem=GetButtonItem("newUI_btn2.png","newUI_btn2.png","newUI_btn2.png",accelerate,nil,getlocal("accelerateBuild"),G_getLS(20, 18))
	accelerateItem:setAnchorPoint(ccp(0.5, 0.5))
	self.accelerateMenu=CCMenu:createWithItem(accelerateItem);
    self.accelerateMenu:setPosition(ccp(G_SW/2, btnY))
    self.accelerateMenu:setTouchPriority((-(self.layerNum-1)*20-4));
    self.bgLayer:addChild(self.accelerateMenu, 3)

    self:judgeCd()

	return btnH
end

function shamBattleDialogNew:refreshNumLb()
	if self.numLb then
		local maxCount = arenaVoApi:getAttack_num()
		local leftCount = math.max(arenaVoApi:getAttack_num() - arenaVoApi:getAttack_count())
		local numStr = leftCount.."/"..maxCount
	    self.numLb:setString(numStr)
	    if leftCount <= 0 then
	    	self.numLb:setColor(G_ColorRed)
	    else
	    	self.numLb:setColor(G_ColorWhite)
	    end

	end
end

function shamBattleDialogNew:refreshUserInfo()
	if self.lianshengLb then
		self.lianshengLb:setString(getlocal("arena_straightTimes",{arenaVoApi:getArenaVo().victory}))
	end

	if self.rankLb then
		self.rankLb:setString(getlocal("shanBattle_rank",{arenaVoApi:getRanking()}))
	end

	if self.powerLb then
		self.powerLb:setString(getlocal("world_war_power",{FormatNumber(playerVoApi:getPlayerPower())}))
	end
end

function shamBattleDialogNew:buyChangeNum()
	-- print("++++++++++",bagVoApi:getItemNumId(292)>0)
	if bagVoApi:getItemNumId(292)>0 then

        local function buyNum()
            local function callback(fn,data)
                if base:checkServerData(data)==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_propSuccess"),30)
                    bagVoApi:useItemNumId(292,1)
                    self:refreshNumLb()
                end
            end

            socketHelper:militaryBuy(2,callback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyNum,getlocal("dialog_title_prompt"),getlocal("arena_buyFightNumByP292"),nil,self.layerNum+1)
    else
    	-- 首先判断是否可以购买
    	if arenaVoApi:isCanBuyChallengeTimes()==false then
    		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage10005"),nil,self.layerNum+1,nil)
    		return
    	end

    	-- 购买次数
    	local needCost = arenaVoApi:needGoldForchallenge()
        local gem=playerVoApi:getGems()-needCost
        if gem<0 then
            local function jumpGemDlg()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1)

            do
                return
            end

        end

        local function buyNum()
            local function callback(fn,data)
                if base:checkServerData(data)==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_buyFightNumSuccess"),30)
                    local gem=playerVoApi:getGems()-needCost
                    playerVoApi:setGems(gem)
                    self:refreshNumLb()
                end
            end

            socketHelper:militaryBuy(2,callback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyNum,getlocal("dialog_title_prompt"),getlocal("shanBattle_buyFightNum",{needCost,arenaCfg.buyNum}),nil,self.layerNum+1)
    end
end

function shamBattleDialogNew:judgeCd()
    if arenaVoApi:getCDTime()<=0 then
        self.cdLb:setVisible(false)
        self.cdTimeLb:setVisible(false)
        self.accelerateMenu:setVisible(false)
        self.addMenu:setVisible(true)

    elseif arenaVoApi:getCDTime()>0 then
        self.cdLb:setVisible(true)
        self.cdTimeLb:setVisible(true)
        self.accelerateMenu:setVisible(true)
        local cdTime=arenaVoApi:getCDTime()
        local timestr=G_getTimeStr(cdTime,1)
        self.cdTimeLb:setString(timestr)
        self.addMenu:setVisible(false)
        

    end

end

function shamBattleDialogNew:eventHandler(handler,fn,idx,cel)
	 if fn=="numberOfCellsInTableView" then
		return 1
        -- return SizeOfTable(self.attacklist)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(G_SW, self.tvHeight)
        -- tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,self.normalHeight)
		return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease() 

		local cellHeight = self.tvHeight
		local cellWidth = G_SW
		local headBgW = 125
		local interval = 65
		local headBgH = G_is5x(210, 170)
		local posTb = {
			ccp(G_SW/2 - (headBgW + interval), cellHeight),
			ccp(G_SW/2, cellHeight),
			ccp(G_SW/2 + (headBgW + interval), cellHeight),
			ccp(G_SW/2 - (headBgW + interval)/2, cellHeight - headBgH),
			ccp(G_SW/2 + (headBgW + interval)/2, cellHeight - headBgH)
		}
        
		local emnemyNum = SizeOfTable(self.attacklist)
		for i = 1, emnemyNum do
			local attackData = self.attacklist[i]
			if attackData then
				-- 船的图标

				-- 头像背景
				local headBg = G_addSp(cell, posTb[i], "shamBattle_sd_topBg.png", {scale=1, anchorCcp=ccp(0.5, 1), childNum=3})
				headBg:setOpacity(0)

				-- 头像
				local pic = attackData[6] or 1
				local photoBoxAdd = {attackData[7], attackData[8]}
				local photoSp = playerVoApi:getPlayerPhotoSpGroup2(pic,photoBoxAdd,"Icon_BG.png",nil,nil,nil,nil,true)
				photoSp:setAnchorPoint(ccp(0.5,0.5))
				photoSp:setPosition(getCenterPoint(headBg))
				headBg:addChild(photoSp)

				-- 名字
				local nameStr = G_getShowNameForGm(attackData[2],attackData[3])
				if attackData[2]<=450 then
					nameStr=arenaVoApi:getNpcNameById(attackData[2])
				end
				local playerNameLb = GetTTFLabelWrap(nameStr,G_getLS(18, 16),CCSizeMake(headBgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
				headBg:addChild(playerNameLb)
				playerNameLb:setAnchorPoint(ccp(0.5,0))
				playerNameLb:setPosition(G_getW(headBg)/2, 5)

				-- 排名
				local rankLb = GetTTFLabelWrap(getlocal("rankOne",{attackData[1]}),G_getLS(20, 16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				headBg:addChild(rankLb)
				rankLb:setAnchorPoint(ccp(0.5, 1))
				rankLb:setPosition(G_getW(headBg)/2, G_getW(headBg) - 5)



				-- 攻击逻辑
				local function fight()
					if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
						if arenaVoApi:getArenaVo().attack_num-arenaVoApi:getArenaVo().attack_count<=0 then
							self:buyChangeNum()
							return
						end

						if self:judgeTroops()==false then
							do
								return
							end
						end

						if arenaVoApi:isCanBattle() then
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage10011"),30)
							return
						end

						-- 保存战斗之前的名次
						local shamRanked = arenaVoApi:getRanking()
						local function callback(fn,data)
							local cresult,retTb=base:checkServerData(data)
							if cresult==true then
								if chapterTaskVoApi then
			                        chapterTaskVoApi:addTaskProgressByType("jq35")
			                    end
								if retTb.data.reward~=nil then
									local award=FormatItem(retTb.data.reward) or {}
									for k,v in pairs(award) do
										G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
									end
								end
								-- 名次变化
								local rankChangeNum = 0
								if retTb.data.userarena and retTb.data.userarena.ranking then
									rankChangeNum = shamRanked - tonumber(retTb.data.userarena.ranking) 
								end

								-- 名次刷新
								if rankChangeNum ~= nil and rankChangeNum ~= 0 then 
									self:refreshRank()
								end

								local reporttb=retTb.data.report
								if retTb.data~=nil and reporttb~=nil and SizeOfTable(reporttb)>0 then
									local dateTb={}
									local dateTb1={}
									dateTb.data=dateTb1
									dateTb.data.report=reporttb
									dateTb.isFuben=true
									dateTb.battleType=5
									dateTb.shamRankChange = rankChangeNum
									dateTb.displayFlag=true
									battleScene:initData(dateTb, self.layerNum+1)
									if dateTb.data.report.w~=nil and dateTb.data.report.w==1 then
										local tarvictory = retTb.data.tarvictory
										if tarvictory>=10 then

											local message={key="arena_fightNumDesc8",param={dateTb.data.report.p[2][1],dateTb.data.report.p[1][1],tarvictory}}
											chatVoApi:sendSystemMessage(message)   
										end
									end
								else
									local name=attackData[3]
									local function onSure()
										eventDispatcher:dispatchEvent("battle.close",{win=true})
									end
									smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("arena_fightSurprise",{name}),nil,self.layerNum+1,nil,onSure)
					
								end
								
								local function getcallback(fn,data)
									if base:checkServerData(data)==true then
										if attackData[1]==1 and arenaVoApi:getArenaVo().ranking==1 then
											local name=G_getShowNameForGm(attackData[2],attackData[3])
											if tonumber(name)~=nil then
												name=arenaVoApi:getNpcNameById(tonumber(name))
											end
											local message={key="arena_fightNumDesc7",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),name}}
											chatVoApi:sendSystemMessage(message)
										end
										self:refresh()
										for k,v in pairs(arenaCfg.noticeStreak) do
											if arenaVoApi:getArenaVo().victory>arenaCfg.noticeStreak[4] then
												local num=arenaVoApi:getArenaVo().victory
												if num%100==0 then
													local message={key="arena_fightNumDesc6",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),arenaVoApi:getArenaVo().victory}}
													chatVoApi:sendSystemMessage(message)
													break
												end
											else
												if arenaVoApi:getArenaVo().victory==v then
													local keyFight="arena_fightNumDesc"..k
													local message={key=keyFight,param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),arenaVoApi:getArenaVo().victory}}
													chatVoApi:sendSystemMessage(message)
													break
												end
											end
										end
										
									end
								end
								socketHelper:militaryGet(getcallback)
							end
						end
						socketHelper:militaryBattle(attackData[1],callback)

					end

				end

				-- 敌方信息
				local function anemyInfo()
					if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
						if G_checkClickEnable()==false then
							do
								return
							end
						else
							base.setWaitTime=G_getCurDeviceMillTime()
						end
						
						if attackData[2]<1000000 then
							arenaVoApi:showNewEnemyInfoSmallDialog(self.layerNum+1,attackData,nil,fight)
						else
							local function getInfo(fn,data)
								local ret,sData=base:checkServerData(data)
								if ret==true then
									if pic then
										sData.data.pic = pic
									end
									if photoBoxAdd then
										sData.data.pic2 = photoBoxAdd
									end
									arenaVoApi:showNewEnemyInfoSmallDialog(self.layerNum+1,attackData,sData.data,fight)
								end
							end
							
							socketHelper:shamBattleGetFleetInfo(attackData[2],getInfo)
							print("request tid",attackData[2])
						end
					end
				end

				-- 船的图标
				local function nilFunc()
				end
				local shipScale = 0.35
				local infoItem = GetButtonItem("info_IconTank_10165.png","info_IconTank_10165.png","info_IconTank_10165.png",nilFunc,11,nil,nil)
				infoItem:setAnchorPoint(ccp(1, 1))
				infoItem:setScale(shipScale)
				local infoMenu = CCMenu:createWithItem(infoItem);
				infoMenu:setPosition(ccp(posTb[i].x + headBgW/2 + 10, posTb[i].y - headBgW + 10));
				infoMenu:setTouchPriority(-(self.layerNum-1)*20-4);

				cell:addChild(infoMenu,1);


				-- 攻击按钮
				local fightItem = GetButtonItem("shamBattle_sd_topBg.png","shamBattle_sd_topBg.png","shamBattle_sd_topBg.png",anemyInfo,11,nil,nil)
				fightItem:setAnchorPoint(ccp(0.5, 1))
				if attackData[2]==playerVoApi:getUid() then
					fightItem:setEnabled(false)
					fightItem:setVisible(false)

					infoItem:setEnabled(false)
					infoItem:setVisible(false)
				end
				local fightMenu = CCMenu:createWithItem(fightItem);
				fightMenu:setPosition(posTb[i]);
				fightMenu:setTouchPriority(-(self.layerNum-1)*20-5);
				cell:addChild(fightMenu,2);
			end

		end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

function shamBattleDialogNew:judgeTroops()
    local isEableAttack=true
    local num=0;
    for k,v in pairs(tankVoApi:getTanksTbByType(5)) do
        if SizeOfTable(v)==0 then
            num=num+1;
        end
    end
    if num==6 then
        isEableAttack=false
    end
    if isEableAttack==false then

        local function setTroops()
            arenaVoApi:showShamBattleFleetDialog(self.layerNum+1)
        end 
        
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),setTroops,getlocal("dialog_title_prompt"),getlocal("backstage10001"),nil,self.layerNum+1)
    end


    return isEableAttack
end

function shamBattleDialogNew:refreshTip()
	if self.RewardTip then
		if arenaVoApi:isHaveScoreReward() then
			self.RewardTip:setVisible(true)
		else
			self.RewardTip:setVisible(false)
		end
	end
	
	if self.tipSp then
		local unreadNum=arenaReportVoApi:getUnreadNum() or 0
		if unreadNum>0 then
			self.tipSp:setVisible(true)
		else
			self.tipSp:setVisible(false)
		end
	end
	
end

function shamBattleDialogNew:refresh()

	self.attacklist=arenaVoApi:getAttacklist()
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

	self:refreshNumLb()
	self:refreshUserInfo()
	self:refreshTip()
end

function shamBattleDialogNew:tick()
	local isToday = arenaVoApi:isToday()
    if isToday==false and self.tv then
        local function reCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self:refresh()
            end
        end
        socketHelper:militaryGet(reCallback)
    end

	self:refreshTip()
	self:judgeCd()
end

-- 刷新排行数据
function shamBattleDialogNew:refreshRank()
	local function callBack()
        if self:checkCanRefresh()==true then
			if self.tvRank then
				self.tvRank:reloadData()
			end
        end
    end
	arenaVoApi:getRankList(callBack)
end

function shamBattleDialogNew:dispose()
	G_rp("public/defenceEnemy/defenceEnemyImage")
	G_rp("public/shamBattleNewImages/shamBattleNewImages")
	G_rj("public/shamBattleNewImages/shamBattle_main_contentBg.jpg")
	self.tvHeight = nil
	self.rankTvHeight = nil
	self.numLb=nil
	self.tipSp=nil
	self.lianshengLb=nil
	self.rankLb=nil
	self.powerLb=nil
end
