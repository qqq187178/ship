playerDialogTab1New={

}

function playerDialogTab1New:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	
	self.tv=nil;
	self.bgLayer=nil;
	self.tableCellBg={}
	self.layerNum=nil;
	self.enTime=nil;
	self.enTimeCount=nil;
	self.rankmenuItem1=nil;
	self.troopsMenuItem1=nil;
	self.m_rankPlayer=nil;
	self.isGuide=nil;

	self.pic = nil

	self.picBox = nil --头像框
	self.picAdd = nil -- 头像框挂饰

    self.playerHeight = 0 --上部分玩家基础信息的高度
    self.playerBg = nil --上部分玩家基础信息的背景
    self.photoBg = nil --玩家头像背景

    self.totalTroops = nil --总带兵量
    self.blueColor = nil
    self.energyNeedCd=1800--恢复1点体力需要的时间
    self.showIndexTb = nil

    G_ap("public/player/changeNameImage")
    G_ap("public/player/playerPhotoChange")
    
	return nc;
end

function playerDialogTab1New:init(layerNum,isGuide)
	local buffData23 = G_findBuffData("b23")
	if buffData23 then
		self.energyNeedCd=1800/(1+buffData23.rate)
	end
	self.isGuide=isGuide;
	self.enTime=playerVoApi:getPlayerEnergycd()%self.energyNeedCd
	self.enTimeCount=playerVoApi:getPlayerEnergycd()/self.energyNeedCd
	if self.enTime==0 and self.enTimeCount>0 then
		self.enTime=self.energyNeedCd
		self.enTimeCount=self.enTimeCount-1
	end

	self.bgLayer=CCLayer:create();
	self.layerNum=layerNum;
	self.blueColor = ccc3(37,180,255)
	self.totalTroops = playerVoApi:getTotalTroops(nil,true)
	self.tickFlag=false
	local function realShow()
		-- 个人信息面板的带兵量不包含军徽的加成，所以清空临时的军徽
		self:initPlayer()
		self:initTableView();

	    if littleHelperGuide and littleHelperGuide:isNewGuiding() then  --小助手引导
	        littleHelperGuide:toNextStep()
	    end
		eventDispatcher:addEventListener("user.power.change",self.onUserPowerChange)

		-- 个人信息面板的带兵量不包含超级装备的加成，所以清空临时的超级装备
		if base.superEquipSwitch==1 then
			superEquipVoApi:setTmpEquip(nil)
		end
		self.tickFlag=true
    end

    local function getMedalData()
    	if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==96)then
		    otherGuideMgr:toNextStep(97)
		end
		realShow()
    end
    if achievementVoApi:checkInitFlag() == false then
	    achievementVoApi:getAvtsData(getMedalData)
	else
		getMedalData()
	end

	return self.bgLayer
