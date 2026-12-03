--配件精炼的tab
accessoryEquipDialogTabPurify={}

function accessoryEquipDialogTabPurify:new(tankID,partID)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tankID=tankID
	nc.partID=partID
	nc.flag = 1
	nc.data=accessoryVoApi:getAccessoryByPart(tankID,partID)
	-- nc.changeTypeLb={}
	nc.changeTypeTb = {0,0,0,0}
	return nc
end

function accessoryEquipDialogTabPurify:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	-- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSingles.plist")
	if self.data==nil then
		do return end
	end
	require "luascript/script/game/gamemodel/activity/acPjjlVoApi"

	self:initIcon()
	self:initUp()
	self:initDown()

	local function refreshListener(event,data)
		for k,v in pairs(data.type) do
			if(v==4 or v==3)then
				self:refreshAccessoryIconInfo()
				break
			end
		end
	end
	self.refreshListener=refreshListener
	eventDispatcher:addEventListener("accessory.data.refresh",refreshListener)
	return self.bgLayer
end

function accessoryEquipDialogTabPurify:initIcon()

	self.crystalBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    self.crystalBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,40))
    self.crystalBg:setAnchorPoint(ccp(0.5,1))
    self.crystalBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83))
    self.bgLayer:addChild(self.crystalBg,2)

    local propNum=accessoryVoApi:getShopPropNum()
    local crystalTypeNum = 0
    if(accessoryCfg.unLockPart<5)then
        crystalTypeNum=3
    elseif(accessoryCfg.unLockPart<7)then
        crystalTypeNum=4
    else
        crystalTypeNum=5
    end
    for i=1,crystalTypeNum do
        local numStr
        local iconName
        local lbTag
        if(i==1)then
        	numStr=FormatNumber(playerVoApi:getR4())
            iconName="resource_r4.png"
            lbTag=101
        elseif(i==2)then	
        	numStr=FormatNumber(playerVoApi:getGems())
            iconName="IconGold.png"
            lbTag=102
        elseif(i==3)then
            numStr=FormatNumber(propNum["p8"])
            iconName="accessoryP8_1.png"
            lbTag=108
        elseif(i==4)then
            numStr=FormatNumber(propNum["p9"])
            iconName="accessoryP9_1.png"
            lbTag=109
        else
            numStr=FormatNumber(propNum["p10"])
            iconName="accessoryP10_1.png"
            lbTag=110
        end
        local icon=CCSprite:createWithSpriteFrameName(iconName)
        icon:setScale(45/icon:getContentSize().width)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(15+125*(i-1),self.crystalBg:getContentSize().height/2))
        self.crystalBg:addChild(icon)
        local propLb=GetTTFLabel(numStr,23)
        propLb:setAnchorPoint(ccp(0,0.5))
        propLb:setPosition(ccp(icon:getPositionX()+48,self.crystalBg:getContentSize().height/2))
        propLb:setTag(lbTag)
        self.crystalBg:addChild(propLb)
    end

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
	local bg=CCSprite:create("boatImage/pressedPkg/accessoryNew/accessoryFuncBg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	bg:setAnchorPoint(ccp(0.5,1))
	bg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
	self.bgLayer:addChild(bg)

	local iconBg=CCSprite:createWithSpriteFrameName("accessoryRoundBg.png")
	iconBg:setPosition(bg:getPosition(),bg:getPositionY()-bg:getContentSize().height/2+85)
	self.bgLayer:addChild(iconBg)

	local function nilFun()
	end

	local icon=accessoryVoApi:getAccessoryIconNew(self.data.type,70,100)
	icon:setPosition(iconBg:getPositionX(),iconBg:getPositionY())
	icon:setTag(11011)
	self.bgLayer:addChild(icon)

	local rankTip=CCSprite:createWithSpriteFrameName("IconLevel.png")
	self.rankLb=GetTTFLabel(self.data.rank,30)
	self.rankLb:setPosition(ccp(rankTip:getContentSize().width/2,rankTip:getContentSize().height/2))
	rankTip:addChild(self.rankLb)
	rankTip:setScale(0.5)
	rankTip:setAnchorPoint(ccp(0,1))
	rankTip:setPosition(ccp(0,100))
	icon:addChild(rankTip)
	self.lvLb1=GetTTFLabel(getlocal("fightLevel",{self.data.lv}),20)
	self.lvLb1:setAnchorPoint(ccp(1,0))
	self.lvLb1:setPosition(ccp(85,5))
	icon:addChild(self.lvLb1)
	if(self.data.bind==1 and self.data:getConfigData("quality")>3 and base.accessoryTech==1)then
		local techTip=CCSprite:createWithSpriteFrameName("IconLevelBlue.png")
		self.techLb=GetTTFLabel(self.data.techLv or 0,30)
		self.techLb:setPosition(getCenterPoint(techTip))
		techTip:addChild(self.techLb)
		techTip:setScale(0.5)
		techTip:setAnchorPoint(ccp(1,1))
		techTip:setPosition(ccp(98,100))
		icon:addChild(techTip)
	end

	local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_name_blue_bg.png",CCRect(79,21,2,2),function()end)

	local nameSize = 23
	local nameWidth = 40
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
		nameSize = 20
		nameWidth = 80
	end
	local nameLb=GetTTFLabelWrap(getlocal(self.data:getConfigData("name")),nameSize,CCSizeMake(600,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	nameLb:setAnchorPoint(ccp(0.5,0.5))
	nameLb:setPosition(getCenterPoint(nameBg))
	nameBg:addChild(nameLb)

	local color = accessoryCfg.aCfg[self.data.type].quality
	color = G_AccessoryColorTb[color]
	if color then
		nameLb:setColor(color)
	end

	local nameBgPosY = 35
	if G_isIphone5()==false and G_isIphoneX() == false then
		nameBgPosY = 0
	end

	nameBg:setContentSize(CCSizeMake(icon:getContentSize().width+nameWidth+30,nameBg:getContentSize().height))
	nameBg:setPosition(ccp(icon:getPositionX(),icon:getPositionY()-icon:getContentSize().height-nameBgPosY))
	self.bgLayer:addChild(nameBg)

end

function accessoryEquipDialogTabPurify:initUp()
	-- local function touchItem()
	-- 	PlayEffect(audioCfg.mouseClick)
	-- 	local td=smallDialog:new()
	-- 	local str1 = getlocal("purifying_item_des1")
	-- 	local str2 = getlocal("purifying_item_des2")
	-- 	local str3 = getlocal("purifying_item_des3")
	-- 	local tabStr = {" ",str3,str2,str1," "}
	-- 	local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,{})
	-- 	sceneGame:addChild(dialog,self.layerNum+1)
	-- end
	-- local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touchItem,11,nil,nil)
	-- local infoBtn = CCMenu:createWithItem(infoItem)
	-- infoBtn:setPosition(ccp(self.bgLayer:getContentSize().width - 80,G_VisibleSizeHeight - 245))
	-- infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	-- self.bgLayer:addChild(infoBtn,3)
	-- local function touchSp()
	-- 	PlayEffect(audioCfg.mouseClick)
	-- 	require "luascript/script/game/scene/gamedialog/purifying/purifyingSmallUpdateDialog"
	-- 	local smallDialog=purifyingSmallUpdateDialog:new()
	-- 	smallDialog:init(self.layerNum+1,self.parent,getlocal("upgradeBuild"))
	-- end

	-- local engineerSp = LuaCCSprite:createWithSpriteFrameName("accessoryPurifyEngineer.png",touchSp)
	-- engineerSp:setTouchPriority(-(self.layerNum-1)*20-4)
	-- self.bgLayer:addChild(engineerSp)
	-- engineerSp:setPosition(90,G_VisibleSizeHeight - 245)
	-- engineerSp:setScale(1.2)
	-- local lbWidth = 220
	-- local strSize2 = 25
	-- local needWidth = 40
	-- if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
	-- 	lbWidth =150
	-- 	strSize2 = 16
	-- 	needWidth = 120
	-- end
	-- if self.data==nil then
	-- 	do return end
	-- end
	-- local quality = self.data:getConfigData("quality")
	-- local lvLb = GetTTFLabel(getlocal("purifying_engineer_level",{accessoryVoApi:getSuccinct_level()}),strSize2)
	-- lvLb:setPosition(ccp(lbWidth,G_VisibleSizeHeight - 200))
	-- lvLb:setAnchorPoint(ccp(0,0.5))
	-- self.bgLayer:addChild(lvLb)
	-- self.lvLb=lvLb
	-- local exp=succinctCfg.engineerExp[accessoryVoApi:getSuccinct_level()+1]
	-- local subLevel
	-- if  accessoryVoApi:getSuccinct_level()==1 then
	-- 	subLevel=0
	-- else
	-- 	subLevel=succinctCfg.engineerExp[accessoryVoApi:getSuccinct_level()]
	-- end
	-- local exLb = GetTTFLabel(getlocal("purifying_engineer_experience",{accessoryVoApi:getSuccinct_exp()-subLevel,exp-subLevel}),strSize2)
	-- exLb:setPosition(ccp(lbWidth,G_VisibleSizeHeight - 230))
	-- exLb:setAnchorPoint(ccp(0,0.5))
	-- self.bgLayer:addChild(exLb)
	-- self.exLb=exLb
	-- local lifeLb
	-- if quality==3 then
	-- 	lifeLb = GetTTFLabel(getlocal("engineer_experience1_limit",{""}),strSize2)
	-- else
	-- 	lifeLb = GetTTFLabel(getlocal("engineer_experience1_limit",{succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100 .. "%%"}),strSize2)
	-- end
	-- lifeLb:setPosition(ccp(lbWidth,G_VisibleSizeHeight - 260))
	-- lifeLb:setAnchorPoint(ccp(0,0.5))
	-- self.bgLayer:addChild(lifeLb)
	-- self.lifeLb=lifeLb

	-- local proLb
	-- if quality==3 then
	-- 	proLb = GetTTFLabel(getlocal("engineer_experience2_limit",{""}),strSize2)
	-- else
	-- 	proLb = GetTTFLabel(getlocal("engineer_experience2_limit",{succinctCfg.arpArmorLimit[accessoryVoApi:getSuccinct_level()]}),strSize2)
	-- end
	-- proLb:setPosition(ccp(lbWidth,G_VisibleSizeHeight - 290))
	-- proLb:setAnchorPoint(ccp(0,0.5))
	-- self.bgLayer:addChild(proLb)
	-- self.proLb=proLb
	-- if quality==3 then
	-- 	local lifePercent = GetTTFLabel(succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100/2 .. "%",strSize2)
	-- 	lifePercent:setPosition(ccp(lifeLb:getContentSize().width,lifeLb:getContentSize().height/2))
	-- 	lifeLb:addChild(lifePercent)
	-- 	lifePercent:setAnchorPoint(ccp(0,0.5))
	-- 	lifePercent:setColor(G_ColorRed)
	-- 	self.lifePercent=lifePercent

	-- 	local proPercent = GetTTFLabel(succinctCfg.arpArmorLimit[accessoryVoApi:getSuccinct_level()]/2,strSize2)
	-- 	proPercent:setPosition(ccp(proLb:getContentSize().width,proLb:getContentSize().height/2))
	-- 	proLb:addChild(proPercent)
	-- 	proPercent:setAnchorPoint(ccp(0,0.5))
	-- 	proPercent:setColor(G_ColorRed)
	-- 	self.proPercent=proPercent
	-- end
end

function accessoryEquipDialogTabPurify:initDown()
	local spH = G_VisibleSizeHeight - 100
	local lbWidth = 220
	local strSize2 = 25
	local needWidth = 40
	local btnDiffY = 0
	-- if accessoryVoApi:getSuccinct_level()<succinctCfg.privilege_2 then
	-- 	btnDiffY = 25
	-- end
	if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
		lbWidth =150
		strSize2 = 20
		needWidth = 120
	end
	local function btnSaveCallback()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:save()
	end
	local saveItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnSaveCallback,nil,getlocal("collect_border_save"),25)
	saveItem:setScale(0.85)
	local saveMenu=CCMenu:createWithItem(saveItem)
	saveMenu:setPosition(ccp(G_VisibleSizeWidth/2,155+btnDiffY))
	saveMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(saveMenu)
	saveItem:setEnabled(false)
	self.saveItem=saveItem

	local function btnPurifyingCallback()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		self:purify()
	end
	local purifyingItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnPurifyingCallback,nil,getlocal("purifying"),25)
	purifyingItem:setScale(0.85)
	local purifyingMenu=CCMenu:createWithItem(purifyingItem)
	purifyingMenu:setPosition(ccp(G_VisibleSizeWidth/2 + 200,155+btnDiffY))
	purifyingMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(purifyingMenu)

	local award = self:getConsume()
	local level = accessoryVoApi:getSuccinct_level()
	local num = award.num
	if level < succinctCfg.privilege_5 then
		num=award.num
	elseif level < succinctCfg.privilege_10 then
		num=award.num*0.9
	else
		num=award.num*0.8
	end
	--精炼消耗石油降低x%（消耗类）
    local addNum=G_addBuff("b28") or 0
    num=num*(1-addNum)

	local numStr = FormatNumber(num)
	local consumeStr = getlocal("activity_tankjianianhua_Consume")  .. numStr
	self.consumeLb=GetTTFLabel(consumeStr,20)
	self.bgLayer:addChild(self.consumeLb)
	self.consumeLb:setPosition(ccp(G_VisibleSizeWidth/2+185,210+btnDiffY))
	
	local r4 = playerVoApi:getR4()
	if num>r4 then
		self.consumeLb:setColor(G_ColorRed)
	else
		self.consumeLb:setColor(G_ColorWhite)
	end

	local function nilTouch()
	end
	self.consumeSp=LuaCCSprite:createWithSpriteFrameName("resource_r4.png",nilTouch)
	self.consumeSp:setAnchorPoint(ccp(0,0.5))
	self.consumeLb:addChild(self.consumeSp)
	self.consumeSp:setPosition(ccp(self.consumeLb:getContentSize().width + 5,self.consumeLb:getContentSize().height/2))
    
    if base.harmonyversion == 1 then
	    local usedTimes = accessoryVoApi:getSuccinct_nums(self.flag)
	    local maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.flag)
	    local lastTimes = 0
	    if maxTimes > usedTimes then
	    	lastTimes = maxTimes - usedTimes
	    end
		self.timesLimit = GetTTFLabel(getlocal("purifying_limitCurrent",{getlocal("purifying_common"),lastTimes}),16)
		self.timesLimit:setAnchorPoint(ccp(0.5,0.5))
		self.bgLayer:addChild(self.timesLimit)
		self.timesLimit:setPosition(ccp(self.bgLayer:getContentSize().width/2,110))
	    if lastTimes == 0 then
			self.timesLimit:setColor(G_ColorRed)
		else
			self.timesLimit:setColor(G_ColorWhite)
		end

		local function clickAddTimes()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			if accessoryVoApi:getPurifyAddTimesProp(self.flag) == nil then
				do return end
			end
			local needProp = accessoryVoApi:getPurifyAddTimesProp(self.flag)
			if bagVoApi:getItemNumId(needProp.id) > 0 then
				local function confirmHandler()
					local function addCallBack()
						self:refresh()
					end
					accessoryVoApi:requestAddPurifyTimes(needProp,addCallBack)
				end
				local typeStr = ""
				if self.flag==1 then
					typeStr = getlocal("purifying_common")
				elseif self.flag==2 then
					typeStr = getlocal("purifying_expert")
				else
					typeStr = getlocal("purifying_master")
				end
				local promptStr = getlocal("accessoryPurify_addTimesPrompt",{needProp.name,typeStr,accessoryVoApi:getPurifyTimesPropCanAddNum(self.flag)}) 
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
			else
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessoryPurify_addTimesPrompt2",{needProp.name}),28)
			end
		end
		self.timesAddBtn = LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",clickAddTimes)
		self.timesAddBtn:setAnchorPoint(ccp(0,0.5))
		self.timesAddBtn:setTouchPriority(-(self.layerNum-1)*20-5)
		self.bgLayer:addChild(self.timesAddBtn)
		self:refreshTimesAddBtn()
	end
	local function btnAutoPurifyingCallback()
		if accessoryVoApi:getSuccinct_level()<succinctCfg.privilege_1 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_purify_auto_need_lv",{succinctCfg.privilege_1}),30)
			do return end
		end
		local flag = 0
		if self.changeTypeTb then
			for i,v in ipairs(self.changeTypeTb) do
				if v>0 then
					flag = v
					break
				end
			end
		end 
		PlayEffect(audioCfg.mouseClick)
		local function closeCallBack()
			self:refreshTopPropNum()
		end
		if flag>0 then

			require "luascript/script/game/scene/gamedialog/purifying/purifyingCheckSave"
			local smallDialog=purifyingCheckSave:new(self,true,closeCallBack)
			smallDialog:init(self.layerNum+1,self.parent,getlocal("dialog_title_prompt"))
		else
			-- if self.changeTypeLb then
			-- 	for k,v in pairs(self.changeTypeLb) do
			-- 		v:removeFromParentAndCleanup(true)
			-- 	end
			   
			-- end
			-- self.changeTypeLb=nil
			self.changeTypeTb=nil
			-- if self.gsAddLb then
			-- 	self.gsAddLb:removeFromParentAndCleanup(true)
			-- end
			-- self.gsAddLb=nil

			self:refreshType()

			require "luascript/script/game/scene/gamedialog/purifying/begingPurifyingDialog"
			local td=begingPurifyingDialog:new(self,self.data,"p"..self.partID,"t"..self.tankID,closeCallBack)
			local tbArr={}
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("begin_purifying"),true,self.layerNum+1)
			sceneGame:addChild(dialog,self.layerNum+1)
		end
	end
	local autoPurifyingItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnAutoPurifyingCallback,nil,getlocal("privilege_1"),25)
	autoPurifyingItem:setScale(0.85)
	self.autoPurifyingItem=autoPurifyingItem
	local autoPurifyingMenu=CCMenu:createWithItem(autoPurifyingItem)
	autoPurifyingMenu:setPosition(ccp(G_VisibleSizeWidth/2 - 200,155+btnDiffY))
	autoPurifyingMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(autoPurifyingMenu)

	local function bsClick(hd,fn,idx)
	end

	local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),bsClick)
	local backDiffY = 360
	if G_isIphoneX() == true then
		backDiffY = 420
		backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth,246))
	elseif G_isIphone5()==true then
		backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth,246))
	else
		backDiffY = 307
		backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth,196))
	end
	backSprie:setAnchorPoint(ccp(0.5,1))
	backSprie:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-backDiffY))
	backSprie:setOpacity(0)
	self.bgLayer:addChild(backSprie)

	local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_content_bg.png",CCRect(132,45,1,1),function()end)
	if G_isIphone5()==true or G_isIphoneX() == true then
		leftBg:setContentSize(CCSizeMake(leftBg:getContentSize().width,backSprie:getContentSize().height))
	else
		leftBg:setContentSize(CCSizeMake(leftBg:getContentSize().width,backSprie:getContentSize().height-20))
	end
	leftBg:setAnchorPoint(ccp(0.5,0.5))
	leftBg:setPosition(ccp(backSprie:getContentSize().width/4-10,backSprie:getContentSize().height/2))
	backSprie:addChild(leftBg)

	local directSp = CCSprite:createWithSpriteFrameName("acc_right_director.png")
	directSp:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2))
	backSprie:addChild(directSp)

	local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("acc_content_bg.png",CCRect(132,45,1,1),function()end)
	if G_isIphone5()==true or G_isIphoneX() == true then
		rightBg:setContentSize(CCSizeMake(rightBg:getContentSize().width,backSprie:getContentSize().height))
	else
		rightBg:setContentSize(CCSizeMake(rightBg:getContentSize().width,backSprie:getContentSize().height-20))
	end
	rightBg:setAnchorPoint(ccp(0.5,0.5))
	rightBg:setPosition(ccp(backSprie:getContentSize().width*3/4+10,backSprie:getContentSize().height/2))
	backSprie:addChild(rightBg)

	local succinct = self.data:getSuccinct()
	local fontSize = 18
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 16
	end

	local oldValueStr = GetTTFLabelWrap(getlocal("accessory_purify_old_value"),fontSize,CCSizeMake(leftBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	oldValueStr:setAnchorPoint(ccp(0.5,0.5))
	oldValueStr:setPosition(ccp(leftBg:getContentSize().width/2,leftBg:getContentSize().height-22))
	leftBg:addChild(oldValueStr)

	local newValueStr = GetTTFLabelWrap(getlocal("accessory_purify_new_value"),fontSize,CCSizeMake(leftBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	newValueStr:setAnchorPoint(ccp(0.5,0.5))
	newValueStr:setPosition(ccp(rightBg:getContentSize().width/2,rightBg:getContentSize().height-22))
	rightBg:addChild(newValueStr)

	local fontPosX = 15
	local fontPosY = leftBg:getContentSize().height-45
	local diffY = 30
	local maxFontWidth = 100
	if G_isIphone5()==true or G_isIphoneX() == true then
		fontPosY = fontPosY - 25
		diffY = 35
	else
		fontPosY = fontPosY - 15
		diffY = 25
	end

	local gsStr = math.ceil((succinct[1]+succinct[2])*800+(succinct[3]+succinct[4])*20)
	local gsLb1=GetTTFLabelWrap(getlocal("purifying_gsAdd",{gsStr}),fontSize,CCSizeMake(leftBg:getContentSize().width-fontPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	gsLb1:setAnchorPoint(ccp(0,0.5))
	gsLb1:setPosition(fontPosX,fontPosY)
	leftBg:addChild(gsLb1)
	self.gsLb1=gsLb1

	local gsLb2=GetTTFLabelWrap(getlocal("purifying_gsAdd",{0}),fontSize,CCSizeMake(rightBg:getContentSize().width-fontPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	gsLb2:setAnchorPoint(ccp(0,0.5))
	gsLb2:setPosition(fontPosX,fontPosY)
	rightBg:addChild(gsLb2)
	self.gsLb2=gsLb2

	fontPosY = fontPosY - diffY

	self.attributeTb={} -- 原属性
	self.attributeTbNew={} -- 新属性
	self.attMaxTb = {} -- 属性上限

	-- 品质
	local quality = self.data:getConfigData("quality")

	local arrStr1=succinct[1]*100 .. "%%"
	local attribute1 = GetTTFLabelWrap(getlocal("purifying_attribute1",{arrStr1}),fontSize,CCSizeMake(leftBg:getContentSize().width-fontPosX-maxFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attribute1:setAnchorPoint(ccp(0,0.5))
	attribute1:setPosition(fontPosX,fontPosY)
	leftBg:addChild(attribute1)
	self.attributeTb[1]=attribute1

	local maxStr1 = succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100
	if quality==3 then
		maxStr1 = maxStr1/2
	end
	maxStr1 = "/ ".. maxStr1 .. "%"
	local maxFontDiff=0
	if G_getCurChoseLanguage()=="ar" then
		maxFontDiff = 17
	end
	local maxLb1 = GetTTFLabelWrap(maxStr1,fontSize,CCSizeMake(maxFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	maxLb1:setAnchorPoint(ccp(0,0.5))
	maxLb1:setPosition(attribute1:getPositionX()+attribute1:getContentSize().width-maxFontDiff,fontPosY)
	leftBg:addChild(maxLb1)
	self.attMaxTb[1]=maxLb1

	local attribute1New = GetTTFLabelWrap(getlocal("purifying_attribute1",{0}),fontSize,CCSizeMake(rightBg:getContentSize().width-fontPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attribute1New:setAnchorPoint(ccp(0,0.5))
	attribute1New:setPosition(fontPosX,fontPosY)
	rightBg:addChild(attribute1New)
	self.attributeTbNew[1]=attribute1New

	fontPosY = fontPosY - diffY

	local attribute3 = GetTTFLabelWrap(getlocal("purifying_attribute3",{succinct[3]}),fontSize,CCSizeMake(leftBg:getContentSize().width-fontPosX-maxFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attribute3:setAnchorPoint(ccp(0,0.5))
	attribute3:setPosition(fontPosX,fontPosY)
	leftBg:addChild(attribute3)
	self.attributeTb[3]=attribute3

	local maxStr3 = succinctCfg.arpArmorLimit[accessoryVoApi:getSuccinct_level()]
	if quality==3 then
		maxStr3 = maxStr3/2
	end
	maxStr3 = "/ ".. maxStr3
	local maxLb3 = GetTTFLabelWrap(maxStr3,fontSize,CCSizeMake(maxFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	maxLb3:setAnchorPoint(ccp(0,0.5))
	maxLb3:setPosition(attribute3:getPositionX()+attribute3:getContentSize().width-maxFontDiff,fontPosY)
	leftBg:addChild(maxLb3)
	self.attMaxTb[3]=maxLb3

	local attribute3New = GetTTFLabelWrap(getlocal("purifying_attribute3",{0}),fontSize,CCSizeMake(rightBg:getContentSize().width-fontPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attribute3New:setAnchorPoint(ccp(0,0.5))
	attribute3New:setPosition(fontPosX,fontPosY)
	rightBg:addChild(attribute3New)
	self.attributeTbNew[3]=attribute3New

	fontPosY = fontPosY - diffY

	local arrStr2=succinct[2]*100 .. "%%"
	local attribute2 = GetTTFLabelWrap(getlocal("purifying_attribute2",{arrStr2}),fontSize,CCSizeMake(leftBg:getContentSize().width-fontPosX-maxFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attribute2:setAnchorPoint(ccp(0,0.5))
	attribute2:setPosition(fontPosX,fontPosY)
	leftBg:addChild(attribute2)
	self.attributeTb[2]=attribute2

	local maxStr2 = succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100 
	if quality==3 then
		maxStr2 = maxStr2/2
	end
	maxStr2 = "/ "..maxStr2 .. "%"
	local maxLb2 = GetTTFLabelWrap(maxStr2,fontSize,CCSizeMake(maxFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	maxLb2:setAnchorPoint(ccp(0,0.5))
	maxLb2:setPosition(attribute2:getPositionX()+attribute2:getContentSize().width-maxFontDiff,fontPosY)
	leftBg:addChild(maxLb2)
	self.attMaxTb[2]=maxLb2

	local attribute2New = GetTTFLabelWrap(getlocal("purifying_attribute2",{0}),fontSize,CCSizeMake(rightBg:getContentSize().width-fontPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attribute2New:setAnchorPoint(ccp(0,0.5))
	attribute2New:setPosition(fontPosX,fontPosY)
	rightBg:addChild(attribute2New)
	self.attributeTbNew[2]=attribute2New

	fontPosY = fontPosY - diffY

	local attribute4 = GetTTFLabelWrap(getlocal("purifying_attribute4",{succinct[4]}),fontSize,CCSizeMake(leftBg:getContentSize().width-fontPosX-maxFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attribute4:setAnchorPoint(ccp(0,0.5))
	attribute4:setPosition(fontPosX,fontPosY)
	leftBg:addChild(attribute4)
	self.attributeTb[4]=attribute4

	local maxStr4 = succinctCfg.arpArmorLimit[accessoryVoApi:getSuccinct_level()]
	if quality==3 then
		maxStr4 = maxStr4/2
	end
	maxStr4 = "/ "..maxStr4
	local maxLb4 = GetTTFLabelWrap(maxStr4,fontSize,CCSizeMake(maxFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	maxLb4:setAnchorPoint(ccp(0,0.5))
	maxLb4:setPosition(attribute4:getPositionX()+attribute4:getContentSize().width-maxFontDiff,fontPosY)
	leftBg:addChild(maxLb4)
	self.attMaxTb[4]=maxLb4

	local attribute4New = GetTTFLabelWrap(getlocal("purifying_attribute4",{0}),fontSize,CCSizeMake(rightBg:getContentSize().width-fontPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attribute4New:setAnchorPoint(ccp(0,0.5))
	attribute4New:setPosition(fontPosX,fontPosY)
	rightBg:addChild(attribute4New)
	self.attributeTbNew[4]=attribute4New

	-- 解锁特效
	local bounsAttBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
	-- local bounHeight = 200
	-- local bounDiffY = 20
	-- local iconDiffY = 20
	-- if G_isIphone5()==false and G_isIphoneX() == false then
	-- 	bounHeight = 170
	-- 	bounDiffY = -5
	-- 	iconDiffY = 30
	-- end
	local bounHeight = 170
	local bounDiffY = 5
	local iconDiffY = 30
	if G_isIphone5()==false and G_isIphoneX() == false then
		bounHeight = 120
		bounDiffY = -5
		iconDiffY = 20
	end
	bounsAttBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,bounHeight))
	bounsAttBg:setAnchorPoint(ccp(0.5,1))
	bounsAttBg:setPosition(ccp(G_VisibleSizeWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height-bounDiffY))
	self.bgLayer:addChild(bounsAttBg) 

	local function touchSp()
		PlayEffect(audioCfg.mouseClick)
		require "luascript/script/game/scene/gamedialog/accessory/new/purifyingSmallUpdateDialogNew"
		local smallDialog=purifyingSmallUpdateDialogNew:new(self.data)
		smallDialog:init(self.layerNum+1,self.parent,getlocal("accessory_purify_engineer"))
	end
	local engineerSp = LuaCCSprite:createWithSpriteFrameName("accessoryPurifyEngineer.png",touchSp)
	engineerSp:setTouchPriority(-(self.layerNum-1)*20-4)
	local engineerScale = 1
	if G_isIphone5()==false and G_isIphoneX() == false then
		engineerScale = 0.5
	end
	engineerSp:setScale(engineerScale)
	engineerSp:setPosition(80,bounsAttBg:getContentSize().height/2+iconDiffY)
	bounsAttBg:addChild(engineerSp)

	local lvLb = GetTTFLabelWrap(getlocal("purifying_engineer_level",{accessoryVoApi:getSuccinct_level()}),fontSize,CCSizeMake(engineerSp:getContentSize().width+15,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	lvLb:setAnchorPoint(ccp(0.5,1))
	lvLb:setPosition(ccp(engineerSp:getPositionX(),engineerSp:getPositionY()-engineerSp:getContentSize().height*engineerScale/2-5))
	bounsAttBg:addChild(lvLb)
	self.lvLb=lvLb

	local pointPosX = engineerSp:getPositionX()+engineerSp:getContentSize().width*engineerScale/2+65

	local function showPointDesc()
		accessoryVoApi:showPurifyBuffSmallDialog(self.layerNum+1,self.data)
	end
	local pointBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(5, 5, 1, 1),showPointDesc)
	pointBg:setContentSize(CCSizeMake(bounsAttBg:getContentSize().width-engineerSp:getPositionX()*2,100))
	pointBg:setAnchorPoint(ccp(0,0.5))
	pointBg:setPosition(ccp(pointPosX,bounsAttBg:getContentSize().height/2))
	pointBg:setTouchPriority(-(self.layerNum-1)*20-4)
	pointBg:setOpacity(0)
	bounsAttBg:addChild(pointBg)

	if acPjjlVoApi:checkIsActiveStatus() then
		local acPjjlBg = G_addSp(bounsAttBg, ccp(G_getW(bounsAttBg)/2,-5), "ac_pjjl_textBg.png", {anchorCcp=ccp(0.5,1)})
		local descStr = getlocal("ac_pjjl_accessoryDesc",{acPjjlVoApi:getUpTotalNum(),acPjjlVoApi:getUpTotalNum()-acPjjlVoApi:getUpLeftNum(),acPjjlVoApi:getUpTotalNum()})
		self.acPjjlDescLb = G_addWrapLb(acPjjlBg, ccp(G_getW(acPjjlBg)/2, G_getH(acPjjlBg)/2), descStr, G_getLS(20,16), 450, {anchorCcp=ccp(0.5,0.5), childNum=2, lbTypeV="center"})
		G_addInfoBtn(acPjjlBg, self.layerNum, ccp(45, G_getH(acPjjlBg)/2), 4, "ac_pjjl_tab1_info", {paramTb = {}, anchorCcp = ccp(0.5, 0.5)})
		local function gotoHandler()
			G_closeAllCommonDialog()
			activityVoApi:showAcitveMainDialog(3, "pjjl")
		end
		G_addSp(acPjjlBg, ccp(G_getW(acPjjlBg)-45,G_getH(acPjjlBg)/2), "newUI_goto.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=6,callFun=gotoHandler})
	end

	local desType = self.data.type
	local refineId = accessoryCfg.aCfg[desType].refineId
	local bounsAtt = succinctCfg.bounsAtt[refineId]
	self.bounsAtt=bounsAtt
	local pointFlag={0,0,0,0}
	self.pointSpTb={}
	pointPosX = 0
	local pointIconPicTb = {"skill_111.png","skill_110.png","attributeArmor.png","attributeARP.png"}
	for i=1,4 do
		local attIndex
		if(i==1)then
			attIndex=2
		elseif(i==2)then
			attIndex=1
		else
			attIndex=i
		end
		for k,v in pairs(bounsAtt[i][1]) do
			if succinct[attIndex]>=v then
				pointFlag[i]=1
			end
		end

		local pointSp = CCSprite:createWithSpriteFrameName(pointIconPicTb[i])
		if pointFlag[i]==1 then
		else
			pointSp:setColor(ccc3(86,86,86))
		end
		pointSp:setAnchorPoint(ccp(0,0.5))
		pointSp:setPosition(pointPosX,pointBg:getContentSize().height/2)
		pointSp:setScale(0.7)
		pointBg:addChild(pointSp)
		self.pointSpTb[i]=pointSp

		pointPosX = pointPosX + pointSp:getContentSize().width*0.7 + 30
	end

	local function touch1(object,name,tag)   
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		if tag==self.flag+100 then
			return
		else
			PlayEffect(audioCfg.mouseClick)
			if self.flag==1 then
				self.typeSp1:initWithSpriteFrameName("LegionCheckBtnUn.png")
			elseif self.flag==2 then
				self.typeSp2:initWithSpriteFrameName("LegionCheckBtnUn.png")
			else
				self.typeSp3:initWithSpriteFrameName("LegionCheckBtnUn.png")
			end
			self.flag=tag-100
			if self.flag==1 then
				self.typeSp1:initWithSpriteFrameName("LegionCheckBtn.png")
			elseif self.flag==2 then
				self.typeSp2:initWithSpriteFrameName("LegionCheckBtn.png")
			else
				self.typeSp3:initWithSpriteFrameName("LegionCheckBtn.png")
			end
			self:refreshConsume()
		end
	end
	for i=1,3 do
		local typeSp1=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",touch1)
		typeSp1:setTag(i+100)
		typeSp1:setTouchPriority(-(self.layerNum-1)*20-4)
		typeSp1:setPosition(100+(i-1)*180,260)
		self.bgLayer:addChild(typeSp1,2)
		local str
		if i==1 then
			str = getlocal("purifying_common")
		elseif i==2 then
			str = getlocal("purifying_expert")
		else
			str = getlocal("purifying_master")
		end
		local typeLb1 = GetTTFLabel(str,25)
		typeLb1:setPosition(ccp(140+(i-1)*180,typeSp1:getPositionY()))
		typeLb1:setAnchorPoint(ccp(0,0.5))
		typeLb1:setColor(ccc3(140,221,255))
		self.bgLayer:addChild(typeLb1)
		if i==1 then
			self.typeSp1=typeSp1
			self.typeLb1 = typeLb1
		elseif i==2 then
			self.typeSp2=typeSp1
			self.typeLb2 = typeLb1
		else
			self.typeSp3=typeSp1
			self.typeLb3 = typeLb1
		end
	end
	self.partIDTb={}
	self.partIDTb[1]=self.typeSp2:getPosition()
	self.partIDTb[2]=self.typeSp3:getPosition()
	self.typeSp1:initWithSpriteFrameName("LegionCheckBtn.png")
	local level = accessoryVoApi:getSuccinct_level()
	if level < succinctCfg.privilege_2 then

		self.typeSp1:setVisible(false)
		self.typeSp1:setTouchPriority(-(self.layerNum-1)*20-0);
		self.typeLb1:setVisible(false)

		self.typeSp2:setVisible(false)
		self.typeSp2:setTouchPriority(-(self.layerNum-1)*20-0);
		self.typeLb2:setVisible(false)

		self.typeSp3:setVisible(false)
		self.typeSp3:setTouchPriority(-(self.layerNum-1)*20-0);
		self.typeLb3:setVisible(false)
	elseif level < succinctCfg.privilege_4 then

		self.typeSp1:setPositionX(G_VisibleSizeWidth/3)
		self.typeLb1:setPositionX(G_VisibleSizeWidth/3+40)
		self.typeSp2:setPositionX(G_VisibleSizeWidth*2/3)
		self.typeLb2:setPositionX(G_VisibleSizeWidth*2/3+40)

		self.typeSp3:setVisible(false)
		self.typeSp3:setPositionX(999333)
		self.typeSp3:setTouchPriority(-(self.layerNum-1)*20-0);
		self.typeLb3:setVisible(false)
	else
	end
	-- if level<succinctCfg.privilege_1 then
	-- 	self.autoPurifyingItem:setEnabled(false)
	-- end
end

function accessoryEquipDialogTabPurify:refreshConsume()
	local key,num = self:getConsumeKeyAndNum()
	if self.consumeLb and self.consumeSp then
		if key=="r4" then
			local numStr = FormatNumber(num)
			local consumeStr = getlocal("activity_tankjianianhua_Consume")  .. numStr
			self.consumeLb:setString(consumeStr)
			self.consumeSp:initWithSpriteFrameName("resource_r4.png")
			self.consumeSp:setScale(1)
			self.consumeSp:setAnchorPoint(ccp(0,0.5))
			self.consumeSp:setPosition(ccp(self.consumeLb:getContentSize().width+5,self.consumeLb:getContentSize().height/2))
			self.consumeSp:setVisible(true)
			local r4 = playerVoApi:getR4()
			if num>r4 then
				self.consumeLb:setColor(G_ColorRed)
			else
				self.consumeLb:setColor(G_ColorWhite)
			end
		elseif key=="p8" then
			local succ_at = accessoryVoApi:getSucc_at()
			if G_isToday(succ_at)==false then
				num=getlocal("daily_lotto_tip_2")
				self.consumeLb:setColor(G_ColorWhite)
			else
				local shopProps = accessoryVoApi:getShopPropNum()
				if num>shopProps.p8 then
					self.consumeLb:setColor(G_ColorRed)
				else
					self.consumeLb:setColor(G_ColorWhite)
				end
			end
			local numStr = num
			if type(num)=="number" then
				numStr = FormatNumber(numStr)
			end

			local consumeStr = getlocal("activity_tankjianianhua_Consume")  .. numStr
			self.consumeLb:setString(consumeStr)
			self.consumeSp:initWithSpriteFrameName("accessoryP8_1.png")
			self.consumeSp:setScale(0.3)
			self.consumeSp:setAnchorPoint(ccp(0,0.5))
			self.consumeSp:setPosition(ccp(self.consumeLb:getContentSize().width+5,self.consumeLb:getContentSize().height/2))
			if G_isToday(succ_at)==false then
				self.consumeSp:setVisible(false)
			else
				self.consumeSp:setVisible(true)
			end
		elseif key=="p9" then
			local succ_at = accessoryVoApi:getSucc_at()
			if G_isToday(succ_at)==false then
				num=getlocal("daily_lotto_tip_2")
				self.consumeLb:setColor(G_ColorWhite)
			else
				local shopProps = accessoryVoApi:getShopPropNum()
				if num>shopProps.p9 then
					self.consumeLb:setColor(G_ColorRed)
				else
					self.consumeLb:setColor(G_ColorWhite)
				end
			end
			local numStr = num
			if type(num)=="number" then
				numStr = FormatNumber(numStr)
			end
			local consumeStr = getlocal("activity_tankjianianhua_Consume")  .. numStr
			self.consumeLb:setString(consumeStr)
			self.consumeSp:initWithSpriteFrameName("accessoryP9_1.png")
			self.consumeSp:setScale(0.3)
			self.consumeSp:setAnchorPoint(ccp(0,0.5))
			self.consumeSp:setPosition(ccp(self.consumeLb:getContentSize().width+5,self.consumeLb:getContentSize().height/2))
			if G_isToday(succ_at)==false then
				self.consumeSp:setVisible(false)
			else
				self.consumeSp:setVisible(true)
			end
		elseif key=="p10" then
			local succ_at = accessoryVoApi:getSucc_at()
			if G_isToday(succ_at)==false then
				num=getlocal("daily_lotto_tip_2")
				self.consumeLb:setColor(G_ColorWhite)
			else
				local shopProps = accessoryVoApi:getShopPropNum()
				if num>shopProps.p10 then
					self.consumeLb:setColor(G_ColorRed)
				else
					self.consumeLb:setColor(G_ColorWhite)
				end
			end
			local numStr = num
			if type(num)=="number" then
				numStr = FormatNumber(numStr)
			end
			local consumeStr = getlocal("activity_tankjianianhua_Consume")  .. numStr
			self.consumeLb:setString(consumeStr)
			self.consumeSp:initWithSpriteFrameName("accessoryP10_1.png")
			self.consumeSp:setScale(0.3)
			self.consumeSp:setAnchorPoint(ccp(0,0.5))
			self.consumeSp:setPosition(ccp(self.consumeLb:getContentSize().width+5,self.consumeLb:getContentSize().height/2))
			if G_isToday(succ_at)==false then
				self.consumeSp:setVisible(false)
			else
				self.consumeSp:setVisible(true)
			end
		elseif key=="gems" then
			local numStr = FormatNumber(num)
			local consumeStr = getlocal("activity_tankjianianhua_Consume")  .. numStr
			self.consumeLb:setString(consumeStr)
			self.consumeSp:initWithSpriteFrameName("IconGold.png")
			self.consumeSp:setScale(1)
			self.consumeSp:setAnchorPoint(ccp(0,0.5))
			self.consumeSp:setPosition(ccp(self.consumeLb:getContentSize().width+5,self.consumeLb:getContentSize().height/2))
			self.consumeSp:setVisible(true)
			if playerVoApi:getGems()<num then
				self.consumeLb:setColor(G_ColorRed)
			else
				self.consumeLb:setColor(G_ColorYellow)
			end 
		end

		--刷新精炼次数显示
		if base.harmonyversion == 1 and self.timesLimit then
			local usedTimes = accessoryVoApi:getSuccinct_nums(self.flag)
		    local maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.flag)
		    local lastTimes = 0
		    if maxTimes > usedTimes then
		    	lastTimes = maxTimes - usedTimes
		    end
		    local str
			if self.flag==1 then
				str = getlocal("purifying_common")
			elseif self.flag==2 then
				str = getlocal("purifying_expert")
			else
				str = getlocal("purifying_master")
			end
			self.timesLimit:setString(getlocal("purifying_limitCurrent",{str,lastTimes}))
			self:refreshTimesAddBtn()
			if lastTimes == 0 then
				self.timesLimit:setColor(G_ColorRed)
			else
				self.timesLimit:setColor(G_ColorWhite)
			end
		end		
	end
end

function accessoryEquipDialogTabPurify:refreshTimesAddBtn()
	if self.timesAddBtn then
		self.timesAddBtn:setPosition(self.timesLimit:getPositionX()+self.timesLimit:getContentSize().width/2 + 10,self.timesLimit:getPositionY())
		if accessoryVoApi:getPurifyAddTimesProp(self.flag) == nil then
			self.timesAddBtn:setVisible(false)
		else
			self.timesAddBtn:setVisible(true)
		end
	end
end

function accessoryEquipDialogTabPurify:refresh()
    if self==nil or self.bgLayer==nil then
        do return end
    end
    if self.lvLb then
	    self.lvLb:setString(getlocal("purifying_engineer_level",{accessoryVoApi:getSuccinct_level()}))
    end
	local exp
	-- if accessoryVoApi:getSuccinct_level()==succinctCfg.engineerLvLimit then
	--	 exp=succinctCfg.engineerExp[succinctCfg.engineerLvLimit]
	-- else
		exp=succinctCfg.engineerExp[accessoryVoApi:getSuccinct_level()+1]
	-- end
	local subLevel
	 if  accessoryVoApi:getSuccinct_level()==1 then
		subLevel=0
	else
		subLevel=succinctCfg.engineerExp[accessoryVoApi:getSuccinct_level()]
	 end
	-- self.exLb:setString(getlocal("purifying_engineer_experience",{accessoryVoApi:getSuccinct_exp()-subLevel,exp-subLevel}))

	local quality = self.data:getConfigData("quality")
	if self.attMaxTb then
		for k,v in pairs(self.attMaxTb)do
			local maxStr
			if k<3 then
				maxStr = succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100
				if quality==3 then
					maxStr = maxStr/2
				end
				maxStr = "/ "..maxStr.."%"
			else
				maxStr = succinctCfg.arpArmorLimit[accessoryVoApi:getSuccinct_level()]
				if quality==3 then
					maxStr = maxStr/2
				end
				maxStr = "/ "..maxStr
			end
			v:setString(maxStr)
		end
	end

	-- if self.lifePercent then
	-- 	self.lifePercent:setString(succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100/2 .. "%")
	-- else
	-- 	self.lifeLb:setString(getlocal("engineer_experience1_limit",{succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100 .. "%%"}))
	-- end
	
	-- if self.proPercent then
	-- 	self.proPercent:setString(/2)
	-- else
	-- 	self.proLb:setString(getlocal("engineer_experience2_limit",{succinctCfg.arpArmorLimit[accessoryVoApi:getSuccinct_level()]}))
	-- end

	-- 类型
	local level = accessoryVoApi:getSuccinct_level()
	if level < succinctCfg.privilege_2 then
	elseif level < succinctCfg.privilege_4 then

		self.typeSp1:setVisible(true)
		self.typeSp1:setTouchPriority(-(self.layerNum-1)*20-4);
		self.typeLb1:setVisible(true)

		self.typeSp1:setPositionX(G_VisibleSizeWidth/3)
		self.typeLb1:setPositionX(G_VisibleSizeWidth/3+40)

		self.typeSp2:setVisible(true)
		self.typeSp2:setTouchPriority(-(self.layerNum-1)*20-4);
		self.typeLb2:setVisible(true)

		self.typeSp2:setPositionX(G_VisibleSizeWidth*2/3)
		self.typeLb2:setPositionX(G_VisibleSizeWidth*2/3+40)
	else
		
		self.typeSp1:setVisible(true)
		self.typeSp1:setTouchPriority(-(self.layerNum-1)*20-4);
		self.typeLb1:setVisible(true)

		self.typeSp1:setPositionX(100+(1-1)*180)
		self.typeLb1:setPositionX(140+(1-1)*180)

		self.typeSp2:setVisible(true)
		self.typeSp2:setTouchPriority(-(self.layerNum-1)*20-4);
		self.typeLb2:setVisible(true)

		self.typeSp2:setPositionX(100+(2-1)*180)
		self.typeLb2:setPositionX(140+(2-1)*180)

		self.typeSp3:setVisible(true)
		self.typeSp3:setTouchPriority(-(self.layerNum-1)*20-4);
		self.typeLb3:setVisible(true)

		self.typeSp3:setPositionX(100+(3-1)*180)
		self.typeLb3:setPositionX(140+(3-1)*180)
	end

	-- if level>=succinctCfg.privilege_1 then
	-- 	self.autoPurifyingItem:setEnabled(true)
	-- end

	--刷新精炼次数显示
	if base.harmonyversion == 1 and self.timesLimit then
		local usedTimes = accessoryVoApi:getSuccinct_nums(self.flag)
	    local maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.flag)
	    local lastTimes = 0
	    if maxTimes > usedTimes then
	    	lastTimes = maxTimes - usedTimes
	    end
	    local str
		if self.flag==1 then
			str = getlocal("purifying_common")
		elseif self.flag==2 then
			str = getlocal("purifying_expert")
		else
			str = getlocal("purifying_master")
		end
		self.timesLimit:setString(getlocal("purifying_limitCurrent",{str,lastTimes}))
		self:refreshTimesAddBtn()
		if lastTimes == 0 then
			self.timesLimit:setColor(G_ColorRed)
		else
			self.timesLimit:setColor(G_ColorWhite)
		end
	end
end 

function accessoryEquipDialogTabPurify:refreshType()
	-- 原属性
	local succinct = self.data:getSuccinct()
	for k,v in pairs(self.attributeTb) do
		local str 
		if k==1 or k==2 then
			str = succinct[k]*100 .."%%"
		else
			str = succinct[k]
		end
		v:setString(getlocal("purifying_attribute" .. k,{str}))
	end
	local gsStr = math.ceil((succinct[1]+succinct[2])*800+(succinct[3]+succinct[4])*20)
	self.gsLb1:setString(getlocal("purifying_gsAdd",{gsStr}))

	-- 新属性
	for k,v in pairs(self.attributeTbNew) do
		v:setString(getlocal("purifying_attribute" .. k,{0}))
		v:setColor(G_ColorWhite)
	end
	self.gsLb2:setString(getlocal("purifying_gsAdd",{0}))
	self.gsLb2:setColor(G_ColorWhite)

	local pointFlag={0,0,0,0}
	for k,v in pairs(self.bounsAtt[1][1]) do
		if succinct[2]>=v then
			pointFlag[1]=1
		end
	end
	for k,v in pairs(self.bounsAtt[2][1]) do
		if succinct[1]>=v then
			pointFlag[2]=1
		end
	end
	for k,v in pairs(self.bounsAtt[3][1]) do
		if succinct[3]>=v then
			pointFlag[3]=1
		end
	end
	for k,v in pairs(self.bounsAtt[4][1]) do
		if succinct[4]>=v then
			pointFlag[4]=1
		end
	end
	for k,v in pairs(pointFlag) do
		if v == 1 then
			self.pointSpTb[k]:setColor(G_ColorWhite)
		else
			self.pointSpTb[k]:setColor(ccc3(86,86,86))
		end
	end
end 

function accessoryEquipDialogTabPurify:getConsumeKeyAndNum()
	local award = self:getConsume()
	local level = accessoryVoApi:getSuccinct_level()
	local num=0
	if award.key=="r4" then
		if level < succinctCfg.privilege_5 then
			num=award.num
		elseif level < succinctCfg.privilege_10 then
			num=award.num*0.9
		else
			num=award.num*0.8
		end
		--精炼消耗石油降低x%（消耗类）
        local addNum=G_addBuff("b28") or 0
        num=num*(1-addNum)
	elseif award.key=="p8" then	   
		if level < succinctCfg.privilege_7 then
			num=award.num
		elseif level < succinctCfg.privilege_11 then
			num=award.num*0.9
		else
			num=award.num*0.8
		end
	elseif award.key=="p9" then
		if level < succinctCfg.privilege_7 then
			num=award.num
		elseif level < succinctCfg.privilege_11 then
			num=award.num*0.9
		else
			num=award.num*0.8
		end
	elseif award.key=="p10" then	   
	   if level < succinctCfg.privilege_7 then
			num=award.num
		elseif level < succinctCfg.privilege_11 then
			num=award.num*0.9
		else
			num=award.num*0.8
		end
	elseif award.key=="gems" then
	   if level < succinctCfg.privilege_8 then
			num=award.num
		else
			num=award.num*0.9
		end
	end
	return award.key,num
end

function accessoryEquipDialogTabPurify:getConsume()
	local priceTb = succinctCfg.price[self.partID]
	local price = priceTb[self.flag]
	local award = FormatItem(price)
	return award[1]
end

function accessoryEquipDialogTabPurify:save()
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then 
			if sData.data==nil then 
				return
			end
			if sData.data.accessory then
				-- if self.changeTypeLb then
				-- 	for k,v in pairs(self.changeTypeLb) do
				-- 		v:removeFromParentAndCleanup(true)
				-- 	end
				-- 	self.changeTypeLb=nil
					self.changeTypeTb=nil
				-- end
				-- if self.gsAddLb then
				-- 	self.gsAddLb:removeFromParentAndCleanup(true)
				-- 	self.gsAddLb=nil
				-- end
				accessoryVoApi:updateSuccinctData(sData.data.accessory)
				self:refresh()
				self:refreshType()
				self.saveItem:setEnabled(false)
			end
		end
	end
	if self.changeTypeTb==nil then
		self.changeTypeTb = {0,0,0,0}
	end
	local gsAdd = G_keepNumber((self.changeTypeTb[1]+self.changeTypeTb[2])*800 + (self.changeTypeTb[3]+self.changeTypeTb[4])*20,1)
	if gsAdd<0 then
		require "luascript/script/game/scene/gamedialog/purifying/purifyingCheckSave"
		local smallDialog=purifyingCheckSave:new(self)
		smallDialog:init(self.layerNum+1,self,getlocal("dialog_title_prompt"),getlocal("purifying_gsAdd_sub"),callback)
	else
		socketHelper:accessoryPurifyingSave(1,callback)
	end	   
end

function accessoryEquipDialogTabPurify:purify()
	if base.harmonyversion == 1 then
		local usedTimes = accessoryVoApi:getSuccinct_nums(self.flag)
	    local maxTimes = accessoryVoApi:getPurifyTimesByFlag(self.flag)
	    if usedTimes >= maxTimes then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_limitMax"),30)
			return
	    end
    end

	local key,num = self:getConsumeKeyAndNum()
	if key=="r4" then
		local r4 = playerVoApi:getR4()
		if num>r4 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourcelimit"),30)
			return
		end
	elseif key=="p8" then
		local succ_at = accessoryVoApi:getSucc_at()
		if G_isToday(succ_at)==false then
		else
			local shopProps = accessoryVoApi:getShopPropNum()
			if num>shopProps.p8 then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
				return
			end 
			local propNum = {shopProps.p8-num,shopProps.p9,shopProps.p10}
			accessoryVoApi:setShopPropNum(propNum)
		end
	elseif key=="p9" then
		local succ_at = accessoryVoApi:getSucc_at()
		if G_isToday(succ_at)==false then
		else
			local shopProps = accessoryVoApi:getShopPropNum()
			if num>shopProps.p9 then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
				return
			end
			local propNum = {shopProps.p8,shopProps.p9-num,shopProps.p10}
			accessoryVoApi:setShopPropNum(propNum) 
		end			
	elseif key=="p10" then
		local succ_at = accessoryVoApi:getSucc_at()
		if G_isToday(succ_at)==false then
		else
			local shopProps = accessoryVoApi:getShopPropNum()
			if num>shopProps.p10 then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_crystal_notenough"),30)
				return
			end 
			local propNum = {shopProps.p8,shopProps.p9,shopProps.p10-num}
			accessoryVoApi:setShopPropNum(propNum) 
		end
	elseif key=="gems" then
		if playerVoApi:getGems()<num then
			GemsNotEnoughDialog(nil,nil,num-playerVoApi:getGems(),self.layerNum+1,num)
			return
		end 
	end
	-- if self.changeTypeLb then
	-- 	for k,v in pairs(self.changeTypeLb) do
	-- 		v=tolua.cast(v, "CCNode")
	-- 		if v~=nil then
	-- 			v:removeFromParentAndCleanup(true)
	-- 		end
	-- 	end
	-- end
	local function callback(fn,data)
		self.oldLevel = accessoryVoApi:getSuccinct_level()
		local ret,sData = base:checkServerData(data)
		if ret==true then 
			if sData.data==nil then 
			  return
			end

			if sData.data.accessory then
				accessoryVoApi:updateSuccinctData(sData.data.accessory)
				self:refresh()
				self:refreshConsume()
			end
			local succ_at = accessoryVoApi:getSucc_at()
			if G_isToday(succ_at)==false and self.flag==2 then
				accessoryVoApi:setSucc_at(sData.data.ts)
			end
			local level = accessoryVoApi:getSuccinct_level()
			if level~=self.oldLevel then
				 require "luascript/script/game/scene/gamedialog/purifying/purifyingSmallUpdateDialog2"
				local smallDialog=purifyingSmallUpdateDialog2:new(self.oldLevel)
				smallDialog:init(self.layerNum+1,self.parent,getlocal("upgradeBuild"))
			end
			if sData.data.report and sData.data.report[1] then
				self.saveItem:setEnabled(true)
				local oldTb = sData.data.report[1][1]
				local newTb = sData.data.report[1][2]
				self.changeTypeTb = {0,0,0,0}
				self.changeTypeLb = {}
				for k,v in pairs(newTb) do
					self.changeTypeTb[k]=v-oldTb[k]
					local str
					if k==1 or k==2 then
						str=G_keepNumber(self.changeTypeTb[k],3)*100 .. "%%"
					else
						str=G_keepNumber(self.changeTypeTb[k],1)
					end
					if self.changeTypeTb[k]>=0 then
						str = "+" .. str
					else
						str = str
					end
					if self.attributeTbNew[k] then
						self.attributeTbNew[k]:setString(getlocal("purifying_attribute"..k,{str}))
						if self.changeTypeTb[k]>=0 then
							 self.attributeTbNew[k]:setColor(ccc3(75,226,125))
						else
							 self.attributeTbNew[k]:setColor(ccc3(249,78,65))
						end
					end
					-- local changeLb = GetTTFLabel(str,20)
					-- if self.changeTypeTb[k]>=0 then
					-- 	 changeLb:setColor(G_ColorYellow)
					-- else
					-- 	 changeLb:setColor(G_ColorRed)
					-- end					   
					-- local needWidth = self.attributeTb[k]:getContentSize().width*0.5+10
					-- if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
				 --        needWidth =40
				 --    elseif G_getCurChoseLanguage() =="ar" then
					-- 	needWidth = -80
					-- end
					-- self.attributeTb[k]:addChild(changeLb)
					-- changeLb:setPosition(self.attributeTb[k]:getContentSize().width/2+needWidth,self.attributeTb[k]:getContentSize().height/2)
					-- local scaleBig = CCScaleTo:create(0.5,1.5)
					-- local scaleSmall = CCScaleTo:create(0.5,1)
					-- local seq = CCSequence:createWithTwoActions(scaleBig,scaleSmall)
					-- changeLb:runAction(seq)
					-- self.changeTypeLb[k]=changeLb
				end
				if self.changeTypeTb==nil then
					self.changeTypeTb = {0,0,0,0}
				end
				local gsAdd = G_keepNumber((self.changeTypeTb[1]+self.changeTypeTb[2])*800 + (self.changeTypeTb[3]+self.changeTypeTb[4])*20,1)
				local gsAddStr=gsAdd
				if gsAddStr>=0 then
					gsAddStr="+" .. gsAddStr
				end

				if self.gsLb2 then
					self.gsLb2:setString(getlocal("purifying_gsAdd",{gsAddStr}))
					if gsAdd>=0 then
						self.gsLb2:setColor(ccc3(75,226,125))
					else
						self.gsLb2:setColor(ccc3(249,78,65))
					end
				end

				self:refreshTopPropNum()

				if self.acPjjlDescLb then
					local descStr = getlocal("ac_pjjl_accessoryDesc",{acPjjlVoApi:getUpTotalNum(),acPjjlVoApi:getUpTotalNum()-acPjjlVoApi:getUpLeftNum(),acPjjlVoApi:getUpTotalNum()})
					self.acPjjlDescLb:setString(descStr)
				end
				-- self.gsAddLb = GetTTFLabel(gsAddStr,25)
				-- if gsAdd>=0 then
				-- 	self.gsAddLb:setColor(G_ColorYellow)
				-- else
				-- 	self.gsAddLb:setColor(G_ColorRed)
				-- end 
				-- local needWidth2 = 70
			 --    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
			 --        needWidth2 =0
			 --    elseif G_getCurChoseLanguage() =="ar" then
				-- 	needWidth2 = -140
				-- end					
				-- self.gsAddLb:setAnchorPoint(ccp(0,0.5))
				-- self.gsAddLb:setPosition(ccp(self.gsLb1:getContentSize().width/2+needWidth2,self.gsLb1:getContentSize().height/2))
				-- self.gsLb1:addChild(self.gsAddLb)
				-- local scaleBig = CCScaleTo:create(0.5,1.5)
				-- local scaleSmall = CCScaleTo:create(0.5,1)
				-- local seq = CCSequence:createWithTwoActions(scaleBig,scaleSmall)
				-- self.gsAddLb:runAction(seq)
			end
		end
	end
	socketHelper:accessoryPurifying(1,self.flag,"p"..self.partID,"t"..self.tankID,nil,callback)
end

-- 刷新顶部道具拥有数量
function accessoryEquipDialogTabPurify:refreshTopPropNum()
	local propNum=accessoryVoApi:getShopPropNum()
    local crystalTypeNum = 0
    if(accessoryCfg.unLockPart<5)then
        crystalTypeNum=3
    elseif(accessoryCfg.unLockPart<7)then
        crystalTypeNum=4
    else
        crystalTypeNum=5
    end
    for i=1,crystalTypeNum do
        local lbTag
        local numStr
        if(i==1)then
            numStr=FormatNumber(playerVoApi:getR4())
            lbTag=101
        elseif(i==2)then	
        	numStr=FormatNumber(playerVoApi:getGems())
            lbTag=102
        elseif(i==3)then
            numStr=FormatNumber(propNum["p8"])
            lbTag=108
        elseif(i==4)then
            numStr=FormatNumber(propNum["p9"])
            lbTag=109
        else
            numStr=FormatNumber(propNum["p10"])
            lbTag=110
        end
        print("prop  tag=",lbTag,numStr)
        local rLb
        if self.crystalBg and self.crystalBg:getChildByTag(lbTag) and tolua.cast(self.crystalBg:getChildByTag(lbTag),"CCLabelTTF") then
            rLb =tolua.cast(self.crystalBg:getChildByTag(lbTag),"CCLabelTTF")
        end
    	if rLb then
    		print("set rLb ",numStr)
    		rLb:setString(numStr)
    	end
    end
end

function accessoryEquipDialogTabPurify:close(hasAnim)
	local flag = 0
	if self.changeTypeTb then
		for i,v in ipairs(self.changeTypeTb) do
			if v>0 then
				flag = v
				break
			end
		end
	end
	if flag>0 then
		PlayEffect(audioCfg.mouseClick)
		require "luascript/script/game/scene/gamedialog/purifying/purifyingCheckSave"
		local smallDialog=purifyingCheckSave:new(self)
		smallDialog:init(self.layerNum+1,self.parent,getlocal("dialog_title_prompt"))
	else
		self:purifyingClose()
	end
   
   
end

function accessoryEquipDialogTabPurify:purifyingClose()
	if self.isCloseing==true then
		do return end
	end
	if self.isCloseing==false then
		self.isCloseing=true
	end

	if hasAnim==nil then
		hasAnim=true
	end
	base.allShowedCommonDialog=base.allShowedCommonDialog-1
	for k,v in pairs(base.commonDialogOpened_WeakTb) do
		 if v==self then
			 v=nil
			 base.commonDialogOpened_WeakTb[k]=nil
		 end
	end
	if base.allShowedCommonDialog<0 then
		base.allShowedCommonDialog=0
	end
	if newGuidMgr:isNewGuiding() and (newGuidMgr.curStep==9 or newGuidMgr.curStep==46 or newGuidMgr.curStep==17 or newGuidMgr.curStep==35 or newGuidMgr.curStep==41) then --新手引导
			newGuidMgr:toNextStep()
	end
	local function realClose()
		return self:realClose()
	end
	-- if base.allShowedCommonDialog==0 and storyScene.isShowed==false then
	if base.allShowedCommonDialog==0 and storyScene.isShowed==false and battleScene.isBattleing==false then
				if portScene.clayer~=nil then
					if sceneController.curIndex==0 then
						portScene:setShow()
					elseif sceneController.curIndex==1 then
						mainLandScene:setShow()
					elseif sceneController.curIndex==2 then
						worldScene:setShow()
					end
					mainUI:setShow()
				end
	end
	 base:removeFromNeedRefresh(self) --停止刷新
	local time=0.3
	if newGuidMgr.curStep==16 then
	  time=0;
	end
	local fc= CCCallFunc:create(realClose)
	local moveTo=CCMoveTo:create((hasAnim==true and time or 0),CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
	local acArr=CCArray:create()
	acArr:addObject(moveTo)
	acArr:addObject(fc)
	local seq=CCSequence:create(acArr)
	self.bgLayer:runAction(seq)	
end

function accessoryEquipDialogTabPurify:tick()
	local succ_at=accessoryVoApi:getSucc_at()
	if G_isToday(succ_at)==false and self.flag==2 then
		self:refreshConsume()
	end
	if self.acPjjlDescLb and tolua.cast(self.acPjjlDescLb,"CCLabelTTF") then
		local descStr = getlocal("ac_pjjl_accessoryDesc",{acPjjlVoApi:getUpTotalNum(),acPjjlVoApi:getUpTotalNum()-acPjjlVoApi:getUpLeftNum(),acPjjlVoApi:getUpTotalNum()})
		self.acPjjlDescLb:setString(descStr)
	end
end

function accessoryEquipDialogTabPurify:refreshAccessoryIconInfo()
	self.data=accessoryVoApi:getAccessoryByPart(self.tankID,self.partID)
	if self.data==nil then
		do return end
	end
	if self.rankLb then
		self.rankLb:setString(self.data.rank)
	end
	if self.lvLb1 then
		self.lvLb1:setString(getlocal("fightLevel",{self.data.lv}))
	end
	if(self.techLb)then
		self.techLb:setString(self.data.techLv or 0)
	end
end

function accessoryEquipDialogTabPurify:dispose()
	eventDispatcher:removeEventListener("accessory.data.refresh",self.refreshListener)
	-- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWar2.plist")
	-- CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWar2.pvr.ccz")
	self.data = nil
	self.parent = nil
	self.flag = nil
	self.partID=nil
	self.tankID=nil
	self.lvLb=nil
	self.exLb=nil
	-- self.lifeLb=nil
	-- self.proLb=nil
	self.tv=nil
	-- self.lifePercent=nil
	-- self.proPercent=nil
	-- self.changeTypeLb=nil
	self.changeTypeTb=nil
	-- self.gsAddLb=nil
	self.saveItem=nil
	self.oldLevel=nil
	self.attributeTb=nil
	self.consumeLb=nil
	self.consumeSp=nil
	self.des1=nil
	self.des2=nil
	self.des3=nil
	self.des4=nil
	self.typeSp2=nil
	self.typeSp3=nil
	self.typeSp1=nil
end
