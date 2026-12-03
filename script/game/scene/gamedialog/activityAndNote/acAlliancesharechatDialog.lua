acAlliancesharechatDialog=smallDialog:new()

function acAlliancesharechatDialog:new(layerNum)
	local nc={}
	setmetatable(nc,self)
	self.__index= self
	self.layerNum=layerNum

    if G_isPressedPkg()==false then
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
	return nc
end

function acAlliancesharechatDialog:init(chatId,playerId,curPro,maxPro,playerName,goldNum,infoTb,isDraw)
	self.bgLayer=CCLayer:create()
	self.isTouch=true
    self.isUseAmi=true
    self.infoTb=infoTb
    self.goldNum=goldNum
    self.dialogLayer=CCLayer:create()

    local function tfun()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            -- return true
        else
            do return end
        end
        self:close()
    end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tfun);
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(touchDialogBg);

	local dialogBg = LuaCCSprite:createWithSpriteFrameName("allianceshare_dialogBkg.png",function()end)
	dialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(dialogBg:getContentSize().width,dialogBg:getContentSize().height)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	-- self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local bkgW=dialogBg:getContentSize().width
	local bkgH=dialogBg:getContentSize().height

	local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=16
    end
    local titleLb=GetTTFLabel(getlocal("ac_allianceshare_lab7",{playerName,goldNum}),cmSize)
    titleLb:setAnchorPoint(ccp(0.5, 1))
    titleLb:setColor(G_ColorYellow)
    titleLb:setPosition(ccp(bkgW*0.5, bkgH-15))
    self.bgLayer:addChild(titleLb)

    local function goHandler(tag,object)
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		
		G_goToDialog("acallianceshare",self.layerNum)
		self:close()
	end

    local goBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",goHandler,1,getlocal("ac_allianceshare_lab9"),25)
	goBtn:setAnchorPoint(ccp(0.5,0))
    goBtn:setScale(0.8)
	local goMenu=CCMenu:createWithItem(goBtn);
	goMenu:setTouchPriority(-(self.layerNum-1)*20-2);
	goMenu:setPosition(ccp(bkgW*0.25,25))
	self.bgLayer:addChild(goMenu)
	self.goMenu=goMenu

	local function drawHandler(tag,object)
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		
		local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
            	local award={}
                for k,v in pairs(sData.data.reward) do
                    local obj=FormatItem(v)[1]
                    table.insert(award,obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                end
                G_showRewardTip(award,true)

                local infoTb=sData.data.ginfo
                local playerId=infoTb.sender
                local curPro = infoTb.left
                local maxPro = infoTb.nu
                self.infoTb = infoTb.ulist
                local isDraw = infoTb.received==1

                --todo 把详情再带下来
                self:updateUI(playerId,curPro,maxPro,isDraw)
                -- self:close()
            end
        end
        socketHelper:allianceshare_getreward(chatId,realSwitchSubTab)
	end

    local drawBtn=GetButtonItem("allianceshare_green.png","allianceshare_green2.png","allianceshare_green2.png",drawHandler,1,getlocal("superEquipLimit_tab1_drawBtn"),20)
	drawBtn:setAnchorPoint(ccp(0.5,0))
	local drawMenu=CCMenu:createWithItem(drawBtn);
	drawMenu:setTouchPriority(-(self.layerNum-1)*20-2);
	drawMenu:setPosition(ccp(bkgW*0.75,25))
	self.bgLayer:addChild(drawMenu)
	self.drawBtn=drawMenu

	if playerVoApi:getUid()==playerId then
        titleLb:setString(getlocal("ac_allianceshare_lab7",{getlocal("ac_allianceshare_lab15"),goldNum}))
        titleLb:setPosition(ccp(bkgW*0.5, bkgH-15))
    end

    local tvH=bkgH-260
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bkgW-10,tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,110))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)

    local percentStr=curPro.."/"..maxPro
    local per=(curPro/maxPro)*100
    AddProgramTimer(self.bgLayer,ccp(bkgW*0.5,bkgH-100),11,12,percentStr,"player_barBgGreen.png","player_barGreen.png",13,1,1)
    local timerSpriteLv=tolua.cast(self.bgLayer:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    local loadingBarBg = tolua.cast(self.bgLayer:getChildByTag(13),"CCSprite")

    timerSpriteLv:setScaleX(1.6)
    progressLb:setScaleX(0.6)
    loadingBarBg:setScaleX(1.6)
    timerSpriteLv:setScaleY(1.3)
    progressLb:setScaleY(0.8)
    loadingBarBg:setScaleY(1.3)

    self:updateUI(playerId,curPro,maxPro,isDraw)
	
  	return self.dialogLayer
end

 function acAlliancesharechatDialog:eventHandler(handler,fn,idx,cel)
 	local cellH=60
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.infoTb)
  elseif fn=="tableCellSizeForIndex" then
  	local bkgW=self.bgLayer:getContentSize().width
  	local tmpSize=CCSizeMake(bkgW-60, cellH)
    return tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local bkgW=self.bgLayer:getContentSize().width
    local smallBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
    smallBkg:setContentSize(CCSizeMake(bkgW-60,cellH-5))
    smallBkg:setAnchorPoint(ccp(0.5,0))
    smallBkg:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,5))
    cell:addChild(smallBkg)

    local fsize=20
    local addX=20
    local info=self.infoTb[idx+1]
    local my=cellH*0.5
    local award=FormatItem(info[3][1])[1]
    if G_isLongLanguage() then
        fsize=14
        addX=0
    end

    local lb_idx=GetTTFLabel(idx+1,fsize)
    lb_idx:setAnchorPoint(ccp(0.5, 0.5))
    lb_idx:setPosition(ccp(20, my))
    smallBkg:addChild(lb_idx)

    local lb_playerName=GetTTFLabel(info[2],fsize)
    lb_playerName:setAnchorPoint(ccp(0.5, 0.5))
    lb_playerName:setPosition(ccp(90, my))
    smallBkg:addChild(lb_playerName)

    local lb_desc=GetTTFLabel(getlocal("ac_allianceshare_lab8"),fsize)
    lb_desc:setAnchorPoint(ccp(0.5, 0.5))
    lb_desc:setPosition(ccp(180+addX, my))
    smallBkg:addChild(lb_desc)

    local lb_itemName=GetTTFLabelWrap(award.name,fsize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb_itemName:setAnchorPoint(ccp(0.5, 0.5))
    lb_itemName:setPosition(ccp(330, my))
    smallBkg:addChild(lb_itemName)

    local ibgIcon = LuaCCSprite:createWithSpriteFrameName("allianceshare_hotIcon.png",function()end)
    ibgIcon:setAnchorPoint(ccp(0.5, 0.5))
    ibgIcon:setPosition(ccp(410, my))
    smallBkg:addChild(ibgIcon)

    local isBigReward=acAllianceshareVoApi:isBigReward(award)
    ibgIcon:setVisible(isBigReward)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acAlliancesharechatDialog:updateUI(playerId,curPro,maxPro,isDraw)
    if self.tv then
		self.tv:reloadData()
    end

    if curPro==0 or isDraw or playerVoApi:getUid()==playerId then
        self.drawBtn:setVisible(false)
        self.goMenu:setPosition(ccp(self.bgSize.width*0.5-10,20))
    else
        self.drawBtn:setVisible(true)
    end

    local percentStr=(maxPro-curPro).."/"..maxPro
    local per=((maxPro-curPro)/maxPro)*100
    local timerSpriteLv=tolua.cast(self.bgLayer:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    progressLb:setString(percentStr)
end

function acAlliancesharechatDialog:dispose()
end

