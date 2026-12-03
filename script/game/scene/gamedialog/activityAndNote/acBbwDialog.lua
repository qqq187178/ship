--表白屋主面板
acBbwDialog=commonDialog:new()

function acBbwDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerTab1=nil
    self.layerTab2=nil
    self.initFlag = 0

    self.dmSpTb = nil--弹幕集合
    self.dmAddTs = nil--弹幕新建时间
    self.dmIntervals = nil--弹幕间隔时间
    self.dmBgSize = nil--弹幕移动区间
    self.dmIndex = nil--下一个弹幕的索引
    self.dmIndexReset = 0--是否重置弹幕索引
    self.dmDirect=0--弹幕所在位置 0 左边 1右边

    self.selectedTaskIndex = 0--当前点击送礼的任务索引
    
    spriteController:addPlist("public/plane/planeOLImages2.plist")
    spriteController:addTexture("public/plane/planeOLImages2.pvr.ccz")

    G_ap("public/acBbw/acBbwImages")
    G_ap("public/acBbw/acBbwImages2021")

    spriteController:addPlist("public/acCpem.plist")
    spriteController:addTexture("public/acCpem.png")

    G_ap("public/newYearImages")
    
    return nc
end

function acBbwDialog:initTableView( ... )
    if(self.bgLayer == nil)then
        return
    end
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(130, 130))
    self.titleLabel:setColor(G_orangeBtnColor)
    
    self.bigBg = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_panel.png",CCRect(304, 80,2,1), function()end)
    self.bigBg:setContentSize(CCSizeMake(610, 860))
    self.bigBg:setAnchorPoint(ccp(0.5, 1))
    self.bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(100, 100)))
    self.bgLayer:addChild(self.bigBg)
    
    local function exitCallback()
        if self.selectedTaskIndex > 0 then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem6("newYear_close.png",exitCallback)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - self:getYPos(130, 130)))
    self.bgLayer:addChild(exitMenu, 1)
    -------------------------------------------------------------------
    local tabBtn=CCMenu:create()
    self.allTabs = {}
    local tabBtnItemH
    for i=1,2 do
        local tabBtnItem=CCMenuItemImage:create("newYear_btn_circle.png", "newYear_btnDown_circle.png","newYear_btnDown_circle.png")
        local function tabClick(idx)
            return self:tabClick(idx)
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtn:addChild(tabBtnItem)
        self.allTabs[i]=tabBtnItem
        tabBtnItemH = tabBtnItem:getContentSize().height
        local lb=GetTTFLabelWrap(getlocal("ac_bbw_tab"..i),G_subTabTitleSize,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width*0.5,tabBtnItemH*0.5))
        tabBtnItem:addChild(lb)
        lb:setTag(31)
        if i == 1 then
            tabBtnItem:setAnchorPoint(CCPointMake(1,0))
            tabBtnItem:setPosition(G_VisibleSizeWidth*0.5 - 40, 0)
        elseif i == 2 then
            tabBtnItem:setAnchorPoint(CCPointMake(0,0))
            tabBtnItem:setPosition(G_VisibleSizeWidth*0.5 + 40, 0)
        end
        tabBtnItem:setTag(i)
        tabBtnItem:setEnabled(false)
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    tabBtn:setPosition(0,self.bigBg:getPositionY() - 65 - tabBtnItemH)
    self.bgLayer:addChild(tabBtn)

    local function callback()
        self.initFlag = 1
        self:tabClick(1,false)
    end
    acBbwVoApi:getAcData(callback)
end

function acBbwDialog:hideMainUI()
end

function acBbwDialog:getYPos(s4, s5)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    do return s4 + yPosOffset / 2 end

    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end


function acBbwDialog:tabClick(idx,isEffect)
    if self.selectedTaskIndex > 0 then
        do return end
    end
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function tabClickSure()
        self:tabClickColor(idx)
        self:switchTab(idx)
        self:update()
    end
    if idx == 2 and acBbwVoApi:checkIfNeedRefreshRankData() == true then
        acBbwVoApi:getRankData(tabClickSure)
    else
        tabClickSure()
    end
end

function acBbwDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(243,209,92))

         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(163,95,15))

         end
    end
end


