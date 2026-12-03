--战术组件探宝奖励小面板
tacLotteryRewardSDialog=smallDialog:new()

function tacLotteryRewardSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=600
    nc.dialogHeight=800
    nc.tv = nil
    nc.selectDoubleType = 0
    nc.gemSp = nil
    nc.costLb = nil
    nc.noLb = nil
    nc.checkLabelTb =  nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneImage.plist")
    G_ap("public/allianceDomain/allianceDomainImage2")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/moreBtnImage.plist")
    return nc
end

function tacLotteryRewardSDialog:init(layerNum)
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    local function close()
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            return self:close()
        end
    end
    
    local titleLb=GetTTFLabel(getlocal("tacLottery_reward"),G_t4)
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
    dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local descLb=GetTTFLabelWrap(getlocal("tacLottery_rewardSaveMaxDay",{3}),G_t15,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(10,self.dialogHeight-70)
    dialogBg:addChild(descLb)


    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("tacLottery_reward_tip1"),getlocal("tacLottery_reward_tip2",{3}),getlocal("tacLottery_reward_tip3"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(self.dialogWidth-20,descLb:getPositionY()-descLb:getContentSize().height*0.5)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    dialogBg:addChild(infoMenu)
    

    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    attBg:setAnchorPoint(ccp(0.5,0))
    attBg:setPosition(ccp(self.dialogWidth/2,350))
    attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,descLb:getPositionY() - descLb:getContentSize().height-attBg:getPositionY()-20))
    dialogBg:addChild(attBg)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth - 10,attBg:getContentSize().height),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(5,attBg:getPositionY()))
    dialogBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    self.noLb = GetTTFLabelWrap(getlocal("email_zanwu"),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noLb:setAnchorPoint(ccp(0.5,0.5))
    self.noLb:setPosition(getCenterPoint(attBg))
    attBg:addChild(self.noLb)

    local descLb=GetTTFLabelWrap(getlocal("tacLottery_rewardDouble"),G_t15,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(ccp(self.dialogWidth*0.5,attBg:getPositionY() - 10))
    dialogBg:addChild(descLb)


    self.checkLabelTb = {}
    local checkY = descLb:getPositionY() - descLb:getContentSize().height - 60
    local checkIconTb = {}
    local num = tacticalVoApi:getDoubleItemNums()
    local itemSize = 60
    for i=1,num do
        local function checkClick(hd,fn,idx)
            if self.selectDoubleType ~= idx then
                self.selectDoubleType = idx
            else
                self.selectDoubleType = 0
            end
            self:update()
            for j=1,num do
                if j == self.selectDoubleType then
                    checkIconTb[j]:setVisible(true)
                else
                    checkIconTb[j]:setVisible(false)
                end
            end
        end
        local checkBg = LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png",checkClick)
        checkBg:setAnchorPoint(ccp(0.5,0.5))
        checkBg:setTouchPriority(-(self.layerNum-1)*20-4)
        checkBg:setPosition(ccp(100,checkY))
        dialogBg:addChild(checkBg)
        checkBg:setTag(i)

        local checkIcon = CCSprite:createWithSpriteFrameName("alien_stone_check_flag.png")
        checkIcon:setPosition(getCenterPoint(checkBg))
        checkBg:addChild(checkIcon)
        if i ~= self.selectDoubleType then
            checkIcon:setVisible(false)
        end
        checkIconTb[i]=checkIcon


        local itemId = tacticalVoApi:getDoubleItemByIndex(i)
        local itemNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(itemId)))
        local item = {}
        item[itemId] = itemNum
        item = FormatItem({p=item})[1]
        local itemIcon = G_getItemIcon(item,itemSize,false,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        itemIcon:setAnchorPoint(ccp(0,0.5))
        itemIcon:setPosition(ccp(140,checkY))
        dialogBg:addChild(itemIcon)

        local LbW = self.dialogWidth - itemIcon:getPositionX() - itemIcon:getContentSize().width - 120
        local checkLabel = GetTTFLabel(getlocal("tacLottery_rewardDouble_"..i)..getlocal("hero_honor_has_prop",{itemNum}),G_t5)
        if checkLabel:getContentSize().width > LbW then
            checkLabel = GetTTFLabelWrap(getlocal("tacLottery_rewardDouble_"..i)..getlocal("hero_honor_has_prop",{itemNum}),G_t5,CCSize(LbW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        end
        checkLabel:setAnchorPoint(ccp(0,0.5))
        checkLabel:setPosition(ccp(itemIcon:getPositionX() + itemSize,checkY))
        dialogBg:addChild(checkLabel)

        local function addPropFun(tag,object)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:close()
            G_closeAllCommonDialog()
            if base.mergedShopSwitch == 1 then
                local td = allShopVoApi:showAllPropDialog(3,"gems",4)
            else
                local td=shopVoApi:showPropDialog(3,true,4)
            end 
        end
        local rMenuItem=GetButtonItem("addMoreBtn.png","addMoreBtnDown.png","addMoreBtnDown.png",addPropFun,i)
        rMenuItem:setScale(0.7)
        local rBtn=CCMenu:createWithItem(rMenuItem)
        rBtn:setPosition(ccp(checkLabel:getPositionX() + checkLabel:getContentSize().width+ 60,checkY))
        rBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        dialogBg:addChild(rBtn)

        self.checkLabelTb[i] = {checkLabel,rMenuItem}

        checkY = checkY - 60
    end
    
    -- 全部领取
    local function getAllRewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function getRewadCallback()
            self:update()
        end
        tacticalVoApi:getLotteryReward(0,self.selectDoubleType,getRewadCallback,layerNum)
    end

    self.getAllRewardBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",getAllRewardHandler,11,getlocal("alien_tech_acceptAll"),G_t8)
    self.getAllRewardBtn:setAnchorPoint(ccp(0.5,0.5))
    local getAllRewardMenu=CCMenu:createWithItem(self.getAllRewardBtn)
    getAllRewardMenu:setPosition(ccp(self.dialogWidth*0.5,50))
    getAllRewardMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(getAllRewardMenu)

    if tacticalVoApi:getLotteryRewardTbSize() > 0 then
        self.noLb:setVisible(false)
        self.getAllRewardBtn:setEnabled(true)
    else
        self.noLb:setVisible(true)
        self.getAllRewardBtn:setEnabled(false)
    end

    local needGemsNum = tacticalVoApi:getDoubleCost(self.selectDoubleType)
    self.gemSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.gemSp:setAnchorPoint(ccp(1,0.5))
    self.gemSp:setPosition(ccp(getAllRewardMenu:getPositionX()-2,getAllRewardMenu:getPositionY() + 55))
    dialogBg:addChild(self.gemSp)
    self.gemSp:setVisible(false)

    self.costLb=GetTTFLabel(tostring(needGemsNum),25)
    self.costLb:setAnchorPoint(ccp(0,0.5))
    self.costLb:setPosition(ccp(self.gemSp:getPositionX()+4,self.gemSp:getPositionY()))
    dialogBg:addChild(self.costLb)
    self.costLb:setVisible(false)

    self:updateCost()
    
    self.refreshData.tableView = self.tv
    self:addForbidSp(self.bgLayer,self.bgSize,self.layerNum)

    sceneGame:addChild(self.dialogLayer,layerNum)
    return self.dialogLayer
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tacLotteryRewardSDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return tacticalVoApi:getLotteryRewardTbSize()
    elseif fn=="tableCellSizeForIndex" then
        -- local rewardInfo = tacticalVoApi:getLotteryRewardByIndex(idx+1)
        return CCSizeMake(self.dialogWidth-10,240)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellW = self.dialogWidth-10
        local cellH = 240--可能需要动态计算
        local rewardInfo = tacticalVoApi:getLotteryRewardByIndex(idx+1)
        if rewardInfo then
            local subTitleSp=CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
            subTitleSp:setAnchorPoint(ccp(0,1))
            subTitleSp:setPosition(ccp(0,cellH))
            cell:addChild(subTitleSp)

            local rewardTitleLb=GetTTFLabel(getlocal("tacLottery_reward_step",{rewardInfo.step}),G_t5)
            rewardTitleLb:setPosition(40,subTitleSp:getPositionY() - subTitleSp:getContentSize().height * 0.5)
            rewardTitleLb:setAnchorPoint(ccp(0,0.5))
            cell:addChild(rewardTitleLb)

            local taskQuality = rewardInfo:getTaskQuality()
            local sp = CCSprite:createWithSpriteFrameName("tender_cell_head_sign_"..taskQuality..".png")
            if sp then
                sp:setAnchorPoint(ccp(0,0.5))
                sp:setPosition(ccp(10,rewardTitleLb:getPositionY()))
                cell:addChild(sp)
            end
            
            local upLb=GetTTFLabel(getlocal("tacLottery_reward_up",{(rewardInfo.up * 100).."%%"}),G_t6)
            upLb:setPosition(rewardTitleLb:getPositionX()+rewardTitleLb:getContentSize().width+10,rewardTitleLb:getPositionY())
            upLb:setAnchorPoint(ccp(0,0.5))
            cell:addChild(upLb)

            local expireTimeLb=GetTTFLabel(G_getDataTimeStr(rewardInfo.ts),G_t6)
            expireTimeLb:setPosition(cellW-10,rewardTitleLb:getPositionY())
            expireTimeLb:setAnchorPoint(ccp(1,0.5))
            cell:addChild(expireTimeLb)

            local rewardDescLb=GetTTFLabelWrap(getlocal("tacLottery_reward_luck"..rewardInfo.luck),G_t5,CCSizeMake(cellW-10, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            rewardDescLb:setPosition(40,cellH-subTitleSp:getContentSize().height-5)
            rewardDescLb:setAnchorPoint(ccp(0,1))
            cell:addChild(rewardDescLb)

            -- 奖励列表
            -- print("-----dmj----len:"..SizeOfTable(rewardVo.reward))
            -- G_dayin(rewardVo.reward)
            local curRewardList = rewardInfo:getReward()
            local rewardVd = self:initRewarListDialog(curRewardList,idx)
            rewardVd:setAnchorPoint(ccp(0,0))
            rewardVd:setPosition(ccp(7,20))
            cell:addChild(rewardVd)
            
            
            -- 领取按钮或者已过期文本
            local function getRewadHandler(tag,object)
                -- print("~~~~~~~~领取奖励: ", self.tv:getScrollEnable(), self.tv:getIsScrolled(), G_checkClickEnable(),tag)
                if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end

                    PlayEffect(audioCfg.mouseClick)
                    local function getRewadCallback()
                        self:update()
                    end
                    tacticalVoApi:getLotteryReward(tag,self.selectDoubleType,getRewadCallback,self.layerNum)
                end
            end

            local getRewardBtn=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",getRewadHandler,idx+1,getlocal("daily_scene_get"),G_t5)
            getRewardBtn:setAnchorPoint(ccp(1,0))
            local getRewardBtnMenu=CCMenu:createWithItem(getRewardBtn)
            getRewardBtnMenu:setPosition(ccp(cellW-10,55))
            getRewardBtnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(getRewardBtnMenu)
            getRewardBtnMenu:setTag(idx+1)
            
            local needGemsNum = tacticalVoApi:getDoubleCost(self.selectDoubleType)
            if needGemsNum and needGemsNum > 0 then
                local itemId = tacticalVoApi:getDoubleItemByIndex(self.selectDoubleType)
                local itemNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(itemId)))
                if itemNum > 0 then
                    local item = {}
                    item[itemId] = itemNum
                    item = FormatItem({p=item})[1]
                    local itemIcon = G_getItemIcon(item,60,false,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
                    itemIcon:setAnchorPoint(ccp(1,0.5))
                    itemIcon:setPosition(ccp(getRewardBtnMenu:getPositionX()-getRewardBtn:getContentSize().width*0.5+4,getRewardBtnMenu:getPositionY() + 50))
                    cell:addChild(itemIcon)

                    local costLb=GetTTFLabel("1",G_t5)
                    costLb:setAnchorPoint(ccp(0,0.5))
                    costLb:setPosition(ccp(itemIcon:getPositionX()+4,itemIcon:getPositionY()))
                    cell:addChild(costLb)
                else
                    local gemSp=CCSprite:createWithSpriteFrameName("IconGold.png")
                    gemSp:setAnchorPoint(ccp(1,0.5))
                    gemSp:setPosition(ccp(getRewardBtnMenu:getPositionX()-getRewardBtn:getContentSize().width*0.5-4,getRewardBtnMenu:getPositionY() + 50))
                    cell:addChild(gemSp)

                    local costLb=GetTTFLabel(tostring(needGemsNum),G_t5)
                    costLb:setAnchorPoint(ccp(0,0.5))
                    costLb:setPosition(ccp(gemSp:getPositionX()+4,gemSp:getPositionY()))
                    cell:addChild(costLb)
                end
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


function tacLotteryRewardSDialog:initRewarListDialog(curRewardList,index)
    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    rewardBg:setContentSize(CCSizeMake(self.dialogWidth-150,130))
    rewardBg:setPosition(ccp(0,0))
    rewardBg:setAnchorPoint(ccp(0,0))
    local function callBack2(handler,fn,idx,cell)
        return self:eventHandler2(handler,fn,idx,cell,curRewardList,index)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(self.dialogWidth-165,125),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setAnchorPoint(ccp(0,1))
    tv:setPosition(ccp(8,-5))
    rewardBg:addChild(tv,self.layerNum)

    return rewardBg
end


function tacLotteryRewardSDialog:eventHandler2(handler,fn,idx,cel,curRewardList,index)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(110,120)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rewardItem = curRewardList[idx+1]
        if rewardItem then 
            local function showTip()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    PlayEffect(audioCfg.mouseClick)
                    return true
                end
                return false
            end
            local iconSize=90
            local iconSp = G_getItemIcon(rewardItem,iconSize,true,self.layerNum,showTip)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(ccp(10,30))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(iconSp)

            local numLb=GetTTFLabel("x"..rewardItem.num,20)
            numLb:setPosition(iconSize/2+7,8)
            numLb:setAnchorPoint(ccp(0.5,0))
            cell:addChild(numLb,3)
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

function tacLotteryRewardSDialog:updateCost()
    local needGemsNum = tacticalVoApi:getDoubleCost(self.selectDoubleType)
    if needGemsNum and needGemsNum > 0 then
        local itemId = tacticalVoApi:getDoubleItemByIndex(self.selectDoubleType)
        local itemNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(itemId)))
        needGemsNum = needGemsNum * (tacticalVoApi:getLotteryRewardTbSize()-itemNum)
    end
    if needGemsNum and needGemsNum > 0 then
        self.gemSp:setVisible(true)
        self.costLb:setVisible(true)
        self.costLb:setString(tostring(needGemsNum))
    else
        self.gemSp:setVisible(false)
        self.costLb:setVisible(false)
    end
end

function tacLotteryRewardSDialog:update()
    self:updateCost()
    if tacticalVoApi:getLotteryRewardTbSize() > 0 then
        self.noLb:setVisible(false)
        self.getAllRewardBtn:setEnabled(true)
    else
        self.noLb:setVisible(true)
        self.getAllRewardBtn:setEnabled(false)
    end
    if self.tv then
        self.tv:reloadData()
    end

    if self.checkLabelTb then
        for i=1,SizeOfTable(self.checkLabelTb) do
            local itemId = tacticalVoApi:getDoubleItemByIndex(i)
            if itemId then
                local itemNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(itemId)))
                self.checkLabelTb[i][1]:setString(getlocal("tacLottery_rewardDouble_"..i)..getlocal("hero_honor_has_prop",{itemNum}))
            end
        end
    end
end

function tacLotteryRewardSDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienStone/alienStoneImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alienStoneImage.pvr.ccz")
    G_rp("public/allianceDomain/allianceDomainImage2")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/moreBtnImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/moreBtnImage.pvr.ccz")
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.tv = nil
    self.selectDoubleType = 0
    self.gemSp = nil
    self.costLb = nil
    self.noLb = nil
    self.checkLabelTb = nil
    self = nil
end