end
function playerDialogTab1New:initPlayer()
	if self == nil or self.bgLayer == nil then
		do return end
	end
	self.playerBg = CCSprite:createWithSpriteFrameName("player_titleBg.jpg")
	self.playerHeight = self.playerBg:getContentSize().height
	self.playerBg:setAnchorPoint(ccp(0.5,1))
	self.playerBg:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160)
	self.bgLayer:addChild(self.playerBg)

	if base.changepic > 0 then
		local function showPlayerPhotoDialog()
			G_showPlayerPhotoDialog(self.layerNum)
		end

		local function clickPhotoIcon()
			-- 0604添加tv拖动判断
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	            if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            if playerVoApi:picListIsInit() == true then
	            	showPlayerPhotoDialog()
	            else
	            	local function afterGetList()
	            		showPlayerPhotoDialog()
	            	end
	            	playerVoApi:getPlayerPhotoList(afterGetList)
	            end	            
	        end
		end
		self.photoBg = LuaCCSprite:createWithSpriteFrameName("changePicBg.png",clickPhotoIcon) --GetBgIcon(personPhotoName,showPlayerPhotoDialog,nil,photoSpSize,nil)
		self.photoBg:setTouchPriority(-(self.layerNum-1)*20-2)
		self.photoBg:setAnchorPoint(ccp(0,0.5))
	    self.photoBg:setPosition(10,self.playerHeight/2 + 6)
	else
		self.photoBg = CCSprite:createWithSpriteFrameName("player_photoBg.png")
		self.photoBg:setAnchorPoint(ccp(0,0.5))
	    self.photoBg:setPosition(10,self.playerHeight/2)
	end
	
	self.playerBg:addChild(self.photoBg,1)

	self.pic = playerVoApi:getPic()
	local photoBoxTb = playerVoApi:getPicOther()
	if photoBoxTb then 
		self.picBox = photoBoxTb[1]
		self.picAdd = photoBoxTb[2]
	end
	local photoSp = playerVoApi:getPhotoContainer(self.pic,self.picBox,self.picAdd,playerVoApi:getUid(),"changePicBgBox.png")
	photoSp:setScale(150/photoSp:getContentSize().height)
	photoSp:setAnchorPoint(ccp(0.5,0.5))
	photoSp:setPosition(ccp(10 + self.photoBg:getContentSize().width/2,self.playerHeight/2 + 6))
	photoSp:setTag(6)
	self.playerBg:addChild(photoSp,2)

	local levelLb = GetTTFLabel(getlocal("fightLevel",{playerVoApi:getPlayerLevel()}),G_textSize)
	levelLb:setAnchorPoint(ccp(0.5,0.5));
	if base.changepic > 0 then
		levelLb:setPosition(ccp(10 + self.photoBg:getContentSize().width/2,self.playerHeight/2 - self.photoBg:getContentSize().height/2 - 10))
	else
		levelLb:setPosition(ccp(10 + self.photoBg:getContentSize().width/2,self.playerHeight/2 - self.photoBg:getContentSize().height/2 + 23))
	end
	levelLb:setTag(20)
	self.playerBg:addChild(levelLb);
    
    local fontSize = G_textSize
    local rightStartX = 20 + self.photoBg:getContentSize().width --右侧一列的起始x
	local troopsY = self.playerHeight/2 - 12
	local troopsFontSize = fontSize
	if G_getCurChoseLanguage() == "in" or G_getCurChoseLanguage() == "thai" or G_getCurChoseLanguage() == "en" then 
		troopsFontSize = fontSize - 3
	elseif G_getCurChoseLanguage() == "de" then
		troopsFontSize = fontSize - 5
	end

	local troopsLb = GetTTFLabel(getlocal("player_leader_troop_num",{""}),troopsFontSize)
	troopsLb:setAnchorPoint(ccp(0,0))
	troopsLb:setPosition(ccp(rightStartX,troopsY))
	self.playerBg:addChild(troopsLb);
    
    local troopsX = rightStartX + troopsLb:getContentSize().width + 5
	local troopsNumLb = GetTTFLabel(self.totalTroops,troopsFontSize)
	troopsNumLb:setTag(519)
	troopsNumLb:setAnchorPoint(ccp(0,0))
	troopsNumLb:setPosition(ccp(troopsX,troopsY))
	self.playerBg:addChild(troopsNumLb)

    local function touch2()
		if self.tv:getIsScrolled()==true then
			do
				return
			end
		end
		if G_checkClickEnable()==false then
			do
				return
			end
		end
		
		local troopNumStr = self.totalTroops.."="..playerVoApi:getTroopsLvNum()
		troopNumStr = troopNumStr.."+<raycolor><coloryellow>"..playerVoApi:getRankTroops().."<raycolor>"
		troopNumStr = troopNumStr.."+<raycolor><colorblue>"..playerVoApi:getTroopsNum().."<raycolor>"
		if base.boomTroops==1 then
			troopNumStr = troopNumStr.."+<raycolor><colorgreen>"..boomVoApi:getTroopsAdd().."<raycolor>"
		end
		if base.warStatueSwitch == 1 then
			troopNumStr = troopNumStr.."+<raycolor><colorgold>"..warStatueVoApi:getTroopsAdd().."<raycolor>"
		end
		if armorMatrixVoApi:checkArmorShopOpen()==true then
			troopNumStr = troopNumStr.."+<raycolor><colorpurple>"..armorMatrixVoApi:getSuitAddTroopNum().."<raycolor>"
		end
		-- 异星战略加带兵量
	    if alienArmsVoApi:isOpen()==true then
	    	troopNumStr = troopNumStr.."+<raycolor><colorred>"..alienArmsVoApi:getAddTroopsNum().."<raycolor>"
	    end
		if tacticalVoApi:isShow() == 1 then
			troopNumStr = troopNumStr.."+<raycolor><colorpink>"..tacticalVoApi:getTroopsAdd().."<raycolor>"
		end
		if planeZjgxVoApi:isSkillTreeSystemOpen() == true then
            local troopsAddNum = planeZjgxVoApi:getZjgxAddTroops()
            troopNumStr = troopNumStr.."+<raycolor><coloryellow>"..troopsAddNum.."<raycolor>"
        end
		-- 军阵增加的带兵量
		if armyFormationVoApi:checkSysOpen() == true then
			troopNumStr = troopNumStr.."+<raycolor><colorblue>"..armyFormationVoApi:getAddTroopsNum().."<raycolor>"
		end
		-- 天梯科技增加的带兵量
        if warTechVoApi:checkOpen(false) == true then
            local attTb, addN = warTechVoApi:getAttTb()
            troopNumStr = troopNumStr.."+<raycolor><colorpurple>"..addN.."<raycolor>"
        end
        

		-- 舰队编制
		if shipFormationVoApi:isCanEnter(false) == true then
			local sfAddTroop = shipFormationVoApi:getTroopsAdd()
			troopNumStr = troopNumStr.."+<raycolor><colorblue>"..sfAddTroop.."<raycolor>"
		end

		-- 军装形象
		if armyUniformVoApi:checkOpen(false) then
			local attTb=armyUniformVoApi:getPlayerPhotoAttr() or {}
			local amAdd = attTb.add or 0
			troopNumStr = troopNumStr.."+<raycolor><colorgold>"..amAdd.."<raycolor>"
		end

		if base.zjtz == 1 then
	         local x, x2, x3, addNum = zjtzVoApi:getQd_gz()
	         troopNumStr = troopNumStr.."+<raycolor><colorred>"..addNum.."<raycolor>"
	     end

		local td=smallDialog:new()

		local str8 = " "  
		if base.switchBoom==1 and base.boomTroops==1 then
			str8 = getlocal("troops_add_rank_boom")
		else
			str8 = getlocal("troops_add_rank")
		end
		if base.warStatueSwitch == 1 then
			str8 = str8.."+"..getlocal("warStatue_title")
		end
		if armorMatrixVoApi:checkArmorShopOpen()==true then
			str8 = str8.."+"..getlocal("armorMatrix")
		end

		if alienArmsVoApi:isOpen()==true then
			str8 = str8.."+"..getlocal("alienArms_name")
		end
		if tacticalVoApi:isShow() == 1 then
			str8 = str8.."+"..getlocal("tactical_title")
		end
		if planeZjgxVoApi:isSkillTreeSystemOpen() == true then
			str8 = str8.."+"..getlocal("plane2_sub_title3")
        end
		if armyFormationVoApi:checkSysOpen() == true then
			str8 = str8.."+"..getlocal("armyFormation_lb_title1")
		end
		if warTechVoApi:checkOpen(false) == true then
            str8 = str8.."+"..getlocal("sample_build_name_123")
        end
		if shipFormationVoApi:isCanEnter(false) == true then
            str8 = str8.."+"..getlocal("shipformation_info_des1")
        end
		if armyUniformVoApi:checkOpen(false) then
            str8 = str8.."+"..getlocal("player_army_tabLb")
        end
        if base.zjtz==1 then
	      str8 = str8.."+"..getlocal("zjtz_title") --zjtzVoApi:getQd_gz()
	   end

		local str7 = "<raycolor><colorred>"..getlocal("superEquip_player_troops_tip").."<raycolor>"
		local tabStr = {" ",str8," ",troopNumStr," "}
		if base.superEquipSwitch==1 then
			tabStr = {" ",str7," ",str8," ",troopNumStr," "}
		end
		local fontSize = G_textSize
		if G_getCurChoseLanguage()=="fr" then
			fontSize = 25
		end
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,fontSize,nil,nil,nil,true)
		sceneGame:addChild(dialog,self.layerNum+1)
		PlayEffect(audioCfg.mouseClick)
	end
	-- 提示按钮 --new_info_btn 因舰队编制部署会修改为  
	local menuItem2 = GetButtonItem("newUI_info_btn1.png","newUI_info_btn1.png","newUI_info_btn1.png",touch2,11,nil,nil)
	local menu2 = CCMenu:createWithItem(menuItem2)
	-- local infoBtnX = troopsX + rightBrackets:getContentSize().width + 30
	-- if infoBtnX > G_VisibleSizeWidth - 100 then
	-- 	menu2:setPosition(ccp(infoBtnX,troopsY + troopsLb:getContentSize().height/2))
	-- else
		menu2:setPosition(ccp(G_getPx(troopsNumLb) + G_getW(troopsNumLb) + 20,troopsY + troopsLb:getContentSize().height/2))
	-- end
	menu2:setTouchPriority(-(self.layerNum-1)*20-2)
	self.playerBg:addChild(menu2)
    local jiange = 5
    if G_isIOS()==true then
    	jiange = 5
    else
    	jiange = 0
    end
    local theY = troopsY + jiange + troopsLb:getContentSize().height
	local powerLb=GetTTFLabel(getlocal("showAttackRank")..":",fontSize)
	powerLb:setAnchorPoint(ccp(0,0))
	powerLb:setPosition(ccp(rightStartX,theY))
	self.playerBg:addChild(powerLb)

	local powerLbCount=GetTTFLabel(G_getNumberString(playerVoApi:getPlayerPower()),fontSize)
	powerLbCount:setTag(518)
	powerLbCount:setAnchorPoint(ccp(0,0))
	powerLbCount:setPosition(ccp(rightStartX + powerLb:getContentSize().width + 5,theY))
	self.playerBg:addChild(powerLbCount)

    theY = theY + jiange + powerLb:getContentSize().height
	local nameLb=GetTTFLabel(getlocal("playerName")..":",fontSize)
	nameLb:setAnchorPoint(ccp(0,0))
	nameLb:setPosition(ccp(rightStartX,theY))
	self.playerBg:addChild(nameLb)

	local nameLbCount=GetTTFLabel(G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),fontSize)
	nameLbCount:setAnchorPoint(ccp(0,0))
	nameLbCount:setTag(100)
	nameLbCount:setPosition(ccp(rightStartX + nameLb:getContentSize().width + 5,theY))
	self.playerBg:addChild(nameLbCount)
	nameLbCount:setColor(G_ColorWhite)
	if (base.isNamed and  base.isNamed==0 and playerVoApi:getPlayerLevel() <= 5) or (base.reNameSwitch == 1) then
	    local changeNameItem,changeNameMenu
	    local function onUserNameChange()
	  --   	if self.playerBg then
	  --   		local lb=tolua.cast(self.playerBg:getChildByTag(100),"CCLabelTTF")
	  --   		if lb then
			--     	lb:setString(playerVoApi:getPlayerName())
			--     end
			--     local btn = tolua.cast(self.playerBg:getChildByTag(101),"CCMenu")
			--     if btn then
			--     	btn:removeAllChildrenWithCleanup(true)
			--     	btn:removeFromParentAndCleanup(true)
			--     	btn = nil
			-- 	end
			-- end
	    end
	    eventDispatcher:addEventListener("user.name.change",onUserNameChange)
	    local function changName()
			if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	            base.setWaitTime=G_getCurDeviceMillTime()
	        end
	        PlayEffect(audioCfg.mouseClick)

	        
	        if GM_UidCfg and GM_UidCfg[playerVoApi:getUid()] == 1 then
	        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("changenameTip_Gm"),30)
	        elseif (base.isNamed and  base.isNamed==0 and playerVoApi:getPlayerLevel() <= 5) then
	        	mainUI:showCreateNewRole(true,self.layerNum + 1)
	        elseif base.reNameSwitch == 1 then
	        	local limitTime = playerVoApi:getChangeNameCD()
	        	if limitTime > 0 then
	                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("changenameTip_timeLimit2",{GetTimeForItemStrState(limitTime)}),30)
			    else
			    	require "luascript/script/game/scene/gamedialog/mergerServersChangeNameDialog"
			        mergerServersChangeNameDialog:create(self.layerNum+1,getlocal("player_changeName"),getlocal("changenameTip_tip"),1,nil,CCSizeMake(500,500),true)
			    end
			end
		end
		-- 提示按钮
		changeNameItem = GetButtonItem("changeNameBtn.png","changeNameBtn_Down.png","changeNameBtn_Down.png",changName,12,nil,nil)
		changeNameItem:setScale(0.7)
		changeNameMenu = CCMenu:createWithItem(changeNameItem)
		local infoBtnX = rightStartX + nameLb:getContentSize().width + 30
		if infoBtnX > G_VisibleSizeWidth - 100 then
			changeNameMenu:setPosition(ccp(infoBtnX,theY + nameLb:getContentSize().height/2))
		else
			changeNameMenu:setPosition(ccp(G_VisibleSizeWidth - 100,theY + nameLb:getContentSize().height/2))
		end
		changeNameMenu:setTouchPriority(-(self.layerNum-1)*20-2)
		self.playerBg:addChild(changeNameMenu)
		changeNameMenu:setTag(101)
	end
 

	local expLb = GetTTFLabel(getlocal("sample_general_exp"),fontSize)
	expLb:setAnchorPoint(ccp(0,0.5))
	expLb:setPosition(ccp(rightStartX,65))
	self.playerBg:addChild(expLb)

	local xOffset = 0
    if G_getCurChoseLanguage()=="de" then
        xOffset = 32
    end

	-- local lvPer= playerVoApi:getLvPercent()
	local lvExp,lvMaxExp = playerVoApi:getLvExp()
    local playerMaxLv=playerVoApi:getMaxLvByKey("roleMaxLevel")
    local expStr=lvExp.."/"..lvMaxExp
    if playerVoApi:getPlayerLevel()==playerMaxLv then
        expStr=getlocal("alliance_lvmax")
    end
	AddProgramTimer(self.playerBg,ccp(rightStartX+expLb:getContentSize().width+135+xOffset,65),21,22,expStr,"player_barBgGreen.png","player_barGreen.png",23,nil,nil,nil,22)
	local timerSpriteLv = self.playerBg:getChildByTag(21);
	timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
	timerSpriteLv:setPercentage(playerVoApi:getLvPercent());
    
    local energySize = fontSize
    if(G_getCurChoseLanguage() == "ru")then
    	energySize = energySize - 10 + 4
	elseif G_getCurChoseLanguage() == "fr" or G_getCurChoseLanguage() == "ja" or G_getCurChoseLanguage() == "nl"  or G_getCurChoseLanguage() == "thai" then
		energySize = energySize - 10
	elseif G_getCurChoseLanguage() == "en" or G_getCurChoseLanguage() == "de" then
		energySize = energySize - 4
	end
	local energyLb = GetTTFLabel(getlocal("energy"),energySize)
	energyLb:setAnchorPoint(ccp(0,0.5));
	energyLb:setPosition(ccp(rightStartX,30));
	self.playerBg:addChild(energyLb);

	local energyStr
	-- local energyFontSize
	local energyPosY = 0
	if playerVoApi:getEnergy()<G_playerEnergyMax then
		energyStr = playerVoApi:getEnergy().."/"..G_playerEnergyMax.."("..GetTimeStr(self.enTime)..")"
		-- energyFontSize = 21
		energyPosY = 2
	else
		energyStr = playerVoApi:getEnergy().."/"..G_playerEnergyMax
		-- energyFontSize = 26
		energyPosY = 0
	end

	AddProgramTimer(self.playerBg,ccp(rightStartX+ energyLb:getContentSize().width+135,30),24,25,energyStr,"player_barBgYellow.png","player_barYellow.png",26,nil,nil,nil,22)
	local timerSpriteEnergy = self.playerBg:getChildByTag(24)
	timerSpriteEnergy=tolua.cast(timerSpriteEnergy,"CCProgressTimer")
	timerSpriteEnergy:setPercentage(playerVoApi:getEnergyPercent()*100)
	local energyLbl = tolua.cast(timerSpriteEnergy:getChildByTag(25),"CCLabelTTF")
	if energyLbl then
		-- energyLbl:setFontSize(energyFontSize)
		energyLbl:setPosition(ccp(timerSpriteEnergy:getContentSize().width/2,timerSpriteEnergy:getContentSize().height/2+energyPosY))
	end
	if G_isToday(base.daily_buy_energy.ts)==false then
		base.daily_buy_energy.num=0
	end


	--舰队编制部署生产会 收集经验时候的按钮
	local function openBshc()
		if self.tv:getIsScrolled()==true then
			do return end
		end
		PlayEffect(audioCfg.mouseClick)
		shipFormationVoApi:showBuffTipsSD(4)
	end
	local menuItemBssc = GetButtonItem("newUI_info_bshy_btn.png","newUI_info_bshy_btn.png","newUI_info_bshy_btn.png",openBshc,10,nil,nil)
	local menuAddEnergyBssc = CCMenu:createWithItem(menuItemBssc);
	menuAddEnergyBssc:setTouchPriority(-(self.layerNum-1)*20-2);
	menuAddEnergyBssc:setPosition(ccp(G_VisibleSizeWidth - 100,65));
	self.playerBg:addChild(menuAddEnergyBssc);


	if shipFormationVoApi and shipFormationVoApi:isOpen2() and shipFormationVoApi:isShowProduceIcon()==true then
        menuItemBssc:setEnabled(true)
    else
        menuItemBssc:setEnabled(false)
    end

	--弹出添加能量的板子
	local function addEnergy()
		if self.tv:getIsScrolled()==true then
			do return end
		end
		PlayEffect(audioCfg.mouseClick)
		G_buyEnergy(self.layerNum)
	end
	-- player_btn 改为 newUI_plusBtn
	local menuItem = GetButtonItem("newUI_plusBtn.png","newUI_plusBtn.png","newUI_plusBtn.png",addEnergy,10,nil,nil)
	local menuAddEnergy = CCMenu:createWithItem(menuItem);
	menuAddEnergy:setTouchPriority(-(self.layerNum-1)*20-2);
	-- menuItem:setScale(0.7)
	menuAddEnergy:setPosition(ccp(G_VisibleSizeWidth - 100,30));
	self.playerBg:addChild(menuAddEnergy);