function acBbwDialog:switchTab(tabType)
   	if tabType==nil then
        tabType=1
    end
    if self["layerTab"..tabType]==nil then
        local tabLayer
        if(tabType==1)then
            tabLayer = self:initTabLayer1()
        else
            tabLayer = self:initTabLayer2()
        end
        self.bgLayer:addChild(tabLayer)
        tabLayer:setAnchorPoint(ccp(0,0))
        tabLayer:setPosition(0,self.bigBg:getPositionY()-self.bigBg:getContentSize().height)
        self["layerTab"..tabType] = tabLayer
    end
    for i=1,2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPositionX(self.bigBg:getPositionX()-self.bigBg:getContentSize().width*0.5)
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPositionX(999333)
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
    self:resetForbidLayer()
end

function acBbwDialog:resetForbidLayer()
    -- self.topforbidSp:setVisible(true)
    -- self.bottomforbidSp:setVisible(true)
    -- self.topforbidSp:setOpacity(180)
    -- self.bottomforbidSp:setOpacity(180)
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex == 2) then
            self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-6)
            self.bottomforbidSp:setTouchPriority(-(self.layerNum-1)*20-6)
            self.topforbidSp:setPosition(ccp(0,self.bigBg:getPositionY()-200))
            self.topforbidSp:setContentSize(CCSizeMake(self.bigBg:getContentSize().width, self.bgLayer:getContentSize().height - self.bigBg:getPositionY()+200))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bigBg:getContentSize().width, self.bigBg:getPositionY() - self.bigBg:getContentSize().height))
        else
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acBbwDialog:initTabLayer1( ... )
    local tabLayer=CCLayer:create()--CCLayerColor:create(ccc4(0,255,0,100))
    local tabLayerW = self.bigBg:getContentSize().width
    local tabLayerH = self.bigBg:getContentSize().height - 120
    tabLayer:setContentSize(CCSizeMake(tabLayerW,tabLayerH))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/ac_bbw_bg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5,0))
    bg:setPosition(ccp(tabLayerW*0.5,5))
    tabLayer:addChild(bg)

    --上部分
    local topW,topH = tabLayerW-20,100
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_bar3.png", CCRect(22, 18, 2, 1),function () end)
    topBg:setContentSize(CCSizeMake(topW, topH))
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(tabLayerW*0.5,tabLayerH))
    tabLayer:addChild(topBg)

    local fontSize = G_getLS(20,18)
    local timeTitleLb = GetTTFLabelWrap(getlocal("activity_timeLabel")..":"..acBbwVoApi:getTimeStr(),fontSize,CCSizeMake(topW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    timeTitleLb:setAnchorPoint(ccp(0.5,1))
    timeTitleLb:setPosition(ccp(topW*0.5,topH - 10))
    topBg:addChild(timeTitleLb)
    timeTitleLb:setColor(G_PropertyColor21)


    local desTv,desLabel = G_LabelTableView(CCSizeMake(topW-20,timeTitleLb:getPositionY()-timeTitleLb:getContentSize().height-10),getlocal("ac_bbw_desc"),fontSize,kCCTextAlignmentLeft)
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    desTv:setMaxDisToBottomOrTop(70)
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(ccp(10, 5))
    topBg:addChild(desTv)
    desLabel:setColor(ccc3(253,128,100))


    -- local function touch(tag,object)
    --     if G_checkClickEnable()==false then
    --         do return end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     local sd=smallDialog:new()
    --     local tabStr={"\n\n",getlocal("ac_bbw_info4",acBbwVoApi:getSectionNumCfg()),"\n\n",getlocal("ac_bbw_info3"),"\n\n",getlocal("ac_bbw_info2"),"\n\n",getlocal("ac_bbw_info1"),"\n\n"}
    --     local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
    --     sceneGame:addChild(dialogLayer,self.layerNum+1)
    --     dialogLayer:setPosition(ccp(0,0))
    -- end
    -- local menuItemDesc=GetButtonItem("yellow_info_btn.png","yellow_info_btnDown.png","yellow_info_btnDown.png",touch,nil,nil,0)
    -- menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-8)
    -- menuDesc:setPosition(ccp(topW - 40, timeTitleLb:getPositionY()-timeTitleLb:getContentSize().height*0.5))
    -- topBg:addChild(menuDesc)
    G_addInfoBtn(topBg, self.layerNum, ccp(topW - 40, timeTitleLb:getPositionY()-timeTitleLb:getContentSize().height*0.5), 4, "ac_bbw_info",{touchNum=8, scale=1, anchorCcp=ccp(0.5,0.5),paramTb={{},{},{},acBbwVoApi:getSectionNumCfg()},btnPic="yellow_info_btn.png",btnPicDown="yellow_info_btnDown.png"})

    -- local allTip = GetTTFLabelWrap(getlocal("ac_bbw_lotteryAll_tip",{acBbwVoApi:getTotalNum()}),fontSize,CCSizeMake(tabLayerW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- allTip:setAnchorPoint(ccp(0.5,1))
    -- allTip:setPosition(ccp(tabLayerW*0.5,topBg:getPositionY() - topH))
    -- tabLayer:addChild(allTip)
    -- allTip:setTag(11)

    --下部分
    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_bar10.png",CCRect(22,20,2,2),function()end)
    bottomBg:setAnchorPoint(ccp(0.5,0))
    tabLayer:addChild(bottomBg)
    bottomBg:setPosition(ccp(tabLayerW*0.5,10))
    
    local rightW = 120
    local leftW = 582 - rightW

    local taskTip = GetTTFLabelWrap(getlocal("ac_bbw_tip",{acBbwVoApi:getTaskNum(),acBbwVoApi:taskGetLimit()}),fontSize,CCSizeMake(leftW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    
    bottomBg:setContentSize(CCSizeMake(582,math.max(142 + taskTip:getContentSize().height + 20,174)))
    
    taskTip:setAnchorPoint(ccp(0.5,0.5))
    taskTip:setPosition(ccp(bottomBg:getPositionX() - bottomBg:getContentSize().width*0.5 + leftW*0.5,bottomBg:getPositionY() + 142 + (bottomBg:getContentSize().height - 142)*0.5))
    tabLayer:addChild(taskTip)
    taskTip:setTag(12)
    
    local posX,posY = bottomBg:getContentSize().width - rightW*0.5,10
    local viewLb = GetTTFLabelWrap(getlocal("ac_bbw_rewardView"),fontSize,CCSizeMake(rightW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    viewLb:setAnchorPoint(ccp(0.5,0))
    bottomBg:addChild(viewLb)
    viewLb:setColor(ccc3(254,102,115))
    viewLb:setPosition(posX,posY)

    posY = posY + viewLb:getContentSize().height

    local function viewReward( ... )
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBbw/acBbwRewardSDialog"
        local td = acBbwRewardSDialog:new()
        td:init(self.layerNum+1)
    end
    local viewIcon = LuaCCSprite:createWithSpriteFrameName("ac_bbw_taskView.png",viewReward)
    viewIcon:setAnchorPoint(ccp(0.5,0))
    bottomBg:addChild(viewIcon)
    viewIcon:setPosition(ccp(posX, posY))
    viewIcon:setTouchPriority(-(self.layerNum-1)*20-5)

    posY = posY + viewIcon:getContentSize().height + 10

    local myLb = GetTTFLabelWrap(getlocal("ac_bbw_myLottery"),fontSize,CCSizeMake(rightW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    myLb:setAnchorPoint(ccp(0.5,0))
    bottomBg:addChild(myLb)
    myLb:setColor(ccc3(254,102,115))
    myLb:setPosition(posX,posY)

    posY = posY + myLb:getContentSize().height
    
    local function showMyTicket( ... )
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBbw/acBbwMySDialog"
        local td = acBbwMySDialog:new()
        td:init(self.layerNum+1)
    end
    local myIcon = LuaCCSprite:createWithSpriteFrameName("ac_bbw_my.png",showMyTicket)
    myIcon:setAnchorPoint(ccp(0.5,0))
    bottomBg:addChild(myIcon)
    myIcon:setPosition(ccp(posX,posY))
    myIcon:setTouchPriority(-(self.layerNum-1)*20-5)
    
    local taskSelectBg = CCSprite:createWithSpriteFrameName("ac_bbw_taskBox2.png")
    taskSelectBg:setAnchorPoint(ccp(0.5,0.5))
    bottomBg:addChild(taskSelectBg,2)
    taskSelectBg:setOpacity(0)

    local len = acBbwVoApi:getTaskListSize()
    local taskSpace = leftW / len
    local taskX,taskY = taskSpace * 0.5,40
    local taskBgCenterY = 0
    
    local function buyCallBack()
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bbw_LotterySuccess"),30)
        self:resetDm()
        self:update()
    end
    local function sureToBuy()
        if self.selectedTaskIndex > 0 then
            local taskCfg = acBbwVoApi:getTaskCfgByIndex(self.selectedTaskIndex)
            if taskCfg then
                if taskCfg.cost>playerVoApi:getGems() then --金币不足
                    GemsNotEnoughDialog(nil,nil,taskCfg.cost-playerVoApi:getGems(),self.layerNum+1,taskCfg.cost)
                else
                    acBbwVoApi:buy(self.selectedTaskIndex,buyCallBack)
                end
            end
            self.selectedTaskIndex = 0
        end
    end
    local function cancelToBuy()
        self.selectedTaskIndex = 0
    end

    local function selectTask(hd,fn,idx)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- print("~~~~~~~~~~self.selectedTaskIndex: ", self.selectedTaskIndex, idx)
        if self.selectedTaskIndex > 0 then
            do return end
        end
        local taskCfg = acBbwVoApi:getTaskCfgByIndex(idx)
        if taskCfg then
            self.selectedTaskIndex = idx
            local function checkIfToBuy()
                taskSelectBg:stopAllActions()
                taskSelectBg:setOpacity(0)
                if acBbwVoApi:checkIsRankRewardTime() == true then
                    self.selectedTaskIndex = 0
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_kuangnuzhishi_endToReward"),30)
                else
                    if acBbwVoApi:getTaskLeftNum() > 0 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToBuy,getlocal("dialog_title_prompt"),getlocal("ac_bbw_LotteryTip",{taskCfg.cost,getlocal("ac_bbw_task"..idx)}),nil,self.layerNum+1,nil,nil,cancelToBuy)
                    else
                        self.selectedTaskIndex = 0
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bbw_LotteryMaxTip"),30)
                    end
                end
            end
            taskSelectBg:setPosition(ccp(taskSpace * 0.5 + (idx-1) * taskSpace,taskBgCenterY))
            local acArr=CCArray:create()
            acArr:addObject(CCFadeIn:create(0.3))
            acArr:addObject(CCFadeOut:create(0.3))
            acArr:addObject(CCCallFuncN:create(checkIfToBuy))
            local seq=CCSequence:create(acArr)
            taskSelectBg:runAction(seq)
        end
    end

    local taskCfg
    for i=1,len do
        taskCfg = acBbwVoApi:getTaskCfgByIndex(i)
        if taskCfg then
            local taskBg = LuaCCSprite:createWithSpriteFrameName("ac_bbw_taskBox1.png",selectTask)
            if taskBgCenterY == 0 then
                taskBgCenterY = taskY+taskBg:getContentSize().height*0.5
            end
            taskBg:setAnchorPoint(ccp(0.5,0.5))
            taskBg:setPosition(ccp(taskX,taskBgCenterY))
            bottomBg:addChild(taskBg,1)
            taskBg:setTag(i)
            taskBg:setTouchPriority(-(self.layerNum-1)*20-6)

            local taskIcon = CCSprite:createWithSpriteFrameName("ac_bbw_task"..i..".png")
            if i == 3 then
                taskIcon = CCSprite:createWithSpriteFrameName("ac_bbw_task"..i.."_v2.png")
            end
            taskIcon:setAnchorPoint(ccp(0.5,0.5))
            taskIcon:setPosition(ccp(taskX,taskBgCenterY))
            bottomBg:addChild(taskIcon,3)
            
            local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
            gemIcon:setAnchorPoint(ccp(1,0.5))
            gemIcon:setPosition(ccp(taskX-10,taskY-15))
            bottomBg:addChild(gemIcon)

            local lbPrice=GetTTFLabel(tostring(taskCfg.cost),fontSize)
            lbPrice:setAnchorPoint(ccp(0,0.5))
            lbPrice:setPosition(gemIcon:getPositionX()+5,gemIcon:getPositionY())
            bottomBg:addChild(lbPrice)
            taskX = taskX + taskSpace
        end
    end


    local clipperY = bottomBg:getPositionY() + bottomBg:getContentSize().height
    local clipperH = topBg:getPositionY() - topH - clipperY --allTip:getPositionY() - allTip:getContentSize().height - clipperY
    -- local function callBack(...)
    --    return self:eventHandler1(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv1=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tabLayerW,tvH),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv1:setPosition(ccp(0,tvY))
    -- tabLayer:addChild(self.tv1)
    -- self.tv1:setMaxDisToBottomOrTop(120)
    self.dmBgSize = CCSizeMake(tabLayerW,clipperH)
    local dmBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    dmBg:setContentSize(self.dmBgSize)
    dmBg:setAnchorPoint(ccp(0,0))
    dmBg:setPosition(ccp(0, 0))
    dmBg:setTag(11)
    dmBg:setOpacity(0)

    -- 添加遮罩层
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(tabLayerW,clipperH))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,clipperY)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(tabLayerW,clipperH),1,1)
    clipper:setStencil(stencil) --遮罩
    clipper:addChild(dmBg)
    tabLayer:addChild(clipper)
    clipper:setTag(101)

    self.dmSpTb = {}
    self.dmIntervals = 1
    self:resetDm()

    local function createDmSpFun()
        -- self.selectedTabIndex == 1 and
        if self.dmIndex and (self.dmAddTs== nil or (self.dmAddTs and base.serverTime >= self.dmAddTs + self.dmIntervals)) then
            -- print("~~~~~~~tick~~~~~~2")
            self.dmAddTs = base.serverTime
            self:createDmSp()
        end
    end 
    self.dmTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(createDmSpFun,self.dmIntervals,false)
    return tabLayer
end

function acBbwDialog:resetDm()
    --从最新开始弹幕
    if acBbwVoApi:getDmTbBySize() > 0 then
        if self.dmIndex then
            self.dmIndexReset = 1
        else
            self.dmIndex = 1
        end
    end
end

function acBbwDialog:createDmSp()
    -- print("~~~~~~~~~~~createDmSp~~~~~~~1: ", self.dmIndex)
    if self.layerTab1 == nil or self.dmIndex == nil then
        do return end
    end
    local clipper = tolua.cast(self.layerTab1:getChildByTag(101),"CCClippingNode")
    if clipper == nil then
        do return end
    end
    local dmBg = tolua.cast(clipper:getChildByTag(11),"LuaCCScale9Sprite")
    if dmBg == nil then
        do return end
    end
    local dmData = acBbwVoApi:getDmTbByIndex(self.dmIndex)
    -- print("~~~~~~~~~~~createDmSp~~~~~~~2: ")
    if dmData then
        -- G_dayin(dmData)
        local uid = dmData[1] or 0
        local uName = dmData[2] or ""
        local taskIndex = dmData[3] or 1
        local pic = dmData[4] or playerVoApi:getDefaultPic(1)
        local apic = dmData[5] or ""
        local bpic = dmData[6] or ""
        local isMy = false
        if uid == playerVoApi:getUid() then
            isMy = true
        end
        local cellBgH = G_getLS(80,100)
        local bgPic
        if isMy then
            bgPic = self.dmDirect == 1 and "ac_bbw_dm2_r.png" or "ac_bbw_dm2_l.png"
        else
            bgPic = self.dmDirect == 1 and "ac_bbw_dm1_r.png" or "ac_bbw_dm1_l.png"
        end
        local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName(bgPic, CCRect(34, 32, 1, 1),function ( ... ) end)
        cellBg:setContentSize(CCSizeMake(G_getLS(300,400),cellBgH))
        dmBg:addChild(cellBg)

        local playerPic = playerVoApi:getPlayerPhotoSpGroup(pic,{apic,bpic},"Icon_BG.png",nil,uid)
        playerPic:setAnchorPoint(ccp(0.5,0.5))
        cellBg:addChild(playerPic)

        -- 玩家名字
        local nameLb = GetTTFLabel(uName,G_t4)
        nameLb:setAnchorPoint(ccp(0,1))
        cellBg:addChild(nameLb)

        local contentLabel=GetTTFLabel(getlocal("ac_bbw_lotteryDesc",{getlocal("ac_bbw_task"..taskIndex)}),G_getLS(20,16))
        if contentLabel:getContentSize().width > cellBg:getContentSize().width-90 then
            contentLabel = GetTTFLabelWrap(getlocal("ac_bbw_lotteryDesc",{getlocal("ac_bbw_task"..taskIndex)}),G_getLS(20,16),CCSizeMake(cellBg:getContentSize().width-90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        end
        contentLabel:setAnchorPoint(ccp(0,0))
        cellBg:addChild(contentLabel)

        if isMy == true then
            nameLb:setColor(G_orangeBtnColor)
            contentLabel:setColor(G_orangeBtnColor)
        else
            nameLb:setColor(G_PropertyColor24)
            contentLabel:setColor(G_PropertyColor24)            
        end
        local taskIcon
        if taskIndex ~= 3 then
            local pngNumCfg = {9,16,12,12}
            taskIcon = CCSprite:createWithSpriteFrameName("ac_bbw_task"..taskIndex.."_"..pngNumCfg[taskIndex]..".png")
            cellBg:addChild(taskIcon)
            taskIcon:setTag(1)
            local pzArr=CCArray:create()
            for kk=1,pngNumCfg[taskIndex] do
                local nameStr="ac_bbw_task"..taskIndex.."_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    pzArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.125)
            taskIcon:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        else
            taskIcon = CCSprite:createWithSpriteFrameName("ac_bbw_task"..taskIndex.."_v2.png")
            cellBg:addChild(taskIcon)
            taskIcon:setTag(1)
            local acArr = CCArray:create()
            local sc1 = CCScaleTo:create(0.2,1.06,0.92)
            local sc2 = CCScaleTo:create(0.2,0.92,1.06)
            local sc3 = CCScaleTo:create(0.2,1.03,0.96)
            local sc4 = CCScaleTo:create(0.2,0.98,1.02)
            local sc5 = CCScaleTo:create(0.2,1,1)
            acArr:addObject(sc1)
            acArr:addObject(sc2)
            acArr:addObject(sc3)
            acArr:addObject(sc4)
            acArr:addObject(sc5)
            local seq = CCSequence:create(acArr)
            local rep = CCRepeatForever:create(seq)
            taskIcon:runAction(rep)
        end
        

        if self.dmDirect == 1 then
            playerPic:setPosition(ccp(cellBg:getContentSize().width+45,cellBgH*0.5))
            cellBg:setAnchorPoint(ccp(1,0))
            cellBg:setPosition(ccp(self.dmBgSize.width-105,-cellBgH))
            
            nameLb:setPosition(ccp(cellBg:getContentSize().width-nameLb:getContentSize().width-15,cellBgH-10))
            contentLabel:setPosition(CCPointMake(cellBg:getContentSize().width-contentLabel:getContentSize().width-15,10))

            taskIcon:setAnchorPoint(ccp(0,0.5))
            taskIcon:setPosition(ccp(0,cellBgH*0.5))
        else
            playerPic:setPosition(ccp(-45,cellBgH*0.5))
            cellBg:setAnchorPoint(ccp(0,0))
            cellBg:setPosition(ccp(105,-cellBgH))

            nameLb:setPosition(ccp(15,cellBgH-10))
            contentLabel:setPosition(CCPointMake(15,10))
            taskIcon:setAnchorPoint(ccp(1,0.5))
            taskIcon:setPosition(ccp(cellBg:getContentSize().width,cellBgH*0.5))
        end
        if taskIndex == 3 then
            taskIcon:setAnchorPoint(ccp(0.5,0))
            if self.dmDirect == 1 then
                taskIcon:setPosition(ccp(30,0))
            else
                taskIcon:setPosition(ccp(cellBg:getContentSize().width-30,0))
            end
        end

        local function onMoveEnd()
            if cellBg then
                local taskIcon = tolua.cast(cellBg:getChildByTag(1),"CCSprite")
                if taskIcon then
                    taskIcon:stopAllActions()
                end
                cellBg:stopAllActions()
                cellBg:removeFromParentAndCleanup(true)
                cellBg = nil
                table.remove(self.dmSpTb,1)
            end
        end
        local moveTo = CCMoveTo:create(5,ccp(cellBg:getPositionX(),self.dmBgSize.height))
        local callFunc=CCCallFunc:create(onMoveEnd)
        local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
        cellBg:runAction(seq)
        table.insert(self.dmSpTb,cellBg)
        if self.dmIndexReset == 0 and self.dmIndex < acBbwVoApi:getDmTbBySize() then
            self.dmIndex = self.dmIndex + 1
        else
            self.dmIndex = 1
            self.dmIndexReset = 0 
        end
        if self.dmDirect == 0 then
            self.dmDirect = 1
        else
            self.dmDirect = 0
        end
    end
end

function acBbwDialog:initTabLayer2( ... )
    local tabLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    local tabLayerW = self.bigBg:getContentSize().width
    local tabLayerH = self.bigBg:getContentSize().height - 120
    tabLayer:setContentSize(CCSizeMake(tabLayerW,tabLayerH))

    local fontSize = G_getLS(20,18)
    local posY = tabLayerH - 10
    local timeTitleLb = GetTTFLabelWrap(getlocal("activity_timeLabel")..acBbwVoApi:getRewardTimeStr(),fontSize,CCSizeMake(tabLayerW-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    timeTitleLb:setAnchorPoint(ccp(0.5,1))
    timeTitleLb:setPosition(ccp(tabLayerW*0.5,posY))
    tabLayer:addChild(timeTitleLb)
    timeTitleLb:setColor(G_PropertyColor21)
    
    posY = posY - timeTitleLb:getContentSize().height - 10
    local rewardTipLb = GetTTFLabelWrap(getlocal("ac_bbw_rewardTip"),fontSize,CCSizeMake(tabLayerW-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    rewardTipLb:setAnchorPoint(ccp(0.5,1))
    rewardTipLb:setPosition(ccp(tabLayerW*0.5,posY))
    tabLayer:addChild(rewardTipLb)

    posY = posY - rewardTipLb:getContentSize().height - 10
    --活动规则
    -- local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    -- tvBg:setContentSize(CCSizeMake(tabLayerW-16,posY  - 10))
    -- tvBg:setAnchorPoint(ccp(0.5,1))
    -- tvBg:setPosition(ccp(tabLayerW*0.5, posY))
    -- tabLayer:addChild(tvBg)

    local function callBack(...)
       return self:eventHandler2(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tabLayerW-20,posY - 20),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv2:setPosition(ccp(10,15))
    tabLayer:addChild(self.tv2)
    self.tv2:setMaxDisToBottomOrTop(120)
    return tabLayer
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acBbwDialog:eventHandler2(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return acBbwVoApi:getGiftCfgSize()
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bigBg:getContentSize().width-20,155)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rankIndex = idx+1
        local len = acBbwVoApi:getGiftCfgSize()
        local rewardTb = acBbwVoApi:getGiftCfgByIndex(rankIndex)--奖励配置
        local peopleTb = acBbwVoApi:getGiftPeopleTb(rankIndex)--获得该档奖励的
        local num = 0
        if peopleTb then
            num = SizeOfTable(peopleTb)
        end

        local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("newYear_bar11.png", CCRect(24, 24, 1, 1),function ( ... ) end)
        -- cellBg:setTouchPriority(-(self.layerNum-1)*20-2)
        cellBg:setAnchorPoint(ccp(0.5,0))
        cellBg:setContentSize(CCSizeMake(self.bigBg:getContentSize().width-24,145))
        cellBg:setPosition(ccp((self.bigBg:getContentSize().width-20)/2,5))
        cell:addChild(cellBg)

        -- local bkgStr="acXrqd_titleBkg"..sidx..".png"
        local titleBkg = CCSprite:createWithSpriteFrameName("ac_bbw_rank"..math.min(rankIndex,5)..".png")
        titleBkg:setAnchorPoint(ccp(0,1))
        titleBkg:setPosition(0,cellBg:getContentSize().height)
        cellBg:addChild(titleBkg)

        local rankStr = ""
        if rankIndex < len then
            if num > 0 then
                rankStr = getlocal("ac_bbw_rankNum",{num})
            else
                rankStr = getlocal("email_zanwu")
            end
        end
        local titleStr = getlocal("ac_bbw_rank"..rankIndex)
        local titleLabel = GetTTFLabelWrap(titleStr..":"..rankStr,G_getLS(20,16),CCSizeMake(cellBg:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        titleLabel:setAnchorPoint(ccp(0,0.5))
        titleLabel:setPosition(CCPointMake(10,cellBg:getContentSize().height - titleBkg:getContentSize().height*0.5))
        cellBg:addChild(titleLabel)

        local posY = 60
        local tvW = cellBg:getContentSize().width - 170
        if rankIndex == len then
            tvW = cellBg:getContentSize().width - 20
        end
        local function callBack2(handler,fn,idx,cell)
            return self:eventHandler22(handler,fn,idx,cell,rewardTb,rankIndex)
        end
        local hd2= LuaEventHandler:createHandler(callBack2)
        local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(tvW,105),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        tv:setAnchorPoint(ccp(0,0))
        tv:setPosition(ccp(10,0))
        cellBg:addChild(tv)

        if rankIndex < len then
            --屏幕
            local luckBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
            luckBg:setContentSize(CCSizeMake(200,cellBg:getContentSize().height))
            luckBg:setAnchorPoint(ccp(0,0))
            luckBg:setPosition(ccp(cellBg:getContentSize().width-160,0))
            luckBg:setOpacity(0)
            luckBg:setTouchPriority(-(self.layerNum-1)*20-4)
            cellBg:addChild(luckBg)

            local function viewLuck()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                if num > 0 then
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acBbw/acBbwLuckerSDialog"
                    local td = acBbwLuckerSDialog:new()
                    td:init(self.layerNum+1,titleStr,peopleTb)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_rank_no_player"),30)
                end
            end
            local luckItem=GetButtonItem("newYear_btn_yellow.png","newYear_btnDown_yellow.png","newYear_btnDown_yellow.png",viewLuck,nil,getlocal("ac_bbw_lucker"),G_getLS(20,16),11)
            luckItem:setAnchorPoint(ccp(1,0.5))
            local luckBtn=CCMenu:createWithItem(luckItem)
            luckBtn:setPosition(ccp(cellBg:getContentSize().width -10 ,posY))
            luckBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            cellBg:addChild(luckBtn)
            local itemLb = tolua.cast(luckItem:getChildByTag(11),"CCLabelTTF")
            if itemLb then
                itemLb:setColor(G_PropertyColor29)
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

function acBbwDialog:eventHandler22(handler,fn,idx,cel,curRewardList,index)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(90,105)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rewardItem = curRewardList[idx+1]
        if rewardItem then 
            local function checkTvScroll()
                if self.tv2 and self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
                    return true
                end
                return false
            end
            local iconSp = G_getItemIcon(rewardItem,80,true,self.layerNum,checkTvScroll)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(ccp(0,24))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(iconSp)

            local numLb=GetTTFLabel("x"..rewardItem.num,20)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(40,12)
            cell:addChild(numLb)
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


function acBbwDialog:update()
    if self.layerTab1 then
        -- local allTip = tolua.cast(self.layerTab1:getChildByTag(11),"CCLabelTTF")
        -- if allTip then
        --     allTip:setString(getlocal("ac_bbw_lotteryAll_tip",{acBbwVoApi:getTotalNum()}))
        -- end
        local taskTip = tolua.cast(self.layerTab1:getChildByTag(12),"CCLabelTTF")
        if taskTip then
            taskTip:setString(getlocal("ac_bbw_tip",{acBbwVoApi:getTaskNum(),acBbwVoApi:taskGetLimit()}))
        end
    end
    if self.tv2 then
        self.tv2:reloadData()
    end
end

function acBbwDialog:tick()
    local vo=acBbwVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        self:close()
    elseif self.initFlag == 1 and acBbwVoApi:checkIfNeedRefreshAcData() == true then
        acBbwVoApi:setRefreshTs()
        local function callback( ... )
            self:resetDm()
            self:update()
        end
        acBbwVoApi:getAcData(callback)
    end
end

function acBbwDialog:dispose()
    spriteController:removePlist("public/plane/planeOLImages2.plist")
    spriteController:removeTexture("public/plane/planeOLImages2.pvr.ccz")

    G_rp("public/acBbw/acBbwImages")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/newYearImages")
    
    if self.dmTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.dmTimer)
        self.dmTimer=nil
    end
    self.layerTab1=nil
    self.layerTab2=nil
    self.initFlag = nil

    self.dmSpTb = nil--弹幕集合
    self.dmAddTs = nil--弹幕新建时间
    self.dmIntervals = nil--弹幕间隔时间
    self.dmBgSize = nil--弹幕移动区间
    self.dmIndex = nil--下一个弹幕的索引
    self.dmIndexReset = nil--是否重置弹幕索引
    self.dmDirect=nil--弹幕所在位置 0 左边 1右边

    self = nil
end
