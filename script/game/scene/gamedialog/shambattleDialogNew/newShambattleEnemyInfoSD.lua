newShambattleEnemyInfoSD=smallDialog:new()

function newShambattleEnemyInfoSD:new(layerNum,attacklist,data,dataType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.layerNum=layerNum
	self.attacklist=attacklist
	self.data=data
	self.dataType = dataType or 0

	self.sid=sid
	self.cellHeight=72
	self.selectedTabIndex=0  --当前选中的tab
	self.oldSelectedTabIndex=0--上一次选中的tab
	self.allTabs={}

	return nc
end

function newShambattleEnemyInfoSD:init(bgSize, confirmFunc)
	self.bgSize = bgSize
	self.confirmFunc = confirmFunc
	self.dialogWidth=self.bgSize.width
	self.dialogHeight=self.bgSize.height
	self:initData()

	self.isTouch=nil


	local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))

	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn,2)

	local tfs = G_getLS(24,20)
    -- 标题
    local titleStr = getlocal("playerRole")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    -- titleLb:setColor(G_ColorYellowPro)

	-- 底下的黑背景
    local blackBgPosY = 10
    local blackHeight = titleLb:getPositionY() - G_getH(titleLb)/2 - 10 - blackBgPosY
    local blackBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, blackBgPosY), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width - 10, blackHeight), {anchorCcp=ccp(0.5, 0), childNum=1, opacity=120})

	-- 上面的人物信息
    self:initTop() -- 主体内容

	self:initBottom() -- 功能按钮

	self:show()

    local function touchItem(idx)
     
	    self.oldSelectedTabIndex=self.selectedTabIndex
	    self:tabClickColor(idx)
	    return self:tabClick(idx)
       
    end
    local tabPicName,tabPicNameDown = G_getTabPicName(2)
	local sx = 5
	local btnW = (self.bgSize.width - sx * 4)/3
	local tabH = 60
	local tabY = self.bgLayer:getContentSize().height - 205 - tabH/2

	local strTb = {
		getlocal("fleetInfoTitle2"),
		getlocal("heroTitle"),
		getlocal("superEquip_title")
	}

	for i = 1, 3 do
		local tabX = sx + btnW/2 + (i - 1) * (btnW + sx)
		local tabItem = CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
		tabItem:setTag(i)
		tabItem:registerScriptTapHandler(touchItem)
		tabItem:setAnchorPoint(ccp(0.5, 0.5))
		tabItem:setScale(tabH/G_getH(tabItem))
		local tabMenu=CCMenu:createWithItem(tabItem)
	    tabMenu:setPosition(ccp(tabX, tabY))
	    tabMenu:setTouchPriority(-(self.layerNum-1)*20-4)

		if (i == 3 and (base.superEquipSwitch == 1  and self.superEquip and self.superEquip ~= 0)) or i == 1 or i == 2 then
			self.allTabs[i]=tabItem
			self.bgLayer:addChild(tabMenu,2)
			-- lb
			local btnLb = G_addWrapLb(self.bgLayer, ccp(tabX, tabY), strTb[i], G_getLS(20,16), G_getW(tabItem), {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=3})
		end
	    
	end
	self.allTabs[1]:setEnabled(false)

    self:initTab1()   

	local function nilFunc()
	end
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	base:addNeedRefresh(self)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function newShambattleEnemyInfoSD:initTop()
	-- 背景
	local backSprie = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, self.bgSize.height - 50), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.bgSize.width-10, 160), {anchorCcp=ccp(0.5, 1), childNum=2})
	local bgW = G_getW(backSprie)
	local bgH = G_getH(backSprie)

	-- 头像
	local headPicId = 1 
	local photoBoxAdd
	if self.data then
	    if self.data.pic then
			headPicId = tonumber(self.data.pic) or headPicId
		end
		if self.data.pic2 then
			photoBoxAdd = self.data.pic2
		end
	end
	local photoSp = playerVoApi:getPlayerPhotoSpGroup(headPicId,photoBoxAdd,"Icon_BG.png",nil,nil,nil)
	photoSp:setAnchorPoint(ccp(0, 0.5))
	photoSp:setPosition(ccp(20, bgH/2))
	backSprie:addChild(photoSp)
	photoSp:setScale(100/photoSp:getContentSize().width)

	-- 名字、等级、战力、排名、连胜次数
	local lbBeginX = 140
	local lbBeginY = bgH - 35
	local lbInterval = 15
	local fontSize = G_getLS(20, 18)
	if self.dataType == 1 then--国土保卫战之入侵军
		local serverName = invaderVoApi:getFromServerName()
		local playerNameLb = GetTTFLabelWrap(self.nameStr.."("..serverName..")",fontSize,CCSizeMake(370,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		backSprie:addChild(playerNameLb)
		playerNameLb:setAnchorPoint(ccp(0, 0.5))
		playerNameLb:setPosition(lbBeginX, lbBeginY)
		playerNameLb:setColor(G_subTitleColor)

		-- 难度等级
		local levelLb = GetTTFLabelWrap(getlocal("alliance_fuben_difficulty")..G_LV()..self.lvStr,fontSize,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		backSprie:addChild(levelLb)
		levelLb:setAnchorPoint(ccp(0, 0.5))
		levelLb:setPosition(lbBeginX, playerNameLb:getPositionY() - G_getH(playerNameLb) - lbInterval)
		
		local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{self.powerStr}),fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		backSprie:addChild(powerLb)
		powerLb:setAnchorPoint(ccp(0, 0.5))
		powerLb:setPosition(lbBeginX + 170, levelLb:getPositionY())

	else
		-- 名字
		local playerNameLb = GetTTFLabelWrap(self.nameStr,fontSize,CCSizeMake(370,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		backSprie:addChild(playerNameLb)
		playerNameLb:setAnchorPoint(ccp(0, 0.5))
		playerNameLb:setPosition(lbBeginX, lbBeginY)
		playerNameLb:setColor(G_subTitleColor)

		-- 等级
		local levelLb = GetTTFLabelWrap(getlocal("world_war_level",{self.lvStr}),fontSize,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		backSprie:addChild(levelLb)
		levelLb:setAnchorPoint(ccp(0, 0.5))
		levelLb:setPosition(lbBeginX, playerNameLb:getPositionY() - G_getH(playerNameLb) - lbInterval)
		
		-- 战力
		local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{self.powerStr}),fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		backSprie:addChild(powerLb)
		powerLb:setAnchorPoint(ccp(0,0.5))
		powerLb:setPosition(lbBeginX + 170, levelLb:getPositionY())

		-- 排行
		local rankStr = getlocal("shanBattle_rank",{self.rankStr})
		local rankLb = GetTTFLabelWrap(rankStr,fontSize,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		backSprie:addChild(rankLb)
		rankLb:setAnchorPoint(ccp(0,0.5))
		rankLb:setPosition(lbBeginX, levelLb:getPositionY() - G_getH(levelLb) - lbInterval)

		-- 连胜次数
		local straighTimeLb = GetTTFLabelWrap(getlocal("arena_straightTimes",{self.straitTimeStr}),fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		backSprie:addChild(straighTimeLb)
		straighTimeLb:setAnchorPoint(ccp(0,0.5))
		straighTimeLb:setPosition(lbBeginX + 170, rankLb:getPositionY())
	end
end

-- 按钮
function newShambattleEnemyInfoSD:initBottom()
	local btnY = 55
	-- 取消
	local function close()
        if G_checkClickEnable()==false then
          	do
              	return
          	end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local cancelBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2 + 140, btnY), getlocal("cancel"), "newUI_btn4.png", "newUI_btn4.png", close, {touchNum=4, anchorCcp=ccp(0.5, 0.5), childNum=2})

	-- 进攻
	local function confirm()
        if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end 
		PlayEffect(audioCfg.mouseClick)
		if self.confirmFunc then
			self.confirmFunc()
		end

		self:close()
	end
    local fightBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2 - 140, btnY), getlocal("ac_hyhx_lab5"), "newUI_btn5.png", "newUI_btn5.png", confirm, {touchNum=4, anchorCcp=ccp(0.5, 0.5), childNum=2})
	self.fightBtn = fightBtn
	if arenaVoApi:getCDTime()>0 then
		self.fightBtn:setEnabled(false)
	end
end

function newShambattleEnemyInfoSD:initTab1()
	if self.backSprie1==nil then
		local backSprie=G_addScale9Sp(self.bgLayer, ccp(0, 10), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width, self.bgSize.height-275), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=1, opacity=0} )
		self.backSprie1=backSprie

		local bgH = G_getH(backSprie)
		local singleW = 255
		local singleH = 105

		local posTb = {
			ccp(270, bgH - 110),
			ccp(270, bgH - 220),
			ccp(270, bgH - 330),
			ccp(10, bgH - 110),
			ccp(10, bgH - 220),
			ccp(10, bgH - 330),
		}
		local fontSize=G_getLS(20, 16)

		for i=1,6 do
			local bgSp = G_addScale9Sp(backSprie, posTb[i], "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(singleW, singleH), {anchorCcp=ccp(0, 0)})

			if self.tankTb[i] and self.tankTb[i][1] then
				local id = (tonumber(self.tankTb[i][1]) or tonumber(RemoveFirstChar(self.tankTb[i][1])))
				local tankSp=CCSprite:createWithSpriteFrameName(tankCfg[id].icon)
				tankSp:setScale(80/G_getW(tankSp))
				tankSp:setAnchorPoint(ccp(0,0.5));
				tankSp:setPosition(ccp(10, singleH/2))
				bgSp:addChild(tankSp)

				local lbW = 150
				-- 船名字
				local nameStr=getlocal(tankCfg[id].name)
				local tankNameLb = G_addWrapLb(bgSp, ccp(100, singleH - 13), nameStr, fontSize, lbW, {anchorCcp=ccp(0, 1), lbType="left", childNum=3})
				local colcfg=colorCfg[nameStr]
				if colcfg~=nil then
					tankNameLb:setColor(colcfg)
				end
				-- 数量
				local tankNum = G_addWrapLb(bgSp, ccp(100, 20), self.tankTb[i][2], fontSize, lbW, {anchorCcp=ccp(0, 0), lbType="left", childNum=3})
			end
		end

	else
		
	end

end

function newShambattleEnemyInfoSD:initTab2()
	if self.backSprie2==nil then
		local backSprie=G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width, 10), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width, self.bgSize.height-275), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=1, opacity=0} )
		self.backSprie2=backSprie
		
		local bgH = G_getH(backSprie)
		local singleW = 255
		local singleH = 105

		local posTb = {
			ccp(270, bgH - 110),
			ccp(270, bgH - 220),
			ccp(270, bgH - 330),
			ccp(10, bgH - 110),
			ccp(10, bgH - 220),
			ccp(10, bgH - 330),
		}
		local fontSize=G_getLS(20, 16)

		for i=1,6 do
			local bgSp = G_addScale9Sp(backSprie, posTb[i], "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(singleW, singleH), {anchorCcp=ccp(0, 0)})

			if self.heroTb[i] and self.heroTb[i]~="" and tostring(self.heroTb[i])~="0" then
				local arr=Split(self.heroTb[i],"-")
				local adjutants = heroAdjutantVoApi:decodeAdjutant(self.heroTb[i])
				local heroSp=heroVoApi:getHeroIcon(arr[1],arr[3],nil,nil,nil,nil,nil,{adjutants=adjutants})
				heroSp:setScale(0.45)
				heroSp:setAnchorPoint(ccp(0,0.5));
				heroSp:setPosition(ccp(25,bgSp:getContentSize().height/2))
				bgSp:addChild(heroSp)
				--
				local heroLbName = GetTTFLabelWrap(heroVoApi:getHeroName(arr[1]),G_t11,CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop);
				heroLbName:setAnchorPoint(ccp(0,1));
				heroLbName:setPosition(ccp(10+heroSp:getContentSize().width*0.6+5,bgSp:getContentSize().height/2+40));
				bgSp:addChild(heroLbName,2)

				local lvLb = GetTTFLabel("LV."..arr[2],G_t11)
				lvLb:setAnchorPoint(ccp(0,1));
				lvLb:setPosition(ccp(10+heroSp:getContentSize().width*0.6+5,bgSp:getContentSize().height/2+40-heroLbName:getContentSize().height));
				bgSp:addChild(lvLb,2)

			end
			
		end

	else
		
	end

end

function newShambattleEnemyInfoSD:initTab3()
	if self.backSprie3==nil then

		local backSprie=G_addScale9Sp(self.bgLayer, ccp(0, 10), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width, self.bgSize.height-275), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=1, opacity=0} )
		self.backSprie3=backSprie
        
		local equipIcon
		if self.superEquip == nil or self.superEquip == 0 then
			do return end
		else
			local seArr=Split(self.superEquip,"-")
			local skillTb
			if seArr and SizeOfTable(seArr) > 1 then--装备大师"e901-e63_2-0-0-109-hp-dmg-accuracy-evade-crit-anticrit'
				local attUp,strong,posTb,maxWashStrong = superEquipVoApi:getAttAndStrongAndSkillForReport(seArr)
			    local colorTb = superEquipVoApi:getMasterPosEquipColorTbByPosTb(posTb)
                equipIcon = superEquipVoApi:getMasterIconWithBg(seArr[1],strong,maxWashStrong,colorTb)
			    skillTb = superEquipVoApi:getSEMasterSkillsByPosTb(posTb,seArr)
			else
                local equipCfg = superEquipVoApi:getEquipCfgById(self.superEquip)
				equipIcon = superEquipVoApi:getEquipIcon(self.superEquip,nil,nil,nil,equipCfg.qiangdu,equipCfg.color)
			    skillTb = {equipCfg.skill}
			end

            local skillNameLb
            local skillDescLb
            local totalH = 0
			if skillTb == nil then
                skillDescLb = GetTTFLabelWrap(getlocal("superEquip_noSkill"),G_t5,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			    skillDescLb:setAnchorPoint(ccp(0.5,1))
			    skillDescLb:setPosition(ccp(backSprie:getContentSize().width/2,140))
			    backSprie:addChild(skillDescLb)
			else
				local skillLbTb = {}
				local tvW = backSprie:getContentSize().width - 10
				for k,v in pairs(skillTb) do
					local skillId = v[1] --  显示装备的技能信息
			        local skillLv = v[2]
			        skillNameLb=GetTTFLabelWrap(superEquipVoApi:getEquipSkillNameById(skillId,skillLv)..":",G_t11,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
					skillNameLb:setAnchorPoint(ccp(0,1))
					local skillDesc = superEquipVoApi:getEquipSkillDesById(skillId,skillLv)
					if skillDesc then
						skillDescLb = GetTTFLabelWrap(skillDesc,G_t11,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
					    skillDescLb:setAnchorPoint(ccp(0,0))
					    totalH = skillDescLb:getContentSize().height+5
					else
						totalH = skillNameLb:getContentSize().height+5
					end
					table.insert(skillLbTb,{skillNameLb,skillDescLb,totalH})
				end

				local isMoved=false
			    local function tvCallBack(handler,fn,idx,cel)
			        if fn=="numberOfCellsInTableView" then
			        	return SizeOfTable(skillLbTb)
			        elseif fn=="tableCellSizeForIndex" then
			        	local lbTb = skillLbTb[idx+1]
			            if lbTb then
				            return  CCSizeMake(tvW,lbTb[3])
				        end
				        return  CCSizeMake(tvW,0)
			        elseif fn=="tableCellAtIndex" then
			            local cell=CCTableViewCell:new()
			            cell:autorelease()
			            local lbTb = skillLbTb[idx+1]
			            if lbTb then
							lbTb[1]:setPosition(ccp(tvW/2-200,lbTb[3]))
							cell:addChild(lbTb[1])

							lbTb[2]:setPosition(ccp(tvW/2-50,5))
							cell:addChild(lbTb[2])
				        end
			            return cell
			        elseif fn=="ccTouchBegan" then
			            isMoved=false
			            return true
			        elseif fn=="ccTouchMoved" then
			            isMoved=true
			        elseif fn=="ccTouchEnded"  then

			        end
			    end
			    local hd = LuaEventHandler:createHandler(tvCallBack)
			    local tv =LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvW,70),nil)
			    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
			    tv:setAnchorPoint(ccp(0,0))
			    tv:setPosition(ccp(5,90))
			    tv:setMaxDisToBottomOrTop(120)
			    backSprie:addChild(tv)
			end 
		end
		backSprie:addChild(equipIcon)
		equipIcon:setAnchorPoint(ccp(0.5,0))
		equipIcon:setPosition(ccp(backSprie:getContentSize().width/2,180))
	else
		
	end
end

function newShambattleEnemyInfoSD:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
         else
            v:setEnabled(true)
         end
    end
end

function newShambattleEnemyInfoSD:tabClickOld(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx           
         else            
            v:setEnabled(true)
         end
    end

	if self["backSprie"..idx] == nil then
		if idx == 1 then
			self:initTab1()
		elseif idx == 2 then
			self:initTab2()
		elseif idx == 3 then
			self:initTab3()
		end
	end

	for i = 1, 3 do
		if i == idx then
			self["backSprie"..idx]:setPosition(ccp(0,10))
			self["backSprie"..idx]:setVisible(true)
		else
			if self["backSprie"..idx] then
				self["backSprie"..idx]:setPosition(ccp(999333,0))
				self["backSprie"..idx]:setVisible(false)
			end
		end
	end
end

function newShambattleEnemyInfoSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx           
         else            
            v:setEnabled(true)
         end
    end

    if(idx==1)then
        if self.backSprie1==nil then
           self:initTab1()
        end
        if self.backSprie1 then
           self.backSprie1:setPosition(ccp(0,10))
           self.backSprie1:setVisible(true)
        end
        if self.backSprie2 then
           self.backSprie2:setPosition(ccp(999333,0))
           self.backSprie2:setVisible(false)
        end
        if self.backSprie3 then
           self.backSprie3:setPosition(ccp(999333,0))
           self.backSprie3:setVisible(false)
        end
    elseif(idx==2)then
    	if self.backSprie2==nil then
           self:initTab2()
        end
        if self.backSprie2 then
           self.backSprie2:setPosition(ccp(0,10))
           self.backSprie2:setVisible(true)
        end
        if self.backSprie1 then
           self.backSprie1:setPosition(ccp(999333,0))
           self.backSprie1:setVisible(false)
        end
        if self.backSprie3 then
           self.backSprie3:setPosition(ccp(999333,0))
           self.backSprie3:setVisible(false)
        end
	elseif(idx==3)then
        if self.backSprie3==nil then
           self:initTab3()
        end
        if self.backSprie3 then
           self.backSprie3:setPosition(ccp(0,10))
           self.backSprie3:setVisible(true)
        end
        if self.backSprie2 then
           self.backSprie2:setPosition(ccp(999333,0))
           self.backSprie2:setVisible(false)
        end
        if self.backSprie1 then
           self.backSprie1:setPosition(ccp(999333,0))
           self.backSprie1:setVisible(false)
        end
    end


end

function newShambattleEnemyInfoSD:initData()
	if self.dataType == 1 then--国土保卫战之入侵军
		self.lvStr = self.data.grade
		self.nameStr = self.data.name
		self.powerStr = FormatNumber(self.data.fc)
		self.tankTb=self.data.troops or {}
		self.heroTb=self.data.hero or {}
		-- self.superWeaponTb=self.data.weapon or {}
		self.superEquip = self.data.se or nil

	else
		if self.attacklist[2]<1000000 then
			local sid = "s" .. self.attacklist[2]
			self.lvStr = arenanpcCfg[sid].level
			self.nameStr = arenaVoApi:getNpcNameById(self.attacklist[2])
			self.rankStr = self.attacklist[1]
			self.straitTimeStr = 0
			self.powerStr = FormatNumber(arenanpcCfg[sid].Fighting)
			self.tankTb=arenanpcCfg[sid].tank
			self.heroTb={}
			-- self.superWeaponTb={}
			self.superEquip = nil
		else
			self.lvStr = self.attacklist[4]
			self.nameStr = G_getShowNameForGm(self.attacklist[2],self.attacklist[3])
			self.rankStr = self.attacklist[1]
			self.straitTimeStr = self.data.victory
			self.powerStr = FormatNumber(self.attacklist[5])
			self.tankTb=self.data.troops or {}
			self.heroTb=self.data.hero or {}
			-- self.superWeaponTb=self.data.weapon or {}
			self.superEquip = self.data.se or nil
		end
	end
end

function newShambattleEnemyInfoSD:tick()
	if self.fightBtn then
		if arenaVoApi:getCDTime()<=0 then
			self.fightBtn:setEnabled(true)
		else
			self.fightBtn:setEnabled(false)
		end
	end
end

function newShambattleEnemyInfoSD:dispose()
	base:removeFromNeedRefresh(self)

	self.allTabs=nil
	self.backSprie1=nil
	self.backSprie2=nil
	self.backSprie3=nil
	self.selectedTabIndex=nil  --当前选中的tab
	self.oldSelectedTabIndex=nil --上一次选中的tab
	self.lvStr = nil
	self.nameStr = nil
	self.rankStr = nil
	self.straitTimeStr = nil
	self.powerStr = nil
	self.tankTb= nil
	self.heroTb= nil
	-- self.superWeaponTb= nil
	self.superEquip = nil
	self.dataType = nil
	self.fightBtn = nil
end


