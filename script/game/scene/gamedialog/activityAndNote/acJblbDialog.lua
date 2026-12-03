--AI&金币礼包主面板
acJblbDialog=commonDialog:new()

function acJblbDialog:new(acId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.initFlag = nil
    self.acId=acId
    self.showItemTb = nil
    spriteController:addPlist("boatImage/mainUi/activity/jblb/acJblbImages.plist")
    spriteController:addTexture("boatImage/mainUi/activity/jblb/acJblbImages.pvr.ccz")
    G_ap("public/shipFormation/shipFormationImage")
    G_ap("public/shipFormation/shipFormationImage2")
    G_ap("public/shipFormation/acMining")
    return nc
end

function acJblbDialog:initTableView()
    local enterIndex = acJblbVoApi:getEnterIndex(self.acId)
    local function nilFun( ... )
        -- body
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg=LuaCCSprite:createWithFileName("boatImage/mainUi/activity/jblb/ac_jblb_bar"..enterIndex..".jpg",nilFun)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-85))
    topBg:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(topBg,1)

    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, topBg:getPositionY() - topBg:getContentSize().height - 20))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 20))

    local lbBgIndex = acJblbVoApi:getLbBgIndex(self.acId)
    local lbBgSp = CCSprite:createWithSpriteFrameName("ac_jblb_lbBg"..lbBgIndex..".png")
    lbBgSp:setAnchorPoint(ccp(1,0.5))
    lbBgSp:setPosition(ccp(G_VisibleSizeWidth-30,topBg:getPositionY() - topBg:getContentSize().height*0.5))
    self.bgLayer:addChild(lbBgSp,2)

    local timeLabel = GetTTFLabel(acJblbVoApi:getTimeStr(self.acId), G_t4)
    timeLabel:setAnchorPoint(ccp(0.5, 1))
    timeLabel:setPosition(ccp(lbBgSp:getContentSize().width*0.5,lbBgSp:getContentSize().height-15))
    lbBgSp:addChild(timeLabel)

    local lineSp = CCSprite:createWithSpriteFrameName("ac_jblb_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(lbBgSp:getContentSize().width*0.5,timeLabel:getPositionY() - timeLabel:getContentSize().height-5)
    lbBgSp:addChild(lineSp)

    G_addLabelView(lbBgSp, self.layerNum, ccp(20,20), CCSizeMake(lbBgSp:getContentSize().width-40,lineSp:getPositionY()-25), acJblbVoApi:getDescStr(self.acId), {fontsize=G_getLS(20,16), lbType="left"})

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local acType = acJblbVoApi:getAcType(self.acId)
        local strTb = {}
        local maxNum = 1
        if acType == 2 then
            maxNum = 2
        elseif acType == 3 then
            maxNum = 3
        end
        for i=1,maxNum do
            table.insert(strTb,getlocal("ac_jblb_info_t"..acType.."_"..i))
        end        
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(lbBgSp:getContentSize().width-10,lbBgSp:getContentSize().height-10)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    lbBgSp:addChild(infoMenu)

    local line2Sp = CCSprite:createWithSpriteFrameName("ac_jblb_line2.png")
    line2Sp:setAnchorPoint(ccp(0.5,0.5))
    line2Sp:setPosition(G_VisibleSizeWidth*0.5,topBg:getPositionY() - topBg:getContentSize().height)
    self.bgLayer:addChild(line2Sp,3)

    local tvH = line2Sp:getPositionY() - 18
    local tvY = 20
    local function refreshBack()
        self.initFlag = true
        self.showItemTb = acJblbVoApi:getRewardItemTbForShow(self.acId)
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth,tvH - tvY), nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.tv:setAnchorPoint(ccp(0, 0))
        self.tv:setPosition(0, tvY)
        self.tv:setMaxDisToBottomOrTop(120)
        self.bgLayer:addChild(self.tv)

        local leftSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        leftSp:setAnchorPoint(ccp(0,0))
        leftSp:setContentSize(CCSizeMake(150,self.tv:getViewSize().height))
        self.bgLayer:addChild(leftSp)
        leftSp:setPosition(ccp(0,tvY))
        leftSp:setTouchPriority(-(self.layerNum-1)*20-4)
        leftSp:setOpacity(0)

        local rightSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        rightSp:setAnchorPoint(ccp(1,0))
        rightSp:setContentSize(CCSizeMake(160,self.tv:getViewSize().height))
        self.bgLayer:addChild(rightSp)
        rightSp:setPosition(ccp(self.bgLayer:getContentSize().width,tvY))
        rightSp:setTouchPriority(-(self.layerNum-1)*20-4)
        rightSp:setOpacity(0)
    end
    acJblbVoApi:getAcData(self.acId,refreshBack)
