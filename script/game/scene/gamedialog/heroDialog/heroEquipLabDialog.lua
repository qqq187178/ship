heroEquipLabDialog = commonDialog:new()

function heroEquipLabDialog:new(ifOpenShop,callback)
	local  nc = {
        eventCallback = callback
    }
	setmetatable(nc,self)
	self.__index=self
    self.isToday=true
    self.ifOpenShop=ifOpenShop
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dimensionalWar/dimensionalWar.plist")
	-- 新军团战的plist
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
    return nc
end

--初始化对话框面板
function heroEquipLabDialog:initTableView( )
	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
	self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-100))

    local spriteShapeH = 150
    local desTvH = 90
    local desTvY = 40
    local characterScale = 0.75
    local CharacterY1 = 550
    local CharacterY2 = 320
    local subTitleY = 50
    local bottomAddH = 0
    if G_isIphone5()==true then
        spriteShapeH = 200
        desTvH = 140
        CharacterY1=700
        CharacterY2=450
        desTvY = 57
        subTitleY = 90
        bottomAddH = 70
    elseif G_isIphoneX() == true then
        spriteShapeH = 200
        desTvH = 140
        CharacterY1=750
        CharacterY2=500
        desTvY = 57
        subTitleY = 90
        bottomAddH = 70
    end
    local spriteShapeInforY = self.bgLayer:getContentSize().height-85
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local descBgSp= CCSprite:create("public/hero/heroequip/equipLabBigBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    descBgSp:setAnchorPoint(ccp(0.5,0))
    descBgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,20))
    self.bgLayer:addChild(descBgSp)
    descBgSp:setScaleY((spriteShapeInforY-15)/descBgSp:getContentSize().height)

    
	local buildIcon = CCSprite:createWithSpriteFrameName("heroEquipIconForLab.png")
    buildIcon:setAnchorPoint(ccp(0.5,0.5))
    buildIcon:setPosition(ccp(buildIcon:getContentSize().width/2+40,spriteShapeInforY-70))
    self.bgLayer:addChild(buildIcon,1)

    local desStr = getlocal("equip_lab_desc")
    local desTv, desLabel= G_LabelTableView(CCSizeMake(380, desTvH),desStr,G_t5,kCCTextAlignmentLeft)
    desTv:setPosition(ccp(buildIcon:getPositionX()+buildIcon:getContentSize().width/2+5, spriteShapeInforY-desTvY-spriteShapeH/2+10))
    desTv:setAnchorPoint(ccp(0,0.5))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(desTv)

    local ssx=G_VisibleSizeWidth-65
    local ssy=spriteShapeInforY-50
    G_addHistoryBtn(6,self.bgLayer,self.layerNum,ssx,ssy)

    self.rateBtn = G_addRateBtn(self.bgLayer,"jlzb",self.layerNum)

    local guidSp1= CCSprite:createWithSpriteFrameName("NewCharacter01.png")
    guidSp1:setAnchorPoint(ccp(0.5,0))
	guidSp1:setPosition(ccp(90,CharacterY1))    
    self.bgLayer:addChild(guidSp1,3)
    guidSp1:setScale(characterScale)

    local guidSp2= CCSprite:createWithSpriteFrameName("NewCharacter02.png")
    guidSp2:setAnchorPoint(ccp(0.5,0))
    guidSp2:setPosition(ccp(90,CharacterY2))
    self.bgLayer:addChild(guidSp2,3)
    guidSp2:setScale(characterScale)

    local function nilFunc( ... )
        -- body
    end
    
    local descLbSp1 =  LuaCCScale9Sprite:createWithSpriteFrameName("newLetterBgNoRead.png",CCRect(285, 100, 10, 5),nilFunc)--smallGreenQuadrateBg.png  todo 测试
    descLbSp1:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,180))
    descLbSp1:setPosition(ccp(self.bgLayer:getContentSize().width/2,guidSp1:getPositionY()))
    descLbSp1:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:addChild(descLbSp1,2)
    
    local titleSpWidth = 250
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
        titleSpWidth = 320
    end
    local hotSp1=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_sub_title_bg.png",CCRect(30, 22, 1, 1),nilFunc)
    hotSp1:setContentSize(CCSizeMake(titleSpWidth,44))
    hotSp1:setAnchorPoint(ccp(0,1))
    hotSp1:setPosition(ccp(descLbSp1:getContentSize().width-titleSpWidth,descLbSp1:getContentSize().height + 10))
    descLbSp1:addChild(hotSp1,2)

    local titleStr = getlocal("get_prop_title1")
    local ifFree,timeStr = heroEquipVoApi:checkIfHasFreeLottery()
    if ifFree==false then
        titleStr=getlocal("get_prop_title3",{timeStr})
    end
    local lbSize=22
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        lbSize=18
    end
    local titleLb1 = GetTTFLabelWrap(titleStr,lbSize,CCSizeMake(hotSp1:getContentSize().width-20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb1:setAnchorPoint(ccp(0.5,0.5))
    titleLb1:setPosition(ccp(hotSp1:getContentSize().width/2 - 15, hotSp1:getContentSize().height/2 + 2))
    hotSp1:addChild(titleLb1)
    self.titleLb1=titleLb1

    local lotteryGold = heroEquipAwakeShopCfg.payTicketCost
    local lotteryTenGold = heroEquipAwakeShopCfg.payTicketTenCost
    self.lotteryTenGold=lotteryTenGold
    local function studyHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if tag==11 then
            local prop_pid = heroEquipAwakeShopCfg.payitem
            local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))
            local pid = nil
            if bagVoApi:getItemNumId(id)>0 then
                pid=1
            end
            local flag = heroEquipVoApi:checkIfHasFreeLottery()
            local function lotteryHandler(fn,data)
                local oldHeroList=heroVoApi:getHeroList()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip and sData.data.equip.report then
                        self:showHero(sData.data.equip.report[1][1],oldHeroList)
                    end
                    local getid = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                    
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                    end
       
                    if flag==true then
                        self.isToday=true
                    elseif pid==nil then
                        playerVoApi:setGems(playerVoApi:getGems() - lotteryGold)
                    else
                        bagVoApi:useItemNumId(id,1)

                    end
                    bagVoApi:addBag(getid,1)
                    if base.playIntegrateSwitch == 1 then
                        eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
                    end
     
                    self:refreshVisible()
                    self:refreshScorelb()

                end
            end
            if flag==true then
                socketHelper:equipLottery(1,nil,lotteryHandler)
            else
                if pid==nil then
                    
                    if playerVoApi:getGems()<lotteryGold then 
                        GemsNotEnoughDialog(nil,nil,lotteryGold-playerVoApi:getGems(),self.layerNum+1,lotteryGold)
                        do
                            return
                        end
                    end
                    socketHelper:equipLottery(2,nil,lotteryHandler)
                else
                    socketHelper:equipLottery(2,pid,lotteryHandler)
                end
                
            end
            
        elseif tag==12 then
            local function lotteryHandler(fn,data)
                local oldHeroList=heroVoApi:getHeroList()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip and sData.data.equip.report then
                        local reward = {}
                        for k,v in pairs(sData.data.equip.report) do
                            local item = FormatItem(v[1])
                            table.insert(reward,item[1])
                            G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num)
                        end
                        self:showTenSearch(reward)
                    end
                    local id = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                    bagVoApi:addBag(id,10)
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                    end

                    playerVoApi:setGems(playerVoApi:getGems() - lotteryTenGold)

                    self:refreshVisible()
                    self:refreshScorelb()
                end
            end
            
            if playerVoApi:getGems()<lotteryTenGold then 
                GemsNotEnoughDialog(nil,nil,lotteryTenGold-playerVoApi:getGems(),self.layerNum+1,lotteryTenGold)
                do
                    return
                end
            end
            if base.harmonyversion == 1 then
                socketHelper:equipLottery(3,nil,lotteryHandler)
            else
                local function sureCallback( ... )
                    socketHelper:equipLottery(3,nil,lotteryHandler)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallback,getlocal("dialog_title_prompt"),getlocal("sure_To_lottery_heroEquip",{lotteryTenGold}),nil,self.layerNum+2)
            end
            

        end
    end

    local studyBtn1
    if base.harmonyversion == 1 then
        local addLb1 = GetTTFLabel(getlocal("harmony_equiplab"),G_t5)

        local addbg = CCLayerColor:create(ccc4(25,36,45,200))
        addbg:setContentSize(CCSizeMake(descLbSp1:getContentSize().width,addLb1:getContentSize().height + 25))
        addLb1:setAnchorPoint(ccp(0,0.5))
        -- addLb1:setColor(G_ColorYellow2)
        addbg:addChild(addLb1)
        addLb1:setPosition(ccp(100,addbg:getContentSize().height/2))

        addbg:setAnchorPoint(ccp(0,0))
        addbg:setPosition(ccp(0,descLbSp1:getContentSize().height))
        descLbSp1:addChild(addbg) 
        studyBtn1= GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",studyHandler,1,getlocal("harmony_equiplabBuy",{1}),G_t8,51)
    else
        studyBtn1= GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",studyHandler,1,getlocal("startResearch"),G_t8,51)
    end
    studyBtn1:setAnchorPoint(ccp(1,0))
    local studyBtnMenu1 = CCMenu:createWithItem(studyBtn1)
    studyBtnMenu1:setPosition(ccp(descLbSp1:getContentSize().width-10,10));
    studyBtnMenu1:setTouchPriority(-(self.layerNum-1)*20-4);
    descLbSp1:addChild(studyBtnMenu1,3);
    studyBtn1:setTag(11)

    local freeLb = GetTTFLabelWrap(getlocal("daily_lotto_tip_2"),G_t5,CCSizeMake(100, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    freeLb:setAnchorPoint(ccp(0.5,0.5))
    studyBtn1:addChild(freeLb)
    freeLb:setPosition(ccp(studyBtn1:getContentSize().width/2,studyBtn1:getContentSize().height + 25))

    self.freeLb=freeLb

    local propSp=CCSprite:createWithSpriteFrameName("icon_equip_lab.png")
    propSp:setPosition(ccp(descLbSp1:getContentSize().width-110,105))
    descLbSp1:addChild(propSp)
    self.propSp=propSp
    propSp:setScale(0.4)

    local prop_pid = heroEquipAwakeShopCfg.payitem
    local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))

    local propStr = "1" .. "/" .. bagVoApi:getItemNumId(id)
    local propNumLb = GetTTFLabelWrap(propStr,G_t11,CCSizeMake(80, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propNumLb:setAnchorPoint(ccp(0,0.5))
    descLbSp1:addChild(propNumLb)
    propNumLb:setPosition(ccp(propSp:getPositionX()+propSp:getContentSize().width*0.4/2,propSp:getPositionY()))
    self.propNumLb=propNumLb

    local goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setPosition(ccp(descLbSp1:getContentSize().width-100,105))
    descLbSp1:addChild(goldSp)
    self.goldSp=goldSp

    local goldNumLb = GetTTFLabelWrap(lotteryGold,G_t11,CCSizeMake(50, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    goldNumLb:setAnchorPoint(ccp(0,0.5))
    descLbSp1:addChild(goldNumLb)
    goldNumLb:setPosition(ccp(goldSp:getPositionX()+goldSp:getContentSize().width/2,goldSp:getPositionY()))
    self.goldNumLb=goldNumLb


    self:refreshVisible()


    local descLbSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("newLetterBgNoRead.png",CCRect(285, 100, 10, 5),nilFunc)--smallGreenQuadrateBg.png todo 测试
    descLbSp2:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,180))
    descLbSp2:setAnchorPoint(ccp(0.5,0))
	descLbSp2:setPosition(ccp(self.bgLayer:getContentSize().width/2,guidSp2:getPositionY()))
    self.bgLayer:addChild(descLbSp2,2)

    local hotSp2=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_sub_title_bg.png",CCRect(30, 22, 1, 1),nilFunc)
    hotSp2:setContentSize(CCSizeMake(titleSpWidth,44))
    hotSp2:setAnchorPoint(ccp(0,1))
    hotSp2:setPosition(ccp(descLbSp2:getContentSize().width-titleSpWidth,descLbSp2:getContentSize().height +10))
    descLbSp2:addChild(hotSp2,2)

    local titleLb2 = GetTTFLabelWrap(getlocal("get_prop_title2"),20,CCSizeMake(hotSp2:getContentSize().width-20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb2:setAnchorPoint(ccp(0.5,0.5))
    titleLb2:setPosition(ccp(hotSp2:getContentSize().width/2 - 15, hotSp2:getContentSize().height/2 + 2))
    hotSp2:addChild(titleLb2)

    local goldIconSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIconSp2:setPosition(ccp(descLbSp2:getContentSize().width-100,105))
    descLbSp2:addChild(goldIconSp2)

    local goldLb2 = GetTTFLabelWrap(lotteryTenGold.."",G_t11,CCSizeMake(50, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    goldLb2:setAnchorPoint(ccp(0,0.5))
    goldLb2:setPosition(ccp(goldIconSp2:getPositionX()+goldIconSp2:getContentSize().width/2,goldIconSp2:getPositionY()))
    descLbSp2:addChild(goldLb2)
    
    local studyBtn2
    if base.harmonyversion == 1 then
        local addLb2 = GetTTFLabel(getlocal("harmony_equiplab"),G_t5)
        local addbg2=CCLayerColor:create(ccc4(25,36,45,200))
        addbg2:setContentSize(CCSizeMake(descLbSp2:getContentSize().width,addLb2:getContentSize().height + 25))
        addLb2:setAnchorPoint(ccp(0,0.5))
        -- addLb2:setColor(G_ColorYellow2)
        addbg2:addChild(addLb2)
        addLb2:setPosition(ccp(100,addbg2:getContentSize().height/2))

        addbg2:setAnchorPoint(ccp(0,0))
        addbg2:setPosition(ccp(0,descLbSp2:getContentSize().height))
        descLbSp2:addChild(addbg2)


        studyBtn2 = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",studyHandler,1,getlocal("harmony_equiplabBuy",{10}),G_t8,52)
    else
        studyBtn2= GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",studyHandler,1,getlocal("equip_lab_study"),G_t8,52)
    end
    studyBtn2:setAnchorPoint(ccp(1,0))
    local studyBtnMenu2 = CCMenu:createWithItem(studyBtn2)
    studyBtnMenu2:setPosition(ccp(descLbSp2:getContentSize().width-10,10));
    studyBtnMenu2:setTouchPriority(-(self.layerNum-1)*20-4);
    descLbSp2:addChild(studyBtnMenu2,3);
    studyBtn2:setTag(12)


    local desTv1, desLabel1= G_LabelTableView(CCSizeMake(250, 115),getlocal("equip_lab_desc1"),21,kCCTextAlignmentLeft)
    desTv1:setAnchorPoint(ccp(0,0.5))
    desTv1:setPosition(ccp(guidSp1:getPositionX()+guidSp1:getContentSize().width*characterScale/2, descLbSp1:getPositionY() + (descLbSp2:getContentSize().height - 115)/2))
    desTv1:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv1:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(desTv1,3)

    local desTv2, desLabel2= G_LabelTableView(CCSizeMake(250, 115),getlocal("equip_lab_desc2"),21,kCCTextAlignmentLeft)
    desTv2:setAnchorPoint(ccp(0,0.5))
    desTv2:setPosition(ccp(guidSp2:getPositionX()+guidSp2:getContentSize().width*characterScale/2, descLbSp2:getPositionY()+(descLbSp2:getContentSize().height-115)/2))
    desTv2:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv2:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(desTv2,3)


    local subTitleBg = CCSprite:createWithSpriteFrameName("dwTitleBgBlue.png")
    subTitleBg:setPosition(ccp((G_VisibleSizeWidth)/2,CharacterY2 -subTitleY))
    self.bgLayer:addChild(subTitleBg,3)


    local subTileLb = GetTTFLabel(getlocal("hasChanceGet"),G_t4)
    subTileLb:setAnchorPoint(ccp(0.5,0.5))
    subTileLb:setPosition(ccp(self.bgLayer:getContentSize().width/2, CharacterY2 -subTitleY))
    self.bgLayer:addChild(subTileLb,4)

    local infoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
    infoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, subTitleBg:getPositionY() + subTitleBg:getContentSize().height/2 - 15))
    infoLayer:setAnchorPoint(ccp(0,0))
    infoLayer:setPosition(ccp(20,15))
    self.bgLayer:addChild(infoLayer,2)
    infoLayer:setOpacity(100)

    local canReward = heroEquipAwakeShopCfg.canReward
    self.reward = FormatItem(canReward)
    local function callBack( ... )
        return self:eventHandler(...)
    end

    local hd = LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-80,150),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(40,120+bottomAddH))
    self.bgLayer:addChild(self.tv,3)

    -- 觉醒商店
    local function goShop()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local function closeCallback( ... )
            if self then
                self:refreshScorelb()
            end
        end
        heroEquipVoApi:showAwakeShop(self.layerNum+1,closeCallback)
    end

    local lbSize=25
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        lbSize=18
    end
    if G_getCurChoseLanguage() == "nl" then
        lbSize = lbSize + 2
    end
    local item = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",goShop,nil,getlocal("equip_awakenShop"),lbSize)
    local shopMenu = CCMenu:createWithItem(item)
    shopMenu:setPosition(ccp(self.bgLayer:getContentSize().width-110,60+bottomAddH))
    shopMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(shopMenu,3)

    local scoreIcon = CCSprite:createWithSpriteFrameName("icon_awaken_fragment.png")
    scoreIcon:setAnchorPoint(ccp(0.5,0.5))
    scoreIcon:setPosition(ccp(55,60+bottomAddH))
    self.bgLayer:addChild(scoreIcon,3)
    scoreIcon:setScale(0.7)

    local scoreLbSp=LuaCCScale9Sprite:createWithSpriteFrameName("heroEquip_scoreBg.png",CCRect(20, 20, 1, 1),nilFunc)
    scoreLbSp:setContentSize(CCSizeMake(100,45))
    scoreLbSp:setPosition(ccp(140,60+bottomAddH))
    self.bgLayer:addChild(scoreLbSp)
    local propKey = heroEquipAwakeShopCfg.buyitem
    local id = tonumber(propKey) or tonumber(RemoveFirstChar(propKey))
    local num = bagVoApi:getItemNumId(id)
    local scoreLb = GetTTFLabel(num,G_t11)
    scoreLb:setAnchorPoint(ccp(0.5,0.5))
    scoreLb:setPosition(getCenterPoint(scoreLbSp))
    scoreLbSp:addChild(scoreLb)
    self.scoreLb=scoreLb


    if self.ifOpenShop and self.ifOpenShop==true then
        local function closeCallback( ... )
            if self then
                self:refreshScorelb()
            end
        end
        heroEquipVoApi:showAwakeShop(self.layerNum+1,closeCallback)
    end
end

function heroEquipLabDialog:eventHandler( handler,fn,idx,cel )
	if fn=="numberOfCellsInTableView" then
		return SizeOfTable(self.reward)
	elseif fn =="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(120,120)
		return tmpSize
	elseif fn =="tableCellAtIndex" then
		local  cell = CCTableViewCell:new()
		cell:autorelease()
		cell:setAnchorPoint(ccp(0,0))
		local item=self.reward[idx+1]
		if item then
            local function checkIfClickEnable(tag,object)
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    return true
                end
                return false
            end
			local iconSp=G_getItemIcon(item,nil,true,self.layerNum,checkIfClickEnable)--这里不再直接传self.tv是因为self.tv == nil
			iconSp:setPosition(ccp(5,20))
			iconSp:setAnchorPoint(ccp(0,0.5))
			cell:addChild(iconSp)
			iconSp:setTouchPriority(-(self.layerNum-1)*20-2)

            local numLb = GetTTFLabel("X"..item.num,G_t11)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(ccp(iconSp:getContentSize().width-10, 5))
            iconSp:addChild(numLb)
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

function heroEquipLabDialog:tick()
    
    if heroEquipVoApi:checkIfHasFreeLottery()==true and self.isToday==true then
        self.isToday=false
        self:refreshVisible()
        self:refreshVisible2()
    end
    if self and self.titleLb1 then
        local titleStr = getlocal("get_prop_title1")
        local ifFree,timeStr = heroEquipVoApi:checkIfHasFreeLottery()
        if ifFree==false then
            titleStr=getlocal("get_prop_title3",{timeStr})
        end
        self.titleLb1:setString(titleStr)
    end
end

function heroEquipLabDialog:update()

end

function heroEquipLabDialog:refreshScorelb()
    print("----dmj----heroEquipLabDialog:refreshScorelb")
    local propKey = heroEquipAwakeShopCfg.buyitem
    local id = tonumber(propKey) or tonumber(RemoveFirstChar(propKey))
    local num = bagVoApi:getItemNumId(id) or 0
    if self.scoreLb then
        self.scoreLb:setString(tostring(num))
    end
end

function heroEquipLabDialog:refreshVisible()

    local prop_pid = heroEquipAwakeShopCfg.payitem
    local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))

    if heroEquipVoApi:checkIfHasFreeLottery()==true then
        self.freeLb:setVisible(true)

        self.propSp:setVisible(false)
        self.propNumLb:setVisible(false)

        self.goldSp:setVisible(false)
        self.goldNumLb:setVisible(false)

    elseif bagVoApi:getItemNumId(id)>0 then
        self.freeLb:setVisible(false)

        self.propSp:setVisible(true)
        self.propNumLb:setVisible(true)

        self.goldSp:setVisible(false)
        self.goldNumLb:setVisible(false)

        local propStr = "1" .. "/" .. bagVoApi:getItemNumId(id)
        self.propNumLb:setString(propStr)
    else
        self.freeLb:setVisible(false)

        self.propSp:setVisible(false)
        self.propNumLb:setVisible(false)

        self.goldSp:setVisible(true)
        self.goldNumLb:setVisible(true)

    end

