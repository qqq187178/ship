allianceWar2ResultDialog=newSmallDialog:new()

function allianceWar2ResultDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function allianceWar2ResultDialog:disposeOther()
    self.fundsLb=nil
	self.tv=nil
end

function allianceWar2ResultDialog:initOtherParams(params)
    if params then
        
    end
end

function allianceWar2ResultDialog:initContent()
	self.thisW = self.dialogWidth
	self.thisH = self.dialogHeight
	local isVictory = allianceWar2RecordVoApi:isVictory()
	self.closeBtn:setVisible(false)
	
	local function detailHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if callBack then
            callBack(tag,object)
        end

        if G_AllianceWarDialogTb["allianceWar2RecordDialog"] then
            -- G_AllianceWarDialogTb["allianceWar2RecordDialog"]:tabClick(1)
        else
            
            if G_AllianceWarDialogTb["allianceWar2Dialog"]~=nil then
                G_AllianceWarDialogTb["allianceWar2Dialog"]:close()
            end

            -- local td=allianceWar2RecordDialog:new()
            -- local tbArr={getlocal("alliance_war_record_title"),getlocal("alliance_war_stats")}
            -- local tbSubArr={}
            -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,tbSubArr,nil,getlocal("alliance_war_battle_stats"),true,self.layerNum)
            -- sceneGame:addChild(dialog,self.layerNum)
            
            allianceWar2VoApi:showRecordDialog(self.layerNum)

            -- td:tabClick(1)
        end

        self:close()
    end
    local detailBtnItem = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",detailHandler,2,getlocal("record_detail"),22)
    detailBtnItem:setPosition(0,0)
    detailBtnItem:setAnchorPoint(CCPointMake(0,0))
    local detailBtn = CCMenu:createWithItem(detailBtnItem)
    detailBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    detailBtn:setPosition(ccp(80,10))
    self.contentBg:addChild(detailBtn,2)

    local function closeHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- self.contentBg:setVisible(false)
        if G_AllianceWarDialogTb["allianceWar2Dialog"]~=nil then
            G_AllianceWarDialogTb["allianceWar2Dialog"]:close()
            -- local td=allianceWar2OverviewDialog:new(3)
            -- local tbArr={}
            -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_war"),false,3)
            -- sceneGame:addChild(dialog,3)
        end
        if G_AllianceWarDialogTb["allianceWar2OverviewDialog"] and G_AllianceWarDialogTb["allianceWar2OverviewDialog"].refreshCity then
            G_AllianceWarDialogTb["allianceWar2OverviewDialog"]:refreshCity()
        end
        self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",closeHandler,1,getlocal("ok"),22)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(self.closeBtn,2)
    self.closeBtn:setPosition(ccp(self.thisW-detailBtnItem:getContentSize().width-80,10))


    local lbSize=22
    local redPoint=allianceWar2RecordVoApi.redPoint or 0
    local bluePoint=allianceWar2RecordVoApi.bluePoint or 0
    local redDestroy=allianceWar2RecordVoApi.redDestroy or 0
    local blueDestroy=allianceWar2RecordVoApi.blueDestroy or 0
    local rewardContribution=allianceWar2RecordVoApi.rewardContribution or 0

    local redPointLb=GetTTFLabel(redPoint,lbSize)
    local bluePointLb=GetTTFLabel(bluePoint,lbSize)
    local redDestroyLb=GetTTFLabelWrap(getlocal("alliance_war_destroy_total",{redDestroy}),lbSize,CCSize(self.contentBg:getContentSize().width/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    local blueDestroyLb=GetTTFLabelWrap(getlocal("alliance_war_destroy_total",{blueDestroy}),lbSize,CCSize(self.contentBg:getContentSize().width/2-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop) 
    local contributionLb=GetTTFLabelWrap(getlocal("record_personal_contribution",{rewardContribution}),lbSize,CCSize(self.contentBg:getContentSize().width-25,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)


    local lbHeight=0
    local lbheight1=0
    local lbheight2=0
    if redPointLb:getContentSize().height>bluePointLb:getContentSize().height then
        lbheight1=redPointLb:getContentSize().height
        lbHeight=lbHeight+redPointLb:getContentSize().height
    else
        lbheight1=bluePointLb:getContentSize().height
        lbHeight=lbHeight+bluePointLb:getContentSize().height
    end
    if redDestroyLb:getContentSize().height>blueDestroyLb:getContentSize().height then
        lbheight2=redDestroyLb:getContentSize().height
        lbHeight=lbHeight+redDestroyLb:getContentSize().height
    else
        lbheight2=blueDestroyLb:getContentSize().height
        lbHeight=lbHeight+blueDestroyLb:getContentSize().height
    end
    lbHeight=lbHeight+contributionLb:getContentSize().height


    local bgHeight=355+lbHeight
    -- local victoryBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
    -- victoryBg:setAnchorPoint(ccp(0.5,1))
    -- victoryBg:setPosition(ccp(self.thisW/2,bgHeight-40))
    -- self.contentBg:addChild(victoryBg)
    local isVictoryLabel
    -- if isVictory then
    --     G_addSp(self.contentBg, ccp(G_SW*0.5,self.thisH), "allianceWarNew_result_bkg_win.png", {anchorCcp=ccp(0.5,1), childNum=0})
    -- else
    --     G_addSp(self.contentBg, ccp(G_SW*0.5,self.thisH), "allianceWarNew_result_bkg_lose.png", {anchorCcp=ccp(0.5,1), childNum=0})
    -- end
    G_addSp(self.contentBg, ccp(self.thisW*0.5,self.thisH-185), "allianceWarNew_result_bkg_content.jpg", {anchorCcp=ccp(0.5,1), childNum=1})

    local redFlag=CCSprite:createWithSpriteFrameName("IconWarRedFlage.png")
    redFlag:setAnchorPoint(ccp(0.5,0.5))
    redFlag:setPosition(ccp(145,bgHeight-130))
    self.contentBg:addChild(redFlag,2)
    local blueFlag=CCSprite:createWithSpriteFrameName("IconWarBlueFlage.png")
    blueFlag:setAnchorPoint(ccp(0.5,0.5))
    blueFlag:setPosition(ccp(self.thisW-165,bgHeight-130))
    self.contentBg:addChild(blueFlag,2)

    redPointLb:setAnchorPoint(ccp(0.5,0.5))
    redPointLb:setPosition(G_getPx(redFlag), G_getPy(redFlag)-G_getH(redFlag)+10)
    self.contentBg:addChild(redPointLb,2)
    redPointLb:setColor(G_ColorBlue)

    bluePointLb:setAnchorPoint(ccp(0.5,0.5))
    bluePointLb:setPosition(G_getPx(blueFlag), G_getPy(blueFlag)-G_getH(blueFlag)+10)
    self.contentBg:addChild(bluePointLb,2)
    bluePointLb:setColor(G_ColorBlue)

    redDestroyLb:setAnchorPoint(ccp(0.5,0.5))
    redDestroyLb:setPosition(G_getPx(redPointLb), G_getPy(redPointLb)-G_getH(redPointLb)-10)

    self.contentBg:addChild(redDestroyLb,2)

    blueDestroyLb:setAnchorPoint(ccp(0.5,0.5))
    blueDestroyLb:setPosition(G_getPx(bluePointLb), G_getPy(bluePointLb)-G_getH(bluePointLb)-10)
    self.contentBg:addChild(blueDestroyLb,2)

    contributionLb:setAnchorPoint(ccp(0.5,1))
    contributionLb:setPosition(ccp(self.thisW/2,120))
    self.contentBg:addChild(contributionLb,2)
    contributionLb:setColor(ccc3(249,169,98))


    bgHeight=bgHeight+50


    if G_AllianceWarDialogTb["allianceWar2cityDialog"] and G_AllianceWarDialogTb["allianceWar2cityDialog"].close then
        G_AllianceWarDialogTb["allianceWar2cityDialog"]:close()
    end
end