end


function acJblbDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(self.showItemTb)
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, 125)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local itemIndex = self.showItemTb[idx+1][1]
        self:initCell(itemIndex,cell)
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end


function acJblbDialog:initCell(itemIndex,cell)
    local acType = acJblbVoApi:getAcType(self.acId)--1 玩家充值指定钻石才可领取  2 玩家消耗指定钻石才可购买  3 直购礼包
    local rewardItem = acJblbVoApi:getRewardItemByIndex(self.acId,itemIndex)--奖励配置
    local status = acJblbVoApi:getRewardStatusByIndex(self.acId,itemIndex)--奖励领取/购买状态
    local giftIndex = acJblbVoApi:getGiftIndex(self.acId)
    local award = FormatItem(rewardItem.reward,nil,true)
    local fontSize = G_getLS(20,18)
    local titleStr = G_getMsgByLanguage(rewardItem.title)
    if rewardItem.titleAdd then
        titleStr = titleStr..rewardItem.titleAdd
    end

    local itemBg = CCSprite:createWithSpriteFrameName("ac_jblb_itemBg.png")
    itemBg:setAnchorPoint(ccp(0.5, 1))
    itemBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 125))
    cell:addChild(itemBg)
    
    local lbW = 298
    local scheduleLb
    if rewardItem.limit and rewardItem.limit > 0 and acType ~= 1 then
        local scheduleStr
        if acType == 1 then
            scheduleStr = getlocal("super_weapon_challenge_troops_schedule",{status[2],rewardItem.limit})
        else
            scheduleStr = getlocal("super_weapon_challenge_troops_schedule",{status[1],rewardItem.limit})
        end
        scheduleLb = GetTTFLabel(scheduleStr,fontSize)
        lbW = lbW - scheduleLb:getContentSize().width
    end

    local titleLb = GetTTFLabel(titleStr,fontSize)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setPosition(20, itemBg:getContentSize().height-5)
    itemBg:addChild(titleLb)

    if scheduleLb then
        local titleLb2 = GetTTFLabel(titleStr,fontSize)
        scheduleLb:setAnchorPoint(ccp(0,0.5))
        scheduleLb:setPosition(titleLb:getPositionX() + titleLb2:getContentSize().width,titleLb:getPositionY() - titleLb:getContentSize().height*0.5)
        itemBg:addChild(scheduleLb)
    end
    
    local giftScaleTb = {0.9,1.25,0.73,0.8,0.82}
    local giftSp = CCSprite:createWithSpriteFrameName("ac_jblb_box"..giftIndex..".png")
    giftSp:setAnchorPoint(ccp(0.5,0.5))
    giftSp:setScale(giftScaleTb[giftIndex])
    giftSp:setPosition(ccp(70,40))
    itemBg:addChild(giftSp)

    local btnX,btnY = itemBg:getContentSize().width-75,35
    if acType == 3 then--直购礼包
        local mPrice,mType,gold = G_getMoneyName(tonumber(rewardItem.cost))
        gold=tonumber(gold)
        if G_isZeroPay() == false and gold and gold>0 then
            table.insert(award,1,FormatItem({u={gems=gold}})[1])
        end
        local str =getlocal("buyGemsPrice2",{mType,mPrice})
        if G_isKakao()==true then
            str =getlocal("buyGemsPrice2",{mPrice,mType})
        end
        local priceLb = GetTTFLabel(str,fontSize)
        priceLb:setAnchorPoint(ccp(0.5,0.5))
        itemBg:addChild(priceLb)
        priceLb:setPosition(ccp(btnX,btnY+40))
    else
        local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
        iconGold:setAnchorPoint(ccp(0,0.5))
        itemBg:addChild(iconGold)

        local priceStr
        if acType == 1 then
            priceStr = status[1].."/"..rewardItem.cost
        else
            priceStr = tostring(rewardItem.cost)
        end
        local priceLb = GetTTFLabel(priceStr,fontSize)
        priceLb:setAnchorPoint(ccp(0,0.5))
        itemBg:addChild(priceLb)

        local totalW = iconGold:getContentSize().width+5+priceLb:getContentSize().width
        iconGold:setPosition(ccp(btnX-totalW*0.5,btnY+40))
        priceLb:setPosition(ccp(iconGold:getPositionX()+iconGold:getContentSize().width+5,iconGold:getPositionY()))
    end
    
    local tv2
    local tvX = 135
    local function eventHandler2(handler,fn,idx,cel,curRewardList)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(SizeOfTable(curRewardList) * 76,80)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            -- 检查tableview是否滑动
            local function checkTvScroll()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if tv2 and tv2:getScrollEnable()==true and tv2:getIsScrolled()==false then
                        return true
                    end
                end
                return false
            end
            for i=1,SizeOfTable(curRewardList) do
                local rewardItem = curRewardList[i]
                if rewardItem then
                    -- print("~~~~~~rewardItem: ")
                    -- if itemIndex == 1 then
                        -- G_dayin(rewardItem)
                    -- end
                    local iconSp = G_getItemIcon(rewardItem,65,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,nil,70)
                    iconSp:setAnchorPoint(ccp(0.5,0.5))
                    iconSp:setPosition(ccp(38+(i-1)*76,40))
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                    cell:addChild(iconSp)

                    local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),G_getLS(20,18))
                    numLb:setPosition(iconSp:getPositionX()+28,5)
                    numLb:setAnchorPoint(ccp(1,0))
                    cell:addChild(numLb)

                    if rewardItem.isflash then
                        G_addRectFlicker2(cell,1,1,rewardItem.isflash,nil,ccp(iconSp:getPositionX(),iconSp:getPositionY()))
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

    local function callBack2(handler2,fn2,idx2,cell2)
        return eventHandler2(handler2,fn2,idx2,cell2,award)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    tv2=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(itemBg:getContentSize().width - tvX - 145,80),nil)
    tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv2:setAnchorPoint(ccp(0,0))
    tv2:setPosition(ccp(tvX,5))
    itemBg:addChild(tv2)

    local gotoItem
    local enabled = false
    local btnStr = getlocal("buy")--购买
    local btnPng,btnDownPng = "common_cb_btn.png","common_cb_btnDown.png"
    if acType == 1 then
        if status[1] >= rewardItem.cost then
            if status[2] == 0 then--未领取
                btnStr = getlocal("daily_scene_get")--领取
                btnPng,btnDownPng = "common_cy_btn.png","common_cy_btnDown.png"
                enabled = true
            else
                btnStr = getlocal("activity_hadReward")--已领取
                enabled = false
            end
        else
            btnStr = getlocal("activity_heartOfIron_goto")--前往充值
            enabled = true
        end
    elseif acType == 2 then
        if rewardItem.limit == nil or rewardItem.limit == 0 or (rewardItem.limit and rewardItem.limit > 0 and status[1] < rewardItem.limit) then
            btnStr = getlocal("buy")--购买
            enabled = true
        else
            btnStr = getlocal("ac_jblb_sellOut")--售完
            enabled = false
        end
    elseif acType == 3 then
        if status[2] >= rewardItem.limit then--已领取次数达到上限
            btnStr = getlocal("daily_scene_get")--已领取
            enabled = false
        else
            if status[2] < status[1] then--未领取
                btnStr = getlocal("daily_scene_get")--未领取
                btnPng,btnDownPng = "common_cy_btn.png","common_cy_btnDown.png"
                enabled = true
            else
                btnStr = getlocal("buy")--购买
                enabled = true
            end
        end
    end
    local function gotoFun(tag,object)
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local flag = self:getReward(tag)
            if flag == true then
                gotoItem:setEnabled(false)
            end
        end
    end
    gotoItem=GetButtonItem(btnPng,btnDownPng,btnDownPng,gotoFun,itemIndex,btnStr,G_getLS(20,14))
    gotoItem:setAnchorPoint(ccp(0.5,0.5))
    gotoItem:setEnabled(enabled)
    local gotoMenu=CCMenu:createWithItem(gotoItem)
    gotoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    gotoMenu:setPosition(btnX,btnY)
    itemBg:addChild(gotoMenu)