end

function heroEquipLabDialog:showHero(reward,oldHeroList)
    if reward then
        local rewardTb=FormatItem(reward)
        local award=rewardTb[1]
        if award then
            if award.type=="h" then
                local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(award,oldHeroList)
                self:showOneSearch(4,award,self.layerNum+1,heroIsExist,addNum,nil,newProductOrder,nil,"public/hero/heroequip/equipLabBigBg.jpg")

                if award.eType=="h" and heroIsExist==false then
                    heroVoApi:getNewHeroChat(award.key)
                end

                if heroVoApi:heroHonorIsOpen()==true then
                    local hid
                    if award.eType=="h" then 
                        hid=award.key
                    elseif award.eType=="s" then
                        hid=heroCfg.soul2hero[award.key]
                    end 
                    if hid and heroVoApi:getIsHonored(hid)==true then
                        local pid=heroCfg.getSkillItem
                        local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                        bagVoApi:addBag(id,addNum)
                    end
                end
            else
                G_addPlayerAward(award.type,award.key,award.id,award.num,false,true)
                self:showOneSearch(4,award,self.layerNum+1,nil,nil,nil,nil,nil,"public/hero/heroequip/equipLabBigBg.jpg")
            end
        end
    end
end

function heroEquipLabDialog:showTenSearch(reward)
    if self.bgLayer==nil then
        do return end
    end
    if(self.rateBtn)then
        self.rateBtn:setVisible(false)
    end

    if self.tenHuaBg==nil then
        local function callback()
            if self.isAction==false then
                for k,v in pairs(self.spTb) do
                    v[1]:stopAllActions()
                    v[1]:setScale(v[2])
                    self.isAction=true

                    if self.guangSpTb[k] then
                        self.guangSpTb[k]:stopAllActions()
                        self.guangSpTb[k]:setScale(1)
                        local rotateBy = CCRotateBy:create(4,360)
                        local reverseBy = rotateBy:reverse()
                        self.guangSpTb[k]:runAction(CCRepeatForever:create(reverseBy))
                        -- guangSpTb[k]:runAction(CCRepeatForever:create(rotateBy))
                    end

                    if self.guangSpTb2[k] then
                        self.guangSpTb2[k]:stopAllActions()
                        self.guangSpTb2[k]:setScale(1)
                        local rotateBy = CCRotateBy:create(4,360)
                        -- local reverseBy = rotateBy:reverse()
                        -- self.guangSpTb2[k]:runAction(CCRepeatForever:create(reverseBy))
                        self.guangSpTb2[k]:runAction(CCRepeatForever:create(rotateBy))
                    end
                    
                end
                self.againBtn:setVisible(true)
                self.okBtn:setVisible(true)
            end
        end
        self.tenHuaBg=LuaCCSprite:createWithFileName("public/hero/heroequip/equipLabBigBg.jpg",callback)
        -- self.tenHuaBg:setAnchorPoint(ccp(0,0))
        -- self.tenHuaBg:setPosition(ccp(0,0))
        self.bgLayer:addChild(self.tenHuaBg,10)
        -- self.tenHuaBg:setColor(ccc3(150, 150, 150))
        self.tenHuaBg:setScaleX(620/self.tenHuaBg:getContentSize().width)
        self.tenHuaBg:setScaleY((G_VisibleSize.height-100)/self.tenHuaBg:getContentSize().height)
        self.tenHuaBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
        self.tenHuaBg:setTouchPriority(-(self.layerNum-1)*20-10)

        self.tenSearchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),callback)
        self.bgLayer:addChild(self.tenSearchBg,10)
        -- self.tenSearchBg:setColor(ccc3(150, 150, 150))
        self.tenSearchBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-100))
        self.tenSearchBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
        self.tenSearchBg:setTouchPriority(-(self.layerNum-1)*20-10)
        self.tenSearchBg:setOpacity(0)

        -- self.titleBG = LuaCCScale9Sprite:createWithSpriteFrameName("equip_titleBg.png",CCRect(55, 41, 1, 1),callback)
        -- self.titleBG:setContentSize(CCSizeMake(640,100))
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        self.titleBG=LuaCCSprite:createWithFileName("boatImage/story/chapter/story_ui_top.png",callback)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        self.bgLayer:addChild(self.titleBG,10)
        self.titleBG:setAnchorPoint(ccp(0,1))
        self.titleBG:setPosition(0, self.bgLayer:getContentSize().height)
        self.titleBG:setTouchPriority(-(self.layerNum-1)*20-10)

        local titleStr = getlocal("equip_lab_title")
        if titleStr~=nil then
            if G_getCurChoseLanguage() == "de" or G_getCurChoseLanguage() == "en" or G_getCurChoseLanguage() =="in" or G_getCurChoseLanguage() =="thai"  or G_getCurChoseLanguage() =="ru" or G_getCurChoseLanguage()=="pt" or G_getCurChoseLanguage()=="fr" then
                self.titlb = GetTTFLabelWrap(titleStr,G_t1,CCSizeMake(self.bgLayer:getContentSize().width-220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
            else
                self.titlb = GetTTFLabel(titleStr,G_t1)
            end
            self.titlb:setPosition(ccp(self.titleBG:getContentSize().width/2,self.titleBG:getContentSize().height/2))
            self.titleBG:addChild(self.titlb,10);
        end

    else
        self.tenSearchBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
        self.tenSearchBg:setVisible(true)

        self.tenHuaBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
        self.tenHuaBg:setVisible(true)

        self.titleBG:setPosition(0, self.bgLayer:getContentSize().height)
        self.titleBG:setVisible(true)

    end

    local propKey = heroEquipAwakeShopCfg.buyitem
    local name,pic,desc=getItem(propKey,"p")
    local titleLb = GetTTFLabelWrap(getlocal("equip_getReward",{name .. "*" .. 10}),G_t4,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(320,self.tenSearchBg:getContentSize().height-70))
    self.tenSearchBg:addChild(titleLb)
    -- titleLb:setColor(G_ColorYellow2)

    self.isAction = false

    local spTb={}
    local guangSpTb={}
    local guangSpTb2={}
    local subH = 170
    if G_isIphone5()==true then
        subH=190
    elseif G_isIphoneX() == true then
        subH=240
    end
    local nameSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" and G_getCurChoseLanguage()~="ko" then
        nameSize = 18
    end
    for k,v in pairs(reward) do
        
        local i=math.ceil(k/3)
        local j=k%3
        if j==0 then
            j=3
        end

        local sp,spScale = G_getItemIcon(v,100,false,nil,nil,nil,nil,nil,nil,nil,100)
        self.tenSearchBg:addChild(sp,4)
       
        -- sp:setAnchorPoint(ccp(0,0.5))
        sp:setPosition(68+(j-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
        if k==10 then
            sp:setPosition(68+(2-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
        end

        local nameLb = GetTTFLabelWrap(v.name .. "x" .. v.num,G_t11,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameLb:setPosition(ccp(sp:getContentSize().width/2,-30))
        sp:addChild(nameLb)
        sp:setScale(0.0001)
        table.insert(spTb,{sp,spScale})

       

        local flag = self:isAddHuangguang(v.key)
        if flag == true then
            -- 按钮点击加粒子特效
            -- local guangSp = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            local guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            self.tenSearchBg:addChild(guangSp,1)
            guangSp:setPosition(68+(j-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
            if k==10 then
                guangSp:setPosition(68+(2-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
            end
            guangSp:setScale(0.0001)
            guangSpTb[k]=guangSp

            -- local guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            local guangSp = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            self.tenSearchBg:addChild(guangSp,20)
            guangSp:setPosition(68+(j-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
            if k==10 then
                guangSp:setPosition(68+(2-1)*200+50, self.tenSearchBg:getContentSize().height-subH-(i-1)*160)
            end
            guangSp:setScale(0.0001)
            guangSpTb2[k]=guangSp
        end
    end

    for k,v in pairs(spTb) do
        local time = (k-1)*0.7

         if guangSpTb[k] then
            local delay=CCDelayTime:create(time)
            local scaleTo1 = CCScaleTo:create(0.5,1.2)
            local scaleTo2 = CCScaleTo:create(0.1,1)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(scaleTo1)
            acArr:addObject(scaleTo2)

            local function callback()
                local rotateBy = CCRotateBy:create(4,360)
                local reverseBy = rotateBy:reverse()
                guangSpTb[k]:runAction(CCRepeatForever:create(reverseBy))
                -- guangSpTb[k]:runAction(CCRepeatForever:create(rotateBy))
            end
            local callFunc=CCCallFunc:create(callback)
            acArr:addObject(callFunc)

            local seq=CCSequence:create(acArr)
            guangSpTb[k]:runAction(seq)
        end


         if guangSpTb2[k] then
            local delay=CCDelayTime:create(time)
            local scaleTo1 = CCScaleTo:create(0.6,1.2)
            local scaleTo2 = CCScaleTo:create(0.1,1)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(scaleTo1)
            acArr:addObject(scaleTo2)

            local function callback()
                local rotateBy = CCRotateBy:create(4,360)
                -- local reverseBy = rotateBy:reverse()
                -- guangSpTb2[k]:runAction(CCRepeatForever:create(reverseBy))
                guangSpTb2[k]:runAction(CCRepeatForever:create(rotateBy))
            end
            local callFunc=CCCallFunc:create(callback)
            acArr:addObject(callFunc)

            local seq=CCSequence:create(acArr)
            guangSpTb2[k]:runAction(seq)
        end



        local delay=CCDelayTime:create(time)
        local scaleTo1 = CCScaleTo:create(0.3,v[2] + 0.2)
        local scaleTo2 = CCScaleTo:create(0.05,v[2])
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        if k==10 then
            local function callback()
                self.isAction=true
                self.againBtn:setVisible(true)
                self.okBtn:setVisible(true)
            end
            local callFunc=CCCallFunc:create(callback)
            acArr:addObject(callFunc)
        end
        local seq=CCSequence:create(acArr)
        v[1]:runAction(seq)
    end

    self.guangSpTb=guangSpTb
    self.guangSpTb2=guangSpTb2
    self.spTb=spTb

    local function ok()
        self.tenSearchBg:setPosition(ccp(0,999999))
        self.tenSearchBg:setVisible(false)
        self.tenSearchBg:removeAllChildrenWithCleanup(true)

        self.titleBG:setPosition(ccp(0,999999))
        self.titleBG:setVisible(false)

        self.tenHuaBg:setPosition(ccp(0,999999))
        self.tenHuaBg:setVisible(false)

        if(self.rateBtn)then
            self.rateBtn:setVisible(true)
        end
    end

    local subWidth=160
    local okItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",ok,nil,getlocal("confirm"),G_t8,100)
    local okBtn=CCMenu:createWithItem(okItem)
    okBtn:setTouchPriority(-(self.layerNum+1)*20-1)
    okBtn:setAnchorPoint(ccp(0.5,0.5))
    okBtn:setPosition(ccp(320-subWidth,50))
    self.tenSearchBg:addChild(okBtn)
    okBtn:setVisible(false)
    self.okBtn=okBtn
    local okLabel = tolua.cast(okItem:getChildByTag(100),"CCLabelTTF")
    okLabel:setPosition(ccp(okItem:getContentSize().width/2,okItem:getContentSize().height/2 + 5))

    local function tenCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function lotteryHandler(fn,data)
            local oldHeroList=heroVoApi:getHeroList()
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.equip and sData.data.equip.report then
                    local reward = {}
                    for k,v in pairs(sData.data.equip.report) do
                        local item = FormatItem(v[1])
                        table.insert(reward,item[1])
                        G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num)
                    end
                    self:showTenSearch(reward)
                end
                local id = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                bagVoApi:addBag(id,10)
                if sData and sData.data and sData.data.equip then
                    heroEquipVoApi:formatData(sData.data.equip)
                end

                playerVoApi:setGems(playerVoApi:getGems() - self.lotteryTenGold)

                self:refreshVisible()
                self:refreshScorelb()
            end
        end
        
        if playerVoApi:getGems()<self.lotteryTenGold then 
            GemsNotEnoughDialog(nil,nil,self.lotteryTenGold-playerVoApi:getGems(),self.layerNum+1,self.lotteryTenGold)
            do
                return
            end
        end
        
        if base.harmonyversion == 1 then
            self.tenSearchBg:removeAllChildrenWithCleanup(true)
            socketHelper:equipLottery(3,nil,lotteryHandler)
        else
            local function sureCallback( ... )
                self.tenSearchBg:removeAllChildrenWithCleanup(true)
                socketHelper:equipLottery(3,nil,lotteryHandler)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallback,getlocal("dialog_title_prompt"),getlocal("sure_To_lottery_heroEquip",{self.lotteryTenGold}),nil,self.layerNum+2)
        end
    end
    local itemStr = getlocal("heroEquip_again")
    if base.harmonyversion == 1 then
        itemStr = getlocal("harmony_heroEquip_again")
    end
    local againItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",tenCallback,nil,itemStr,G_t8,100)
    local againBtn=CCMenu:createWithItem(againItem)
    againBtn:setTouchPriority(-(self.layerNum+1)*20-1)
    againBtn:setAnchorPoint(ccp(0.5,0.5))
    againBtn:setPosition(ccp(320+subWidth,50))
    self.tenSearchBg:addChild(againBtn)
    againBtn:setVisible(false)
    self.againBtn=againBtn
    local againLabel = tolua.cast(againItem:getChildByTag(100),"CCLabelTTF")
    againLabel:setPosition(ccp(againItem:getContentSize().width/2,againItem:getContentSize().height/2 + 5))

    local moneyNode = CCNode:create()

    local goldIconSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIconSp2:setAnchorPoint(ccp(0,0.5))
    moneyNode:addChild(goldIconSp2)

    local goldLb2 = GetTTFLabel(self.lotteryTenGold,G_t11)
    goldLb2:setAnchorPoint(ccp(0,0.5))
    moneyNode:addChild(goldLb2)

    local moneyLabelWidth = goldIconSp2:getContentSize().width + goldLb2:getContentSize().width
    moneyNode:setContentSize(CCSizeMake(moneyLabelWidth,goldLb2:getContentSize().height))
    goldIconSp2:setPosition(ccp(0,moneyNode:getContentSize().height/2))
    goldLb2:setPosition(ccp(goldIconSp2:getContentSize().width,moneyNode:getContentSize().height/2))

    moneyNode:setPosition(ccp((againItem:getContentSize().width - moneyLabelWidth)/2,againItem:getContentSize().height+10))
    moneyNode:setAnchorPoint(ccp(0,0.5))
    againItem:addChild(moneyNode)


    if G_isIphone5()==true or G_isIphoneX() == true then
        okBtn:setPosition(ccp(320-subWidth,150))
        againBtn:setPosition(ccp(320+subWidth,150))
    end

end

function heroEquipLabDialog:showOneSearch(type,item,layerNum,heroIsExist,addSoulNum,callback,newProductOrder,score,scenePic)
    if self.myLayer==nil then
        self.myLayer=CCLayer:create()
        self.bgLayer:addChild(self.myLayer,layerNum)
    end
   
    if(self.rateBtn)then
        self.rateBtn:setVisible(false)
    end

    local layer = CCLayer:create()
    self.myLayer:addChild(layer,2)

    local function callback()
     
    end
    local diPic = "story/CheckpointBg.jpg"
    if scenePic then
        diPic = scenePic
    end
    local sceneSp=LuaCCSprite:createWithFileName(diPic,callback)
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum)*20-1)
    self.myLayer:addChild(sceneSp)
    -- sceneSp:setColor(ccc3(150, 150, 150))
    if G_isIphone5()==true or G_isIphoneX() == true then
        sceneSp:setScaleY(1.2)
    end

    if scenePic then
        sceneSp:setScaleY(G_VisibleSizeHeight/sceneSp:getContentSize().height)
        sceneSp:setScaleX(G_VisibleSizeWidth/sceneSp:getContentSize().width)
    end
    
    local function showParticle1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS,10)

        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS2,11)
    end

    local function showParticle2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS,12)
    end

    local function callback2()
        local mIcon
        if item.type=="h" then
            if item.eType=="h" then
                mIcon=heroVoApi:getHeroIcon(item.key,item.num)
            else
                mIcon=heroVoApi:getHeroIcon(item.key,1,false)
            end
        else
            mIcon=G_getItemIcon(item,100,false,layerNum)
        end
        if mIcon then
            local function callback3()
                local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
                starParticleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
                starParticleS:setScale(1.5)
                layer:addChild(starParticleS,20)
                

                local particleName = "public/superEquip/superEquipGetyellow.plist"
                local starParticleS = CCParticleSystemQuad:create(particleName)
                starParticleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
                starParticleS:setScale(1.8)
                layer:addChild(starParticleS)

                local descStr=""
                local nameStr=item.name or ""
                if item.type=="h" and item.eType=="h" then
                else
                    nameStr=nameStr.."x"..item.num
                end
                if type==1 then
                    descStr=getlocal("getNewHeroDesc")
                elseif type==2 then
                    descStr=getlocal("getNewSoulDesc")
                elseif type==4 then
                    local propKey = heroEquipAwakeShopCfg.buyitem
                    local name,pic,desc=getItem(propKey,"p")
                    descStr=getlocal("equip_getReward",{name .. "*" .. 1})
                else
                    descStr=getlocal("getNewPropDesc")
                end
                local lb=GetTTFLabelWrap(descStr,G_t1,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lb:setPosition(ccp(320,G_VisibleSizeHeight-150))
                -- lb:setColor(G_ColorYellowPro)
                layer:addChild(lb,11)

                local nameBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
                nameBg:setPosition(ccp(320,G_VisibleSizeHeight/2-80))
                layer:addChild(nameBg)

                local nameLb=GetTTFLabel(nameStr,G_t11)
                nameLb:setPosition(getCenterPoint(nameBg))
                -- nameLb:setColor(G_ColorYellowPro)
                nameBg:addChild(nameLb,11)

                if addSoulNum and addSoulNum>0 then
                    local hid
                    if item.type=="h" then
                        if item.eType=="h" then
                            hid=item.key
                        elseif item.eType=="s" then
                            hid=heroCfg.soul2hero[item.key]
                        end
                    end
                    local existStr=""
                    if hid and heroVoApi:getIsHonored(hid)==true and heroVoApi:heroHonorIsOpen()==true then
                        existStr=getlocal("hero_honor_recruit_honored_hero",{addSoulNum})
                    elseif type==1 and heroIsExist==true then
                        if newProductOrder then
                            existStr=getlocal("hero_breakthrough_desc",{newProductOrder})
                        else
                            existStr=getlocal("alreadyHasDesc",{addSoulNum})
                        end
                    end
                    if existStr and existStr~="" then
                        local existLb=GetTTFLabelWrap(existStr,G_t5,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        existLb:setPosition(ccp(320,300))
                        -- existLb:setColor(G_ColorYellowPro)
                        layer:addChild(existLb,11)
                    end
                end
                if score and score~="" then
                        local scoreLb=GetTTFLabelWrap(getlocal("serverwar_get_point")..score,G_t5,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        scoreLb:setPosition(ccp(320,350))
                        -- scoreLb:setColor(G_ColorYellowPro)
                        layer:addChild(scoreLb,777)
                end
                local function ok( ... )
                    self.myLayer:removeFromParentAndCleanup(true)
                    self.freeLb1=nil

                    self.propSp1=nil
                    self.propNumLb1=nil

                    self.goldSp1=nil
                    self.goldNumLb1=nil
                    self.myLayer=nil
                    if callback then
                        callback()
                    end
                    if(self.rateBtn)then
                        self.rateBtn:setVisible(true)
                    end
                end

                local subWidth=160
                local okItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",ok,nil,getlocal("confirm"),G_t8,100)
                local okBtn=CCMenu:createWithItem(okItem)
                okBtn:setTouchPriority(-(layerNum)*20-2)
                okBtn:setAnchorPoint(ccp(1,0.5))
                okBtn:setPosition(ccp(320-subWidth,150))
                layer:addChild(okBtn,11)
                local okLabel = tolua.cast(okItem:getChildByTag(100),"CCLabelTTF")
                okLabel:setPosition(ccp(okItem:getContentSize().width/2,okItem:getContentSize().height/2 + 5))

                local lotteryGold = heroEquipAwakeShopCfg.payTicketCost
                local function oneCallback()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end


                    local prop_pid = heroEquipAwakeShopCfg.payitem
                    local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))
                    local pid = nil
                    if bagVoApi:getItemNumId(id)>0 then
                        pid=1
                    end
                    local flag = heroEquipVoApi:checkIfHasFreeLottery()
                    local function lotteryHandler(fn,data)
                        local oldHeroList=heroVoApi:getHeroList()
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.equip and sData.data.equip.report then
                                self:showHero(sData.data.equip.report[1][1],oldHeroList)
                            end
                            local getid = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                            
                            if sData and sData.data and sData.data.equip then
                                heroEquipVoApi:formatData(sData.data.equip)
                            end
               
                            if flag==true then
                                self.isToday=true
                            elseif pid==nil then
                                playerVoApi:setGems(playerVoApi:getGems() - lotteryGold)
                            else
                                bagVoApi:useItemNumId(id,1)

                            end
                            bagVoApi:addBag(getid,1)
                            if base.playIntegrateSwitch == 1 then
                                eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
                            end
                            self:refreshVisible()
                            self:refreshScorelb()

                        end
                    end
                    if flag==true then
                        layer:removeFromParentAndCleanup(true)
                        self.freeLb1=nil

                        self.propSp1=nil
                        self.propNumLb1=nil

                        self.goldSp1=nil
                        self.goldNumLb1=nil
                        socketHelper:equipLottery(1,nil,lotteryHandler)
                    else
                        if pid==nil then
                            
                            if playerVoApi:getGems()<lotteryGold then 
                                GemsNotEnoughDialog(nil,nil,lotteryGold-playerVoApi:getGems(),layerNum+1,lotteryGold)
                                do
                                    return
                                end
                            end
                            layer:removeFromParentAndCleanup(true)
                            self.freeLb1=nil

                            self.propSp1=nil
                            self.propNumLb1=nil

                            self.goldSp1=nil
                            self.goldNumLb1=nil
                            socketHelper:equipLottery(2,nil,lotteryHandler)
                        else
                            layer:removeFromParentAndCleanup(true)
                            self.freeLb1=nil

                            self.propSp1=nil
                            self.propNumLb1=nil

                            self.goldSp1=nil
                            self.goldNumLb1=nil
                            socketHelper:equipLottery(2,pid,lotteryHandler)
                        end
                        
                    end
                end
                local itemStr = getlocal("heroEquip_again")
                if base.harmonyversion == 1 then
                    itemStr = getlocal("harmony_heroEquip_again")
                end
                local againItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",oneCallback,nil,itemStr,G_t8,100)
                local againBtn=CCMenu:createWithItem(againItem)
                againBtn:setTouchPriority(-(self.layerNum+1)*20-2)
                againBtn:setAnchorPoint(ccp(0.5,0.5))
                againBtn:setPosition(ccp(320+subWidth,150))
                layer:addChild(againBtn,11)
                local againLabel = tolua.cast(againItem:getChildByTag(100),"CCLabelTTF")
                againLabel:setPosition(ccp(againItem:getContentSize().width/2,againItem:getContentSize().height/2 + 5))

                local height=againItem:getContentSize().height+10
                local freeLb = GetTTFLabelWrap(getlocal("daily_lotto_tip_2"),G_t5,CCSizeMake(100, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                freeLb:setAnchorPoint(ccp(0.5,0.5))
                againItem:addChild(freeLb)
                freeLb:setPosition(ccp(againItem:getContentSize().width-140,height))
                self.freeLb1=freeLb


                local propSp=CCSprite:createWithSpriteFrameName("icon_equip_lab.png")
                propSp:setPosition(ccp(againItem:getContentSize().width-150,height))
                againItem:addChild(propSp)
                propSp:setScale(0.4)
                self.propSp1=propSp

                local prop_pid = heroEquipAwakeShopCfg.payitem
                local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))

                local propStr = "1" .. "/" .. bagVoApi:getItemNumId(id)
                local propNumLb = GetTTFLabelWrap(propStr,G_t11,CCSizeMake(80, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                propNumLb:setAnchorPoint(ccp(0,0.5))
                againItem:addChild(propNumLb)
                propNumLb:setPosition(ccp(propSp:getPositionX()+propSp:getContentSize().width*0.4/2,propSp:getPositionY()))
                self.propNumLb1=propNumLb

                local moneyNode = CCNode:create()

                local goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
                goldSp:setAnchorPoint(ccp(0,0.5))
                moneyNode:addChild(goldSp)
                self.goldSp1=goldSp

                local goldNumLb = GetTTFLabel(lotteryGold,G_t11)
                goldNumLb:setAnchorPoint(ccp(0,0.5))
                moneyNode:addChild(goldNumLb)
                self.goldNumLb1=goldNumLb

                local moneyLabelWidth = goldSp:getContentSize().width + goldNumLb:getContentSize().width
                moneyNode:setContentSize(CCSizeMake(moneyLabelWidth,goldNumLb:getContentSize().height))
                goldSp:setPosition(ccp(0,moneyNode:getContentSize().height/2))
                goldNumLb:setPosition(ccp(goldSp:getContentSize().width,moneyNode:getContentSize().height/2))

                moneyNode:setPosition(ccp((againItem:getContentSize().width - moneyLabelWidth)/2,againItem:getContentSize().height+10))
                moneyNode:setAnchorPoint(ccp(0,0.5))
                againItem:addChild(moneyNode)

                self:refreshVisible2()
            end
            mIcon:setScale(0)
            mIcon:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
            layer:addChild(mIcon,11)
            local ccScaleTo = CCScaleTo:create(0.6,150/mIcon:getContentSize().width)
            local ccScaleTo1 = CCScaleTo:create(0.1,(150+100)/mIcon:getContentSize().width)
            local ccScaleTo2 = CCScaleTo:create(0.1,150/mIcon:getContentSize().width)
            local callFunc3=CCCallFunc:create(callback3)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            local seq=CCSequence:create(acArr)
            mIcon:runAction(seq)
        end
    end
    local callFunPar1=CCCallFunc:create(showParticle1)
    local callFunPar2=CCCallFunc:create(showParticle2)

    local callFunc2=CCCallFunc:create(callback2)

    local delay=CCDelayTime:create(0.2)
    local acArr=CCArray:create()
    acArr:addObject(callFunPar1)
    acArr:addObject(delay)
    acArr:addObject(callFunPar2)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)
end

function heroEquipLabDialog:refreshVisible2()

    local prop_pid = heroEquipAwakeShopCfg.payitem
    local id = tonumber(prop_pid) or tonumber(RemoveFirstChar(prop_pid))

    if self.freeLb1==nil or self.propSp1==nil or self.propNumLb1==nil or self.goldSp1==nil or self.goldNumLb1==nil then
        return
    end

    if heroEquipVoApi:checkIfHasFreeLottery()==true then
        self.freeLb1:setVisible(true)

        self.propSp1:setVisible(false)
        self.propNumLb1:setVisible(false)

        self.goldSp1:setVisible(false)
        self.goldNumLb1:setVisible(false)

    elseif bagVoApi:getItemNumId(id)>0 then
        self.freeLb1:setVisible(false)

        self.propSp1:setVisible(true)
        self.propNumLb1:setVisible(true)

        self.goldSp1:setVisible(false)
        self.goldNumLb1:setVisible(false)

        local propStr = "1" .. "/" .. bagVoApi:getItemNumId(id)
        self.propNumLb1:setString(propStr)
    else
        self.freeLb1:setVisible(false)

        self.propSp1:setVisible(false)
        self.propNumLb1:setVisible(false)

        self.goldSp1:setVisible(true)
        self.goldNumLb1:setVisible(true)

    end

end

function heroEquipLabDialog:isAddHuangguang(key)
    for k,v in pairs(self.reward) do
        if v.key==key then
            return true
        end
    end
    return false
end

function heroEquipLabDialog:dispose( ... )
    self.tv = nil
    if self and self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.tenHuaBg=nil
    self.tenSearchBg=nil
    self.titleBG=nil
    self.titlb=nil

    if self.eventCallback then
        self.eventCallback()
        self.eventCallback = nil

    end
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/dimensionalWar/dimensionalWar.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/dimensionalWar/dimensionalWar.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.pvr.ccz")
end
