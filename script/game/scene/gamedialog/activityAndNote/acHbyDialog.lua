--红包雨主面板(202-7服)
acHbyDialog={}

function acHbyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.initFlag = nil
    self.refreshTime = nil--刷新时间，每次只有一个红包雨时间到，记录下一个红包雨开始或结束时间，用来刷新界面

    spriteController:addPlist("boatImage/mainUi/activity/acHby/acHbyImages.plist")
    spriteController:addTexture("boatImage/mainUi/activity/acHby/acHbyImages.pvr.ccz")

    G_addFlickerPlist()
    return nc
end

function acHbyDialog:initTableView(layerNum)
    self.layerNum=layerNum
    self.cellHeight = 175

    local function exitCallback()
        if G_checkClickEnable()==false then
            do return end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:dispose()
    end

    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),exitCallback)
    self.touchDialogBg:setContentSize(G_VisibleSize)
    self.touchDialogBg:setOpacity(0)
    self.touchDialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    sceneGame:addChild(self.touchDialogBg,self.layerNum)
    self.touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)

    self.touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),exitCallback)
    self.touchDialogBg2:setContentSize(G_VisibleSize)
    self.touchDialogBg2:setOpacity(0)
    self.touchDialogBg2:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight+400)
    sceneGame:addChild(self.touchDialogBg2,self.layerNum)
    self.touchDialogBg2:setTouchPriority(-(self.layerNum - 1) * 20 - 9)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.bgLayer = LuaCCSprite:createWithFileName("boatImage/mainUi/activity/acHby/acHby_bg.jpg", function()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    sceneGame:addChild(self.bgLayer,self.layerNum)
    self.bgLayer:setScaleY(0)

    local girlSp = CCSprite:createWithSpriteFrameName("ac_hby_girl.png")
    girlSp:setAnchorPoint(ccp(0.5,0.5))
    girlSp:setPosition(ccp(86,self.bgLayer:getContentSize().height-60))
    self.bgLayer:addChild(girlSp)
    
    local fontSize = G_getLS(20,18)
    local timeTime=GetTTFLabelWrap(getlocal("activity_timeLabel"),fontSize,CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeTime:setAnchorPoint(ccp(0.5,0.5))
    timeTime:setPosition(ccp(350,self.bgLayer:getContentSize().height + 35))
    self.bgLayer:addChild(timeTime)

    local timeLb=GetTTFLabelWrap(acHbyVoApi:getTimeStr(),fontSize,CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0.5,0.5))
    timeLb:setPosition(ccp(350,self.bgLayer:getContentSize().height + 15))
    self.bgLayer:addChild(timeLb)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {" ",getlocal("ac_hby_info4",{math.floor(acHbyVoApi:getRedBagDuration()/60)}), " ",getlocal("ac_hby_info3"), " ",getlocal("ac_hby_info2"), " ",getlocal("ac_hby_info1"), " "}   
        local tabColor = {}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("yellow_info_btn.png","yellow_info_btnDown.png","yellow_info_btnDown.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    menuDesc:setPosition(ccp(self.bgLayer:getContentSize().width - 25, self.bgLayer:getContentSize().height - 25))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    
    local posY = self.bgLayer:getContentSize().height - 20

    local lb1=GetTTFLabelWrap(getlocal("ac_hby_lb1"),fontSize+G_getLS(16,8),CCSizeMake(G_getLS(310,370),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    lb1:setAnchorPoint(ccp(0.5,1))
    lb1:setPosition(ccp(G_getLS(370,340),posY))
    self.bgLayer:addChild(lb1)
    lb1:setColor(G_PropertyColor23)

    posY = posY - lb1:getContentSize().height - 5

    local lb2=GetTTFLabelWrap(getlocal("ac_hby_lb2"),fontSize+G_getLS(10,4),CCSizeMake(G_getLS(250,330),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    lb2:setAnchorPoint(ccp(0.5,1))
    lb2:setPosition(ccp(G_getLS(400,400),posY))
    self.bgLayer:addChild(lb2)
    lb2:setColor(G_PropertyColor23)

    posY = posY - lb2:getContentSize().height - 15

    local lb3=GetTTFLabelWrap(getlocal("ac_hby_lb3"),fontSize,CCSizeMake(G_getLS(250,330),0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    lb3:setAnchorPoint(ccp(0.5,1))
    lb3:setPosition(ccp(G_getLS(400,360),posY))
    self.bgLayer:addChild(lb3)
    lb3:setColor(G_ColorYellowTask)


    local function showRecord( ... )
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then 
                G_cancleLoginLoading()
                if sData.data.report and #sData.data.report==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                        local reward={}
                        if v[3] then--必得奖励
                            reward = FormatItem(v[3])
                        end
                        if v[2] then--随机奖励
                            local extraRewardTb = FormatItem(v[2])
                            for k,v in pairs(extraRewardTb) do
                                if v then
                                    table.insert(reward,v)
                                end
                            end
                        end
                        local desc=getlocal("ac_hby_recordTitle",{acHbyVoApi:getRainingIndexByTime(v[1])})
                        local colorTb={nil,G_ColorYellowPro,nil}
                        table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                    end
                end
                local function sortFunc(a,b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time)>tonumber(b.time)
                    end
                end
                table.sort(record,sortFunc)
                local recordCount=SizeOfTable(record)
                if recordCount==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("aD_smallBg.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 100, 2, 1),getlocal("ac_hby_record"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        G_showLoginLoading()
        socketHelper:hby_getLog(callback)
    end
    local recordIcon = LuaCCSprite:createWithSpriteFrameName("ac_hby_record.png",showRecord)
    recordIcon:setAnchorPoint(ccp(0.5,0.5))
    recordIcon:setPosition(ccp(self.bgLayer:getContentSize().width - G_getLS(60,100), self.bgLayer:getContentSize().height - G_getLS(185,175)))
    self.bgLayer:addChild(recordIcon)
    recordIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 7)

    local recordLb = GetTTFLabelWrap(getlocal("ac_hby_record"),fontSize,CCSizeMake(G_getLS(110,190),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(ccp(recordIcon:getContentSize().width*0.5,15))
    recordIcon:addChild(recordLb)

    local function showContent()
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width,460), nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.tv:setAnchorPoint(ccp(0, 0))
        self.tv:setPosition(0, 10)
        self.tv:setMaxDisToBottomOrTop(120)
        self.bgLayer:addChild(self.tv)

        local recordPoint = self.tv:getRecordPoint()
        local curIndex=acHbyVoApi:getCurIndexForShow()
        local hang = self.tv:getViewSize().height - self.cellHeight * acHbyVoApi:getRewardCfgSize() + self.cellHeight * (curIndex-1)
        if hang > 0 then
            hang = 0
        end
        recordPoint.y=hang
        self.tv:recoverToRecordPoint(recordPoint)

        local topSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        topSp:setAnchorPoint(ccp(0,0))
        topSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height - 460))
        self.bgLayer:addChild(topSp)
        topSp:setPosition(ccp(0,470))
        topSp:setTouchPriority(-(self.layerNum-1)*20-6)
        topSp:setOpacity(0)

        local bottomSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),exitCallback)
        bottomSp:setAnchorPoint(ccp(0,1))
        bottomSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getPositionY()-self.bgLayer:getContentSize().height*0.5+10))
        self.bgLayer:addChild(bottomSp)
        bottomSp:setPosition(ccp(0,10))
        bottomSp:setTouchPriority(-(self.layerNum-1)*20-6)
        bottomSp:setOpacity(0)

         
        local leftSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),exitCallback)
        leftSp:setAnchorPoint(ccp(1,0))
        leftSp:setContentSize(CCSizeMake(100,self.tv:getViewSize().height))
        self.bgLayer:addChild(leftSp)
        leftSp:setPosition(ccp(0,10))
        leftSp:setTouchPriority(-(self.layerNum-1)*20-6)
        leftSp:setOpacity(0)

        local rightSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),exitCallback)
        rightSp:setAnchorPoint(ccp(0,0))
        rightSp:setContentSize(CCSizeMake(100,self.tv:getViewSize().height))
        self.bgLayer:addChild(rightSp)
        rightSp:setPosition(ccp(self.bgLayer:getContentSize().width,10))
        rightSp:setTouchPriority(-(self.layerNum-1)*20-6)
        rightSp:setOpacity(0)
    end
    local function callback()
        showContent()
        self.bgLayer:runAction(CCScaleTo:create(0.27, 1, 1))
        self.touchDialogBg:runAction(CCFadeTo:create(0.27, 200))
        self.initFlag = 1
        base:addNeedRefresh(self)
    end
    acHbyVoApi:getAcData(callback)
    self.initFlag = 0