end

function playerDialogTab1New:initTableView()
	local tvBgY = 25
	local tvBgH = G_VisibleSizeHeight - 160 - self.playerHeight - tvBgY
	local function cellClick(hd,fn,idx)
	end
    local bg =LuaCCScale9Sprite:createWithSpriteFrameName("player_bgSmall.png",CCRect(20, 20, 10, 10),cellClick)
	bg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, tvBgH))
	bg:setAnchorPoint(ccp(0.5,0.5))
	bg:setTouchPriority(-(self.layerNum-1)*20-2)
	bg:setPosition(G_VisibleSizeWidth/2, tvBgY + tvBgH/2)

	self.bgLayer:addChild(bg)
	self.showIndexTb = {}
	if base.medalSwitch == 1 and playerVoApi:getPlayerLevel() >= medalVoApi:getShowLevel() then
		table.insert(self.showIndexTb,"medal")
	end
	table.insert(self.showIndexTb,"rank")--军衔
	table.insert(self.showIndexTb,"leader")--统率
	table.insert(self.showIndexTb,"honor")--声望

	if base.switchBoom==1 then
		table.insert(self.showIndexTb,"boom")--繁荣度
	end
	if achievementVoApi:isOpen()~=0 then --成就系统开放
    	table.insert(self.showIndexTb,"achievement")--成就系统
    end
	local skinVo = playerVoApi:getSkinVo()
	if skinVo~=nil and skinVo.id then
		if skinVo.et == 0 or (skinVo.et > 0 and skinVo.et>base.serverTime) then
			table.insert(self.showIndexTb,"skin")--基地皮肤
		end
	end

	-- 海域科技 个人核心联动
	if base.domainTechSwitch==1 and playerVoApi:getPlayerLevel() >= (domainTechVoApi:getConfig("openLv")-5) then
		table.insert(self.showIndexTb,"domainTechPerson")
	end

	local function callBack(...)
		return self:eventHandlerNew(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,tvBgH - tvBgY),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(ccp(20,tvBgY))
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(120)
	
	local function refresh(event,data)
        self:refresh(data)
    end
    self.refreshListener=refresh
    eventDispatcher:addEventListener("player.dialogtab1.refresh",refresh)

    -- eventDispatcher:addEventListener("medal.data.refresh",refresh)
end


