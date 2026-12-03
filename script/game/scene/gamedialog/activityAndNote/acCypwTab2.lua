acCypwTab2=commonDialog:new()

function acCypwTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.oneRowNum = 3
    self.isToday2=true
    self.__index=self

    return nc
end 

function acCypwTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    -- local function realSwitchSubTab(fn, data)
    --     local ret, sData = base:checkServerData(data)
    --     if ret == true and sData.data.cypw then
    --         acCypwVoApi:updateData(sData.data.cypw)
            
    --     end
    -- end
    -- socketHelper:cypw_refresh(realSwitchSubTab)
    self:initTableView()
    return self.bgLayer
end

function acCypwTab2:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/acCypw_topBg2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(ccp(G_VisibleSizeWidth/ 2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(topBg)
    topBg:setTag(1)

    local topForbidSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp1:setContentSize(CCSizeMake(topBg:getContentSize().width,topBg:getContentSize().height+200))
    topForbidSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp1:setAnchorPoint(ccp(0.5, 1))
    topForbidSp1:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight)
    topForbidSp1:setVisible(false)
    self.bgLayer:addChild(topForbidSp1)

    local topForbidSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp2:setContentSize(CCSizeMake(topBg:getContentSize().width,40))
    topForbidSp2:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp2:setAnchorPoint(ccp(0, 0))
    topForbidSp2:setPosition(0,0)
    topForbidSp2:setVisible(false)
    self.bgLayer:addChild(topForbidSp2)

    local vo = acCypwVoApi:getAcVo()
    local unlockLimitList = acCypwVoApi:getUnlockLimitList(  )
    local paramTb = {{},{},{#unlockLimitList,unlockLimitList[#unlockLimitList].unlockLimit}}
    acCypwVoApi:addTimeDes(self.bgLayer, "cypw_tab2", self.layerNum, 3 , vo.st , vo.et , nil , {sy = G_VisibleSizeHeight - 160,fColor = G_ColorWhite,titleH=60,fsize = G_getLS(22,16),gap = 10,paramTb=paramTb},"acCypw_timeDesBg.png",CCRect(15,25,1,1))

    local shopList = acCypwVoApi:getShopList()
    self.tvH=140
    self.tvLen=math.ceil((#shopList)/self.oneRowNum)
    self.cellWidth = G_VisibleSizeWidth-20
    self.cellHeight = 240
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth,G_VisibleSizeHeight-topBg:getContentSize().height-180-60), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20, 40))
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)


    local titleLb4 = GetTTFLabel(acCypwVoApi:getprop2Num(  ),23)
    titleLb4:setAnchorPoint(ccp(1,1))
    titleLb4:setPosition(ccp(G_VisibleSizeWidth-45 ,topBg:getPositionY()-topBg:getContentSize().height-5))
    self.bgLayer:addChild(titleLb4)
    titleLb4:setColor(G_ColorEquipGreen)
    titleLb4:setTag(2)

    local function propInfo( ... )
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/componet/propInfoDialog"
        local showProp = {cypw={{p2=acCypwVoApi:getprop2Num(),index=1}}}
        for k,v in pairs(FormatItem(showProp)) do
            propInfoDialog:create(sceneGame,v,self.layerNum+1,nil,nil,nil,nil,nil,nil)
        end
        
    end
    local prop2Icon = LuaCCSprite:createWithSpriteFrameName("acCypw_icon2.png",propInfo)
    prop2Icon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    prop2Icon:setAnchorPoint(ccp(1,0.5))
    prop2Icon:setPosition(ccp(titleLb4:getPositionX()-titleLb4:getContentSize().width-20,titleLb4:getPositionY()-titleLb4:getContentSize().height/2-2))
    self.bgLayer:addChild(prop2Icon)
    prop2Icon:setScale(0.5)
    
    self:initUp()
end

function acCypwTab2:initUp(  )
    local topBg = tolua.cast(self.bgLayer:getChildByTag(1),"CCSprite")
    if self.node then
        self.node:removeFromParentAndCleanup(true)
        self.node=nil
    end
    self.node = CCNode:create()
    self.bgLayer:addChild(self.node)

    local per,num,needScore,unlockLimitNow,unlockLimitNext,showNum = acCypwVoApi:getPercent(  )
    local unlockLimitList = acCypwVoApi:getUnlockLimitList()
    local equalGems = acCypwVoApi:getEqualGems(  )
    local posX = 30

    local str1 = getlocal("ac_cypw_tab2_lb1",{num})
    if per==100 and num == #unlockLimitList then
        str1 = getlocal("ac_cypw_tab2_lb7")
    end
    local titleLb1 = GetTTFLabelWrap(str1,G_getLS(22,18),CCSizeMake(topBg:getContentSize().width-posX,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    titleLb1:setAnchorPoint(ccp(0,1))
    titleLb1:setPosition(ccp(posX,G_VisibleSizeHeight-180-40))
    self.node:addChild(titleLb1)

    local titleLb2Bg = LuaCCScale9Sprite:createWithSpriteFrameName("acCypw_titleBg_tab2.png", CCRect(14, 0, 10, 25), function()end)
    titleLb2Bg:setContentSize(CCSizeMake(G_getLS(300,350),28))
    titleLb2Bg:setAnchorPoint(ccp(0,1))
    titleLb2Bg:setPosition(ccp(posX,titleLb1:getPositionY()-titleLb1:getContentSize().height))
    self.node:addChild(titleLb2Bg)

    local function propInfo( ... )
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/componet/propInfoDialog"
        local showProp = {cypw={{p1=acCypwVoApi:getprop1Num(),index=1}}}
        for k,v in pairs(FormatItem(showProp)) do
            propInfoDialog:create(sceneGame,v,self.layerNum+1,nil,nil,nil,nil,nil,nil)
        end
    end
    local prop1Icon = LuaCCSprite:createWithSpriteFrameName("acCypw_icon1.png",propInfo)
    prop1Icon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    prop1Icon:setAnchorPoint(ccp(0,0.5))
    prop1Icon:setPosition(ccp(0,titleLb2Bg:getContentSize().height/2))
    titleLb2Bg:addChild(prop1Icon)
    local scale = 0.4
    prop1Icon:setScale(scale)

    local titleLb2 = GetTTFLabelWrap(getlocal("ac_cypw_tab2_lb2",{getlocal("activity_fqdzz_num",{showNum,needScore})}),G_getLS(20,16),CCSizeMake(topBg:getContentSize().width-posX,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    titleLb2:setAnchorPoint(ccp(0,0.5))
    titleLb2:setPosition(ccp(prop1Icon:getContentSize().width*scale+10,titleLb2Bg:getContentSize().height/2))
    titleLb2Bg:addChild(titleLb2)
    titleLb2:setColor(G_ColorYellowPro)
    --进度条
 
    AddProgramTimer(self.node,ccp(G_VisibleSizeWidth/2,titleLb2Bg:getPositionY()-titleLb2Bg:getContentSize().height-13),11,12,"","common_bar2.png","common_bar1.png",13,1.4,0.8,nil)
    
    local timerSpriteLv = self.node:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    local titleLb3 = GetTTFLabelWrap(getlocal("ac_cypw_tab2_lb3",{equalGems,unlockLimitNext}),G_getLS(18,14),CCSizeMake(topBg:getContentSize().width-posX,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    titleLb3:setAnchorPoint(ccp(0,1))
    titleLb3:setPosition(ccp(posX,timerSpriteLv:getPositionY()-timerSpriteLv:getContentSize().height*0.8+5))
    self.node:addChild(titleLb3)
    titleLb3:setColor(G_ColorYellowPro)
    

    local desLb = GetTTFLabelWrap(getlocal("ac_cypw_tab2_lb4",{unlockLimitNow}),G_getLS(22,16),CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    desLb:setAnchorPoint(ccp(0,1))
    desLb:setPosition(ccp(posX,topBg:getPositionY()-topBg:getContentSize().height-5))
    desLb:setColor(G_ColorYellowPro)
    self.node:addChild(desLb)
    desLb:setColor(G_ColorYellowPro)
end

function acCypwTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvLen
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local shopList = acCypwVoApi:getShopList( )

        local num = (idx+1)*self.oneRowNum
        if num>SizeOfTable(shopList) then
            num = SizeOfTable(shopList)-idx*self.oneRowNum
        else
            num = self.oneRowNum
        end
        local gap1 = 10  --与前面的间距
        local gap2 = (self.cellWidth-gap1*2)/self.oneRowNum--与下一个位置差距
        for i=1,num do
            local index = idx*self.oneRowNum+i
            local shopListEach = shopList[index]
            local limitNum = shopListEach.limit
            local costProp = shopListEach.gems
            local rewardTb = shopListEach.r
            local shopBuyNumTb = acCypwVoApi:getShopBuyTb()
            local shopBuyNum = 0
            if shopBuyNumTb[index] then
                shopBuyNum = shopBuyNumTb[index]
            end

            local cellBg = CCSprite:createWithSpriteFrameName("acCypw_shopBg.png")
            cellBg:setAnchorPoint(ccp(0,1))
            cellBg:setPosition(ccp( gap1+gap2*(i-1)+5 ,self.cellHeight-10))
            cell:addChild(cellBg)

            local iconSize = 100
            if rewardTb then
                for k,v in pairs(FormatItem(rewardTb,nil,true)) do
                    local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil)
                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    cellBg:addChild(icon)
                    icon:setAnchorPoint(ccp(0.5,1))
                    icon:setPosition(ccp(cellBg:getContentSize().width/2,cellBg:getContentSize().height-15))
                    local scale=iconSize/icon:getContentSize().width


                    local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
                    numLabel:setAnchorPoint(ccp(1,0))
                    numLabel:setPosition(icon:getContentSize().width-5, 5)
                    numLabel:setScale(1/scale)
                    icon:addChild(numLabel,1)
                end
            end

            local limitLb = GetTTFLabel(getlocal("super_weapon_challenge_troops_schedule",{shopBuyNum,limitNum}),22)
            limitLb:setAnchorPoint(ccp(0.5,0))
            limitLb:setPosition(ccp(cellBg:getContentSize().width/2,90))
            cellBg:addChild(limitLb)
            
 
            local function callBack()
                PlayEffect(audioCfg.mouseClick)

                -- if shopBuyNum>=limitNum then
                --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_fgql_tab2_lb1"),30)
                --     do return end
                -- end
                local per,num,needScore,unlockLimitNow,unlockLimitNext,showNum = acCypwVoApi:getPercent(  )
                local prop2Num = math.min(unlockLimitNow,acCypwVoApi:getprop2Num())
                if playerVoApi:getGems()<(costProp-prop2Num) then
                    local function buyGems()
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        end
                        vipVoApi:showRechargeDialog(self.layerNum+1)
                    end
                    local num1 = costProp - prop2Num
                    local num2 = costProp - prop2Num - playerVoApi:getGems()
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{num1,playerVoApi:getGems(),num2}),nil,self.layerNum+1)
                else

                    local function callback( num )
                        local buyNum = num

                        local function callbackBuy()
                            
                            self:refreshUI()
                            if self.parent.acTab1 then
                                self.parent.acTab1:refreshUI( )
                            end
                        end
                        local function secondConfirmFunc(  )
                            acCypwVoApi:shopSocket( index,buyNum,callbackBuy )
                            playerVoApi:setGems(playerVoApi:getGems()-(costProp - buyNum))
                        end
                        if (costProp - buyNum)>0 then
                            local popKey = "active_cypw"
                            if G_isPopBoard(popKey) then
                                local function secondTipFunc(sbFlag)
                                    local sValue=base.serverTime .. "_" .. sbFlag
                                    G_changePopFlag(popKey,sValue)
                                end
                                G_showSecondConfirm(self.layerNum+1,true,true,getlocal("dialog_title_prompt"),getlocal("ac_lighttower_tab2_buy_tip",{costProp - buyNum}),true,secondConfirmFunc,secondTipFunc,nil,nil,nil,nil,nil,true)
                            else
                                acCypwVoApi:shopSocket( index,buyNum,callbackBuy )
                                playerVoApi:setGems(playerVoApi:getGems()-(costProp - buyNum))
                            end
                        else
                            acCypwVoApi:shopSocket( index,buyNum,callbackBuy )
                            playerVoApi:setGems(playerVoApi:getGems()-(costProp - buyNum))
                        end
                    end

                    require "luascript/script/game/scene/gamedialog/activityAndNote/acCypwSmallDialog"
                    local td = acCypwSmallDialog:new()
                    local finalMaxNum = math.min(prop2Num,costProp)
                    local minNum = costProp-playerVoApi:getGems()
                    if minNum<0 then
                        minNum=0
                    end
                    local params = {
                        callBack = callback,
                        maxNum = finalMaxNum,
                        minNum = minNum,
                        dialogWidth = 600,
                        dialogHeight = 480,
                        titleStr1 = getlocal("buy"),
                        fontSize1 = 25,
                        titleStr2 = getlocal("ac_cypw_tab2_lb5",{unlockLimitNow}),
                        fontSize2 = G_getLS(22,18),
                        fontColor2 = G_ColorYellow,
                        titleStr3 = "ac_cypw_tab2_lb6",
                        fontSize3 = G_getLS(22,18),
                        fontColor3 = G_ColorWhite,
                        btnStr = getlocal("buy"),
                        titleStr3params = acCypwVoApi:getEqualGems(),
                        costProp = costProp,
                        -- smallTitleStr = getlocal("ac_fgql_tab2_lb3"),
                        -- tipStr = getlocal("ac_fgql_tab2_lb4"),
                    }
                    local dialog = td:init(self.layerNum+1,params)
                    sceneGame:addChild(dialog, self.layerNum+1)
                end
            end
            local btnScale = 1
            local buyItem = GetButtonItem("ac_common_btn13.png", "ac_common_btn14.png", "ac_common_btn14.png", callBack, 2, getlocal("code_gift"), G_getLS(24,20))
            buyItem:setAnchorPoint(ccp(0.5, 0))
            buyItem:setScale(btnScale)
            local buyBtn = CCMenu:createWithItem(buyItem)
            buyBtn:setPosition(ccp(cellBg:getContentSize().width/2, 10))
            buyBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            cellBg:addChild(buyBtn)

            local buyCostLb = GetTTFLabel(costProp,22)
            buyCostLb:setAnchorPoint(ccp(0,0))
            buyCostLb:setPosition(ccp(cellBg:getContentSize().width/2-10,buyItem:getContentSize().height*btnScale+buyBtn:getPositionY()))
            cellBg:addChild(buyCostLb)
            buyCostLb:setColor(G_ColorEquipGreen)

            local boxIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
            boxIcon:setAnchorPoint(ccp(1,0))
            boxIcon:setPosition(ccp(buyCostLb:getPositionX()-5,buyCostLb:getPositionY()-5))
            -- boxIcon:setScale(0.4)
            cellBg:addChild(boxIcon)

            if shopBuyNum ==limitNum then
                limitLb:setColor(G_ColorRed)
                buyBtn:setVisible(false)
                buyBtn:setEnabled(false)

                local finishLb = GetTTFLabel(getlocal("soldOut"),G_getLS(24,20))
                finishLb:setAnchorPoint(ccp(0.5,0))
                finishLb:setPosition(ccp(cellBg:getContentSize().width/2, 10))
                cellBg:addChild(finishLb)
                finishLb:setColor(G_ColorRed)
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

function acCypwTab2:updateUI()
    local acVo = acCypwVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
          
        elseif self ~= nil and self.tv ~= nil then
          
        end
    end
end

function acCypwTab2:refreshUI( ... )
    local prop2Num = tolua.cast(self.bgLayer:getChildByTag(2),"CCLabelTTF")
    if prop2Num then
        prop2Num:setString(acCypwVoApi:getprop2Num(  ))
    end
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acCypwTab2:tick(  )
    if acCypwVoApi:isToday()==false and self.isToday2==true then
        
        self.isToday2=false
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.cypw then
                acCypwVoApi:updateData(sData.data.cypw)
                acCypwVoApi:refreshTab2()
                if self.tv then
                    local recordPoint = self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
                if self.parent.acTab1 then
                    self.parent.acTab1:refreshUI( )
                end
            end
        end
        socketHelper:cypw_refresh(realSwitchSubTab)
    end
end

function acCypwTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
