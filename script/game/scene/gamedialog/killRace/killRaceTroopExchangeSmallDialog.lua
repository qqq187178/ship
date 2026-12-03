-- 夺海奇兵 补兵小面板
killRaceTroopExchangeSmallDialog=smallDialog:new()

function killRaceTroopExchangeSmallDialog:new(fleetId)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.fleetId = fleetId

	return nc
end

function killRaceTroopExchangeSmallDialog:init(layerNum,parentCallBack)
	self.isTouch=nil
	self.isUseAmi = true
	self.layerNum=layerNum
	
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(550,680)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	dialogBg:setTouchPriority(-(layerNum-1)*20-2)

	local alphaBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	alphaBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	alphaBg:setOpacity(220)
	alphaBg:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:addChild(alphaBg,-1)

	local titleLb = GetTTFLabel(getlocal("killRace_troop_buy_title"),G_t9)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-40))
	dialogBg:addChild(titleLb)

	local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn,2)

	-- 内容
	self:initContent(parentCallBack)

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function killRaceTroopExchangeSmallDialog:initContent(parentCallBack)

	-- 背景
	local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
    backSprie:setContentSize(CCSize(self.bgSize.width-40,self.bgSize.height-275))
   	backSprie:setAnchorPoint(ccp(0.5,1))
   	backSprie:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-100))
    self.bgLayer:addChild(backSprie,2)
	
	local titleBg = CCSprite:createWithSpriteFrameName("killRace_header_bg.png")
	titleBg:setAnchorPoint(ccp(0.5,1))
	titleBg:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height))
	backSprie:addChild(titleBg,1)

	local fontSize = 25
	if G_isLongLanguage()==true or G_getCurChoseLanguage()=="thai" then
		fontSize = 18
	end
	local buyCount = killRaceVoApi:getTroopDayExchange() + 1
	-- 第几次兑换
	local timesLb = GetTTFLabelWrap(getlocal("killRace_troop_buy_times",{buyCount}),G_t11,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	timesLb:setAnchorPoint(ccp(0,0.5))
	timesLb:setPosition(ccp(70,titleBg:getContentSize().height/2))
	titleBg:addChild(timesLb,1)

	-- 兑换比例
	local rateLb = GetTTFLabelWrap(getlocal("killRace_troop_buy_rate",{killRaceVoApi:getTroopExchangeCostNum(1),killRaceCfg.troopsNum}),G_t11,CCSizeMake(titleBg:getContentSize().width-170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	rateLb:setAnchorPoint(ccp(0,0.5))
	rateLb:setPosition(ccp(timesLb:getPositionX()+timesLb:getContentSize().width+10,titleBg:getContentSize().height/2))
	titleBg:addChild(rateLb,1)

	local function infoHandler()
	   	local td=smallDialog:new()
        local str1 = getlocal("killRace_troop_exchange_info_1")
        local str2 = getlocal("killRace_troop_exchange_info_2")
        local str3 = getlocal("killRace_troop_exchange_info_3")
        local str4 = getlocal("killRace_troop_exchange_info_4")
        local tabStr = {" ",str4,str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler,11)
	infoItem:setPosition(ccp(self.bgSize.width-50,backSprie:getPositionY()-titleBg:getContentSize().height/2))
	
	local fleetPosY = 0
	-- 兑换所需的舰队
	local needNum = 0
	-- 是否可以兑换
	local canBuy = true
	if self.fleetId then
		local descLb = GetTTFLabelWrap(getlocal("killRace_troop_buy_prompt",{killRaceVoApi:getTroopExchangeCostNum(1),getlocal(tankCfg[self.fleetId].name),killRaceCfg.troopsNum,getlocal(tankCfg[self.fleetId].name)}),G_t17,CCSizeMake(self.bgSize.width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
		descLb:setAnchorPoint(ccp(0.5,1))
		descLb:setPosition(ccp(backSprie:getContentSize().width/2,titleBg:getPositionY()-titleBg:getContentSize().height-20))
		descLb:setColor(G_ColorServerLocalBlue)
		backSprie:addChild(descLb)
		
		for k=1,2,1 do

			local sprite = CCSprite:createWithSpriteFrameName(tankCfg[self.fleetId].icon)
			sprite:setAnchorPoint(ccp(0.5,0.5))			
			local posX = k==1 and (backSprie:getContentSize().width/4-10) or (backSprie:getContentSize().width*3/4+10)
			sprite:setPosition(posX,descLb:getPositionY()-descLb:getContentSize().height-25-sprite:getContentSize().height/2)
			backSprie:addChild(sprite,2)
			fleetPosY = sprite:getPositionY()

			local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[self.fleetId].name),G_t11,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			soldiersLbName:setAnchorPoint(ccp(0.5,1))
			soldiersLbName:setPosition(ccp(sprite:getContentSize().width/2,-35))
			sprite:addChild(soldiersLbName,2)

			local numSprie =LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(15, 15, 1, 1),function()end)
			numSprie:setContentSize(CCSizeMake(130,36))
			numSprie:ignoreAnchorPointForPosition(false)
			numSprie:setPosition(ccp(sprite:getContentSize().width/2,-16))
			sprite:addChild(numSprie,1)

			-- 兑换所需的舰队
			needNum = killRaceVoApi:getTroopExchangeCostNum(1) or 0
			local num = k==1 and needNum or killRaceCfg.troopsNum
			local soldiersLbNum = GetTTFLabel(num,G_t11)
			soldiersLbNum:setAnchorPoint(ccp(0.5,0.5))
			soldiersLbNum:setPosition(ccp(sprite:getContentSize().width/2,-16))
			sprite:addChild(soldiersLbNum,2)

			-- 数量不足，红色
			if tankVoApi:getTankCountByItemId(self.fleetId)<needNum then
				soldiersLbNum:setColor(G_ColorRed)
				canBuy = false
			end
		end
	end

	-- 中间方向标
	local directSp = CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
	directSp:setPosition(ccp(backSprie:getContentSize().width/2,fleetPosY))
	directSp:setFlipX(true)
	backSprie:addChild(directSp)

	local checkBox
	local uncheckBox
	local isCheck = killRaceVoApi:checkAutoExchange()
	local function selectAutoExchangeHandler()
		if isCheck==false then
			local function onConfirm()
	        	local function autoCallBack()
	        		isCheck = true
	        		if checkBox then
						checkBox:setVisible(isCheck)
					end
	        	end
	        	killRaceVoApi:requestAutoExchange(autoCallBack,1)
	        end
	        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("killRace_troop_buy_oneKey_desc"),nil,self.layerNum+1)
		else
			
			local function autoCallBack()
        		isCheck = false
				if checkBox then
					checkBox:setVisible(isCheck)
				end
        	end
        	killRaceVoApi:requestAutoExchange(autoCallBack,0)
		end
	end
	checkBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtn.png",selectAutoExchangeHandler)
	checkBox:setAnchorPoint(ccp(0.5,0.5))
	checkBox:setPosition(ccp(self.bgSize.width/2-90,135))
	checkBox:setVisible(isCheck)
	checkBox:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(checkBox,4)

	uncheckBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",selectAutoExchangeHandler)
	uncheckBox:setAnchorPoint(ccp(0.5,0.5))
	uncheckBox:setPosition(ccp(self.bgSize.width/2-90,135))
	uncheckBox:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(uncheckBox,3)

	local onKeyLb = GetTTFLabelWrap(getlocal("killRace_troop_buy_oneKey"),G_t17,CCSizeMake(self.bgSize.width/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	onKeyLb:setAnchorPoint(ccp(0,0.5))
	onKeyLb:setPosition(ccp(uncheckBox:getPositionX()+uncheckBox:getContentSize().width/2+10,135))
	-- onKeyLb:setColor(G_ColorServerLocalBlue)
	self.bgLayer:addChild(onKeyLb)

	-- 确定
    local function okHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if canBuy==false then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_troop_buy_not_enough",{getlocal(tankCfg[self.fleetId].name)}),30)
        	do return end
        end
        local fleetTb = {}
	    table.insert(fleetTb,{"a"..self.fleetId,needNum})
	    local function requestCallBack()
	    	local fleetId = self.fleetId
	    	local fleetNameStr = ""
	    	if fleetId and tankCfg[fleetId] then
	    		fleetNameStr = getlocal(tankCfg[fleetId].name)
	    	end
	    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_troop_buy_ok",{killRaceCfg.troopsNum,fleetNameStr,needNum}),30)
	    	if parentCallBack then
	    		parentCallBack()
	    	end
	    	self:close()
	    end
	    killRaceVoApi:requestTroopExchange(requestCallBack,fleetTb)
    end
    local exchangeItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",okHandler,nil,getlocal("confirm"),25)
    exchangeItem:setPosition(ccp(self.bgSize.width/2,60))

    local menu = CCMenu:createWithItem(infoItem)
    menu:addChild(exchangeItem)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(menu,3)
end

function killRaceTroopExchangeSmallDialog:dispose()

    -- self.fleetId = nil
end







