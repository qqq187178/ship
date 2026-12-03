
-- 火焰岛 兑换材料
fireLandExchangeSD=smallDialog:new()
function fireLandExchangeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 780

    return nc
end

function fireLandExchangeSD:init(layerNum,parent)

    self.layerNum=layerNum
    self.parent = parent
        
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        spriteController:removePlist("public/alienMonster/alienMonsterImage.plist")
        spriteController:removeTexture("public/alienMonster/alienMonsterImage.png")
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("fireLand_exchangeBtn"),G_t4)
    titleLb:setColor(ccc3(183,247,255))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local topContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    topContentBg:setContentSize(CCSizeMake(self.dialogWidth-4,350))
    topContentBg:setAnchorPoint(ccp(0.5,1))
    topContentBg:setPosition(self.dialogWidth/2,self.dialogHeight-55)
    dialogBg:addChild(topContentBg)

    local headerBg = CCSprite:createWithSpriteFrameName("fireLand_fontBg.png")
    headerBg:setAnchorPoint(ccp(0,1))
    headerBg:setPosition(5,topContentBg:getContentSize().height-10)
    topContentBg:addChild(headerBg)

    local descFontLb = GetTTFLabelWrap(getlocal("fireLand_exchangeDesc1"),G_getLS(22,18),CCSizeMake(headerBg:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descFontLb:setAnchorPoint(ccp(0,0.5))
    descFontLb:setPosition(20,headerBg:getContentSize().height/2)
    headerBg:addChild(descFontLb)

    local labelViewPosX = 25
    local labelViewPosY = headerBg:getPositionY()-headerBg:getContentSize().height-10-100
    G_addLabelView(topContentBg, self.layerNum, 
        ccp(labelViewPosX,labelViewPosY), 
        CCSizeMake(topContentBg:getContentSize().width-labelViewPosX*2,100), 
        getlocal("fireLand_exchangeDesc2"), {fontsize=G_getLS(20,16)})

    local headerBg2 = CCSprite:createWithSpriteFrameName("fireLand_fontBg.png")
    headerBg2:setAnchorPoint(ccp(0,1))
    headerBg2:setPosition(headerBg:getPositionX(),labelViewPosY-10)
    topContentBg:addChild(headerBg2)

    local descFontLb2 = GetTTFLabelWrap(getlocal("fireLand_exchangeProp"),G_getLS(22,18),CCSizeMake(headerBg:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descFontLb2:setAnchorPoint(ccp(0,0.5))
    descFontLb2:setPosition(descFontLb:getPositionX(),headerBg2:getContentSize().height/2)
    headerBg2:addChild(descFontLb2)

    local rewardTb = FormatItem(fireLandVoApi:getConfig("exchangePool")[1].reward)
    G_addRewardListTableView(topContentBg,CCSizeMake(topContentBg:getContentSize().width-labelViewPosX*2,125),ccp(labelViewPosX-10,headerBg2:getPositionY()-headerBg2:getContentSize().height-10-125),self.layerNum,rewardTb,{isShowNum=false,cellWidth=115})

    local bottomContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    bottomContentBg:setContentSize(CCSizeMake(self.dialogWidth,topContentBg:getPositionY()-topContentBg:getContentSize().height))
    bottomContentBg:setAnchorPoint(ccp(0.5,1))
    bottomContentBg:setPosition(self.dialogWidth/2,topContentBg:getPositionY()-topContentBg:getContentSize().height)
    bottomContentBg:setOpacity(0)
    dialogBg:addChild(bottomContentBg)

    local bgWidth = bottomContentBg:getContentSize().width
    local bgHeight = bottomContentBg:getContentSize().height

    G_addHistoryBtn(12,bottomContentBg,self.layerNum,bgWidth-labelViewPosX-45,bgHeight-10-30,"adj_icon_record.png",getlocal("killRace_troop_buy_record"), true)

    self.selectFontLb = GetTTFLabelWrap(getlocal("fireLand_exchangeSelectFont1"),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.selectFontLb:setAnchorPoint(ccp(0.5,1))
    self.selectFontLb:setPosition(bgWidth/2,bgHeight-80)
    self.selectFontLb:setColor(G_subTitleColor)
    bottomContentBg:addChild(self.selectFontLb)

    local function selectHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if fireLandVoApi:getExchangeLeftTimes()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30815"),28)
            do return end
        end
        local function selectCallBack(id)
            self.selectFleetId = id
            self:refreshSelectInfo()
        end
        fireLandVoApi:showSelectFleetSmallDialog(self.layerNum+1,selectCallBack,self.selectFleetId)
    end

    self.selectFleetSp = LuaCCSprite:createWithSpriteFrameName("fireLand_selectShip.png",selectHandler)
    self.selectFleetSp:setAnchorPoint(ccp(0.5,1))
    self.selectFleetSp:setPosition(self.selectFontLb:getPositionX(),self.selectFontLb:getPositionY()-self.selectFontLb:getContentSize().height-5)
    self.selectFleetSp:setTouchPriority(-(self.layerNum-1)*20-6)
    bottomContentBg:addChild(self.selectFleetSp)

    local addSp = CCSprite:createWithSpriteFrameName("fireLand_add.png")
    addSp:setPosition(getCenterPoint(self.selectFleetSp))
    addSp:setTag(101)
    self.selectFleetSp:addChild(addSp)

    local shipNameBg = LuaCCScale9Sprite:createWithSpriteFrameName("fireLand_shipNameBg.png",CCRect(5,0,5,28),function()end)
    shipNameBg:setContentSize(CCSizeMake(G_getLS(270,350),30))
    shipNameBg:setAnchorPoint(ccp(0,1))
    shipNameBg:setPosition(5,bgHeight-10)
    bottomContentBg:addChild(shipNameBg)

    self.selectNameLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_getLS(20,16),CCSizeMake(shipNameBg:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.selectNameLb:setAnchorPoint(ccp(0,0.5))
    self.selectNameLb:setPosition(20,shipNameBg:getContentSize().height/2)
    shipNameBg:addChild(self.selectNameLb)

    local function operateHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.selectFleetId==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_buffPrompt"),28)
            do return end
        end
        if fireLandVoApi:getExchangeLeftTimes()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30815"),28)
            do return end
        end
        local hasNum = tankVoApi:getBagNumForItem({key="a"..self.selectFleetId})
        local costNum,costIdx = fireLandVoApi:getExchangeCostAndIndex(self.selectFleetId)
        if hasNum<costNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fireLand_exchange_prompt"),28)
            do return end
        end
        local function confirm()
            local function operateCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    fireLandVoApi:setExchangeTimes(fireLandVoApi:getExchangeTimes()+1)
                    if sData.reward then
                        local reward=FormatItem(sData.reward)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                        end
                        G_showRewardTip(reward,true)
                    end
                    self:refreshSelectInfo()
                end
            end
            socketHelper:fireLandExchange(operateCallBack,costIdx,1,"a"..self.selectFleetId)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("fireLand_exchangePrompt",{costNum,G_getFleetName(self.selectFleetId)}),nil,self.layerNum+1)
    end
    local operateItem=GetButtonItem("ac_common_btn1.png","ac_common_btn2.png","ac_common_btn2.png",operateHandler,nil,getlocal("code_gift"),G_getLS(22,18))
    operateItem:setAnchorPoint(ccp(0.5,0.5))
    operateItem:setPosition(self.selectFleetSp:getPositionX(),45)

    local operatorBtn=CCMenu:createWithItem(operateItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    bottomContentBg:addChild(operatorBtn)

    self.fleetLeftNumLb = GetTTFLabelWrap("",G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.fleetLeftNumLb:setAnchorPoint(ccp(0.5,0))
    self.fleetLeftNumLb:setPosition(self.selectFleetSp:getPositionX(),operateItem:getPositionY()+operateItem:getContentSize().height/2+5)
    bottomContentBg:addChild(self.fleetLeftNumLb)

    local leftTimes = fireLandVoApi:getExchangeLeftTimes()
    self.exchangeLeftTimesLb = GetTTFLabelWrap(getlocal("fireLand_exchangeTimes",{leftTimes,fireLandVoApi:getConfig("exchangeLimit")}),G_getLS(20,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.exchangeLeftTimesLb:setAnchorPoint(ccp(0,1))
    self.exchangeLeftTimesLb:setPosition(20,shipNameBg:getPositionY()-shipNameBg:getContentSize().height-5)
    self.exchangeLeftTimesLb:setColor(G_subTitleColor)
    bottomContentBg:addChild(self.exchangeLeftTimesLb)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function fireLandExchangeSD:refreshSelectInfo()

    if self.selectFontLb then
        if self.selectFleetId then
            self.selectFontLb:setString(getlocal("fireLand_exchangeSelectFont2"))
        else
            self.selectFontLb:setString(getlocal("fireLand_exchangeSelectFont1"))
        end
    end

    if self.selectFleetSp then
        local fleetCfg = G_getFleetCfgByKey("a"..self.selectFleetId)
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(fleetCfg.icon)
        if frame then
            self.selectFleetSp:setDisplayFrame(frame)
            local addSp = self.selectFleetSp:getChildByTag(101)
            addSp:setVisible(false)
        end
    end

    if self.selectNameLb then
        if self.selectFleetId then
            self.selectNameLb:setString(G_getFleetName(self.selectFleetId))
        else
            self.selectNameLb:setString(getlocal("alliance_info_content"))
        end
    end

    if self.fleetLeftNumLb then
        local hasNum = tankVoApi:getBagNumForItem({key="a"..self.selectFleetId})
        local needNum = fireLandVoApi:getExchangeCostAndIndex(self.selectFleetId)
        local limitTimes = fireLandVoApi:getConfig("exchangeLimit")
        self.fleetLeftNumLb:setString(getlocal("activity_fqdzz_num",{hasNum,needNum}))
        if hasNum<needNum then
            self.fleetLeftNumLb:setColor(G_ColorRedFlower)
        else
            self.fleetLeftNumLb:setColor(G_ColorEquipGreen)
        end

        if self.exchangeLeftTimesLb then
            local leftTimes = fireLandVoApi:getExchangeLeftTimes()
            self.exchangeLeftTimesLb:setString(getlocal("fireLand_exchangeTimes",{leftTimes,limitTimes}))
        end
    end
    
end

function fireLandExchangeSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end




