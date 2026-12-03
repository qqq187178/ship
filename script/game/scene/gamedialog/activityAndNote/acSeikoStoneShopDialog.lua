acSeikoStoneShopDialog = commonDialog:new()

function acSeikoStoneShopDialog:new(closeCallback)
    local nc={}
    nc.normalHeight=195
   	acSeikoStoneShopVoApi:initShopList()
    nc.pShopItems=acSeikoStoneShopVoApi:getShopList()
    nc.costPropName=""
    nc.costId=0
    nc.costPropPic=""
    nc.numLb=nil
    nc.num=0

    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acSeikoStoneShopDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, G_VisibleSizeHeight-100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
end

function acSeikoStoneShopDialog:initTableView()
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        self.normalHeight=160
    elseif G_getCurChoseLanguage() =="ru" then
        self.normalHeight=210
    end
	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-406),nil)
 	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,80))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acSeikoStoneShopDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return SizeOfTable(self.pShopItems) or 0
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,self.normalHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

        local propItem=self.pShopItems[idx+1]
		local cellWidth=self.bgLayer:getContentSize().width-40
        
        local capInSet = CCRect(20, 20, 10, 10)
        local function cellClick(hd,fn,idx)
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
	    backSprie:setContentSize(CCSizeMake(cellWidth-10, self.normalHeight-5))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5,0))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(ccp((self.bgLayer:getContentSize().width-20)/2,5))
        cell:addChild(backSprie,1)

        local reward=propItem.reward
        local propSp=G_getItemIcon(reward,100,nil,self.layerNum+1)
        propSp:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(propSp,1)
        local propSpWidth=propSp:getContentSize().width*propSp:getScaleX()
        local propSpHeight=propSp:getContentSize().height*propSp:getScaleY()

        local numLabel = GetTTFLabel("x"..reward.num,25)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(ccp(propSpWidth-5,5))
        numLabel:setScale(1/propSp:getScale())
        propSp:addChild(numLabel,1)

		local countLb = GetTTFLabel("("..getlocal("scheduleChapter",{propItem.curCount,propItem.maxCount})..")",25)
        countLb:setAnchorPoint(ccp(0.5,1))
		countLb:setPosition(ccp(propSpWidth/2,0))
		propSp:addChild(countLb)
		if propItem.maxCount-propItem.curCount<=0 then
			countLb:setColor(G_ColorRed)
		else
			countLb:setColor(G_ColorWhite)
		end
        propSp:setPosition(ccp(15,backSprie:getContentSize().height/2+countLb:getContentSize().height/2))
        local needWidh = 0
        local lbSortHeight = 50
        local neddHeight = 0
        local lbName=GetTTFLabelWrap(reward.name,G_getLS(25,22),CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        lbName:setPosition(15+propSpWidth+10,backSprie:getContentSize().height-15)
        lbName:setAnchorPoint(ccp(0,1))
        backSprie:addChild(lbName,2)
        lbName:setColor(G_ColorYellow2)

        local offY=0
        if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
            offY=0
        end
        local labelSize = CCSize(310, 0)
        local lbDescription=GetTTFLabelWrap(getlocal(reward.desc),G_getLS(22,20),labelSize, kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        lbDescription:setPosition(15+propSpWidth+10,(backSprie:getContentSize().height-50+offY)/2)
        lbDescription:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(lbDescription,2)

        local function exchange()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			    if G_checkClickEnable()==false then
			        do
			            return
			        end
			    else
			        base.setWaitTime=G_getCurDeviceMillTime()
			    end

			    if self.num<propItem.price then
			    	smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage1996"),nil,self.layerNum+1)
			    	return
			    end
				local function buycallback()
	                local function callback(fn,data)
	                    local ret,sData=base:checkServerData(data)
	                    if ret==true then
	                    	if sData.data then
	                    		if sData.data.seikoStoneShop then
			                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionBuySuccess",{reward.name}),30)
	                        		acSeikoStoneShopVoApi:updateData(sData.data.seikoStoneShop)
	                        		self:refresh()
                    				self.tv:reloadData()
                    			end
	                    	end	                        
	                    end
	                end
	                socketHelper:seikoStoneShopBuy(propItem.itemId,callback)
		        end

				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buycallback,getlocal("dialog_title_prompt"),getlocal("equip_shopBuy",{propItem.price..self.costPropName,reward.name}),nil,self.layerNum+1)
			end
        end
        local exchangeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",exchange,nil,getlocal("code_gift"),25)
        local exchangeBtn=CCMenu:createWithItem(exchangeItem)
        exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        exchangeItem:setAnchorPoint(ccp(1,0))
        exchangeItem:setScale(0.8)
        exchangeBtn:setPosition(ccp(backSprie:getContentSize().width-15,propSp:getPositionY()-propSpHeight/2-countLb:getContentSize().height/2))
        backSprie:addChild(exchangeBtn,1)

        if (propItem.maxCount-propItem.curCount<=0) or (self.num<propItem.price) then
        	exchangeItem:setEnabled(false)
        else
        	exchangeItem:setEnabled(true)
        end

		if self.costPropPic~="" then
			local pointSp = CCSprite:createWithSpriteFrameName(self.costPropPic)
			pointSp:setScale(0.7*1/exchangeItem:getScale())
			pointSp:setAnchorPoint(ccp(0,0.5))
			pointSp:setPosition(ccp(4,exchangeItem:getContentSize().height * exchangeItem:getScaleY()+pointSp:getContentSize().height*pointSp:getScaleY()/2 + 5))
			exchangeItem:addChild(pointSp,6)

			local numLb = GetTTFLabel(propItem.price,25)
			numLb:setAnchorPoint(ccp(0,0.5))
			numLb:setScale(1/exchangeItem:getScale())
			numLb:setPosition(ccp(pointSp:getPositionX()+pointSp:getContentSize().width*pointSp:getScaleX()-5,pointSp:getPositionY()))
			exchangeItem:addChild(numLb)
			if self.num<propItem.price then
				numLb:setColor(G_ColorRed)
			else
				numLb:setColor(G_ColorYellow2)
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

function acSeikoStoneShopDialog:doUserHandler()
	local propKey=acSeikoStoneShopVoApi:getBuyItem()
	if propKey==nil then
		self.num=0
		return
	end
    local strSize2 = 25
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    local titleBg = CCSprite:create("boatImage/mainUi/activity/acSeikoShopTitleBg.jpg")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height-90))
    self.bgLayer:addChild(titleBg,1)

    local girlSp=CCSprite:createWithSpriteFrameName("guideHelperGirl.png")
    girlSp:setAnchorPoint(ccp(0.5,0))
    girlSp:setScale(0.6)
    girlSp:setPosition(ccp(85, 0))
    titleBg:addChild(girlSp)
    
    local timeX = math.floor(titleBg:getContentSize().width * 0.65)
    local timeStr = acSeikoStoneShopVoApi:getTimeStr()
    local timeStrLabel = GetTTFLabel(timeStr,25)
    timeStrLabel:setAnchorPoint(ccp(0.5,0))
    timeStrLabel:setPosition(ccp(timeX,titleBg:getContentSize().height/2 + 5))
    titleBg:addChild(timeStrLabel)
    timeStrLabel:setColor(G_ColorYellow2)


    local timeTitle = GetTTFLabel(getlocal("activity_timeLabel"),25)
    timeTitle:setAnchorPoint(ccp(0.5,0))
    timeTitle:setColor(G_ColorYellow2)
    timeTitle:setPosition(ccp(timeX,timeStrLabel:getPositionY() + timeStrLabel:getContentSize().height + 10))
    titleBg:addChild(timeTitle)

    -- local contentLabel = GetTTFLabelWrap(getlocal("activity_seikostone_shop_tip"),strSize2,CCSizeMake(titleBg:getContentSize().width-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    local contentTv, contentLabel = G_LabelTableView(CCSizeMake(titleBg:getContentSize().width-230, 120),getlocal("activity_seikostone_shop_tip"),strSize2,kCCTextAlignmentLeft)
    -- desTv:setAnchorPoint(ccp(0,0))
    -- desTv:setPosition(ccp(20, 10))
    -- backSprie:addChild(desTv)
    contentTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    contentTv:setMaxDisToBottomOrTop(50)

    contentTv:setAnchorPoint(ccp(0,0))
    contentTv:setPosition(ccp(math.floor(titleBg:getContentSize().width * 0.35),5))
    -- contentLabel:setColor(ccc3(255,222,0))
    titleBg:addChild(contentTv)

    local function onTouchInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:showAcInfo()
    end

    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",onTouchInfo,11,nil,nil)
    infoItem:setScale(0.8) 
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(titleBg:getContentSize().width - 40,titleBg:getContentSize().height - 40))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    titleBg:addChild(infoBtn)

	local id=tonumber(propKey) or tonumber(RemoveFirstChar(propKey))
	local name,pic,desc=getItem(propKey,"p")
    self.costPropName=name
	self.costPropPic=pic
	self.num=bagVoApi:getItemNumId(id)
	self.costId=id

	local width=G_VisibleSizeWidth-50
	local height=50

	--点击添加按钮则跳转至装备研究所页面抽奖获得
	local function addCallBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

		G_goToDialog("hy",self.layerNum,true)
	end
  	local addItem=GetButtonItem("newUI_moreBtn.png","newUI_moreBtn_Down.png","newUI_moreBtn_Down.png",addCallBack)
    local addBtn=CCMenu:createWithItem(addItem)
    addBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    addBtn:setPosition(ccp(width,height))
    self.bgLayer:addChild(addBtn,1)
    width=width-40

	local numBg =LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(20,20,10,10),function () do return end end)
	numBg:setContentSize(CCSizeMake(100, 40))
	numBg:setAnchorPoint(ccp(1,0.5))
	numBg:setIsSallow(false)
	numBg:setTouchPriority(-(self.layerNum-1)*20-1)
	numBg:setPosition(ccp(width,height))
	self.bgLayer:addChild(numBg,1)
    width=width-numBg:getContentSize().width

	local numLb = GetTTFLabel(FormatNumber(self.num),25)
    numLb:setAnchorPoint(ccp(0.5,0.5))
    numLb:setPosition(getCenterPoint(numBg))
    numBg:addChild(numLb)
    self.numLb=numLb

	local iconSp = CCSprite:createWithSpriteFrameName(pic)
	iconSp:setScale(130/iconSp:getContentSize().width)
	iconSp:setAnchorPoint(ccp(1,0.5))
	iconSp:setPosition(ccp(width,height))
	iconSp:setScale(0.8)
	self.bgLayer:addChild(iconSp)
	width=width-iconSp:getContentSize().width*iconSp:getScaleX()

	local promptLb = GetTTFLabel(getlocal("resourceOwned"),25)
    promptLb:setAnchorPoint(ccp(1,0.5))
    promptLb:setPosition(ccp(width,height))
    promptLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(promptLb)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
end

function acSeikoStoneShopDialog:showAcInfo()
    local tabStr = {getlocal("activity_seikostone_shop_rule3"),"\n",getlocal("activity_seikostone_shop_rule2"),"\n",getlocal("activity_seikostone_shop_rule1"),"\n"}
    local tabColor ={G_ColorRed,nil,nil,nil}
    local td=smallDialog:new()
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
    sceneGame:addChild(dialog,self.layerNum+1)
end

function acSeikoStoneShopDialog:refresh()
	self.num=bagVoApi:getItemNumId(self.costId)
	if self.numLb then
		self.numLb:setString(FormatNumber(self.num))
	end
end

function acSeikoStoneShopDialog:tick()
    if acSeikoStoneShopVoApi:isEnd()==true then
        self:close()
        do return end
    end
end

function acSeikoStoneShopDialog:dispose()
    self.normalHeight=195
    self.pShopItems=nil
    self.costPropName=""
    self.costId=0
    self.costPropPic=""
    self.numLb=nil
    self.num=0
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/acSeikoShopTitleBg.jpg")
end