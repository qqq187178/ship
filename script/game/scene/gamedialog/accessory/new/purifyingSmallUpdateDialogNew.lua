purifyingSmallUpdateDialogNew=smallDialog:new()

function purifyingSmallUpdateDialogNew:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=820
    self.dialogWidth=540

    self.parent=nil
    self.data=data
    self.type=0     --是配件还是碎片
    return nc
end

function purifyingSmallUpdateDialogNew:init(layerNum,parent,titleStr)
    local strSize2 = 22
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =25
    end
	self.layerNum=layerNum
    self.parent=parent  
    self.level = accessoryVoApi:getSuccinct_level()
    self.privilegeTb=
    {
        "privilege_1",
        "privilege_2",
        "privilege_3",
        "privilege_4",
        "privilege_5",
        "privilege_6",
        "privilege_7",
        "privilege_8",
        "privilege_9",
        "privilege_10",
        "privilege_11",
    }
    local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()

    local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(size)
    self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);

    if titleStr~=nil then
        self.titleLabel = GetTTFLabel(titleStr, G_t4)
        self.titleLabel:setAnchorPoint(ccp(0.5,0.5))
        self.titleLabel:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 22.5))
        self.titleLabel:setColor(G_ColorWhite)
        dialogBg:addChild(self.titleLabel,2)
    end

    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
	closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
	closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(0,0)
	dialogBg:addChild(self.closeBtn)

	--遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    G_addSp_noPlist(dialogBg, "boatImage/pressedPkg/accessoryNew/accessory_engineerBg.jpg", ccp(self.dialogWidth/2,self.dialogHeight-50), {anchorCcp=ccp(0.5,1), childNum=0})

    local engineerSp = LuaCCSprite:createWithSpriteFrameName("accessoryPurifyEngineer.png",function()end)
    engineerSp:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(engineerSp)
    engineerSp:setPosition(85,size.height - 125)
    engineerSp:setScale(1.2)
    local lbWidth = G_getLS(250, 170)
    local strSize2 = G_getLS(20, 16)
    if self.data==nil then
        do return end
    end
    local quality = self.data:getConfigData("quality")
    local lvLb = GetTTFLabel(getlocal("purifying_engineer_level",{accessoryVoApi:getSuccinct_level()}),strSize2)
    lvLb:setPosition(ccp(lbWidth,engineerSp:getPositionY()+engineerSp:getContentSize().height/2))
    lvLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(lvLb)
    self.lvLb=lvLb
    local exp=succinctCfg.engineerExp[accessoryVoApi:getSuccinct_level()+1]
    local subLevel
    if  accessoryVoApi:getSuccinct_level()==1 then
        subLevel=0
    else
        subLevel=succinctCfg.engineerExp[accessoryVoApi:getSuccinct_level()]
    end
    local exLb = GetTTFLabel(getlocal("purifying_engineer_experience",{accessoryVoApi:getSuccinct_exp()-subLevel,exp-subLevel}),strSize2)
    exLb:setPosition(ccp(lbWidth,lvLb:getPositionY()-35))
    exLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(exLb)
    self.exLb=exLb
    local lifeLb
    if quality==3 then
        lifeLb = GetTTFLabel(getlocal("engineer_experience1_limit",{""}),strSize2)
    else
        lifeLb = GetTTFLabel(getlocal("engineer_experience1_limit",{succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100 .. "%%"}),strSize2)
    end
    lifeLb:setPosition(ccp(lbWidth,exLb:getPositionY()-35))
    lifeLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(lifeLb)
    self.lifeLb=lifeLb

    if quality==3 then
        G_addWrapLb(self.bgLayer, ccp(lbWidth,lifeLb:getPositionY()-35), getlocal("engineer_experience2_limit",{succinctCfg.arpArmorLimit[accessoryVoApi:getSuccinct_level()]/2}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=G_ColorRed})

        local lifePercent = GetTTFLabel(succinctCfg.attLifeLimit[accessoryVoApi:getSuccinct_level()]*100/2 .. "%",strSize2)
        lifePercent:setPosition(ccp(lifeLb:getContentSize().width,lifeLb:getContentSize().height/2))
        lifeLb:addChild(lifePercent)
        lifePercent:setAnchorPoint(ccp(0,0.5))
        lifePercent:setColor(G_ColorRed)
    else
        G_addWrapLb(self.bgLayer, ccp(lbWidth,lifeLb:getPositionY()-35), getlocal("engineer_experience2_limit",{succinctCfg.arpArmorLimit[accessoryVoApi:getSuccinct_level()]}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    end

	local panelLineBg = G_addScale9Sp(dialogBg, ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height/2+10-65), "newUI_bkg6.png", CCRect(14, 14, 2, 2), CCSizeMake(G_getW(self.bgLayer)-20, G_getH(self.bgLayer)-320), {anchorCcp=ccp(0.5,0.5), childNum=0})  

    G_addScale9Sp(panelLineBg, ccp(G_getW(panelLineBg)/2,G_getH(panelLineBg)), "accessoryNew_headerBg.png", CCRect(0, 0, 20, 34), CCSizeMake(G_getW(panelLineBg), 40), {anchorCcp=ccp(0.5,1), childNum=1})  

	local lbWidth = 80
	local lbHeight = dialogBg:getContentSize().height-235

	local privilegeLb = GetTTFLabel(getlocal("dailyTask_sub_title_4"),strSize2)
    privilegeLb:setPosition(ccp(460,lbHeight))
    privilegeLb:setAnchorPoint(ccp(0.5,0.5))
    dialogBg:addChild(privilegeLb)

    local lvLb = GetTTFLabel(getlocal("RankScene_level"),strSize2)
    lvLb:setPosition(ccp(lbWidth,lbHeight))
    lvLb:setAnchorPoint(ccp(0.5,0.5))
    dialogBg:addChild(lvLb)

    local icon1=CCSprite:createWithSpriteFrameName("refiningAtkIcon.png")
    icon1:setAnchorPoint(ccp(0,0.5))
    icon1:setPosition(ccp(lbWidth+90,lbHeight))
    dialogBg:addChild(icon1)
    icon1:setScale(0.6)

    local andLb = GetTTFLabel("&",22/0.6)
    andLb:setPosition(ccp(icon1:getContentSize().width+3,icon1:getContentSize().height/2))
    andLb:setAnchorPoint(ccp(0,0.5))
    icon1:addChild(andLb)

    local icon2=CCSprite:createWithSpriteFrameName("refiningLifeIcon.png")
    icon2:setAnchorPoint(ccp(0,0.5))
    icon2:setPosition(ccp(andLb:getContentSize().width+3,andLb:getContentSize().height/2))
    andLb:addChild(icon2)

    local icon1=CCSprite:createWithSpriteFrameName("refiningPenIcon.png")
    icon1:setAnchorPoint(ccp(0,0.5))
    icon1:setPosition(ccp(lbWidth+210,lbHeight))
    dialogBg:addChild(icon1)
    icon1:setScale(0.6)

    local andLb = GetTTFLabel("&",22/0.6)
    andLb:setPosition(ccp(icon1:getContentSize().width+3,icon1:getContentSize().height/2))
    andLb:setAnchorPoint(ccp(0,0.5))
    icon1:addChild(andLb)

    local icon2=CCSprite:createWithSpriteFrameName("refiningDefIcon.png")
    icon2:setAnchorPoint(ccp(0,0.5))
    icon2:setPosition(ccp(andLb:getContentSize().width+3,andLb:getContentSize().height/2))
    andLb:addChild(icon2)

    self:initTableView()

	local function touchBtn()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local btnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touchBtn,nil,getlocal("confirm"),strSize2)
	btnItem:setAnchorPoint(ccp(0.5,0))
	local Btn=CCMenu:createWithItem(btnItem);
	Btn:setTouchPriority(-(self.layerNum-1)*20-4);
	Btn:setPosition(ccp(dialogBg:getContentSize().width/2,30))
	dialogBg:addChild(Btn)


    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    

