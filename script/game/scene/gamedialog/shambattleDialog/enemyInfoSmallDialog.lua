enemyInfoSmallDialog=smallDialog:new()

function enemyInfoSmallDialog:new(layerNum,attacklist,data,dataType)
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
	-- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superWeapon/superWeapon.plist")
	return nc
end

function enemyInfoSmallDialog:init(callback)
	self.dialogWidth=G_VisibleSizeWidth-60
	self.dialogHeight=650
	self:initData()

	self.isTouch=nil
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local function close()
		PlayEffect(audioCfg.mouseClick)    
		return self:close()
	end
	local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0, 0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))

	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.bgLayer:getContentSize().width-closeBtnItem:getContentSize().width,self.bgLayer:getContentSize().height-closeBtnItem:getContentSize().height))
	self.bgLayer:addChild(self.closeBtn)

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
	photoSp:setAnchorPoint(ccp(0.5,0.5))
	photoSp:setPosition(ccp(75,self.bgLayer:getContentSize().height-110))
	self.bgLayer:addChild(photoSp,2)
	photoSp:setScale(120/photoSp:getContentSize().width)
    
	

	if self.dataType == 1 then--国土保卫战之入侵军
		local serverName = invaderVoApi:getFromServerName()
		local playerNameLb = GetTTFLabelWrap(self.nameStr.."("..serverName..")",G_t4,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.bgLayer:addChild(playerNameLb)
		playerNameLb:setAnchorPoint(ccp(0,0.5))
		playerNameLb:setPosition(140, self.bgLayer:getContentSize().height-70)

		-- 难度等级
		local levelLb = GetTTFLabelWrap(getlocal("alliance_fuben_difficulty")..G_LV()..self.lvStr,G_t6,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.bgLayer:addChild(levelLb)
		levelLb:setAnchorPoint(ccp(0,0.5))
		levelLb:setPosition(140, self.bgLayer:getContentSize().height-110)

		local sf=25
	    if G_getCurChoseLanguage()=="en" then
	        sf=20
	    end
		local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{self.powerStr}),G_t6,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.bgLayer:addChild(powerLb)
		powerLb:setAnchorPoint(ccp(0,0.5))
		powerLb:setPosition(330, self.bgLayer:getContentSize().height-110)

	else
		local playerNameLb = GetTTFLabelWrap(self.nameStr,G_t4,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.bgLayer:addChild(playerNameLb)
		playerNameLb:setAnchorPoint(ccp(0,0.5))
		playerNameLb:setPosition(140, self.bgLayer:getContentSize().height-70)

		-- 等级
		local levelLb = GetTTFLabelWrap(getlocal("world_war_level",{self.lvStr}),G_t6,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.bgLayer:addChild(levelLb)
		levelLb:setAnchorPoint(ccp(0,0.5))
		levelLb:setPosition(140, self.bgLayer:getContentSize().height-110)

		local rankStr = getlocal("shanBattle_rank",{self.rankStr})
		local rankLb = GetTTFLabelWrap(rankStr,G_t6,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.bgLayer:addChild(rankLb)
		rankLb:setAnchorPoint(ccp(0,0.5))
		rankLb:setPosition(140, self.bgLayer:getContentSize().height-150)

		local sf=25
	    if G_getCurChoseLanguage()=="en" then
	        sf=20
	    end
		local powerLb = GetTTFLabelWrap(getlocal("world_war_power",{self.powerStr}),G_t6,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.bgLayer:addChild(powerLb)
		powerLb:setAnchorPoint(ccp(0,0.5))
		powerLb:setPosition(330, self.bgLayer:getContentSize().height-110)

		local straighTimeLb = GetTTFLabelWrap(getlocal("arena_straightTimes",{self.straitTimeStr}),G_t6,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		self.bgLayer:addChild(straighTimeLb)
		straighTimeLb:setAnchorPoint(ccp(0,0.5))
		straighTimeLb:setPosition(330, self.bgLayer:getContentSize().height-150)
	end

	local lineSp=CCSprite:createWithSpriteFrameName("player_line.png");
    lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-180));
    self.bgLayer:addChild(lineSp,1)


    local function touchItem(idx)
     
	    self.oldSelectedTabIndex=self.selectedTabIndex
	    self:tabClickColor(idx)
	    return self:tabClick(idx)
       
    end
    local tabPicName,tabPicNameDown = G_getTabPicName(3)
    local tabItem1 = CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
    tabItem1:setTag(1)
    tabItem1:registerScriptTapHandler(touchItem)
    tabItem1:setEnabled(false)
    self.allTabs[1]=tabItem1
    local tabMenu1=CCMenu:createWithItem(tabItem1)
    tabMenu1:setPosition(ccp(30+tabItem1:getContentSize().width/2,self.bgLayer:getContentSize().height-210))
    tabMenu1:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(tabMenu1,2)

    local fleetLb = GetTTFLabelWrap(getlocal("fleetInfoTitle2"),20,CCSizeMake(tabItem1:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	fleetLb:setPosition(CCPointMake(tabItem1:getContentSize().width/2,tabItem1:getContentSize().height/2))
	tabItem1:addChild(fleetLb)

    local tabItem2 = CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
    tabItem2:setTag(2)
    tabItem2:registerScriptTapHandler(touchItem)
    self.allTabs[2]=tabItem2
    local tabMenu2=CCMenu:createWithItem(tabItem2)
    tabMenu2:setPosition(ccp(30+tabItem1:getContentSize().width/2*3,self.bgLayer:getContentSize().height-210))
    tabMenu2:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(tabMenu2,2)

    local heroLb = GetTTFLabelWrap(getlocal("heroTitle"),20,CCSizeMake(tabItem2:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	heroLb:setPosition(CCPointMake(tabItem2:getContentSize().width/2,tabItem2:getContentSize().height/2))
	tabItem2:addChild(heroLb)
    
    if base.superEquipSwitch == 1  and self.superEquip and self.superEquip ~= 0 then
	    local tabItem3 = CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
	    tabItem3:setTag(3)
	    tabItem3:registerScriptTapHandler(touchItem)
	    self.allTabs[3]=tabItem3
	    local tabMenu3=CCMenu:createWithItem(tabItem3)
	    tabMenu3:setPosition(ccp(30+tabItem1:getContentSize().width/2*5,self.bgLayer:getContentSize().height-210))
	    tabMenu3:setTouchPriority(-(self.layerNum-1)*20-4)
	    self.bgLayer:addChild(tabMenu3,2)

	    local superLb = GetTTFLabelWrap(getlocal("superEquip_title"),20,CCSizeMake(tabItem3:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		superLb:setPosition(CCPointMake(tabItem3:getContentSize().width/2,tabItem3:getContentSize().height/2))
		tabItem3:addChild(superLb)
	end

    self:initTab1()

   

	local function nilFunc()
	end
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function enemyInfoSmallDialog:initTab1()
	if self.backSprie1==nil then
		local capInSet = CCRect(20, 20, 10, 10)
	    local function nilFunc()
	    end
		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,nilFunc)
		backSprie:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight-250))
		backSprie:setAnchorPoint(ccp(0,0));
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		backSprie:setPosition(0, 10)
		self.bgLayer:addChild(backSprie)
		self.backSprie1=backSprie
		backSprie:setOpacity(0)

		for i=1,6 do
			local bgSp = CCSprite:createWithSpriteFrameName("emptyTank.png")
			backSprie:addChild(bgSp)
			backSprie:setScale(0.85)
			bgSp:setAnchorPoint(ccp(0,0))
			if i==1 then
				bgSp:setPosition(350, backSprie:getContentSize().height-70)
			elseif i==2 then
				bgSp:setPosition(350, backSprie:getContentSize().height-220)
			elseif i==3 then
				bgSp:setPosition(350, backSprie:getContentSize().height-370)
			elseif i==4 then
				bgSp:setPosition(30, backSprie:getContentSize().height-70)
			elseif i==5 then
				bgSp:setPosition(30, backSprie:getContentSize().height-220)
			elseif i==6 then
				bgSp:setPosition(30, backSprie:getContentSize().height-370)
			end
			
			if self.tankTb[i] and self.tankTb[i][1] then

				local capInSet = CCRect(20, 20, 10, 10);
				local function nilFunc()
				end
				local touchSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,nilFunc)
				touchSp:setContentSize(CCSizeMake(bgSp:getContentSize().width, bgSp:getContentSize().height))
				touchSp:setPosition(getCenterPoint(bgSp))
				bgSp:addChild(touchSp)

				local id = (tonumber(self.tankTb[i][1]) or tonumber(RemoveFirstChar(self.tankTb[i][1])))
				local tankSp=CCSprite:createWithSpriteFrameName(tankCfg[id].icon)
				tankSp:setScale(0.6)
				tankSp:setAnchorPoint(ccp(0,0.5));
				tankSp:setPosition(ccp(5,bgSp:getContentSize().height/2))
				bgSp:addChild(tankSp)

				local cnOrDeTNumheiPos = nil
				local cnOrDeTheightPos=nil
		        cnOrDeTheightPos=40
		        cnOrDeTNumheiPos=30


				local tankNameLb = GetTTFLabelWrap(getlocal(tankCfg[id].name),G_t11,CCSizeMake(170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop);
				tankNameLb:setAnchorPoint(ccp(0,1));
				tankNameLb:setPosition(ccp(tankSp:getContentSize().width*0.6+5,bgSp:getContentSize().height/2+cnOrDeTheightPos));
				bgSp:addChild(tankNameLb,2)

				local tankNum = GetTTFLabel(self.tankTb[i][2],G_t11);
				tankNum:setAnchorPoint(ccp(0,0.5));
				tankNum:setPosition(ccp(tankSp:getContentSize().width*0.6+10,bgSp:getContentSize().height/2-cnOrDeTNumheiPos));
				bgSp:addChild(tankNum,2);
			end
		end

	else
		
	end

end

function enemyInfoSmallDialog:initTab2()
	if self.backSprie2==nil then
		local capInSet = CCRect(20, 20, 10, 10)
	    local function nilFunc()
	    end
		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,nilFunc)
		backSprie:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight-250))
		backSprie:setAnchorPoint(ccp(0,0));
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		backSprie:setPosition(0, 10)
		self.bgLayer:addChild(backSprie)
		self.backSprie2=backSprie
		backSprie:setOpacity(0)

		for i=1,6 do
			local bgSp = CCSprite:createWithSpriteFrameName("emptyHero.png")
			backSprie:addChild(bgSp)
			backSprie:setScale(0.85)
			bgSp:setAnchorPoint(ccp(0,0))
			if i==1 then
				bgSp:setPosition(350, backSprie:getContentSize().height-70)
			elseif i==2 then
				bgSp:setPosition(350, backSprie:getContentSize().height-220)
			elseif i==3 then
				bgSp:setPosition(350, backSprie:getContentSize().height-370)
			elseif i==4 then
				bgSp:setPosition(30, backSprie:getContentSize().height-70)
			elseif i==5 then
				bgSp:setPosition(30, backSprie:getContentSize().height-220)
			elseif i==6 then
				bgSp:setPosition(30, backSprie:getContentSize().height-370)
			end

			if self.heroTb[i] and self.heroTb[i]~="" and tostring(self.heroTb[i])~="0" then

				local capInSet = CCRect(20, 20, 10, 10);
				local function nilFunc()
				end
				local touchSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,nilFunc)
				touchSp:setContentSize(CCSizeMake(bgSp:getContentSize().width, bgSp:getContentSize().height))
				touchSp:setPosition(getCenterPoint(bgSp))
				bgSp:addChild(touchSp)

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

				local lvLb = GetTTFLabel("LV."..arr[3],G_t11)
				lvLb:setAnchorPoint(ccp(0,1));
				lvLb:setPosition(ccp(10+heroSp:getContentSize().width*0.6+5,bgSp:getContentSize().height/2+40-heroLbName:getContentSize().height));
				bgSp:addChild(lvLb,2)

			end
			
		end

	else
		
	end

end

function enemyInfoSmallDialog:initTab3()
	if self.backSprie3==nil then
		local sf=22
        if G_getCurChoseLanguage()=="ru" then
            sf=16
        end


		local capInSet = CCRect(20, 20, 10, 10)
	    local function nilFunc()
	    end
		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,nilFunc)
		backSprie:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight-250))
		backSprie:setAnchorPoint(ccp(0,0));
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		backSprie:setPosition(0, 10)
		self.bgLayer:addChild(backSprie)
		self.backSprie3=backSprie
		backSprie:setOpacity(0)
        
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
			    local tv =LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvW,130),nil)
			    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
			    tv:setAnchorPoint(ccp(0,0))
			    tv:setPosition(ccp(5,10))
			    tv:setMaxDisToBottomOrTop(120)
			    backSprie:addChild(tv)
			end 
		end
		backSprie:addChild(equipIcon)
		equipIcon:setAnchorPoint(ccp(0.5,0))
		equipIcon:setPosition(ccp(backSprie:getContentSize().width/2,150))
	else
		
	end
end

function enemyInfoSmallDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
         else
            v:setEnabled(true)
         end
    end
end

function enemyInfoSmallDialog:tabClick(idx)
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

function enemyInfoSmallDialog:initData()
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



function enemyInfoSmallDialog:dispose()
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
end