end


function acHbyDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return acHbyVoApi:getRewardCfgSize()
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.bgLayer:getContentSize().width, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local curIndex=acHbyVoApi:getCurIndexForShow()
        if idx+1 >= curIndex and idx+1 <= curIndex+2 then
            self:initCell(cell,idx+1)
        else
            local function delayshow()
                self:initCell(cell,idx+1)
            end
            local time
            if idx < curIndex then
                time = curIndex - idx
            else
                time = idx - curIndex
            end
            if time < 1 then
                time = 1
            end
            local dly=CCDelayTime:create(time*0.1)
            local callFunc=CCCallFunc:create(delayshow)
            local seq=CCSequence:createWithTwoActions(dly,callFunc)
            cell:runAction(seq)
        end
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end


function acHbyDialog:initCell(cell,index)
    local cfg = acHbyVoApi:getRewardCfgByIndex(index)--此次红包雨的配置
    local duration = acHbyVoApi:getRedBagDuration()
    local ts = acHbyVoApi:getStartZeroTs()--活动开始的0点时间戳
    local curTs = ts+86400*(cfg.day-1)--此次红包雨当天的0点时间戳
    local startTs = curTs + cfg.openTime * 3600--此次红包雨的开始时间戳
    local endTs = startTs + duration--此次红包雨的结束时间戳
    local date=G_getDate(curTs)

    local function cellClick( ... )
        -- body
    end
    local sprieBg=LuaCCSprite:createWithSpriteFrameName("ac_hby_item_bg.png",cellClick)
    sprieBg:setAnchorPoint(ccp(0.5,1))
    sprieBg:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,self.cellHeight))
    cell:addChild(sprieBg)

    local titleBg = G_addSp(sprieBg, ccp(3, G_getH(sprieBg) - 3), "ac_hby_item_titleBg.png", {anchorCcp=ccp(0, 1), childNum=1})

    local titleLb = GetTTFLabelWrap(getlocal("ac_hby_grabedTitle",{date.month,date.day,cfg.times}),G_getLS(20,16),CCSizeMake(sprieBg:getContentSize().width - 200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(10, G_getH(titleBg)/2))
    titleBg:addChild(titleLb)
    
    local function showReward( ... )
        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
            local rewardTb = FormatItem(cfg.reward,nil,true)
            acHbyVoApi:showRewardDialog(self.layerNum+1,rewardTb)
        end
    end
    local redBagIcon = LuaCCSprite:createWithSpriteFrameName("redBag_icon.png",showReward)
    redBagIcon:setAnchorPoint(ccp(0,0))
    redBagIcon:setPosition(ccp(20, 15))
    redBagIcon:setTouchPriority(-(self.layerNum-1)*20-4)
    sprieBg:addChild(redBagIcon)

    local tvX = redBagIcon:getPositionX()+redBagIcon:getContentSize().width + 20
    local curRewardList = acHbyVoApi:getRewardTbByPool(cfg.pool)
    local itemBg = G_addScale9Sp(sprieBg, ccp(tvX, 10), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(sprieBg:getContentSize().width - tvX - 10,80), {anchorCcp=ccp(0,0), opacity=0} )

    -- 奖励道具图标
    for i=1,SizeOfTable(curRewardList) do
        local rewardItem = curRewardList[i]
        if rewardItem then 
            local iconSp = G_getItemIcon(rewardItem,60,true,self.layerNum)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(ccp(30+(i-1)*65,50))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            itemBg:addChild(iconSp)

            local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),18)
            numLb:setPosition(iconSp:getPositionX()+25, iconSp:getPositionY()-30)
            numLb:setAnchorPoint(ccp(1,0))
            itemBg:addChild(numLb)

            if rewardItem.isflash then
                G_addRectFlicker2(itemBg,0.8,0.8,rewardItem.isflash,nil,ccp(iconSp:getPositionX(),iconSp:getPositionY()))
            end
        end
    end
    
    -- 领取按钮或者已过期文本
    local function getRewadHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        local function getCallBack(rewardTb)
            local layerNum = self.layerNum+1
            if rewardTb then
                acHbyVoApi:showRewardDialog(layerNum,rewardTb,true)
            end
            self:update()
        end
        acHbyVoApi:getReward(getCallBack)
    end

    -- 抢红包按钮：该按钮有以下4种状态。
    --     可抢状态：亮起，显示日期以及时间。
    --     已抢状态：置灰，显示已抢到。
    --     未抢到状态：置灰，显示未抢到。
    --     未到达状态：置灰，显示日期以及时间。
    local btnStr
    local btnEnabled
    local day,hour = date.day,cfg.openTime
    if acHbyVoApi:isGrabedByIndex(index) then--已抢到
        btnStr = getlocal("ac_hby_grabed")
        btnEnabled = false
    else
        if base.serverTime > startTs then--已到达可抢购时间
            if base.serverTime < endTs and acHbyVoApi:isNotGrabedAllByIndex(index) == true then--可抢状态且奖励未被抢光
                btnStr = getlocal("ac_hby_grabTime",{day,hour})
                btnEnabled = true
            else--未抢到
                btnStr = getlocal("ac_hby_notGrabed")
                btnEnabled = false
            end 
        else
            btnStr = getlocal("ac_hby_grabTime",{day,hour})
            btnEnabled = false
        end
    end

    if base.serverTime > startTs then
        if base.serverTime < endTs then
            self.refreshTime = endTs--抢购中结束时刷新
        end
    else
        if self.refreshTime == nil or startTs < self.refreshTime then--非抢购中下一次开始时刷新
            self.refreshTime = startTs
        end
    end

    local getRewardBtn=GetButtonItem("common_sy_btn.png","common_sy_btnDown.png","common_sy_btnDown.png",getRewadHandler,index,btnStr,G_getLS(20,14))
    getRewardBtn:setAnchorPoint(ccp(1,1))
    local getRewardBtnMenu=CCMenu:createWithItem(getRewardBtn)
    getRewardBtnMenu:setPosition(ccp(sprieBg:getContentSize().width-12,sprieBg:getContentSize().height-10))
    getRewardBtnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    sprieBg:addChild(getRewardBtnMenu)

    getRewardBtn:setEnabled(btnEnabled)
