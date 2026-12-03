
-- 异能塔 奖励领取
alienTowerRewardSD=smallDialog:new()
function alienTowerRewardSD:new(armsId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 800

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc
end

function alienTowerRewardSD:init(layerNum,parent)

    self.layerNum=layerNum


    local rewardList = alienArmsVoApi:getRewardList()
    local cellNum = SizeOfTable(rewardList)
    if cellNum<=2 then
        cellNum = 2.1
    else
        cellNum = 2.5
    end
    local cellHeight = 170
    self.dialogHeight = 55 + cellHeight*cellNum + 120 + 20
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268,50,2,1),function()end)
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
        self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("chestText"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:refreshContent()
    G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"alienArms_boxBanner.png",{anchorCcp=ccp(0.5,1)})

    G_addSp(self.bgLayer,ccp(self.dialogWidth-170,self.dialogHeight-90),"alienArms_num6.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(self.dialogWidth-120,self.dialogHeight-90),"alienArms_num0.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(self.dialogWidth-70,self.dialogHeight-90),"alienArms_percent.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(self.dialogWidth-100,self.dialogHeight-150),"alienArms_off.png",{anchorCcp=ccp(0.5,0.5)})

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
    local rect=CCSizeMake(self.bgSize.width,110+(G_SH-self.bgSize.height/2))
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,110))
    touchDialogBg1:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(self.bgSize.width,60+(G_SH-self.bgSize.height/2))
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,self.bgSize.height-200))
    touchDialogBg2:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg2,1);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienTowerRewardSD:refreshContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-100-55))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-55))
    self.bgLayer:addChild(self.blackBg)

    local iconHeight = 80
    local cellWidth = self.blackBg:getContentSize().width
    local cellHeight = 110
    local rewardList = alienArmsVoApi:getRewardList()
    local cellNum = SizeOfTable(rewardList)
    
    local buyOneKeyItem
    local getOneKeyItem

    local function refreshOneKey(initFlag)
        if buyOneKeyItem and getOneKeyItem then
            local canClick,getNum,buyNum = alienArmsVoApi:checkCanReward()
            if getNum>0 then
                getOneKeyItem:setEnabled(true)
            else
                getOneKeyItem:setEnabled(false)
            end
            if buyNum>0 then
                buyOneKeyItem:setEnabled(true)
            else
                buyOneKeyItem:setEnabled(false)
            end
            if initFlag==nil and canClick==false then
                eventDispatcher:dispatchEvent("alienTower.main.refresh")
            end
        end
    end

    local listTv
    local function refreshHandler(reward,gemCost)

        refreshOneKey()

        if listTv then
            rewardList = alienArmsVoApi:getRewardList()
            cellNum = SizeOfTable(rewardList)
            local recordPoint=listTv:getRecordPoint()
            listTv:reloadData()
            listTv:recoverToRecordPoint(recordPoint)
        end

        if reward then
            local rewardTb = FormatItem(reward)
            G_showRewardTip(rewardTb,true)
            for k,v in pairs(rewardTb) do
                G_addPlayerAward(v.type,v.key,v.id,v.num)
            end
        end
        if gemCost then
            playerVoApi:setGems(playerVoApi:getGems()-gemCost)
        end

        local canGet = false
        for k,v in pairs(rewardList) do
            if v[3] == 0 then
                canGet = true
                break
            end
        end
        if canGet then
            getOneKeyItem:setVisible(true)
            buyOneKeyItem:setVisible(false)
        else
            getOneKeyItem:setVisible(false)
            buyOneKeyItem:setVisible(true)
        end
    end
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
            local rewardData = rewardList[index]
            if rewardData then

                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(20, 20, 10, 10),function()end)
                backSprie:setContentSize(CCSizeMake(cellWidth,cellHeight))
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                backSprie:setPosition(cellWidth/2,cellHeight/2)
                backSprie:setOpacity(0)
                cell:addChild(backSprie,1)

                G_addSp(backSprie,ccp(10,cellHeight/2),"alienArms_boxBg1.png",{anchorCcp=ccp(0,0.5),childNum=0})
                G_addSp(backSprie,ccp(cellWidth-10,cellHeight/2),"alienArms_boxBg2.png",{anchorCcp=ccp(1,0.5),childNum=0})
                G_addSp(backSprie,ccp(191,cellHeight/2),"alienArms_barBg.png",{anchorCcp=ccp(0.5,0.5),scaleY=cellHeight/380})
                G_addSp(backSprie,ccp(191,cellHeight/2),"alienArms_bar.png",{anchorCcp=ccp(0.5,0.5),scaleY=cellHeight/380})
                G_addSp(backSprie,ccp(191,cellHeight/2),"alienArms_lvBkg.png",{anchorCcp=ccp(0.5,0.5)})
                G_addLb(backSprie,ccp(191,cellHeight/2),rewardData[1],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

                -- local titleBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
                -- titleBgSp:setAnchorPoint(ccp(0.5,1))
                -- titleBgSp:setPosition(cellWidth/2,cellHeight-10)
                -- backSprie:addChild(titleBgSp)

                -- local layerLb  = GetTTFLabelWrap(getlocal("alienTower_rush_layer",{rewardData[1]}),G_t5,CCSizeMake(titleBgSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                -- layerLb:setAnchorPoint(ccp(0.5,0.5))
                -- layerLb:setPosition(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2+5)
                -- titleBgSp:addChild(layerLb)

                local towerCfg = alienArmsVoApi:getTowerCfgByDiff(rewardData[1],rewardData[2])
                
                local freeRwdData = towerCfg.gift
                freeRwdData = FormatItem(towerCfg.gift)
                freeRwdData = freeRwdData[1]

                local buyRwdData = towerCfg.treasure
                buyRwdData = FormatItem(towerCfg.treasure)
                buyRwdData = buyRwdData[1]

                local function getRewardHandler()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        -- if G_checkClickEnable()==false then
                        --     do return end
                        -- else
                        --     base.setWaitTime=G_getCurDeviceMillTime()
                        -- end
                        PlayEffect(audioCfg.mouseClick)
                        local function requestCalBack(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                G_dayin(sData.data.alienarms)
                                if sData.data.alienarms then
                                    alienArmsVoApi:formatData(sData.data.alienarms)
                                end
                                refreshHandler(sData.data.reward)
                            end
                        end
                        socketHelper:alienTowerFreeBox(requestCalBack,{index})
                    end
                end

                local freeRwdSp = G_getItemIcon(freeRwdData,iconHeight,true,self.layerNum)
                freeRwdSp:setAnchorPoint(ccp(0,0.5))
                freeRwdSp:setPosition(40,iconHeight/2+15)
                backSprie:addChild(freeRwdSp,1)


                local function  showDisplayDialog(param1,param2,tag)
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        if (rewardData[3]==0 and tag == 160) then
                            getRewardHandler()
                        else
                            alienArmsVoApi:showRandomReward(self.layerNum+1,tag==160 and freeRwdData or buyRwdData)
                        end
                    end
                end
                local freeBorderSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
                freeBorderSp:setTouchPriority(-(self.layerNum-1)*20-3)
                freeBorderSp:setScale(iconHeight/freeBorderSp:getContentSize().width)
                freeBorderSp:setAnchorPoint(ccp(0.5,0.5))
                freeBorderSp:setPosition(freeRwdSp:getPositionX()+iconHeight/2,freeRwdSp:getPositionY())
                freeBorderSp:setTag(160)
                freeBorderSp:setOpacity(0)
                backSprie:addChild(freeBorderSp,2)

                local freeMirrSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
                freeMirrSp:setAnchorPoint(ccp(1,0))
                freeMirrSp:setPosition(freeBorderSp:getContentSize().width-5,5)
                freeMirrSp:setScale(1/freeBorderSp:getScale())
                freeBorderSp:addChild(freeMirrSp,2)

                if rewardData[3] ~= 0 then
                    G_addScale9Sp(freeRwdSp,ccp(0,0),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(100,100),{anchorCcp=ccp(0,0)})
                    G_addSp(freeRwdSp,ccp(50,30),"alienArms_got.png",{anchorCcp=ccp(0.5,0.5)})
                end
                -- 领取
                -- local btnStr = getlocal("daily_scene_get")
                -- if rewardData[3]~=0 then
                --     btnStr = getlocal("activity_hadReward")
                -- end
                -- local getRewardItem=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",getRewardHandler,nil,btnStr,G_getLS(22,18))
                -- getRewardItem:setAnchorPoint(ccp(0,0.5))
                -- getRewardItem:setPosition(freeRwdSp:getPositionX()+iconHeight+25,freeRwdSp:getPositionY()-20)
                -- if rewardData[3]~=0 then
                --     getRewardItem:setEnabled(false)
                -- end
                -- local cellMenu=CCMenu:createWithItem(getRewardItem)
                -- cellMenu:addChild(buyRewardItem)
                -- cellMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                -- cellMenu:setPosition(ccp(0,0))
                -- backSprie:addChild(cellMenu)

                local buyRwdSp = G_getItemIcon(buyRwdData,iconHeight,true,self.layerNum+1,checkTvScorll)
                buyRwdSp:setAnchorPoint(ccp(0,0.5))
                buyRwdSp:setPosition(cellWidth/2,freeRwdSp:getPositionY())
                buyRwdSp:setTouchPriority(-(self.layerNum-1)*20-3)
                backSprie:addChild(buyRwdSp)


                local buyBorderSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
                buyBorderSp:setTouchPriority(-(self.layerNum-1)*20-3)
                buyBorderSp:setScale(iconHeight/buyBorderSp:getContentSize().width)
                buyBorderSp:setAnchorPoint(ccp(0.5,0.5))
                buyBorderSp:setPosition(buyRwdSp:getPositionX()+iconHeight/2,buyRwdSp:getPositionY())
                buyBorderSp:setTag(161)
                buyBorderSp:setOpacity(0)
                backSprie:addChild(buyBorderSp,2)

                local buyMirrSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
                buyMirrSp:setAnchorPoint(ccp(1,0))
                buyMirrSp:setPosition(buyBorderSp:getContentSize().width-5,5)
                buyMirrSp:setScale(1/buyBorderSp:getScale())
                buyBorderSp:addChild(buyMirrSp,2)

                if rewardData[4] ~= 0 then
                    G_addScale9Sp(buyRwdSp,ccp(0,0),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(100,100),{anchorCcp=ccp(0,0)})
                    G_addSp(buyRwdSp,ccp(50,30),"alienArms_got.png",{anchorCcp=ccp(0.5,0.5)})
                end
                --原价
                G_addSp(backSprie,ccp(buyRwdSp:getPositionX()+iconHeight+40,freeRwdSp:getPositionY()+30),"IconGold.png",{anchorCcp=ccp(0,0.5)})
                G_addLb(backSprie,ccp(buyRwdSp:getPositionX()+iconHeight+75,freeRwdSp:getPositionY()+30),math.ceil(towerCfg.gemCost/4)*10,20,{anchorCcp=ccp(0,0.5)})
                G_addSp(backSprie,ccp(buyRwdSp:getPositionX()+iconHeight+40,freeRwdSp:getPositionY()+30),"redline.jpg",{anchorCcp=ccp(0,0.5),scaleX=20})

                -- 购买
                local function buyRewardHandler()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function confirm()
                            local function requestCalBack(fn,data)
                                local ret,sData = base:checkServerData(data)
                                if ret==true then
                                    if sData.data.alienarms then
                                        alienArmsVoApi:formatData(sData.data.alienarms)
                                    end
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                    refreshHandler(sData.data.reward,towerCfg.gemCost)
                                end
                            end
                            socketHelper:alienTowerBuyGoldBox(requestCalBack,{index},towerCfg.gemCost)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{towerCfg.gemCost}),nil,self.layerNum+1)
                    end
                end
                -- btnStr = getlocal("buy")
                -- if rewardData[4]~=0 then
                --     btnStr = getlocal("hasBuy")
                -- end
                -- local buyRewardItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",buyRewardHandler,nil,"",G_getLS(22,18))
                -- buyRewardItem:setAnchorPoint(ccp(0,0.5))
                -- buyRewardItem:setPosition(buyRwdSp:getPositionX()+iconHeight+25,freeRwdSp:getPositionY())
                -- if rewardData[4]~=0 then
                --     buyRewardItem:setEnabled(false)
                -- end

                local buyrewardBtn = G_addBtn(backSprie,self.layerNum,ccp(buyRwdSp:getPositionX()+iconHeight+15,freeRwdSp:getPositionY()),"","newUI_btn6.png","newUI_btn6.png",buyRewardHandler,{anchorCcp=ccp(0,0.5),scale=0.8})
                if rewardData[4]~=0 then
                    buyrewardBtn:setEnabled(false)
                end

                local priceSp = CCSprite:createWithSpriteFrameName("IconGold.png")
                priceSp:setAnchorPoint(ccp(0,0.5))
                priceSp:setPosition(buyRwdSp:getPositionX()+iconHeight+35,freeRwdSp:getPositionY())
                priceSp:setScale(40/priceSp:getContentSize().height)
                backSprie:addChild(priceSp,3)

                local priceLb = GetTTFLabel(FormatNumber(towerCfg.gemCost),23)
                priceLb:setAnchorPoint(ccp(0,0.5))
                priceLb:setPosition(buyRwdSp:getPositionX()+iconHeight+75,freeRwdSp:getPositionY())
                backSprie:addChild(priceLb,3)
                if playerVoApi:getGems()<towerCfg.gemCost then
                    priceLb:setColor(G_ColorRedFlower)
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
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.blackBg:getContentSize().width,self.blackBg:getContentSize().height-140),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,10))
    listTv:setPosition(0,8)
    listTv:setMaxDisToBottomOrTop(80)
    self.blackBg:addChild(listTv)

    if cellNum<=0 then
        local noCellLb=GetTTFLabelWrap(getlocal("alienTower_rewardBox_no"),G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noCellLb:setPosition(CCPointMake(self.blackBg:getContentSize().width/2,self.blackBg:getContentSize().height/2))
        self.blackBg:addChild(noCellLb,2)

        if getOneKeyItem and buyOneKeyItem then
            getOneKeyItem:setEnabled(false)
            buyOneKeyItem:setEnabled(false)
        end
    end

    -- 一键领取
    local function getRewardHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function requestCalBack(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData.data.alienarms then
                    alienArmsVoApi:formatData(sData.data.alienarms)
                end
                refreshHandler(sData.data.reward)
            end
        end
        local idxTb = {}
        for k,v in pairs(rewardList) do
            if v[3]==0 then
                table.insert(idxTb,k)
            end
        end
        socketHelper:alienTowerFreeBox(requestCalBack,idxTb)
    end
    getOneKeyItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",getRewardHandler,nil,getlocal("activity_fqdzz_one_key_reward"),G_getLS(22,20))
    getOneKeyItem:setAnchorPoint(ccp(0.5,0.5))
    -- getOneKeyItem:setScale(0.8)
    getOneKeyItem:setPosition(ccp(self.dialogWidth/2,60))

    -- 一键购买
    local function buyRewardHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local idxTb = {}
        local cost = 0
        for k,v in pairs(rewardList) do
            if v[4]==0 then
                local towerCfg = alienArmsVoApi:getTowerCfgByDiff(v[1],v[2])
                table.insert(idxTb,k)
                cost = cost + towerCfg.gemCost
            end
        end
        local function confirm()
            local function requestCalBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData.data.alienarms then
                        alienArmsVoApi:formatData(sData.data.alienarms)
                    end
                    refreshHandler(sData.data.reward,cost)
                end
            end
            socketHelper:alienTowerBuyGoldBox(requestCalBack,idxTb,cost)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{cost}),nil,self.layerNum+1)
    end
    buyOneKeyItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",buyRewardHandler,nil,getlocal("alienTower_oneKeyBuy"),G_getLS(22,20))
    buyOneKeyItem:setAnchorPoint(ccp(0.5,0.5))
    -- buyOneKeyItem:setScale(0.8)
    buyOneKeyItem:setPosition(ccp(self.dialogWidth/2,60))

    local btnMenu=CCMenu:createWithItem(getOneKeyItem)
    btnMenu:addChild(buyOneKeyItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-8)
    btnMenu:setPosition(ccp(0,0))
    self.bgLayer:addChild(btnMenu)

    local canGet = false
    for k,v in pairs(rewardList) do
        if v[3] == 0 then
            canGet = true
            break
        end
    end
    if canGet then
        getOneKeyItem:setVisible(true)
        buyOneKeyItem:setVisible(false)
    else
        getOneKeyItem:setVisible(false)
        buyOneKeyItem:setVisible(true)
    end

    refreshOneKey(true)
end

function alienTowerRewardSD:dispose()
    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end