function playerDialogTab1New:eventHandlerNew(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if self.showIndexTb then
			return math.ceil(SizeOfTable(self.showIndexTb)/2)
		end
		return 0
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(G_VisibleSizeWidth-40,170)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local hei = 170
		local cellW = G_VisibleSizeWidth-40

        local fontSizeT = G_getLS(G_t5,18) --每一项的标题文字大小
        local fontSize = G_getLS(G_t5,16) --每一项的信息文字大小
        
        
		local upAndDown = 15+10 --每一条的最上面和最下面留下的空隙
        
        local btnX = cellW/2 --cellW - 70
		local btnY = hei * 0.5--hei/2--upAndDown + 10

		local bgW,bgH = 288, 169
		local iconX,iconY = 60,65

		--文字信息的开始坐标
        local startX = iconX + 60

		--感叹号按钮的x,y坐标以及缩放
		local btnInforX = 20
		local btnInforY = iconY + 50
		local btnInforSize = 0.7
		local btnInfoPriority=-(self.layerNum-1)*20-2

		local barX = startX + 80
		local barY =  iconY - 30

		local titleStr
		for i=1,2 do
			local showIndex = idx*2+i
			if showIndex > SizeOfTable(self.showIndexTb) then
				do return cell end
			end
			local function showInfo(cellType)
				if self.tv:getIsScrolled()==true then
					do return end
				end
				if newGuidMgr and newGuidMgr:isNewGuiding()==true then
					do return end
				end
				if otherGuideMgr and otherGuideMgr.isGuiding==true then
		            do return end
		        end
				PlayEffect(audioCfg.mouseClick)
				local td=smallDialog:new()
				
				local tabStr = {}
				local tabColor ={}
				
				if cellType == "rank" then
				elseif cellType=="leader" then
					local str1 = getlocal("player_leader_tip_1")
					if G_getBHVersion()==2 then
						str1 = getlocal("new_player_leader_tip_1")
					end
					

					--统率升级基础成功率提升x%：公式=基础成功率*（1+加成1+加成2……）
	    			local buffNum=G_addBuff("b54") or 0

					local str2 = getlocal("player_leader_tip_2")
					local str3 = getlocal("tip_nextLevel",{playerVoApi:getTroops()+1,playerVoApi:getNextTroopsNum()})
					local commandedSpeed=playerCfg.commandedSpeed[playerVoApi:getVipLevel()+1]
					local str4 = playerVoApi:getSuccessNum(playerVoApi:getTroops())
					-- local str4 = getlocal("tip_succeedRate",{playerVoApi:getTroopsSuccess()})
					-- if commandedSpeed>0 and playerVoApi:getTroops()<playerVoApi:getMaxLvByKey("roleMaxLevel") then
					-- 	local commandedSpeedStr=(commandedSpeed+buffNum)*playerVoApi:getTroopsSuccess()
					-- 	str4 = getlocal("tip_succeedRate",{playerVoApi:getTroopsSuccess()}).."+"..commandedSpeedStr.."%"
					-- end
					
					-- --提高统率概率的活动 "data":{"attackIsland":{"propRate":0.3,"exp":0.2},"troopsup":{"upRate":0.1},"attackChallenge":{"exp":0.2}}
					-- local luckupActive=activityVoApi:getActivityVo("luckUp")
					-- if luckupActive and playerVoApi:getTroops()<playerVoApi:getMaxLvByKey("roleMaxLevel") then
					-- 	if luckupActive.otherData and luckupActive.st and luckupActive.et and base.serverTime>luckupActive.st and base.serverTime<luckupActive.et  then
					-- 		if luckupActive.otherData.troopsup and luckupActive.otherData.troopsup.upRate then
					-- 			local upRate=tonumber(luckupActive.otherData.troopsup.upRate)
					-- 			local sPersent=playerVoApi:getTroopsSuccess()
					-- 			str4 = str4.."+"..sPersent*upRate.."%"
					-- 		end
					-- 	end
					-- end
					local str5 = getlocal("player_rank_tip_5")
					local str6 = getlocal("player_rank_tip_6",{playerVoApi:getTroops()+1})
					local str7 = getlocal("dominanceBook",{bagVoApi:getItemNumId(20)})
					
					tabStr = {" ",str7,str6,str5," ",str4,str3," ",str2,str1," "}
					local addValue = strategyCenterVoApi:getAttributeValue(15) or 0
					if tonumber(playerVoApi:getTroops()+1)>playerVoApi:getPlayerLevel() + addValue then
						table.insert(tabColor, 3, G_ColorRed)
					end
					if addValue and addValue > 0 then
						tabStr = {" ",str7,str5," ",str4,str3," ",str2,str1," "}
					end
					if G_getBHVersion()==2 then

						tabStr = {" ",str3," ",str1," "}
					end
					
					if playerVoApi:getTroops()==playerVoApi:getMaxLvByKey("roleMaxLevel") + addValue then
						local str=getlocal("show_tip_maxlevel");
						tabStr={" ",str," "}
					end
				elseif cellType=="honor" then
					local str1 = getlocal("tip_honorInfo")
					local str2 = getlocal("tip_honorInfo1")
					local str3 = getlocal("tip_honorInfo2")

					tabStr = {" ",str3," ",str2," ",str1," "}
				elseif cellType=="boom" then
					local strTroopAndRes = ""
					if base.boomTroops==1 and base.boomRes==1 then
						strTroopAndRes = getlocal("player_boom_and_name",{getlocal("player_boom_troops_name"),getlocal("player_boom_resource_name")})
					elseif base.boomTroops==1 then
						strTroopAndRes = getlocal("player_boom_troops_name")
					elseif base.boomRes==1 then
						strTroopAndRes = getlocal("player_boom_resource_name")
					end

					local str1 = getlocal("player_boom_des_1",{strTroopAndRes})
					local str2 = getlocal("player_boom_des_2")
					local str3 = getlocal("player_boom_des_3")
					local str4 = getlocal("player_boom_des_4",{strTroopAndRes})
					local str5 = getlocal("player_boom_des_5")

					tabStr = {" ",str5," ",str4," ",str3," ",str2," ",str1," "}
				elseif cellType=="skin" then
					if base.baseSkinSwitch2 == 1 then
						tabStr = {" ",getlocal("baseSkin_desc_3")," ",getlocal("baseSkin_desc_2")," ",getlocal("baseSkin_desc_1")," "}
					else
						tabStr = {" ",getlocal("player_skin_desc_3")," ",getlocal("player_skin_desc_2")," ",getlocal("player_skin_desc_1")," "}
					end
				elseif cellType=="achievement" then
					tabStr = {" ",getlocal("achievement_rule4")," ",getlocal("achievement_rule3")," ",getlocal("achievement_rule2")," ",getlocal("achievement_rule1")," "}
				elseif cellType == "medal" then
					tabStr =  {" ",getlocal("medal_system_rule3")," ",getlocal("medal_system_rule2")," ",getlocal("medal_system_rule1")," "}
				elseif cellType == "domainTechPerson" then
					tabStr =  {" ",getlocal("domainTech_person_info3")," ",getlocal("domainTech_person_info2")," ",getlocal("domainTech_person_info1")," "}
				end
				local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5,tabColor)
				sceneGame:addChild(dialog,self.layerNum+1)
			end
			local function cellClick(tag,object)
				if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
					local cellType = self.showIndexTb[tag]
					if cellType == "rank" then
		    		    local function callFun(fn,data)
							local ret,sData = base:checkServerData(data)
							if ret==true then
	                            if self and self.bgLayer and self.layerNum then
	                                local totalNum=sData.myranking and sData.myranking[5] or nil
	                                require "luascript/script/game/scene/gamedialog/playerDialog/playerRankDialog"
	                                local dialog=playerRankDialog:new(totalNum)
	                                local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("help2_t1_t3"),true,self.layerNum+1)
	                                sceneGame:addChild(layer,self.layerNum+1)
	                            end
							end
						end
					    socketHelper:ranking(3,1,callFun)
					elseif cellType=="leader" then
						local function callBack()
							local function serverTroopsUp(fn,data)
								local cresult,retTb=base:checkServerData(data)
								if cresult==true then
									newGuidMgr:checkIfTroopUp()
			                        
			                        if littleHelperGuide and littleHelperGuide:isNewGuiding() then --小助手引导
										littleHelperGuide:toNextStep()
									end
									if retTb.data.ConsumeType==1 then
										--统计使用物品
										statisticsHelper:useItem("p20",1)
									else
										--统计购买物品
										  statisticsHelper:buyItem("p20",propCfg["p20"].gemCost,1,propCfg["p20"].gemCost)
										--统计使用物品
										statisticsHelper:useItem("p20",1)
									end
									if retTb.data.status==1 then
                                        if chapterTaskVoApi then
                                            chapterTaskVoApi:addTaskProgressByType("jq10")
                                        end
										local cell3 = self:getCellByType("leader")
										if cell3 then
											local lableTroops = tolua.cast(cell3:getChildByTag(11),"CCLabelTTF")
											lableTroops:setString(G_LV()..playerVoApi:getTroops())

											local lableSolidersNums2 = tolua.cast(cell3:getChildByTag(13),"CCLabelTTF")
											lableSolidersNums2:setString("+"..playerVoApi:getTroopsNum())
										end

										if G_getBHVersion()==2 then
											local num2 = 0
											if retTb.data.bhreward[2]~=nil then
												num2=retTb.data.bhreward[2]
											end
											local num = retTb.data.bhreward[1]+num2
											-- local honors=playerVoApi:getHonors()+num
											-- print("honors1=",playerVoApi:getHonors(),num)
											-- playerVoApi:setHonors(honors)
											smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("new_player_info_leader_prompt_success",{num,playerVoApi:getTroopsNum()}),28)

											local dataKeys="playerTab1TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
											local timeNow =base.serverTime
											CCUserDefault:sharedUserDefault():setStringForKey(dataKeys,tostring(timeNow))
											CCUserDefault:sharedUserDefault():flush()

											local dataKey="playerTab1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
											local coutNums =tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
											if coutNums~=nil and coutNums <10 then
												coutNums =coutNums+1
											end
											if coutNums==nil then
												coutNums=0
											end
											if self.tenCountsLb then
												self.tenCountsLb:setString(getlocal("dailyTenCounts",{coutNums}))
											end								
											CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(coutNums))
											CCUserDefault:sharedUserDefault():flush()								
										else



											-- 新手引导飘字，否则出现弹出框
											if newGuidMgr:isNewGuiding() then
												smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_info_leader_prompt_success",{playerVoApi:getTroopsNum()}),28)
											else
												local str1 = getlocal("dominance_promotion_tip", {playerVoApi:getTroops(),playerVoApi:getTroopsNum()})
												local tabStr = {" ",str1," "}
												local tabColor = {}
												local td=smallDialog:new()
												local dialog
												if G_getCurChoseLanguage() =="ar" then
													dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t6,tabColor, getlocal("dominance_promotion_success"),true)
												elseif G_getCurChoseLanguage() =="fr" then
													dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t6,tabColor, getlocal("dominance_promotion_success"),true)
												else
													dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t6,tabColor,getlocal("dominance_promotion_success"),true)--,true)
												end
												sceneGame:addChild(dialog,self.layerNum+1)

											end

										end
			                            mainUI:commandedLevelUpgrade()
										local playerTroops=playerVoApi:getTroops()
										if playerTroops>=50 and (playerTroops%5)==0 then
											local message={key="chatSystemMessage1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),playerTroops}}
											chatVoApi:sendSystemMessage(message)
										end
									else

										
										if G_getBHVersion()==2 then

											local num2 = 0
											if retTb.data.bhreward[2]~=nil then
												num2=retTb.data.bhreward[2]
											end
											local num = retTb.data.bhreward[1]+num2
											-- local honors=playerVoApi:getHonors()+num
											-- print("honors2=",playerVoApi:getHonors(),num)
											-- playerVoApi:setHonors(honors)
											smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("new_player_info_leader_prompt_success2",{num}),28)
				
											local dataKeys="playerTab1TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
											local timeNow =base.serverTime
											CCUserDefault:sharedUserDefault():setStringForKey(dataKeys,tostring(timeNow))
											CCUserDefault:sharedUserDefault():flush()

											local dataKey="playerTab1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
											local coutNums =tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
											if coutNums~=nil and coutNums <10 then
												coutNums =coutNums+1
											end
											if coutNums==nil then
												coutNums=0
											end

											if self.tenCountsLb then
												self.tenCountsLb:setString(getlocal("dailyTenCounts",{coutNums}))
											end								
											CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(coutNums))
											CCUserDefault:sharedUserDefault():flush()
										else

											smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_info_leader_prompt_fail"),28)
										end
									end
								end
							end
							socketHelper:troopsUp(serverTroopsUp)
						end
		                if littleHelperGuide and littleHelperGuide.isGuiding==true then
		                    littleHelperGuide:toNextStep()
		                end
						local addValue = strategyCenterVoApi:getAttributeValue(15) or 0
						if playerVoApi:getTroops()==playerVoApi:getMaxLvByKey("roleMaxLevel") + addValue then
							do return end
						end

						if playerVoApi:getTroops()>=playerVoApi:getPlayerLevel() + addValue then
							chapterTaskVoApi:stopCurStep()
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("newUI_speed_lb37"),28)
							do return end
						end

						if G_getBHVersion()==2 then 

							local dataKey="playerTab1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)-- upperTen_small
						    local coutNums = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))	
							if coutNums~=nil and coutNums >=10 then
							
								smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("upperTen"),nil,self.layerNum+1)
								do return end
							end
						end

						G_removeFlicker(self.troopsMenuItem1)

						--如果新手引导过了，且不是小助手跳转的指引，也不是审核版本（有每日使用10次限制）的时候，开启批量购买
						if newGuidMgr:isNewGuiding() or (littleHelperGuide and littleHelperGuide.isGuiding==true) or (otherGuideMgr and otherGuideMgr.isGuiding==true) or G_getBHVersion()==2 then
						else
							require "luascript/script/game/scene/gamedialog/playerDialog/playerTroopsUseDialog"
							local sd=playerTroopsUseDialog:new()
							sd:init(true,true,self.layerNum+1,"newUI_bkg2.png",CCSizeMake(540,400),CCRect(268, 50, 1, 1))
							do return end
						end
						
						local num=bagVoApi:getItemNumId(20)
						if num>0 then
								-- 如果用户背包中存在统率书，则在点击统率升级按钮时不弹出提示，直接使用。
								callBack()
								-- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("usePropPromptLeader"),nil,self.layerNum+1)
						else
							if playerVoApi:getGems()>=tonumber(propCfg["p20"].gemCost) then
								smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("sureBuyAndUse",{propCfg["p20"].gemCost}),nil,self.layerNum+1)
							else
								local function buyGems()
									if G_checkClickEnable()==false then
										do return end
									end
									vipVoApi:showRechargeDialog(self.layerNum+1)
								end
								local ca = tonumber(propCfg["p20"].gemCost)-playerVoApi:getGems()
								smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(propCfg["p20"].gemCost),playerVoApi:getGems(),ca}),nil,self.layerNum+1)
							end
						end
		            elseif cellType=="honor" then
		            	local lv,cur,nextV = playerVoApi:getHonorInfo()
						local honorMaxLv = playerVoApi:getMaxLvByKey("roleMaxLevel")
						local addValue = strategyCenterVoApi:getAttributeValue(14) or 0
						if addValue and addValue > 0 then
							honorMaxLv = honorMaxLv + addValue
						end
		            	if lv>=honorMaxLv or G_isToday(base.userInfoDaily_honors) then
							do return end
						end
		            	require "luascript/script/game/scene/gamedialog/prestigeDialog"
						local td=prestigeDialog:new(self.layerNum+1)
						local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("reputation_scene_title"),true,self.layerNum+1)
						sceneGame:addChild(dialog,self.layerNum+1)
						PlayEffect(audioCfg.mouseClick)
		            elseif cellType=="boom" then
		            	-- 繁荣度达到最大值，则购买按钮不可点击
						if boomVoApi:getCurBoom()>=boomVoApi:getMaxBoom() then
							do return end
						end
		            	require "luascript/script/game/scene/gamedialog/buyBoomDialog"
						local td=buyBoomDialog:new(self.layerNum+1)
						local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("boom_buy_title"),true,self.layerNum+1)
						sceneGame:addChild(dialog,self.layerNum+1)
						PlayEffect(audioCfg.mouseClick)
		            elseif cellType=="skin" then
		            	if base.baseSkinSwitch2 == 1 then
		            		baseSkinVoApi:showMainDialog(self.layerNum+1)
		            	else
	                        showInfo("skin")
	                    end
		            elseif cellType=="achievement" then --成就
		            	if self.avtOpenFlag==2 then
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("lv_not_enough"),28)
							do return end
						end
						achievementVoApi:showAchievementDialog(self.layerNum+1)
		            elseif cellType == "medal" then
		            	if self.medalOpenFlag==2 then
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("lv_not_enough"),28)
							do return end
						end
						medalVoApi:showMedalDialog(self.layerNum+1)
						if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==97)then
						    otherGuideMgr:toNextStep(98)
						end
					elseif cellType == "domainTechPerson" then
						domainTechVoApi:showDomainTechPersonDialog(self.layerNum+1,true)
		            end
		        end
	        end
	        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ( ... ) end)
	        backSprie:setContentSize(CCSizeMake(bgW,bgH))
	        self.tableCellBg[showIndex] = backSprie
	        
	        if i == 1 then
	        	backSprie:setAnchorPoint(ccp(0,1))
		        backSprie:setPosition(ccp(7,hei))
		    else
		    	backSprie:setAnchorPoint(ccp(1,1))
		        backSprie:setPosition(ccp(cellW-7,hei))
		    end
	        cell:addChild(backSprie)
	        backSprie:setOpacity(100)

	        local bgItem = GetButtonItem("medal_newInfo.png","medal_newInfo_down.png","medal_newInfo_down.png",cellClick,showIndex)
            local bgMenu=CCMenu:createWithItem(bgItem)
            bgMenu:setPosition(getCenterPoint(backSprie))
            bgMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(bgMenu)

            local arrowSp = CCSprite:createWithSpriteFrameName("medal_newInfo_arrow.png")
            arrowSp:setPosition(ccp(bgW-20,bgH-20))
            backSprie:addChild(arrowSp)
            arrowSp:setTag(99)

			local cellType = self.showIndexTb[showIndex]
			if cellType=="rank" then
				titleStr = getlocal("help2_t1_t3")
				local iconBg=CCSprite:createWithSpriteFrameName("player_IconBg.png")
		        local iconX = 10 + iconBg:getContentSize().width * 0.6
		        iconBg:setAnchorPoint(ccp(0.5,0.5))
		        iconBg:setScale(1.2)
				iconBg:setPosition(iconX,iconY)
				backSprie:addChild(iconBg)

				self.m_rankPlayer=playerVoApi:getRank();
				local rankStr=playerVoApi:getRankIconName()
				local photoSp = CCSprite:createWithSpriteFrameName(rankStr)
				photoSp:setTag(50)
				photoSp:setAnchorPoint(ccp(0.5,0.5))
				photoSp:setPosition(ccp(iconX,iconY))
				backSprie:addChild(photoSp)

				local nameLb = GetTTFLabelWrap(playerVoApi:getRankName(self.m_rankPlayer),fontSizeT,CCSizeMake(175,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
				nameLb:setAnchorPoint(ccp(0,0));
				nameLb:setPosition(startX,iconY + G_getLS(20, 25))
				nameLb:setTag(1)
				backSprie:addChild(nameLb);
				-- nameLb:setColor(self.blueColor)

	            --带兵数量
				local troopsDescLb=GetTTFLabelWrap(getlocal("military_rank_troopLeader"),fontSize,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				troopsDescLb:setAnchorPoint(ccp(0,1))
				troopsDescLb:setPosition(startX,iconY-G_getLS(20, 25))
				backSprie:addChild(troopsDescLb)
	            
	            local addX = startX+troopsDescLb:getContentSize().width
				local add = GetTTFLabel("+",fontSize)
			    add:setAnchorPoint(ccp(0,0.5))
			    add:setPosition(addX,troopsDescLb:getPositionY()-troopsDescLb:getContentSize().height/2)
			    backSprie:addChild(add)
	            
	            addX = addX + add:getContentSize().width
				local troopsLb=GetTTFLabel(playerVoApi:getRankTroops(),fontSize)
				troopsLb:setAnchorPoint(ccp(0,0.5))
				troopsLb:setPosition(ccp(addX,add:getPositionY()))
				troopsLb:setTag(3)
				backSprie:addChild(troopsLb)

				--军功
				local pointDescLb = GetTTFLabelWrap(getlocal("military_rank_battlePoint")..":",fontSize,CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				pointDescLb:setAnchorPoint(ccp(0,0.5))
				pointDescLb:setPosition(ccp(startX,iconY))
				backSprie:addChild(pointDescLb)

				local pointLb=GetTTFLabel(FormatNumber(playerVoApi:getRankPoint()-playerVoApi:getTodayRankPoint()),fontSize)
				pointLb:setAnchorPoint(ccp(0,0.5))
				pointLb:setPosition(ccp(startX + pointDescLb:getContentSize().width + 5,iconY))
				pointLb:setTag(2)
				backSprie:addChild(pointLb)
			elseif cellType=="leader" then
				titleStr = getlocal("help2_t1_t1")
				local function touch2()
					showInfo("leader")
				end
				local iconBg=LuaCCSprite:createWithSpriteFrameName("player_IconBg.png",touch2)
				iconBg:setTouchPriority(btnInfoPriority);
		        iconBg:setAnchorPoint(ccp(0.5,0.5))
		        iconBg:setScale(1.2)
				iconBg:setPosition(iconX,iconY)
				backSprie:addChild(iconBg)

				local photoSp = CCSprite:createWithSpriteFrameName("player_tongshuai.png");
				photoSp:setAnchorPoint(ccp(0.5,0.5));
				photoSp:setPosition(ccp(iconX,iconY));
				backSprie:addChild(photoSp);
				
				local nameLb = GetTTFLabel(G_LV()..playerVoApi:getTroops(),fontSizeT)
				nameLb:setAnchorPoint(ccp(1,0))
				nameLb:setPosition(ccp(iconX+50,iconY-50))
				nameLb:setTag(11)
				backSprie:addChild(nameLb)
				
				local timerSpriteLvLuck=nil

				local soldiersLb = GetTTFLabelWrap(getlocal("military_rank_troopLeader"),fontSize,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				soldiersLb:setAnchorPoint(ccp(0,0.5))
				soldiersLb:setPosition(ccp(startX,iconY))
				backSprie:addChild(soldiersLb)
				local posX = startX+soldiersLb:getContentSize().width+5
				-- 统率提升
				local soldiersLbNum2 = GetTTFLabel("+"..playerVoApi:getTroopsNum(),fontSize)
				soldiersLbNum2:setColor(G_ColorGreen)
				soldiersLbNum2:setAnchorPoint(ccp(0,0.5))
				soldiersLbNum2:setPosition(ccp(posX,iconY))
				backSprie:addChild(soldiersLbNum2)
				soldiersLbNum2:setTag(13)

				if G_getBHVersion() ==2 then
					local dataKey="playerTab1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)-- upperTen_small
					local coutNums = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))

					if coutNums ==nil or tonumber(coutNums)<1 then
						coutNums =0
					end
					self.tenCountsLb = GetTTFLabelWrap(getlocal("dailyTenCounts",{coutNums}),17,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
					self.tenCountsLb:setAnchorPoint(ccp(0,0.5))
					self.tenCountsLb:setPosition(ccp(startX,15))
					backSprie:addChild(self.tenCountsLb)			 
				end

				self.troopsMenuItem1 = bgItem
				local addValue = strategyCenterVoApi:getAttributeValue(15) or 0
				if playerVoApi:getTroops()>=playerVoApi:getMaxLvByKey("roleMaxLevel") + addValue then
					arrowSp:setVisible(false)
				end
				if playerVoApi:getTroops()>=playerVoApi:getPlayerLevel() + addValue then
					arrowSp:setVisible(false);
				end
				if self.isGuide~=nil then
					if arrowSp:isVisible()==true then
						local scale=1.5--(self.troopsMenuItem1:getContentSize().width+10)/40
						G_addFlicker(self.troopsMenuItem1,scale,scale,ccp(self.troopsMenuItem1:getContentSize().width/2,self.troopsMenuItem1:getContentSize().height/2))
					end
				end

				local menuItem2 = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch2,11,nil,nil)
				menuItem2:setScale(btnInforSize)
				local menu2 = CCMenu:createWithItem(menuItem2);
				menu2:setPosition(ccp(btnInforX,btnInforY));
				menu2:setTouchPriority(btnInfoPriority);
				backSprie:addChild(menu2)
			elseif cellType=="honor" then
				titleStr = getlocal("honor")
				local function touch2()
				    showInfo("honor") 
				end
				local iconBg=LuaCCSprite:createWithSpriteFrameName("player_IconBg.png",touch2)
				iconBg:setTouchPriority(btnInfoPriority)
		        iconBg:setAnchorPoint(ccp(0.5,0.5))
		        iconBg:setScale(1.2)
				iconBg:setPosition(iconX,iconY)
				backSprie:addChild(iconBg)

				local lv,cur,nextV = playerVoApi:getHonorInfo()
				local photoSp = CCSprite:createWithSpriteFrameName("player_prestige.png");
				photoSp:setAnchorPoint(ccp(0.5,0.5));
				photoSp:setPosition(ccp(iconX,iconY));
				backSprie:addChild(photoSp);
				
				local nameLb = GetTTFLabel(G_LV()..lv,fontSizeT);
				nameLb:setAnchorPoint(ccp(1,0));
				nameLb:setPosition(ccp(iconX+50,iconY - 50));
				backSprie:addChild(nameLb);
				nameLb:setTag(10)

				local str = cur.."/"..nextV
				AddProgramTimer(backSprie,ccp(barX,barY-18),11,12,str,"medal_newInfo_bg.png","medal_newInfo_bar.png",13,nil,nil,nil,22)
				local per = cur/nextV*100;
				local timerSpriteLv = backSprie:getChildByTag(11);
				timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
				timerSpriteLv:setPercentage(per);

				local everydayLb = GetTTFLabelWrap(getlocal("rankInfo",{playerVoApi:getRankDailyHonor(playerVoApi:getRank())}),fontSizeT,CCSizeMake(bgW-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				everydayLb:setAnchorPoint(ccp(0,0.5));
				everydayLb:setPosition(ccp(startX,iconY+13));
				everydayLb:setTag(518)
				backSprie:addChild(everydayLb);
				local addValue = strategyCenterVoApi:getAttributeValue(14) or 0
				if lv>=(playerVoApi:getMaxLvByKey("roleMaxLevel") + addValue) or G_isToday(base.userInfoDaily_honors) then
					arrowSp:setVisible(false)
				end
				
				local menuItem2 = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch2,11,nil,nil)
				menuItem2:setScale(btnInforSize)
				local menu2 = CCMenu:createWithItem(menuItem2);
				menu2:setPosition(ccp(btnInforX,btnInforY));
				menu2:setTouchPriority(btnInfoPriority);
				backSprie:addChild(menu2)
			elseif cellType=="boom" then
				titleStr = getlocal("player_boom_name")
				local function touch2()
					showInfo("boom")
				end
	            local iconBg=LuaCCSprite:createWithSpriteFrameName("player_IconBg.png",touch2)
				iconBg:setTouchPriority(btnInfoPriority)
		        iconBg:setAnchorPoint(ccp(0.5,0.5))
		        iconBg:setScale(1.2)
				iconBg:setPosition(iconX,iconY)
				backSprie:addChild(iconBg)

				--繁荣度图标
				local curBoom = boomVoApi:getCurBoom()
				local maxBoom = boomVoApi:getMaxBoom()
				local photoSp = CCSprite:createWithSpriteFrameName("player_boom.png")
				photoSp:setAnchorPoint(ccp(0.5,0.5))
				photoSp:setPosition(ccp(iconX,iconY))
				backSprie:addChild(photoSp)

				-- 繁荣度进度条
				local str = curBoom.."/"..maxBoom
				AddProgramTimer(backSprie,ccp(barX,barY),11,12,str,"medal_newInfo_bg.png","medal_newInfo_bar.png",13,nil,nil,nil,22)
				local per = boomVoApi:getBoomPercent()*100
				local timerSpriteLv = backSprie:getChildByTag(11)
				timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
				timerSpriteLv:setPercentage(per)
	            
	            local resAddLb
				-- 资源产量加成开关
				if base.boomRes==1 then
					-- 资源产量加成
					local resAddStr = "+"..(boomVoApi:getResAdd()*100).."%%"
					resAddLb = GetTTFLabelWrap(getlocal("player_boom_resource_add",{resAddStr}),fontSize,CCSizeMake(26*18,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
					resAddLb:setAnchorPoint(ccp(0,0))
					resAddLb:setPosition(ccp(startX,iconY + 10))
					resAddLb:setTag(518)
					backSprie:addChild(resAddLb)
				end

				-- 带兵量加成开关
				if base.boomTroops==1 then
					local soldiersLb = GetTTFLabelWrap(getlocal("military_rank_troopLeader"),fontSize,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
					soldiersLb:setAnchorPoint(ccp(0,0))
					soldiersLb:setPosition(ccp(startX,iconY + 10))
					backSprie:addChild(soldiersLb)

					local addX = startX+soldiersLb:getContentSize().width+5
					local add = GetTTFLabel("+",fontSize)
				    add:setAnchorPoint(ccp(0,0.5))
				    add:setPosition(addX,soldiersLb:getPositionY()+soldiersLb:getContentSize().height/2)
				    backSprie:addChild(add)
		            
		            addX = addX + add:getContentSize().width
					-- 繁荣度提升
					local soldiersLbNum = GetTTFLabel(boomVoApi:getTroopsAdd(),fontSize)
					soldiersLbNum:setColor(G_ColorGreenNew)
					soldiersLbNum:setAnchorPoint(ccp(0,0.5))
					soldiersLbNum:setPosition(ccp(addX,add:getPositionY()))
					backSprie:addChild(soldiersLbNum)
					soldiersLbNum:setTag(11056)

					if resAddLb then
	                    resAddLb:setPosition(ccp(startX,iconY + 10 + soldiersLb:getContentSize().height))
					end
				end

				-- 繁荣度达到最大值，则购买按钮不可点击
				if boomVoApi:getCurBoom()>=boomVoApi:getMaxBoom() then
					arrowSp:setVisible(false)
				end
				
				-- 提示按钮
				local menuItem2 = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch2,11,nil,nil)
				menuItem2:setScale(btnInforSize)
				local menu2 = CCMenu:createWithItem(menuItem2)
				menu2:setPosition(ccp(btnInforX,btnInforY))
				menu2:setTouchPriority(btnInfoPriority)
				backSprie:addChild(menu2)

			-- 世界基地皮肤信息
			elseif cellType=="skin" then
				-- 提示
				local function touch2( ... )
					showInfo("skin")
				end
				-- 皮肤图标背景
				local iconBg=LuaCCSprite:createWithSpriteFrameName("player_IconBg.png",touch2)
				iconBg:setTouchPriority(btnInfoPriority)
		        iconBg:setAnchorPoint(ccp(0.5,0.5))
		        iconBg:setScale(1.2)
				iconBg:setPosition(iconX,iconY)
				backSprie:addChild(iconBg)

				local skinVo = playerVoApi:getSkinVo()
				if skinVo==nil then
					return cell
				end
				local pic
				local skinId = skinVo.id
				if skinId == 0 then
                    pic = baseSkinVoApi:getDefaultSkinPic()
                    titleStr = getlocal("player_photo_titleByOld")
				else
					local skinCfg = baseSkinCfg[skinId]
					if skinCfg and skinCfg.icon then
                        pic = skinCfg.icon
                        titleStr = getlocal(skinCfg.name)
                    else
						return cell
					end
				end
				
				-- 皮肤图标
				local photoSp = CCSprite:createWithSpriteFrameName(pic)
				photoSp:setScale((100/photoSp:getContentSize().width))
				photoSp:setAnchorPoint(ccp(0.5,0.5))
				photoSp:setPosition(ccp(iconX,iconY))
				backSprie:addChild(photoSp)

				-- 剩余时间
				local leftTimeStr
				if skinVo.et == 0 then
					leftTimeStr = getlocal("foreverTime")
				elseif skinVo.et > 0 then
					local leftTime = skinVo.et - base.serverTime
					leftTime = leftTime<0 and 0 or leftTime
					leftTime = GetTimeStr(leftTime)
					leftTimeStr = getlocal("costTime1",{leftTime})
				end
				-- 剩余时间
				local leftTimeLb = GetTTFLabelWrap(leftTimeStr,fontSizeT,CCSizeMake(bgW-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				leftTimeLb:setAnchorPoint(ccp(0,0.5))
				leftTimeLb:setPosition(ccp(startX,iconY))
				leftTimeLb:setTag(11)
				backSprie:addChild(leftTimeLb)

				-- 提示按钮
				local menuItem2 = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch2,11,nil,nil)
				menuItem2:setScale(btnInforSize)
				local menu2 = CCMenu:createWithItem(menuItem2)
				menu2:setPosition(ccp(btnInforX,btnInforY))
				menu2:setTouchPriority(btnInfoPriority)
				backSprie:addChild(menu2)
			elseif cellType=="achievement" then --成就
				titleStr = getlocal("achievement_name")
				local function showRuleInfo( ... )
					showInfo("achievement")
				end
				local iconBg=LuaCCSprite:createWithSpriteFrameName("player_IconBg.png",showRuleInfo)
				iconBg:setTouchPriority(btnInfoPriority)
		        iconBg:setAnchorPoint(ccp(0.5,0.5))
		        iconBg:setScale(1.2)
				iconBg:setPosition(iconX,iconY)
				backSprie:addChild(iconBg)

				local photoSp=CCSprite:createWithSpriteFrameName("avt_icon.png")
				photoSp:setAnchorPoint(ccp(0.5,0.5))
				photoSp:setScale(0.6)
				photoSp:setPosition(ccp(iconX,iconY))
				backSprie:addChild(photoSp,2)

				local nameStr,color="",G_ColorWhite
				local openFlag,openLv=achievementVoApi:isOpen()
				if openFlag==2 then --等级不够
					nameStr,color=getlocal("youhua_unlock_level",{openLv}),G_ColorRed
				else
					-- nameStr=getlocal("achievement_name")..getlocal("fightLevel",{achievementVoApi:getAchievementLv()})
				    -- nameStr = G_LV()..achievementVoApi:getAchievementLv()
				    nameStr=getlocal("fightLevel",{achievementVoApi:getAchievementLv()})
				end
				self.avtOpenFlag = openFlag
				local nameLb=GetTTFLabelWrap(nameStr,fontSizeT,CCSizeMake(bgW-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				nameLb:setAnchorPoint(ccp(0,0.5))
				nameLb:setPosition(ccp(startX,iconY))
				nameLb:setColor(color)
				backSprie:addChild(nameLb,2)
				nameLb:setTag(10)

				local flag=achievementVoApi:hasReward() --有奖励可以领取
				if flag==true then
					local scale=0.4
                    local rewardSp=CCSprite:createWithSpriteFrameName("giftBox.png")
                    rewardSp:setScale(scale)
                    rewardSp:setPosition(backSprie:getContentSize().width-rewardSp:getContentSize().width*scale/2+10,backSprie:getContentSize().height-rewardSp:getContentSize().height*scale/2+10)
                    backSprie:addChild(rewardSp)

                    G_addShake(rewardSp) --礼包晃动
				end
				G_createBotton(backSprie,ccp(btnInforX,btnInforY),nil,"new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showRuleInfo,btnInforSize,btnInfoPriority,3)
			elseif cellType == "medal" then
				titleStr = getlocal("medal_system")
				local function showRuleInfo( ... )
				    showInfo("medal")
				end
				local iconBg=LuaCCSprite:createWithSpriteFrameName("player_IconBg.png",showRuleInfo)
				iconBg:setTouchPriority(btnInfoPriority)
		        iconBg:setAnchorPoint(ccp(0.5,0.5))
		        iconBg:setScale(1.2)
				iconBg:setPosition(iconX,iconY)
				backSprie:addChild(iconBg)

				local photoSp=CCSprite:createWithSpriteFrameName("medal_systemIcon.png")
				photoSp:setAnchorPoint(ccp(0.5,0.5))
				photoSp:setScale(0.8)
				photoSp:setPosition(ccp(iconX,iconY))
				backSprie:addChild(photoSp,2)

				local openFlag,openLv=medalVoApi:isOpenMedal()
				local nameStr,color="",G_ColorWhite
				if openFlag==2 then --等级不够
					nameStr,color=getlocal("youhua_unlock_level",{openLv}),G_ColorRed
				else
					nameStr=getlocal("superEquip_infoStrong",{medalVoApi:getUserMedalStrong()})
				end
				self.medalOpenFlag = openFlag

				local nameLb=GetTTFLabelWrap(nameStr,fontSizeT,CCSizeMake(bgW-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				nameLb:setAnchorPoint(ccp(0,0.5))
				nameLb:setPosition(ccp(startX,iconX))
				nameLb:setColor(color)
				backSprie:addChild(nameLb,2)
				nameLb:setTag(10)

				local flag=medalVoApi:checkIfMedalCanButNotWear() --有可装却未装的徽章
				if flag == false then
		            local leftTimes = medalVoApi:getLeftFuBenNum()
		            if leftTimes > 0 then
		                flag = true
		            end
		        end
				if flag == false then -- 徽章副本进度宝箱奖励
		            local boxRFlag = medalVoApi:checkHasBoxR()
		            if boxRFlag == true then
		                flag = true
		            end
		        end
				if flag==true then
					G_addIconRedTipSp(backSprie)
				end

				G_createBotton(backSprie,ccp(btnInforX,btnInforY),nil,"new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showRuleInfo,btnInforSize,btnInfoPriority,3)
			elseif cellType=="domainTechPerson" then -- 海域科技 个人核心联动
				
				titleStr = getlocal("domainTech_person")

				local function showRuleInfo()
					showInfo("domainTechPerson")
				end
				local iconBg=LuaCCSprite:createWithSpriteFrameName("player_IconBg.png",showRuleInfo)
				iconBg:setTouchPriority(btnInfoPriority)
		        iconBg:setAnchorPoint(ccp(0.5,0.5))
		        iconBg:setScale(1.2)
				iconBg:setPosition(iconX,iconY)
				backSprie:addChild(iconBg)

				local iconSp = CCSprite:createWithSpriteFrameName("domainTech_personIcon.png")
		        iconSp:setAnchorPoint(ccp(0.5,0.5))
				iconSp:setPosition(iconX,iconY)
				backSprie:addChild(iconSp)

				local powerLb=GetTTFLabelWrap(getlocal("alliance_boss_degree",{domainTechVoApi:getPersonTechPower()}),G_getLS(20,16),CCSizeMake(bgW-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				powerLb:setAnchorPoint(ccp(0,0.5))
				powerLb:setPosition(startX,iconY+iconSp:getContentSize().height/4)
				backSprie:addChild(powerLb)

				local percentLb=GetTTFLabelWrap(getlocal("domainTech_person_percent",{domainTechVoApi:getPersonTechPercent(true)}),G_getLS(20,16),CCSizeMake(bgW-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				percentLb:setAnchorPoint(ccp(0,0.5))
				percentLb:setPosition(startX,iconY-iconSp:getContentSize().height/4)
				backSprie:addChild(percentLb)

				if domainTechVoApi:checkHasCanUpgrade()==true then
                    G_addIconRedTipSp(backSprie)
				end

				G_createBotton(backSprie,ccp(btnInforX,btnInforY),nil,"new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",clickIcon,btnInforSize,btnInfoPriority,3)
			end
			local titleLb=GetTTFLabelWrap(titleStr,G_t7,CCSizeMake(bgW-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			titleLb:setAnchorPoint(ccp(0.5,0.5))
			titleLb:setPosition(ccp(bgW/2,bgH-20))
			backSprie:addChild(titleLb)
		end
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	elseif fn=="ccScrollEnable" then
		if newGuidMgr:isNewGuiding()==true then
			return 0
		else
			return 1
		end
	end
end

function playerDialogTab1New:removeGuied()
	G_removeFlicker(self.troopsMenuItem1)
end

function playerDialogTab1New:getCellByType(cellType)
	local cellIndex
	if self.showIndexTb and cellType then
		for k,v in pairs(self.showIndexTb) do
			if v and v == cellType then
				cellIndex = k
			end
		end
	end
	if cellIndex then
		if self.tableCellBg then
			return self.tableCellBg[cellIndex]
		end
	end
	return nil
end

function playerDialogTab1New:tick()
	if self.tickFlag==false then
		do return end
	end
	if G_getBHVersion()==2 then
		local dataKey="playerTab1TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)-- upperTen_small
		local timeNow = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(dataKey))
		if timeNow ==nil then
			timeNow=0
		end
		--if self.tenCountsLb then
			if G_isToday(timeNow)==false then

				local coutNums =0
				if self.tenCountsLb then
					self.tenCountsLb:setString(getlocal("dailyTenCounts",{coutNums}))
				end
				local dataKey="playerTab1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
				CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(coutNums))
				CCUserDefault:sharedUserDefault():flush()
			else
				local dataKey="playerTab1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
				local coutNum=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
				if coutNum=="" then
					coutNum=0
				end
				if self.tenCountsLb then
					self.tenCountsLb:setString(getlocal("dailyTenCounts",{coutNum}))
				end
			end
		--end
	end
	--刷新上部分人物信息
	local lableLv = self.playerBg:getChildByTag(20);
	lableLv=tolua.cast(lableLv,"CCLabelTTF")
	lableLv:setString(getlocal("fightLevel",{playerVoApi:getPlayerLevel()}))

	local timePro = self.playerBg:getChildByTag(21);
	timePro=tolua.cast(timePro,"CCProgressTimer")
	timePro:setPercentage(playerVoApi:getLvPercent());

	local lableExp = timePro:getChildByTag(22);
	lableExp=tolua.cast(lableExp,"CCLabelTTF")
	-- local lvPer = playerVoApi:getLvPercent()
	local lvExp,lvMaxExp = playerVoApi:getLvExp()
	local expStr= lvExp.."/"..lvMaxExp
    local playerMaxLv=playerVoApi:getMaxLvByKey("roleMaxLevel")
    if playerVoApi:getPlayerLevel()==playerMaxLv then
        expStr=getlocal("alliance_lvmax")
    end
	lableExp:setString(expStr)

	local timeProEn = self.playerBg:getChildByTag(24);
	timeProEn=tolua.cast(timeProEn,"CCProgressTimer")
	timeProEn:setPercentage(playerVoApi:getEnergyPercent()*100);
	
	local energyStr;
	local lableEn = timeProEn:getChildByTag(25);
	lableEn=tolua.cast(lableEn,"CCLabelTTF")

	local buffData23 = G_findBuffData("b23")
	if buffData23 then
		self.energyNeedCd=1800/(1+buffData23.rate)
	end

	if playerVoApi:getEnergy()>=G_playerEnergyMax then
		energyStr = playerVoApi:getEnergy().."/"..G_playerEnergyMax
		lableEn:setString(energyStr)
	else
		if playerVoApi:getPlayerEnergycd()%self.energyNeedCd~=0 then
			self.enTime=playerVoApi:getPlayerEnergycd()%self.energyNeedCd
			self.enTimeCount=playerVoApi:getPlayerEnergycd()/self.energyNeedCd
		end
		
		energyStr = playerVoApi:getEnergy().."/"..G_playerEnergyMax.."("..GetTimeStr(self.enTime)..")"
		lableEn:setString(energyStr)
		
		self.enTime=self.enTime-1
		if self.enTime<=0 then
			playerVo.energy=playerVo.energy+1
			if self.enTimeCount>0 then
				self.enTime=self.energyNeedCd
				self.enTimeCount=self.enTimeCount-1
			end
		end
	end
	--带兵量发生变化时刷新玩家的带兵量
    local nowTotalTroops = playerVoApi:getTotalTroops(nil,true)
    if self.totalTroops ~= nowTotalTroops then
    	self.totalTroops = nowTotalTroops
    	nowTotalTroops = nil
		local troopsLb=tolua.cast(self.playerBg:getChildByTag(519),"CCLabelTTF")
		troopsLb:setString(self.totalTroops)
	end


	--下部分	
	local cell2 = self:getCellByType("rank")
	if cell2 then
		local lablePoint = cell2:getChildByTag(2);
		lablePoint=tolua.cast(lablePoint,"CCLabelTTF")
		lablePoint:setString(FormatNumber(playerVoApi:getRankPoint()-playerVoApi:getTodayRankPoint()))
		local troopsLb=tolua.cast(cell2:getChildByTag(3),"CCLabelTTF")
		troopsLb:setString(playerVoApi:getRankTroops())
		if self.m_rankPlayer~=playerVoApi:getRank() then
			self.m_rankPlayer=playerVoApi:getRank()

			local lableRank = tolua.cast(cell2:getChildByTag(1),"CCLabelTTF")
			lableRank:setString(playerVoApi:getRankName(self.m_rankPlayer))

			local rankSp=tolua.cast(cell2:getChildByTag(50),"CCSprite")
			local oldPos = CCPointMake(10,200)
			if rankSp then
				oldPos = CCPointMake(rankSp:getPositionX(),rankSp:getPositionY())
				rankSp:removeFromParentAndCleanup(true)
				rankSp = nil
			end
			
			local rankStr=playerVoApi:getRankIconName()
			local photoSp = CCSprite:createWithSpriteFrameName(rankStr)--GetBgIcon(rankStr);
			photoSp:setTag(50)
			photoSp:setAnchorPoint(ccp(0.5,0.5))
			photoSp:setPosition(oldPos)
			cell2:addChild(photoSp)
		end
	end

	local cell3 = self:getCellByType("leader")
	if cell3 then
		local lableTroops = tolua.cast(cell3:getChildByTag(11),"CCLabelTTF")
		lableTroops:setString(G_LV()..playerVoApi:getTroops())
		
		local menuItemTroop=tolua.cast(lableTroops,"CCLabelTTF")
		local arrowSp = tolua.cast(cell3:getChildByTag(99),"CCSprite")
		local addValue = strategyCenterVoApi:getAttributeValue(15) or 0
		if playerVoApi:getTroops()>=playerVoApi:getPlayerLevel() + addValue then
			arrowSp:setVisible(false)
		end

		local lableSolidersNums2 = cell3:getChildByTag(13);
		lableSolidersNums2=tolua.cast(lableSolidersNums2,"CCLabelTTF")
		lableSolidersNums2:setString("+"..playerVoApi:getTroopsNum())
	end

	local lv,cur,next = playerVoApi:getHonorInfo()
	local cell4 = self:getCellByType("honor")
	if cell4 then
		local honorLevelLb = cell4:getChildByTag(10);
		honorLevelLb=tolua.cast(honorLevelLb,"CCLabelTTF")
		honorLevelLb:setString(G_LV()..lv)

		local everydayLb=tolua.cast(cell4:getChildByTag(518),"CCLabelTTF")
		everydayLb:setString(getlocal("rankInfo",{playerVoApi:getRankDailyHonor(playerVoApi:getRank())}))	
		
		local honorProEn = cell4:getChildByTag(11);
		local per = cur/next*100;
		honorProEn=tolua.cast(honorProEn,"CCProgressTimer")
		honorProEn:setPercentage(per);
		
		local str = cur.."/"..next
		local honorLb = honorProEn:getChildByTag(12);
		honorLb=tolua.cast(honorLb,"CCLabelTTF")
		honorLb:setString(str)

	    local arrowSp = tolua.cast(cell4:getChildByTag(99),"CCSprite")
		if arrowSp then
			local addValue = strategyCenterVoApi:getAttributeValue(14) or 0
			if lv>=(playerVoApi:getMaxLvByKey("roleMaxLevel") + addValue) or G_isToday(base.userInfoDaily_honors) then
		        if arrowSp:isVisible() == true then
			        arrowSp:setVisible(false)
			    end
		    else
		    	if arrowSp:isVisible() == false then
			    	arrowSp:setVisible(true)
			    end
		    end
		end
	end

	-- 开启繁荣度功能
	if base.switchBoom==1 then
		local cell4 = self:getCellByType("boom")
		if cell4 then
			local boomPro = cell4:getChildByTag(11)
			boomPro=tolua.cast(boomPro,"CCProgressTimer")
			if boomPro then
				-- 更新繁荣度进度条
				local curBoom = boomVoApi:getCurBoom()
				local maxBoom = boomVoApi:getMaxBoom()
				local per = boomVoApi:getBoomPercent()*100
				boomPro:setPercentage(per)
				-- 更新繁荣度
				local str = curBoom.."/"..maxBoom
				local boomLb = boomPro:getChildByTag(12)
				boomLb=tolua.cast(boomLb,"CCLabelTTF")
				if boomLb then
					boomLb:setString(str)
				end
			end
			-- 资源产量加成开关
			if base.boomRes==1 then
				-- 资源产量加成
				local resAddStr = "+"..(boomVoApi:getResAdd()*100).."%%"
				resAddStr = getlocal("player_boom_resource_add",{resAddStr})
				local resAddLb = cell4:getChildByTag(518)
				resAddLb=tolua.cast(resAddLb,"CCLabelTTF")
				if resAddLb then
					resAddLb:setString(resAddStr)
				end
			end
			-- 带兵量加成开关
			if base.boomTroops==1 then
				local troopsNunLb = cell4:getChildByTag(11056)
				troopsNunLb=tolua.cast(troopsNunLb,"CCLabelTTF")
				if troopsNunLb then
					troopsNunLb:setString(boomVoApi:getTroopsAdd())
				end
			end

            local arrowSp = tolua.cast(cell4:getChildByTag(99),"CCSprite")
			-- 判断是否可购买繁荣度
			if arrowSp then
				if boomVoApi:getCurBoom()>=boomVoApi:getMaxBoom() then
					if arrowSp:isVisible()==true then
						arrowSp:setVisible(false)
					end
				else
					if arrowSp:isVisible()==false then
						arrowSp:setVisible(true)
					end
				end
			end
		end
	end

	local skinVo = playerVoApi:getSkinVo()
	-- 当前是否有基地皮肤
	if skinVo~=nil then
		local cell5 = self:getCellByType("skin")
		if cell5 then
			local et = skinVo.et
			if et > 0 then
				if et>=base.serverTime then
					local skinLeftLb = cell5:getChildByTag(11)
					skinLeftLb=tolua.cast(skinLeftLb,"CCLabelTTF")
					if skinLeftLb then
						-- 剩余时间
						local leftTime = skinVo.et - base.serverTime
						leftTime = leftTime<0 and 0 or leftTime
						leftTime = GetTimeStr(leftTime)
	 					leftTime = getlocal("costTime1",{leftTime})
						-- 更新剩余时间
						skinLeftLb:setString(leftTime)
					end
				else
					self:refresh()
				end
			end
		end
	end

	local playerPic = playerVoApi:getPic()
    
    if self.pic ~= playerPic and playerPic ~= nil and base.changepic > 0 then
        self.pic = playerPic
        self:updatePlayerPhoto()
    end
    
    local photoBoxTb = playerVoApi:getPicOther()
	
    if base.changepic > 0 and (self.picBox ~= photoBoxTb[1]) then
        self.picBox = photoBoxTb[1]
        self:updatePlayerPhotoBox()
    end
   
    if base.changepic > 0 and (self.picAdd ~= photoBoxTb[2]) then
		self.picAdd = photoBoxTb[2]
        self:updatePlayerPhotoAdd()
    end
    if base.avt == 1 and self.avtOpenFlag == 2 then--只有在开关打开且等级不够的情况下才会一直判断
    	local openFlag,openLv=achievementVoApi:isOpen()
    	if openFlag ~= self.avtOpenFlag then
    		self.avtOpenFlag = openFlag
	    	local cellForAvt = self:getCellByType("achievement")
	    	if cellForAvt then
	    		local nameLb = tolua.cast(cellForAvt:getChildByTag(10),"CCLabelTTF")
	    		local nameStr,color="",G_ColorWhite
				if openFlag==2 then --等级不够
					nameStr,color=getlocal("youhua_unlock_level",{openLv}),G_ColorRed
				else
					-- nameStr=getlocal("achievement_name")..getlocal("fightLevel",{achievementVoApi:getAchievementLv()})
				    -- nameStr = G_LV()..achievementVoApi:getAchievementLv()
				    nameStr=getlocal("fightLevel",{achievementVoApi:getAchievementLv()})
				end
				nameLb:setString(nameStr)
				nameLb:setColor(color)		
	    	end
	    end
    end
    if base.medalSwitch == 1 and self.medalOpenFlag == 2 then--只有在开关打开且等级不够的情况下才会一直判断
       local openFlag,openLv=medalVoApi:isOpenMedal()
    	if openFlag ~= self.medalOpenFlag then
    		self.medalOpenFlag = openFlag
	    	local cellForAvt = self:getCellByType("medal")
	    	if cellForAvt then
	    		local nameLb = tolua.cast(cellForAvt:getChildByTag(10),"CCLabelTTF")
	    		nameLb:setString()
	    		local nameStr,color="",G_ColorWhite
				if openFlag==2 then --等级不够
					nameStr,color=getlocal("youhua_unlock_level",{openLv}),G_ColorRed
				else
					nameStr=getlocal("superEquip_infoStrong",{medalVoApi:getUserMedalStrong()})
				end
				nameLb:setString(nameStr)
				nameLb:setColor(color)
	    	end
	    end
    end
end


function playerDialogTab1New:onUserPowerChange()
	if(self.playerBg and self.playerBg:getChildByTag(518))then
		local lb=tolua.cast(self.playerBg:getChildByTag(518),"CCLabelTTF")
		lb:setString(G_getNumberString(playerVoApi:getPlayerPower()))
	end
end

function playerDialogTab1New:updatePlayerPhoto()
	if self.playerBg then
		local oldPhotoSp = self.playerBg:getChildByTag(6)
		if oldPhotoSp ~= nil then
			oldPhotoSp:removeFromParentAndCleanup(true)
		end
		local photoSp = playerVoApi:getPhotoContainer(self.pic,self.picBox,self.picAdd,playerVoApi:getUid(),"changePicBgBox.png")
		photoSp:setScale(150/photoSp:getContentSize().height)
		photoSp:setAnchorPoint(ccp(0.5,0.5))
		photoSp:setPosition(ccp(10 + self.photoBg:getContentSize().width/2,self.playerHeight/2 + 6))
		photoSp:setTag(6)
		self.playerBg:addChild(photoSp,2)
	end
end

function playerDialogTab1New:updatePlayerPhotoBox()
	self:updatePlayerPhoto()
end


function playerDialogTab1New:updatePlayerPhotoAdd()
	self:updatePlayerPhoto()
end

function playerDialogTab1New:refresh(data)
	if self.tv then
		self.tableCellBg = {}
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
end


function playerDialogTab1New:dispose()
    G_rp("public/player/changeNameImage")
    G_rp("public/player/playerPhotoChange")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/player_tvBg.png")
	eventDispatcher:removeEventListener("user.power.change",self.onUserPowerChange)
	if self.refreshListener then
    	eventDispatcher:removeEventListener("player.dialogtab1.refresh",self.refreshListener)
    	-- eventDispatcher:removeEventListener("medal.data.refresh",self.refreshListener)
    	self.refreshListener=nil
	end
	self.bgLayer:removeFromParentAndCleanup(true)
	self.bgLayer=nil;
	
	self = nil
end