end

function acJblbDialog:getReward(itemIndex)
    local rewardItem = acJblbVoApi:getRewardItemByIndex(self.acId,itemIndex)--奖励配置
    if rewardItem then
        local acType = acJblbVoApi:getAcType(self.acId)--1 玩家充值指定钻石才可领取  2 玩家消耗指定钻石才可购买  3 直购礼包
        local status = acJblbVoApi:getRewardStatusByIndex(self.acId,itemIndex)--奖励领取/购买状态
        local function backFun( ... )
            self:update()
        end
        if acType == 1 then
            if status[1] >= rewardItem.cost then
                if status[2] == 0 then--未领取
                    acJblbVoApi:getReward(self.acId,itemIndex,backFun)
                    return true
                end
            else
                G_goToDialog("gb", self.layerNum + 1, true)
            end
        elseif acType == 2 then
            if rewardItem.limit == nil or rewardItem.limit == 0 or (rewardItem.limit and rewardItem.limit > 0 and status[1] < rewardItem.limit) then
                local needGemsNum = rewardItem.cost
                if needGemsNum>playerVoApi:getGems() then --钻石不足
                    GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+2,needGemsNum)
                else
                    local function sureFun()
                        acJblbVoApi:buyGift(self.acId,itemIndex,1,backFun)
                    end
                    smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), sureFun, getlocal("dialog_title_prompt"), getlocal("ac_double112019_buySpGift",{needGemsNum}) , nil, self.layerNum + 1,nil,nil,backFun)
                    return true
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jblb_buyMaxLimit"),30)
            end
        elseif acType == 3 then
            if status[2] < status[1] then
                acJblbVoApi:getReward(self.acId,itemIndex,backFun)
                return true
            else
                local parStr=(zgmatchCfg.jblb+rewardItem.cost-1)
                parStr=parStr.."_"..self.acId.."_"..itemIndex
                G_gotoPay(rewardItem.cost,parStr,self.layerNum)
                G_closeAllCommonDialog()
                return true
            end
        end
    end
    return false
end

function acJblbDialog:update()
    if self.tv then
        self.showItemTb = acJblbVoApi:getRewardItemTbForShow(self.acId)
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acJblbDialog:tick()
    local vo=acJblbVoApi:getAcVo(self.acId)
    if vo and activityVoApi:isStart(vo) == true then
        if self.initFlag == true and vo.refreshFlag == true then
            vo.refreshFlag = nil
            local function refreshBack( ... )
                self:update()
            end
            acJblbVoApi:getAcData(self.acId,refreshBack)
        end
    else
        self:close()
    end
end

function acJblbDialog:dispose()
    G_rp("public/shipFormation/shipFormationImage")
    G_rp("public/shipFormation/shipFormationImage2")
    G_rp("public/shipFormation/acMining")
    self.initFlag = nil
    self.tv = nil
    self.acId = nil
    self = nil
end
