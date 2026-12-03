
-- 异能塔 购买buff
alienTowerBuyBuffSD=smallDialog:new()
function alienTowerBuyBuffSD:new(armsId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 0
    G_ap("public/allianceDomain/allianceDomainImage2") 

    return nc
end

function alienTowerBuyBuffSD:init(layerNum,parent)

    self.layerNum=layerNum

    local buffList = alienArmsVoApi:getBuyBuffList()
    local cellNum = SizeOfTable(buffList)

    local cellHeight = 220
    self.dialogHeight = 55 + cellHeight*(cellNum>2.5 and 2.5 or cellNum) + 60 + 20
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268,50,1,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        local function confirm( ... )
           alienArmsVoApi:showTowerBuffInfoSmallDialog(self.layerNum+1,self.parent)
            self:close() 
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("alienArms_buyBuff_close"),nil,self.layerNum+1)
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("alienTower_buyBuff"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local leftStarLb  = GetTTFLabel(getlocal("killRace_shop_buy_permit",{FormatNumber(alienArmsVoApi:getStarNum())}),G_t5)
    leftStarLb:setAnchorPoint(ccp(0,1))
    leftStarLb:setPosition(20,self.dialogHeight-60)
    dialogBg:addChild(leftStarLb)

    local leftStarSp = CCSprite:createWithSpriteFrameName("alienArms_star.png")
    leftStarSp:setAnchorPoint(ccp(0,0.5))
    leftStarSp:setPosition(leftStarLb:getPositionX()+leftStarLb:getContentSize().width+8,leftStarLb:getPositionY()-leftStarLb:getContentSize().height/2)
    dialogBg:addChild(leftStarSp)

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-55-60))
    self.blackBg:setAnchorPoint(ccp(0.5,0))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,20))
    self.bgLayer:addChild(self.blackBg)
    
    local posX = 20
    local iconHeight = 70
    local cellWidth = self.blackBg:getContentSize().width
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1
            local buffData = buffList[index]
            if buffData then

                local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(20, 20, 10, 10),function()end)
                backSprie:setContentSize(CCSizeMake(cellWidth,cellHeight))
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                backSprie:setPosition(cellWidth/2,cellHeight/2)
                backSprie:setOpacity(0)
                cell:addChild(backSprie,1)

                local titleBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
                titleBgSp:setAnchorPoint(ccp(0.5,1))
                titleBgSp:setPosition(cellWidth/2,cellHeight-5)
                backSprie:addChild(titleBgSp)

                local layerLb  = GetTTFLabelWrap(getlocal("alienTower_rush_layer",{buffData[1]}),G_t5,CCSizeMake(titleBgSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                layerLb:setAnchorPoint(ccp(0.5,0.5))
                layerLb:setPosition(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2+5)
                titleBgSp:addChild(layerLb)

                local buffNum = SizeOfTable(buffData[2])
                local posXTb = G_getIconSequencePosx(2,cellWidth/3,cellWidth/2,buffNum)
                for buffIdx=1,buffNum do
                    -- 购买
                    local function buyHandler()
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            local towerAttCfg = alienArmsVoApi:getTowerBuffCfg(buffData[2][buffIdx])
                            if alienArmsVoApi:getStarNum()<towerAttCfg.price then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30066"),28)
                                do return end  
                            end
                            local function confirm()
                                local function requestCalBack(fn,data)
                                    local ret,sData = base:checkServerData(data)
                                    if ret==true then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                        
                                        leftStarLb:setString(getlocal("killRace_shop_buy_permit",{FormatNumber(alienArmsVoApi:getStarNum())}))
                                        leftStarSp:setPositionX(leftStarLb:getPositionX()+leftStarLb:getContentSize().width+8)

                                        buffList = alienArmsVoApi:getBuyBuffList()
                                        cellNum = SizeOfTable(buffList)
                                        if listTv then
                                            listTv:reloadData()
                                        end
                                        if cellNum<=0 then
                                            alienArmsVoApi:showTowerBuffInfoSmallDialog(self.layerNum+1,self.parent)
                                            self:close()
                                        end
                                    end
                                end
                                socketHelper:alienTowerBuyBuff(requestCalBack,buffData[4],buffData[1],buffIdx)
                            end
                            
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("alienTower_buyBuff_prompt",{towerAttCfg.price}),nil,self.layerNum+1)
                        end
                    end
                    local buffBg = GetButtonItem5("alienArms_buff_bg.png","BlackAlphaBg.png",CCRect(10,10,1,1),buyHandler,150)
                    buffBg:setAnchorPoint(ccp(0.5,1))
                    buffBg:setPosition(posXTb[buffIdx],titleBgSp:getPositionY()-titleBgSp:getContentSize().height-5)
                    
                    local buffMenu = CCMenu:createWithItem(buffBg)
                    buffMenu:setPosition(0,0)
                    buffMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                    backSprie:addChild(buffMenu)

                    local towerAttCfg = alienArmsVoApi:getTowerBuffCfg(buffData[2][buffIdx])
                    local buffCfg = buffEffectCfg[towerAttCfg.attType]
                    if buffCfg then
                        local iconSp = CCSprite:createWithSpriteFrameName(buffCfg.icon)
                        iconSp:setAnchorPoint(ccp(0.5,1))
                        iconSp:setPosition(buffBg:getContentSize().width/2,buffBg:getContentSize().height-15)
                        iconSp:setScale(iconHeight/iconSp:getContentSize().height)
                        buffBg:addChild(iconSp)

                        local nameLb = GetTTFLabelWrap(getlocal(buffCfg.name)..alienArmsVoApi:getBuffValueStr(towerAttCfg.attType,towerAttCfg.att),G_t5,CCSizeMake(buffBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                        nameLb:setAnchorPoint(ccp(0.5,0.5))
                        nameLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight-12-nameLb:getContentSize().height/2)
                        buffBg:addChild(nameLb)

                        local posX = 10
                        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                            posX = 5
                        end
                        local starSp = CCSprite:createWithSpriteFrameName("alienArms_star.png")
                        starSp:setAnchorPoint(ccp(0,0.5))
                        starSp:setPosition(posX,20)
                        buffBg:addChild(starSp)

                        local priceLb  = GetTTFLabel(FormatNumber(towerAttCfg.price),G_t5)
                        priceLb:setAnchorPoint(ccp(0,0.5))
                        priceLb:setPosition(starSp:getPositionX()+starSp:getContentSize().width+5,starSp:getPositionY())
                        buffBg:addChild(priceLb)
                        if alienArmsVoApi:getStarNum()<towerAttCfg.price then
                            priceLb:setColor(G_ColorRedFlower)
                        end

                        local fontWidth = buffBg:getContentSize().width-(priceLb:getPositionX()+priceLb:getContentSize().width+5)
                        local buyStr = getlocal("buy")
                        if buffData[3]>0 then -- 此层已购买，则都给按钮遮黑，买哪个，哪个打钩

                            local blackBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
                            blackBgSp:setContentSize(buffBg:getContentSize())
                            blackBgSp:setAnchorPoint(ccp(0,0))
                            blackBgSp:setPosition(0,0)
                            blackBgSp:setTouchPriority(-(self.layerNum-1)*20-4)
                            buffBg:addChild(blackBgSp,10)

                            if buffData[3]==buffIdx then
                                buyStr = getlocal("hasBuy")

                                local markSp = CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
                                markSp:setPosition(getCenterPoint(blackBgSp))
                                blackBgSp:addChild(markSp)
                            else
                                buyStr = ""
                            end
                        end
                        local buyFontLb  = GetTTFLabelWrap(buyStr,G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        buyFontLb:setAnchorPoint(ccp(0.5,0.5))
                        buyFontLb:setPosition(buffBg:getContentSize().width-fontWidth/2,starSp:getPositionY())
                        buffBg:addChild(buyFontLb)
                    end
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.blackBg:getContentSize().width,self.blackBg:getContentSize().height-20),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(0,10)
    listTv:setMaxDisToBottomOrTop(80)
    self.blackBg:addChild(listTv)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local nilFunc = function()
      
    end
    self.bgSize = CCSizeMake(self.dialogWidth,self.dialogHeight)
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(self.bgSize.width,20+(G_SH-self.bgSize.height/2))
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,20))
    touchDialogBg1:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(self.bgSize.width,60+(G_SH-self.bgSize.height/2))
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,self.bgSize.height-60))
    touchDialogBg2:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg2,1);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienTowerBuyBuffSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/allianceDomain/allianceDomainImage2") 
    
end