end

function purifyingSmallUpdateDialogNew:initTableView()
	local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-370),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,115))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function purifyingSmallUpdateDialogNew:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.level==succinctCfg.engineerLvLimit then
            return self.level+1
        else
            return self.level+2
        end
        
    elseif fn=="tableCellSizeForIndex" then
    	self.cellSize = CCSizeMake(self.bgLayer:getContentSize().width-20,50)
       return  self.cellSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		if idx==0 then
            G_addSp(cell, ccp((self.bgLayer:getContentSize().width-20)/2,self.cellSize.height/2), "accessoryNew_cellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
		end

        local lbWidth = 30 

        local lvStr
        local limitStr1
        local limitStr2
        if idx==0 then
            lvStr=self.level
            limitStr1=succinctCfg.attLifeLimit[self.level]*100 .. "%"
            limitStr2=succinctCfg.arpArmorLimit[self.level]
        else
            lvStr=idx
            limitStr1=succinctCfg.attLifeLimit[idx]*100 .. "%"
            limitStr2=succinctCfg.arpArmorLimit[idx]
        end
        local lvLb = GetTTFLabel(lvStr,20)
	    lvLb:setPosition(ccp(70,self.cellSize.height/2))
	    lvLb:setAnchorPoint(ccp(0.5,0.5))
	    cell:addChild(lvLb,10)


	    local limitLb1 = GetTTFLabel(limitStr1,20)
	    limitLb1:setPosition(ccp(200,self.cellSize.height/2))
	    limitLb1:setAnchorPoint(ccp(0.5,0.5))
	    cell:addChild(limitLb1,10)

	    local limitLb2 = GetTTFLabel(limitStr2,20)
	    limitLb2:setPosition(ccp(318,self.cellSize.height/2))
	    limitLb2:setAnchorPoint(ccp(0.5,0.5))
	    cell:addChild(limitLb2,10)

        local priStr=""
        local comLv
        if idx==0 then
            comLv=self.level
        else
            comLv=idx
        end

        if succinctCfg.privilege_1==comLv then
            priStr=getlocal(self.privilegeTb[1])
        elseif succinctCfg.privilege_2==comLv then
            priStr=getlocal(self.privilegeTb[2])
        elseif succinctCfg.privilege_3==comLv then
            priStr=getlocal(self.privilegeTb[3])
        elseif succinctCfg.privilege_4==comLv then
            priStr=getlocal(self.privilegeTb[4])
        elseif succinctCfg.privilege_5==comLv then
            priStr=getlocal(self.privilegeTb[5])
        elseif succinctCfg.privilege_6==comLv then
            priStr=getlocal(self.privilegeTb[6])
        elseif succinctCfg.privilege_7==comLv then
            priStr=getlocal(self.privilegeTb[7])
        elseif succinctCfg.privilege_8==comLv then
            priStr=getlocal(self.privilegeTb[8])
        elseif succinctCfg.privilege_9==comLv then
            priStr=getlocal(self.privilegeTb[9])
        elseif succinctCfg.privilege_10==comLv then
            priStr=getlocal(self.privilegeTb[10])
        elseif succinctCfg.privilege_11==comLv then
            priStr=getlocal(self.privilegeTb[11])
        end

        local priLb=GetTTFLabelWrap(priStr,G_getLS(20,16),CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    priLb:setPosition(ccp(380,self.cellSize.height/2))
	    priLb:setAnchorPoint(ccp(0,0.5))
	    cell:addChild(priLb,10)

        if idx>self.level then
            lvLb:setColor(G_ColorGray)
            limitLb1:setColor(G_ColorGray)
            limitLb2:setColor(G_ColorGray)
            priLb:setColor(G_ColorGray)           
        end

        local lineSp = G_addScale9Sp(cell, ccp(0,0), "accessoryNew_line.png", CCRect(0, 0, 10, 2), CCSizeMake(G_getW(self.bgLayer)-20, 2), {anchorCcp=ccp(0,0), childNum=1})  

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end

end	

