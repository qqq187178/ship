
-- 精英战舰入口界面
eliteShipDialog=commonDialog:new()

function eliteShipDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/eliteShip/eliteShipImage.plist")
    spriteController:addTexture("public/eliteShip/eliteShipImage.pvr.ccz")
    return nc
end

function eliteShipDialog:initTableView()

    self.panelLineBg:setVisible(false)

    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("eliteShip_buildInfo1"),
            getlocal("eliteShip_buildInfo2"),
            getlocal("eliteShip_buildInfo3",{eliteShipVoApi:getBuildMaxLv()}),
            getlocal("eliteShip_buildInfo4",{eliteShipCfg.lvParam})
        }
        table.insert(strTb," ")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0,0.5))
    infoItem:setPosition(25,G_VisibleSizeHeight-123)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu,2)

    local posY = G_VisibleSizeHeight - G_is5x(440,420)
    self.funcBtnTvHeight = posY - 15

    self:initBuildContent()

    local rowNum = 2
    local btnNum = 2
    local cellNum = math.ceil(btnNum/rowNum)
    local cellWidth = G_VisibleSizeWidth
    local cellHeight = 452
    local tableView
    local function clickCell(p1,p2,tag)
        if tableView then
            if tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
                if tag==101 then
                    eliteShipVoApi:showMainDialog(self.layerNum+1)
                else
                    eliteShipVoApi:showSkillDialog(self.layerNum+1)
                end
            end
        end
    end
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for btnIdx=1,rowNum do

                local cellIdx = idx*rowNum + btnIdx

                local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("eliteShip_functionBtn"..(cellIdx%2)..".png", CCRect(5, 5, 1, 1), clickCell)
                cellBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                cellBg:setAnchorPoint(ccp(0.5, 0.5))
                cellBg:setPosition(cellWidth/4+((cellIdx-1)%2)*cellWidth/2+(math.pow(-1,cellIdx-1)*4),cellHeight/2)
                cellBg:setTag(100+cellIdx)
                cell:addChild(cellBg)
                self:addBtnAction(cellBg,(cellIdx%2))

                local btnNameLb = GetTTFLabelWrap(getlocal("eliteShip_function"..cellIdx),G_getLS(22,16),CCSizeMake(cellBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                btnNameLb:setAnchorPoint(ccp(0.5,0.5))
                btnNameLb:setPosition(cellBg:getContentSize().width/2,cellBg:getContentSize().height-30)
                cellBg:addChild(btnNameLb)

                local enterLb = GetTTFLabelWrap(getlocal("eliteShip_clickEnter"),G_getLS(26,22),CCSizeMake(cellBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
                enterLb:setAnchorPoint(ccp(0.5,0.5))
                enterLb:setPosition(cellBg:getContentSize().width/2,55)
                cellBg:addChild(enterLb)

                local fade1 = CCFadeTo:create(1,125)
                local scale1 = CCScaleTo:create(1,0.9)
                local fade2 = CCFadeTo:create(1,255)
                local scale2 = CCScaleTo:create(1,1)
                local spawn1 = G_getActionSpawn({fade1,scale1})
                local spawn2 = G_getActionSpawn({fade2,scale2})
                local seq = G_getActionSequence({spawn1,spawn2})
                local repeat1 = CCRepeatForever:create(seq)
                enterLb:runAction(repeat1)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.funcBtnTvHeight),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tableView:setPosition(0,15)
    self.bgLayer:addChild(tableView,2)
    tableView:setMaxDisToBottomOrTop(50)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(G_VisibleSizeWidth/2, 0)
    self.bgLayer:addChild(bottomBg,1)
end

function eliteShipDialog:addBtnAction(parent,acType)

    if acType==1 then

        local huangzhen1 = CCSprite:createWithSpriteFrameName("es_huang_zhen1.png")
        huangzhen1:setPosition(getCenterPoint(parent))
        G_setBlendFunc(huangzhen1,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(huangzhen1)

        local huangzhen1Rotate = CCRotateBy:create(3,-90)
        local huangzhen1Repeat = CCRepeatForever:create(huangzhen1Rotate)
        huangzhen1:runAction(huangzhen1Repeat)

        local huangzhen2 = CCSprite:createWithSpriteFrameName("es_huang_zhen2.png")
        huangzhen2:setPosition(getCenterPoint(parent))
        G_setBlendFunc(huangzhen2,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(huangzhen2)

        local huangzhen2Rotate = CCRotateBy:create(3,90)
        local huangzhen2Repeat = CCRepeatForever:create(huangzhen2Rotate)
        huangzhen2:runAction(huangzhen2Repeat)

        local huang_chuan = CCSprite:createWithSpriteFrameName("es_huang_chuan.png")
        huang_chuan:setPosition(getCenterPoint(parent))
        parent:addChild(huang_chuan)

        local huang_chuan1 = CCSprite:createWithSpriteFrameName("es_huang_chuan1.png")
        huang_chuan1:setPosition(getCenterPoint(parent))
        huang_chuan1:setOpacity(0)
        G_setBlendFunc(huang_chuan1,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(huang_chuan1)

        local huang_chuan2 = CCSprite:createWithSpriteFrameName("es_huang_chuan2.png")
        huang_chuan2:setPosition(getCenterPoint(parent))
        huang_chuan2:setOpacity(128)
        G_setBlendFunc(huang_chuan2,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(huang_chuan2)

        local huang_glow = CCSprite:createWithSpriteFrameName("es_huang_glow.png")
        huang_glow:setPosition(getCenterPoint(parent))
        huang_glow:setOpacity(191)
        G_setBlendFunc(huang_glow,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(huang_glow)

        local acList = {}
        for k=1,3 do
            table.insert(acList,CCScaleTo:create(1,1.15))
            table.insert(acList,CCScaleTo:create(1,1))
        end
        local chuan1ScaleSeq = G_getActionSequence(acList)

        acList = {}
        for k=1,3 do
            table.insert(acList,CCFadeTo:create(0.2,255))
            table.insert(acList,CCFadeTo:create(0.8,0))
            table.insert(acList,CCFadeTo:create(1,0))
        end
        local chuan1FadeSeq = G_getActionSequence(acList)
        local chuan1Spawn = G_getActionSpawn({chuan1ScaleSeq,chuan1FadeSeq})
        local chuan1Repeat = CCRepeatForever:create(chuan1Spawn)
        huang_chuan1:runAction(chuan1Repeat)

        acList = {}
        for k=1,3 do
            table.insert(acList,CCFadeTo:create(1,0))
            table.insert(acList,CCFadeTo:create(1,128))
        end
        local chuan2FadeSeq = G_getActionSequence(acList)
        local chuan2Repeat = CCRepeatForever:create(chuan2FadeSeq)
        huang_chuan2:runAction(chuan2Repeat)

        acList = {}
        for k=1,6 do
            table.insert(acList,CCFadeTo:create(0.5,38))
            table.insert(acList,CCFadeTo:create(0.5,191))
        end
        local glowFadeSeq = G_getActionSequence(acList)
        local glowRepeat = CCRepeatForever:create(glowFadeSeq)
        huang_glow:runAction(glowRepeat)
    else
        local lanzhen1 = CCSprite:createWithSpriteFrameName("es_lan_zhen1.png")
        lanzhen1:setPosition(getCenterPoint(parent))
        G_setBlendFunc(lanzhen1,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(lanzhen1)

        local lanzhen1Rotate = CCRotateBy:create(3,-90)
        local lanzhen1Repeat = CCRepeatForever:create(lanzhen1Rotate)
        lanzhen1:runAction(lanzhen1Repeat)

        local lanzhen2 = CCSprite:createWithSpriteFrameName("es_lan_zhen2.png")
        lanzhen2:setPosition(getCenterPoint(parent))
        G_setBlendFunc(lanzhen2,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(lanzhen2)

        local lanzhen2Rotate = CCRotateBy:create(3,90)
        local lanzhen2Repeat = CCRepeatForever:create(lanzhen2Rotate)
        lanzhen2:runAction(lanzhen2Repeat)

        local lan_dun1 = CCSprite:createWithSpriteFrameName("es_lan_dun.png")
        lan_dun1:setPosition(getCenterPoint(parent))
        parent:addChild(lan_dun1)

        local lan_dun = CCSprite:createWithSpriteFrameName("es_lan_dun.png")
        lan_dun:setPosition(getCenterPoint(parent))
        G_setBlendFunc(lan_dun,GL_SRC_ALPHA,GL_ONE)
        lan_dun:setOpacity(0)
        parent:addChild(lan_dun)

        local lan_glow1 = CCSprite:createWithSpriteFrameName("es_lan_glow1.png")
        lan_glow1:setPosition(getCenterPoint(parent))
        lan_glow1:setOpacity(191)
        G_setBlendFunc(lan_glow1,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(lan_glow1)

        local lan_glow2 = CCSprite:createWithSpriteFrameName("es_lan_glow2.png")
        lan_glow2:setPosition(getCenterPoint(parent))
        lan_glow2:setOpacity(51)
        G_setBlendFunc(lan_glow2,GL_SRC_ALPHA,GL_ONE)
        parent:addChild(lan_glow2)

        local acList = {}
        for k=1,4 do
            table.insert(acList,CCScaleTo:create(0.5,1.1))
            table.insert(acList,CCScaleTo:create(0.5,1.2))
            table.insert(acList,CCScaleTo:create(0.5,1))
        end
        local landunScaleSeq = G_getActionSequence(acList)

        acList = {}
        for k=1,4 do
            table.insert(acList,CCFadeTo:create(0.5,76.5))
            table.insert(acList,CCFadeTo:create(0.5,0))
            table.insert(acList,CCFadeTo:create(0.5,0))
        end
        local landunFadeSeq = G_getActionSequence(acList)
        local landunSpawn = G_getActionSpawn({landunScaleSeq,landunFadeSeq})
        local landunRepeat = CCRepeatForever:create(landunSpawn)
        lan_dun:runAction(landunRepeat)

        acList = {}
        for k=1,6 do
            table.insert(acList,CCFadeTo:create(0.5,51))
            table.insert(acList,CCFadeTo:create(0.5,191))
        end
        local glow1FadeSeq = G_getActionSequence(acList)
        local glow1Repeat = CCRepeatForever:create(glow1FadeSeq)
        lan_glow1:runAction(glow1Repeat)

        acList = {}
        for k=1,6 do
            table.insert(acList,CCFadeTo:create(0.5,191))
            table.insert(acList,CCFadeTo:create(0.5,51))
        end
        local glow2FadeSeq = G_getActionSequence(acList)
        local glow2Repeat = CCRepeatForever:create(glow2FadeSeq)
        lan_glow2:runAction(glow2Repeat)
    end

end

function eliteShipDialog:initBuildContent(refreshFlag)

    if self.bgLayer==nil then
        do return end
    end

    if refreshFlag==true then
        self.buildContentBg:removeFromParentAndCleanup(true)
        self.buildContentBg = nil
    end

    if self.buildContentBg==nil then 

        self.buildContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 1, 1), function()end)
        self.buildContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-83-self.funcBtnTvHeight-25))
        self.buildContentBg:setAnchorPoint(ccp(0.5, 1))
        self.buildContentBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
        self.buildContentBg:setOpacity(0)
        self.bgLayer:addChild(self.buildContentBg,1)

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local topBg = CCSprite:create("public/eliteShip/eliteShip_TopBg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        topBg:setAnchorPoint(ccp(0.5,1))
        topBg:setPosition(self.buildContentBg:getContentSize().width/2,self.buildContentBg:getContentSize().height)
        self.buildContentBg:addChild(topBg)

        self.buildLv = eliteShipVoApi:getBuildLv()
        self.buildLvLb = GetTTFLabelWrap(G_LV()..self.buildLv,24,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        self.buildLvLb:setAnchorPoint(ccp(0.5,1))
        self.buildLvLb:setPosition(123,self.buildContentBg:getContentSize().height-215)
        self.buildContentBg:addChild(self.buildLvLb)

        local tvHeight = 215
        local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        blackBg:setAnchorPoint(ccp(0,1))
        blackBg:setContentSize(CCSize(365,tvHeight))
        blackBg:setPosition(255,self.buildContentBg:getContentSize().height-5)
        blackBg:setOpacity(0)
        self.buildContentBg:addChild(blackBg)
        
        self.rowNum = 2
        self.propertyTb = eliteShipVoApi:getBuildProperty(true)
        self.propertyNum = #self.propertyTb
        self.cellNum = math.ceil(self.propertyNum/self.rowNum)
        local cellWidth = blackBg:getContentSize().width
        local cellHeight = 70
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return self.cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for btnIdx=1,self.rowNum do

                    local cellIdx = idx*self.rowNum + btnIdx
                    local cellData = self.propertyTb[cellIdx]
                    if cellData then

                        local buffKey = cellData[1]
                        local buffValue = cellData[2]
                        local cfg = tenderVoApi:getBuffEffectCfgByAttKey(buffKey)
                        local iconSp = CCSprite:createWithSpriteFrameName(cfg.iconNew)
                        local iconScale = 60/iconSp:getContentSize().height
                        iconSp:setScale(iconScale)
                        iconSp:setAnchorPoint(ccp(0,0.5))
                        iconSp:setPosition(15+(btnIdx-1)*(cellWidth/2-11),30)
                        cell:addChild(iconSp)

                        local fontSize = G_getLS(20,15)
                        if G_getCurChoseLanguage()=="ja" then
                            fontSize = 16
                        end
                        local attNameLb = GetTTFLabelWrap(getlocal(cfg.name),fontSize,CCSizeMake(G_getLS(110,115),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                        attNameLb:setAnchorPoint(ccp(0,0))
                        attNameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale,iconSp:getPositionY()+2)
                        cell:addChild(attNameLb)
                        
                        local valueStr = redEquipVoApi:getEffectValueStr(buffKey,buffValue)
                        local attValueLb = GetTTFLabelWrap(valueStr,fontSize,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        attValueLb:setAnchorPoint(ccp(0,1))
                        attValueLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale+5,iconSp:getPositionY()-2)
                        if buffValue>0 then
                            attValueLb:setColor(G_ColorEquipGreen)
                        end
                        cell:addChild(attValueLb)
                    end
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.propertyTv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(blackBg:getContentSize().width,blackBg:getContentSize().height),nil)
        self.propertyTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.propertyTv:setPosition(0,0)
        self.propertyTv:setMaxDisToBottomOrTop(50)
        blackBg:addChild(self.propertyTv,2)

        local function upgradeHandler()
            PlayEffect(audioCfg.mouseClick)
            if eliteShipVoApi:checkBuildLvMax()==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_lvmax"),30)
                do return end
            end
            local function upgradeCallBack()

            end
            eliteShipVoApi:showBuildUpgradeSmallDialog(self.layerNum+1,self,upgradeCallBack)
        end
        self.buildMaxLv = eliteShipVoApi:checkBuildLvMax()
        local btnStr = getlocal("upgradeBuild")
        if self.buildMaxLv==true then
            btnStr = getlocal("alliance_lvmax")
        end
        self.upgradeItem=GetButtonItem("eliteShip_goldBtn.png","eliteShip_goldBtnDown.png","eliteShip_goldBtnDown.png",upgradeHandler,nil,btnStr,G_getLS(22,16),31)
        self.upgradeItem:setAnchorPoint(ccp(0.5,0.5))
        self.upgradeItem:setPosition(self.buildLvLb:getPositionX(),self.buildLvLb:getPositionY()-self.buildLvLb:getContentSize().height-8-self.upgradeItem:getContentSize().height/2)
        self.upgradeItem:setEnabled(not self.buildMaxLv)

        local sureMenu=CCMenu:createWithItem(self.upgradeItem)
        sureMenu:setPosition(0,0)
        sureMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        self.buildContentBg:addChild(sureMenu)
        
        AddProgramTimer(self.buildContentBg,ccp(self.buildContentBg:getContentSize().width/2-80,self.upgradeItem:getPositionY()),11,12,"","eliteShip_barBg.jpg","eliteShip_bar.jpg",13,1,1,nil,18,2)
        self.upgradeTimerBar = tolua.cast(self.buildContentBg:getChildByTag(11),"CCProgressTimer")
        self.upgradeTimerLb = tolua.cast(self.upgradeTimerBar:getChildByTag(12),"CCLabelTTF")
        self.upgradeTimerBarBg = tolua.cast(self.buildContentBg:getChildByTag(13),"CCLabelTTF")

        local function upgradeCancelHandler()
            PlayEffect(audioCfg.mouseClick)
            local function confirm()
                local function cancelCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        self:refreshUpgradeProgress()
                    end
                end
                socketHelper:cancleUpgradeBuild(eliteShipVoApi:getBuildBid(),eliteShipVoApi:getBuildType(),cancelCallBack)
            end
            local contenStr = nil
            if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
                contenStr = getlocal("BuildBoard_cancel_prompt")..getlocal("building_auto_upgrade_cancle")
            else
                contenStr = getlocal("BuildBoard_cancel_prompt")
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),contenStr,nil,self.layerNum+1)
        end
        self.upgradeCancelItem=GetButtonItem("eliteShip_close1.png","eliteShip_close2.png","eliteShip_close2.png",upgradeCancelHandler)
        self.upgradeCancelItem:setAnchorPoint(ccp(0,0.5))
        self.upgradeCancelItem:setPosition(self.upgradeTimerBar:getPositionX()+self.upgradeTimerBar:getContentSize().width/2+28,self.upgradeTimerBar:getPositionY())
        sureMenu:addChild(self.upgradeCancelItem)

        local function closeCallBack()
            self:refeshBuildTv()
        end

        local function speedHandler()
            PlayEffect(audioCfg.mouseClick)
            G_showSpeedUpPropSD(self.layerNum+1,1,eliteShipVoApi:getBuildBid(),nil,closeCallBack)
        end
        self.upgradeSpeedItem=GetButtonItem("eliteShip_speed1.png","eliteShip_speed2.png","eliteShip_speed2.png",speedHandler)
        self.upgradeSpeedItem:setAnchorPoint(ccp(0,0.5))
        self.upgradeSpeedItem:setPosition(self.upgradeCancelItem:getPositionX()+self.upgradeCancelItem:getContentSize().width+28,self.upgradeCancelItem:getPositionY())
        sureMenu:addChild(self.upgradeSpeedItem)

        local bvo=buildingVoApi:getBuildiingVoByBId(eliteShipVoApi:getBuildBid())
        if base.fs==1 then
            local function freeHandler()
                PlayEffect(audioCfg.mouseClick)
                local function serverSuperUpgrade(fn,data)
                    if base:checkServerData(data)==true then  
                        if buildingVoApi:superUpgradeBuild(bvo.id) then --加速成功
                            closeCallBack()
                        end
                    end
                end
                if buildingVoApi:checkSuperUpgradeBuildBeforeServer(bvo.id)==true then
                    socketHelper:freeUpgradeBuild(bvo.id,bvo.type,serverSuperUpgrade)
                end
            end
            self.freeSpeedItem=GetButtonItem("eliteShip_freeSpeed1.png","eliteShip_freeSpeed2.png","eliteShip_freeSpeed2.png",freeHandler)
            self.freeSpeedItem:setAnchorPoint(ccp(0.5,0.5))
            self.freeSpeedItem:setPosition(self.upgradeSpeedItem:getPositionX()+self.upgradeSpeedItem:getContentSize().width/2,self.upgradeSpeedItem:getPositionY())
            sureMenu:addChild(self.freeSpeedItem)
        end

        if base.allianceHelpSwitch==1 then
            local function allianceHelpHandler()
                PlayEffect(audioCfg.mouseClick)
                local function helpCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.newhelp then
                            allianceHelpVoApi:noticeOthersHelpMessage(sData)
                            base:tick()
                        end
                    end
                end
                socketHelper:buildingAlliancehelp(bvo.id,bvo.type,helpCallback)
            end
            self.allianceHelpItem=GetButtonItem("eliteShip_aHelp1.png","eliteShip_aHelp2.png","eliteShip_aHelp2.png",allianceHelpHandler)
            self.allianceHelpItem:setAnchorPoint(ccp(0.5,0.5))
            self.allianceHelpItem:setPosition(self.upgradeSpeedItem:getPositionX()+self.upgradeSpeedItem:getContentSize().width/2,self.upgradeSpeedItem:getPositionY())
            sureMenu:addChild(self.allianceHelpItem)
        end
    else
        if self.propertyTv then
            self.propertyTb = eliteShipVoApi:getBuildProperty(true)
            self.propertyNum = #self.propertyTb
            self.cellNum = math.ceil(self.propertyNum/self.rowNum)
            self.propertyTv:reloadData()
        end
    end

    self:refreshUpgradeProgress()
    
end

function eliteShipDialog:refeshBuildTv()
    self.pauseTick = true
    self:initBuildContent()
    self.pauseTick = nil
end

function eliteShipDialog:refreshUpgradeProgress()

    if self.bgLayer==nil then
        do return end
    end

    -- 建筑等级发生变化
    if eliteShipVoApi:getBuildLv()~=self.buildLv then
        self.buildLv = eliteShipVoApi:getBuildLv()
        if self.buildLvLb then
            self.buildLvLb:setString(G_LV()..self.buildLv)
        end
        self:refeshBuildTv()
        do return end
    end

    -- 升级所需剩余时间
    local leftTime=buildingVoApi:getUpgradeLeftTime(eliteShipVoApi:getBuildBid())
    local totalTime=buildingVoApi:getUpgradingTotalUpgradeTime(eliteShipVoApi:getBuildBid())
    local leftTimeStr = "" -- 升级所需剩余时间字符串
    local timerFlag = false
    local upgradeFlag = false
    local percent = 0
    if leftTime>0 then
        timerFlag = true
        leftTimeStr = GetTimeStrForFleetSlot(leftTime)
        percent = (totalTime-leftTime)/totalTime
    else
        upgradeFlag = true
    end

    self.upgradeTimerBar:setVisible(timerFlag)
    self.upgradeTimerBarBg:setVisible(timerFlag)

    self.upgradeTimerBar:setPercentage(percent*100)
    self.upgradeTimerLb:setString(leftTimeStr)

    self.upgradeCancelItem:setVisible(timerFlag)
    self.upgradeCancelItem:setEnabled(timerFlag)

    self.upgradeSpeedItem:setVisible(timerFlag)
    self.upgradeSpeedItem:setEnabled(timerFlag)

    if timerFlag==true then
        if self.allianceHelpItem then
            if allianceHelpVoApi:checkCanAllianceHelp(eliteShipVoApi:getBuildBid())==true then
                self.allianceHelpItem:setEnabled(true)
                self.allianceHelpItem:setVisible(true)

                self.upgradeSpeedItem:setVisible(false)
                self.upgradeSpeedItem:setEnabled(false)
            else
                self.allianceHelpItem:setEnabled(false)
                self.allianceHelpItem:setVisible(false)
            end
        end
        if self.freeSpeedItem then
            if playerVoApi:checkCanSpeedFree(leftTime)==true then
                self.freeSpeedItem:setEnabled(true)
                self.freeSpeedItem:setVisible(true)

                self.allianceHelpItem:setVisible(false)
                self.allianceHelpItem:setEnabled(false)

                self.upgradeSpeedItem:setVisible(false)
                self.upgradeSpeedItem:setEnabled(false)
            else
                self.freeSpeedItem:setEnabled(false)
                self.freeSpeedItem:setVisible(false)
            end
        end
    else
        if self.allianceHelpItem then
            self.allianceHelpItem:setEnabled(false)
            self.allianceHelpItem:setVisible(false)
        end
        if self.freeSpeedItem then
            self.freeSpeedItem:setEnabled(false)
            self.freeSpeedItem:setVisible(false)
        end
    end

    if eliteShipVoApi:checkBuildLvMax()==false then
        self.upgradeItem:setVisible(upgradeFlag)
        self.upgradeItem:setEnabled(upgradeFlag)
    else
        if self.buildMaxLv~=true then
            self.buildMaxLv = true
            self.upgradeItem:setVisible(true)
            self.upgradeItem:setEnabled(false)
            local upgradeBtnLb = tolua.cast(self.upgradeItem:getChildByTag(31),"CCLabelTTF")
            if upgradeBtnLb then
                upgradeBtnLb:setString(getlocal("alliance_lvmax"))
            end
        end
    end
end

function eliteShipDialog:tick()
    if self.pauseTick==true then
        do return end
    end
    self:refreshUpgradeProgress()
end

function eliteShipDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/eliteShip/eliteShipImage.plist")
    spriteController:removeTexture("public/eliteShip/eliteShipImage.pvr.ccz")

    spriteController:removeTexture("public/eliteShip/eliteShip_TopBg.jpg")
    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end
