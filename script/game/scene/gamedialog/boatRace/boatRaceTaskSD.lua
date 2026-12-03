-- 大洋牛仔 日常任务获取支持券
boatRaceTaskSD=smallDialog:new()

function boatRaceTaskSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc
end

function boatRaceTaskSD:init(layerNum)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(550,700)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self:show()

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height-65-55))
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setPosition(self.bgSize.width/2,self.bgSize.height-55)
    self.bgLayer:addChild(blackBg)

    local topDescLb = GetTTFLabelWrap(getlocal("boatRace_taskTopDesc",{boatRaceCfg.main.refreshShop[1],boatRaceCfg.main.refreshShop[2]}),G_t15,CCSizeMake(self.bgSize.width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0.5,0.5))
    topDescLb:setPosition(self.bgSize.width/2,35)
    self.bgLayer:addChild(topDescLb)

    self.rwdList = boatRaceVoApi:getTaskList()
    self.rwdNum = SizeOfTable(self.rwdList) + 1

    self.tvWidth = blackBg:getContentSize().width-10
    self.tvHeight = blackBg:getContentSize().height-20
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(5,10))
    blackBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("boatRace_taskTitle"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    dialogBg:addChild(titleLb)

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
end

function boatRaceTaskSD:refreshTv()
    if self.bgLayer and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function boatRaceTaskSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.rwdNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth,170)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx+1
        local cellData = self.rwdList[cellIdx-1]

        local bgWidth = self.tvWidth
        local bgHeight = 170
        local posX = G_getLS(35,15)

        local bgPicName = "ladder_shop_name_bg.png"
        if cellIdx==1 then
            bgPicName = "boatRace_titleGold.png"
        end
        local titleBgSp = CCSprite:createWithSpriteFrameName(bgPicName)
        if titleBgSp == nil then
            titleBgSp = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
        end
        titleBgSp:setAnchorPoint(ccp(0,1))
        titleBgSp:setPosition(0,bgHeight)
        cell:addChild(titleBgSp,1)

        -- 任务的进度和领奖次数
        local schedule,getTimes = 0,0 
        if cellData then
            schedule,getTimes = boatRaceVoApi:getTaskRewardInfo(cellData.key)
        end

        local titleStr
        if cellIdx==1 then
            titleStr = getlocal("boatRace_exchangeJetton")
        else
            titleStr = getlocal("boatRace_taskDesc_"..cellData.key,{FormatNumber(schedule).."/"..FormatNumber(cellData.para)})
        end
        local titleLb = GetTTFLabelWrap(titleStr,G_getLS(22,18),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(posX,titleBgSp:getContentSize().height/2)
        titleBgSp:addChild(titleLb,1)

        local jettonNum = 0
        if cellIdx==1 then
            jettonNum = boatRaceCfg.main.changeNum
        else
            jettonNum = cellData.jetton
        end
        local item = {boatrace={jetton=jettonNum}}
        item = FormatItem(item)
        item = item[1]

        local iconSp = G_getItemIcon(item,100,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(0,1))
        iconSp:setPosition(posX,titleBgSp:getPositionY()-titleBgSp:getContentSize().height-20)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(iconSp)

        local numLb = GetTTFLabel("x"..item.num,23)
        numLb:setAnchorPoint(ccp(0,0.5))
        numLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()+10,iconSp:getPositionY()-iconSp:getContentSize().height*iconSp:getScale()/2)
        cell:addChild(numLb,1)

        if cellData and cellData.key=="dl2" then
            local posY = numLb:getPositionY()
            numLb:setAnchorPoint(ccp(0,0))
            numLb:setPositionY(posY+3)

            local vipLb = GetTTFLabelWrap(getlocal("boatRace_jettonVipGive",{playerVoApi:getVipLevel(),boatRaceVoApi:getVIPFreeJetton()}),G_getLS(22,18),CCSizeMake(270,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            vipLb:setAnchorPoint(ccp(0,1))
            vipLb:setPosition(numLb:getPositionX(),posY)
            vipLb:setColor(G_subTitleColor)
            cell:addChild(vipLb,1)
        elseif cellIdx==1 then
            local posY = numLb:getPositionY()
            numLb:setAnchorPoint(ccp(0,0))
            numLb:setPositionY(posY+3)

            local limitLb = GetTTFLabelWrap(getlocal("boatRace_buyBetMoneyPrompt2",{boatRaceCfg.main.changeLimit}),G_getLS(22,18),CCSizeMake(270,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            limitLb:setAnchorPoint(ccp(0,1))
            limitLb:setPosition(numLb:getPositionX(),posY)
            limitLb:setColor(G_subTitleColor)
            cell:addChild(limitLb,1)
        end

        local function listBtnCallback()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function rewardHandler(num)
                    local item = {}
                    item.boatrace = {jetton=num}
                    local reward = FormatItem(item)
                    for k,v in pairs(reward) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(reward, true)
                    self:refreshTv()
                end
                if cellIdx==1 then
                    if boatRaceVoApi:getJettonBuyTimes()>=boatRaceCfg.main.changeLimit then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_buyBetMoneyPrompt",{boatRaceCfg.main.changeLimit}),28)
                        do return end
                    end
                    local function selectNumHandler(selectNum)
                        local jettonCost = boatRaceVoApi:getExchangeJettonPrice(selectNum)
                        if jettonCost>playerVoApi:getGems() then
                            GemsNotEnoughDialog(nil,nil,jettonCost-playerVoApi:getGems(),self.layerNum+2,jettonCost)
                            do return end
                        end
                        local function confirm()
                            local function buyCallBack(fn,data)
                                local ret,sData = base:checkServerData(data)
                                if ret==true then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_buySuccess"),28)
                                    playerVoApi:setGems(playerVoApi:getGems()-jettonCost)
                                    rewardHandler(selectNum*boatRaceCfg.main.changeNum)
                                end
                            end
                            socketHelper:boatRaceExchange(buyCallBack,boatRaceVoApi:getRaceId(),jettonCost,selectNum)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("boatRace_jettonPrompt",{jettonCost,selectNum*boatRaceCfg.main.changeNum}),nil,self.layerNum+1)
                    end
                    local showCost = {}
                    showCost.type = "gems"
                    showCost.icon = "IconGold.png"
                    local function getPrice(num)
                        return boatRaceVoApi:getExchangeJettonPrice(num)
                    end
                    showCost.getPrice = getPrice
                    tenderVoApi:showSelectNumSmallDialog(self.layerNum+1,self,boatRaceCfg.main.changeLimit-boatRaceVoApi:getJettonBuyTimes(),selectNumHandler,showCost)
                else
                    local jettonNumTmp = 0
                    if cellData.key=="dl2" then
                        jettonNumTmp = cellData.jetton + boatRaceVoApi:getVIPFreeJetton()
                    else
                        local num = math.floor(schedule/cellData.para)
                        num = num>cellData.limit and cellData.limit or num
                        jettonNumTmp = cellData.jetton*(num-getTimes)
                    end
                    local function getCallBack(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),28)
                            rewardHandler(jettonNumTmp)
                        end
                    end
                    socketHelper:boatRaceTaskReward(getCallBack,boatRaceVoApi:getRaceId(),cellData.key,jettonNumTmp)
                end
            end
        end
        local btnStr = getlocal("daily_scene_get")
        if cellIdx==1 then
            btnStr = getlocal("buy")
        end
        local btnItem = GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",listBtnCallback,nil,btnStr,G_getLS(22,18))
        btnItem:setAnchorPoint(ccp(1,0.5))
        btnItem:setPosition(bgWidth-posX,bgHeight/2-25)
        btnItem:setEnabled(false)
        local btnMenu=CCMenu:createWithItem(btnItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(btnMenu,1)

        if cellIdx==1 then
            if boatRaceVoApi:getJettonBuyTimes()>=boatRaceCfg.main.changeLimit then
                btnItem:setEnabled(false)
            else
                btnItem:setEnabled(true)
            end
        elseif cellData.key=="dl2" then
            if getTimes<cellData.limit then
                btnItem:setEnabled(true)
            end
        else
            if math.floor(schedule/cellData.para)>getTimes and getTimes<cellData.limit then
                btnItem:setEnabled(true)
            end
        end

        if cellIdx==1 then
            local gemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
            gemsSp:setAnchorPoint(ccp(1,0))
            gemsSp:setPosition(btnItem:getPositionX()-btnItem:getContentSize().width/2,btnItem:getPositionY()+btnItem:getContentSize().height/2)
            gemsSp:setScale(45/gemsSp:getContentSize().height)
            cell:addChild(gemsSp,1)

            local gemsNumLb = GetTTFLabel("x"..boatRaceVoApi:getExchangeJettonPrice(1),G_t5)
            gemsNumLb:setAnchorPoint(ccp(0,0.5))
            gemsNumLb:setPosition(gemsSp:getPositionX(),gemsSp:getPositionY()+gemsSp:getContentSize().height/2*gemsSp:getScale())
            cell:addChild(gemsNumLb,1)
        else
            local getTimesLb = GetTTFLabel(getTimes.."/"..cellData.limit,G_t5)
            getTimesLb:setAnchorPoint(ccp(0.5,0))
            getTimesLb:setPosition(btnItem:getPositionX()-btnItem:getContentSize().width/2,btnItem:getPositionY()+btnItem:getContentSize().height/2+5)
            cell:addChild(getTimesLb,1)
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


function boatRaceTaskSD:dispose()

    self.bgLayer = nil
    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
end
