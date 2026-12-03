oceanExpeditionMoraleDialogTab1={}

function oceanExpeditionMoraleDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    
	return nc
end

function oceanExpeditionMoraleDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTopContent()

    local function refreshListener(event,data)
        if self.bgLayer then
            self:initTopContent()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("oe.morale.refresh",refreshListener)

	return self.bgLayer
end

function oceanExpeditionMoraleDialogTab1:initTopContent()

	if self.topLayer~=nil then
		self.topLayer:removeFromParentAndCleanup(true)
		self.topLayer = nil
	end

	self.topLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.topLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.topLayer:setAnchorPoint(ccp(0.5,0.5))
    self.topLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.topLayer:setOpacity(0)
    self.bgLayer:addChild(self.topLayer)

    local yDiff = 20
    if G_VisibleSizeHeight>960 then
    	yDiff = 25
    end

    local startTime,endTime = oceanExpeditionVoApi:getCheerTime()
    startTime = G_getDataTimeStr(startTime)
    endTime = G_getDataTimeStr(endTime)
    local dateFontLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_date",{startTime,endTime}),G_t15,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    dateFontLb:setAnchorPoint(ccp(0.5,1))
    dateFontLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160-yDiff)
    self.topLayer:addChild(dateFontLb)

    local headerBg = CCSprite:createWithSpriteFrameName("aD_line3.png")
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(G_VisibleSizeWidth/2,dateFontLb:getPositionY()-dateFontLb:getContentSize().height-yDiff)
    self.topLayer:addChild(headerBg)

    local myMoraleLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_my"),G_t5,CCSizeMake(headerBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    myMoraleLb:setAnchorPoint(ccp(0.5,0.5))
    myMoraleLb:setPosition(getCenterPoint(headerBg))
    headerBg:addChild(myMoraleLb)

    local moraleLv = oceanExpeditionVoApi:getMyMoraleLv()
    local moraleLvLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_lv",{moraleLv}),G_t4,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    moraleLvLb:setAnchorPoint(ccp(0.5,1))
    moraleLvLb:setPosition(G_VisibleSizeWidth/2,headerBg:getPositionY()-headerBg:getContentSize().height-yDiff)
    self.topLayer:addChild(moraleLvLb)

    local nowMorale,moraleMax = oceanExpeditionVoApi:getMoraleNowAndMax()
    AddProgramTimer(self.topLayer,ccp(76,moraleLvLb:getPositionY()-moraleLvLb:getContentSize().height-yDiff-15),11,12,FormatNumber(nowMorale).."/"..FormatNumber(moraleMax),"player_barBgYellow.png","player_barYellow.png",13,1.85,1)
    local timerSpriteLv = self.topLayer:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    local progressBg = tolua.cast(self.topLayer:getChildByTag(13),"CCSprite") 
    timerSpriteLv:setAnchorPoint(ccp(0,0.5))
    progressBg:setAnchorPoint(ccp(0,0.5))
    local percent = nowMorale/moraleMax
    timerSpriteLv:setPercentage(percent*100)

    local posX = 60
    local moraleDescLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_desc"),G_t5,CCSizeMake(G_VisibleSizeWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    moraleDescLb:setAnchorPoint(ccp(0,1))
    moraleDescLb:setPosition(posX+25,timerSpriteLv:getPositionY()-timerSpriteLv:getContentSize().height/2-yDiff)
    self.topLayer:addChild(moraleDescLb)

    local headerBg1 = CCSprite:createWithSpriteFrameName("aD_line3.png")
    headerBg1:setAnchorPoint(ccp(0.5,1))
    headerBg1:setPosition(G_VisibleSizeWidth/2,moraleDescLb:getPositionY()-moraleDescLb:getContentSize().height-yDiff)
    self.topLayer:addChild(headerBg1)

    local myMoraleLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_effect"),G_t5,CCSizeMake(headerBg1:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    myMoraleLb:setAnchorPoint(ccp(0.5,0.5))
    myMoraleLb:setPosition(getCenterPoint(headerBg1))
    headerBg1:addChild(myMoraleLb)

    local myMasterEffctLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_master_effect"),G_t4,CCSizeMake(G_VisibleSizeWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    myMasterEffctLb:setAnchorPoint(ccp(0,1))
    myMasterEffctLb:setPosition(60,headerBg1:getPositionY()-headerBg1:getContentSize().height-yDiff+15)
    self.topLayer:addChild(myMasterEffctLb)

    local nowFirst,nextFirst = oceanExpeditionVoApi:getFirstValueNowAndNext()
    local nowFirstLb = GetTTFLabelWrap(getlocal("property_first")..":+"..nowFirst,G_t5,CCSizeMake(G_VisibleSizeWidth/2-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nowFirstLb:setAnchorPoint(ccp(0,1))
    nowFirstLb:setPosition(myMasterEffctLb:getPositionX()+25,myMasterEffctLb:getPositionY()-myMasterEffctLb:getContentSize().height-yDiff+15)
    self.topLayer:addChild(nowFirstLb)

    local maraleMaxLv = #oceanExpeditionCfg.morale.moralereward.exp
    local isMaxLv = false
    if moraleLv>=maraleMaxLv then
        isMaxLv = true
    end

    if isMaxLv~=true then
        local nextFirstLb = GetTTFLabelWrap(getlocal("player_rank_tip_3",{"+"..nextFirst}),G_t5,CCSizeMake(G_VisibleSizeWidth/2-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nextFirstLb:setAnchorPoint(ccp(0,0.5))
        nextFirstLb:setPosition(G_VisibleSizeWidth/2+25,nowFirstLb:getPositionY()-nowFirstLb:getContentSize().height/2)
        self.topLayer:addChild(nextFirstLb)
    end

    local posY = nowFirstLb:getPositionY()-nowFirstLb:getContentSize().height-yDiff+15
    local attAddTb = oceanExpeditionVoApi:getMoraleAttNowAndNext()
    for k,v in pairs(attAddTb) do

    	local nowAttLb = GetTTFLabelWrap(tenderVoApi:getBuffNameByAttKey(v.key)..":+"..v.now,G_t5,CCSizeMake(G_VisibleSizeWidth/2-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    nowAttLb:setAnchorPoint(ccp(0,1))
	    nowAttLb:setPosition(myMasterEffctLb:getPositionX()+25,posY)
	    self.topLayer:addChild(nowAttLb)

        if isMaxLv~=true then
    	    local nextAttLb = GetTTFLabelWrap(getlocal("player_rank_tip_3",{"+"..v.next}),G_t5,CCSizeMake(G_VisibleSizeWidth/2-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    	    nextAttLb:setAnchorPoint(ccp(0,0.5))
    	    nextAttLb:setPosition(G_VisibleSizeWidth/2+25,nowAttLb:getPositionY()-nowAttLb:getContentSize().height/2)
    	    self.topLayer:addChild(nextAttLb)
        end

	    posY = posY - nowAttLb:getContentSize().height - yDiff + 15
    end

    local myServerEffctLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_all_effect"),G_t4,CCSizeMake(G_VisibleSizeWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    myServerEffctLb:setAnchorPoint(ccp(0,1))
    myServerEffctLb:setPosition(myMasterEffctLb:getPositionX(),posY)
    self.topLayer:addChild(myServerEffctLb)

    local nowFirstLb1 = GetTTFLabelWrap(getlocal("property_first")..":+"..nowFirst,G_t5,CCSizeMake(G_VisibleSizeWidth/2-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nowFirstLb1:setAnchorPoint(ccp(0,1))
    nowFirstLb1:setPosition(myMasterEffctLb:getPositionX()+25,myServerEffctLb:getPositionY()-myServerEffctLb:getContentSize().height-yDiff+15)
    self.topLayer:addChild(nowFirstLb1)

    if isMaxLv~=true then
        local nextFirstLb1 = GetTTFLabelWrap(getlocal("player_rank_tip_3",{"+"..nextFirst}),G_t5,CCSizeMake(G_VisibleSizeWidth/2-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nextFirstLb1:setAnchorPoint(ccp(0,0.5))
        nextFirstLb1:setPosition(G_VisibleSizeWidth/2+25,nowFirstLb1:getPositionY()-nowFirstLb1:getContentSize().height/2)
        self.topLayer:addChild(nextFirstLb1)
    end

    local headerBg2 = CCSprite:createWithSpriteFrameName("aD_line3.png")
    headerBg2:setAnchorPoint(ccp(0.5,1))
    headerBg2:setPosition(G_VisibleSizeWidth/2,nowFirstLb1:getPositionY()-nowFirstLb1:getContentSize().height-yDiff)
    self.topLayer:addChild(headerBg2)

    local myPayLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_pay_my"),G_t5,CCSizeMake(headerBg2:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    myPayLb:setAnchorPoint(ccp(0.5,0.5))
    myPayLb:setPosition(getCenterPoint(headerBg2))
    headerBg2:addChild(myPayLb)

    local myPayMoraleLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_pay",{oceanExpeditionVoApi:getMyPayMorale()}),G_t5,CCSizeMake(G_VisibleSizeWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    myPayMoraleLb:setAnchorPoint(ccp(0,1))
    myPayMoraleLb:setPosition(myMasterEffctLb:getPositionX(),headerBg2:getPositionY()-headerBg2:getContentSize().height-yDiff)
    self.topLayer:addChild(myPayMoraleLb)

    local sendFlowerLb = GetTTFLabelWrap(getlocal("oceanExpedition_morale_pay_flower",{oceanExpeditionVoApi:getMyFlowerScore()}),G_t5,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    sendFlowerLb:setAnchorPoint(ccp(0,1))
    sendFlowerLb:setPosition(myMasterEffctLb:getPositionX(),myPayMoraleLb:getPositionY()-myPayMoraleLb:getContentSize().height-yDiff)
    self.topLayer:addChild(sendFlowerLb)
end

function oceanExpeditionMoraleDialogTab1:tick()
   
end

function oceanExpeditionMoraleDialogTab1:dispose()
    eventDispatcher:removeEventListener("oe.morale.refresh",self.refreshListener)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self.topLayer = nil


	self = nil
end