end

function acHbyDialog:update()
    if self and self.tv then
        if G_checkCanRrefreshAfterRequest(self) == false then
            do return end
        end
        self.tv:reloadData()
        local recordPoint = self.tv:getRecordPoint()
        local curIndex=acHbyVoApi:getCurIndexForShow()
        local hang = self.tv:getViewSize().height - self.cellHeight * acHbyVoApi:getRewardCfgSize() + self.cellHeight * (curIndex-1)
        if hang > 0 then
            hang = 0
        end
        recordPoint.y=hang
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acHbyDialog:tick()
    -- print("~~~~~~~~~~~acHbyDialog:tick: ", self.refreshTime, base.serverTime)
    if self.initFlag == nil then
        do return end
    end
    local vo=acHbyVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        self:dispose()
    elseif self.initFlag == 1 then
        if self.refreshTime and base.serverTime >= self.refreshTime then
            self.refreshTime = nil--防止重复刷新
            self:update()
        end
    end
end
function acHbyDialog:dispose()
    base:removeFromNeedRefresh(self) --停止刷新
    spriteController:removePlist("boatImage/mainUi/activity/acHby/acHbyImages.plist")
    spriteController:removeTexture("boatImage/mainUi/activity/acHby/acHbyImages.pvr.ccz")

    G_removeFlickerPlist()
    self.cellHeight = nil

    if self and self.touchDialogBg then
        self.touchDialogBg:removeFromParentAndCleanup(true)
        self.touchDialogBg=nil
    end
    if self and self.touchDialogBg2 then
        self.touchDialogBg2:removeFromParentAndCleanup(true)
        self.touchDialogBg2=nil
    end
    if self and self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    self.initFlag = nil
    self.refreshTime = nil
    self.tv = nil
    self = nil
end
