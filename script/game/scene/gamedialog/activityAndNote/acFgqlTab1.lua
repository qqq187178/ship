acFgqlTab1=commonDialog:new()

function acFgqlTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.isToday=true
    self.__index=self

    return nc
end 

function acFgqlTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.curSelectedOrder = 1
    self.turnInterval = 0.3

    self:initTableView()
    return self.bgLayer
end

function acFgqlTab1:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.fgql then
            acFgqlVoApi:updateData(sData.data.fgql)
            self:initUp()
            self:initMiddle()
            self:initDown()
            self:updateUI()
        end
    end
    socketHelper:fgql_refresh(realSwitchSubTab)
    local vo = acFgqlVoApi:getAcVo()
    acFgqlVoApi:addTimeDes(self.bgLayer, "fgql_tab1", self.layerNum, 4 , vo.st , vo.et , nil , {sy = G_VisibleSizeHeight - 85})

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth/ 2, 12))
    self.bgLayer:addChild(bottomBg)
    if G_isIphoneX()==true then
        bottomBg:setScaleY(2)
    elseif G_isIphone5()==true then
        bottomBg:setScaleY(1.5)
    end

    local bgSizeH = G_is5x(520, 450)
    local function nilFunction()
    end
    local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),nilFunction)
    lineBg:setAnchorPoint(ccp(0.5,1))
    lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height-247))
    lineBg:setContentSize(CCSizeMake(615, bgSizeH))
    self.bgLayer:addChild(lineBg)
    lineBg:setTag(2)
   
end

--充值任务（不重置）：index=排序，type=任务类型（gb=累计充值钻石数），value=任务参数，r=任务奖励
function acFgqlTab1:initUp(  )
    local upBg = tolua.cast(self.bgLayer:getChildByTag(1),"CCSprite")
    if upBg then
        upBg:removeFromParentAndCleanup(true)
        upBg = nil
    end
    local upBg = CCSprite:createWithSpriteFrameName("acFgql_upBg.png")
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height-247))
    self.bgLayer:addChild(upBg,2)
    upBg:setTag(1)

    local taskList = (acFgqlVoApi:getTaskList( ))[1]
    if taskList and taskList~=nil then
        local value = taskList.value
        local taskRewardList = FormatItem(taskList.r,nil,true)
        local taskType = taskList.type

        local showGemNum = acFgqlVoApi:showGemNum()
        local titleLb = GetTTFLabel(getlocal("activity_chunjiepansheng_gb_title_ver4",{showGemNum , value}),G_getLS(22,18))
        titleLb:setAnchorPoint(ccp(0,1))
        titleLb:setPosition(ccp(20,upBg:getContentSize().height-8))
        titleLb:setColor(G_ColorYellowTask)
        upBg:addChild(titleLb)

        local taskW = 30
        local midW = 10
        for k,v in pairs(taskRewardList) do
            local icon = G_getItemIcon(v,70,true,self.layerNum+1,nil)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            upBg:addChild(icon)
            icon:setAnchorPoint(ccp(0,0))
            icon:setPosition(taskW, 10)
            local scale=70/icon:getContentSize().width
            -- icon:setScale(scale)
            taskW=icon:getContentSize().width*scale+taskW+midW


            local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-5, 5)
            numLabel:setScale(1/scale)
            icon:addChild(numLabel,1)
        end

        local rechargeState = acFgqlVoApi:rechargeState()
        local upRechargeNum = acFgqlVoApi:upRechargeNum()
        local numLb = GetTTFLabel(getlocal("ac_beerfestival_lab3",{upRechargeNum}),G_getLS(22,22))
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(ccp(upBg:getContentSize().width-100,upBg:getContentSize().height-40))
        upBg:addChild(numLb)
        if upRechargeNum==0 then
            numLb:setVisible(false)
        end


        local function rechargeFunc( ... )
            if rechargeState == 1 then
                G_goToDialog(taskType, self.layerNum+1, true)
            elseif rechargeState == 2 then

                local function callback(fn, data)
                    self:initUp()
                    self:initMiddle()
                    if self.parent.acTab2 then
                        self.parent.acTab2:refreshUI()
                    end
                end
                acFgqlVoApi:taskSocket( 1,callback,upRechargeNum)
            end
        end

        local picName1 = "ac_common_btn5.png"
        local picName2 = "ac_common_btn6.png"
        local str = getlocal("ac_zjzb_lb8")
        if rechargeState == 2 then
            picName1 = "ac_common_btn7.png"
            picName2 = "ac_common_btn8.png"
            str = getlocal("daily_scene_get")
        end
        local purItem=GetButtonItem(picName1,picName2,picName2,rechargeFunc,nil,str,G_t10)
        purItem:setAnchorPoint(ccp(0.5,1))
        -- purItem:setScale(0.8)
        local purBtn=CCMenu:createWithItem(purItem);
        purBtn:setTouchPriority(-(self.layerNum-1)*20-2);
        purBtn:setPosition(ccp(numLb:getPositionX(),numLb:getPositionY()-numLb:getContentSize().height))
        upBg:addChild(purBtn)

    end

end

function acFgqlTab1:initMiddle()
    local upBg = tolua.cast(self.bgLayer:getChildByTag(1),"CCSprite")
    local lineBg = tolua.cast(self.bgLayer:getChildByTag(2),"LuaCCScale9Sprite")
    if self.node then
        self.node:removeFromParentAndCleanup(true)
        self.node=nil
    end
    self.node = CCNode:create()
    self.bgLayer:addChild(self.node)

    local fontSize = G_getLS(22,18)
    local scale = 0.3
    local gap1 = 5
    local gap2 = 5
    local bgScale = G_is5x(1, 0.8)
    if G_isIphoneX()==true or G_isIphone5()==true then
        fontSize = G_getLS(25,21)
        scale = 0.35
        gap2 = 20
    end
    local giftNumLb = GetTTFLabel(getlocal("ac_fgql_tab1_lb1",{acFgqlVoApi:getGiftNum( )}),fontSize)
    giftNumLb:setAnchorPoint(ccp(0.5,1))
    giftNumLb:setPosition(ccp(G_VisibleSizeWidth/2,upBg:getPositionY()-upBg:getContentSize().height-gap1))
    giftNumLb:setColor(G_ColorYellowPro)
    self.node:addChild(giftNumLb)

    local gemIcon = CCSprite:createWithSpriteFrameName("acFgql_boxIcon.png")
    gemIcon:setAnchorPoint(ccp(1,0.5))
    gemIcon:setPosition(ccp(-10,giftNumLb:getContentSize().height/2))
    gemIcon:setScale(scale)
    giftNumLb:addChild(gemIcon)

    local poolTb = acFgqlVoApi:getPoolTb(  )
    local poolLimitList = acFgqlVoApi:getPoolLimitList( )
    if poolTb[3][1] then
        self.selectPurpleId = (poolLimitList[3].jid)[poolTb[3][1]]
    end

    local heroIdTb = { }

    local function refreshFun1( ... )
        self:initMiddle()
    end

    local function refreshFun2( ... )
        self:initMiddle()
        if self.parent.acTab2 then
            self.parent.acTab2:refreshUI()
        end
    end

    local function showHeroDetil( object, name, tag )
        if tag == 3 and heroIdTb[tag] == 0 then
            local params = {adjIdTb = poolLimitList[3].jid  , callBack = refreshFun1, dialogWidth = G_VisibleSizeWidth-80, dialogHeight = 600, titleParams = poolLimitList[3].getNums}
            acFgqlVoApi:showSelectHeroAdjutantDialog(self.layerNum+1,params)
        else
            heroAdjutantVoApi:showInfoSmallDialog(self.layerNum+1, {heroIdTb[tag],nil,nil,nil,nil,nil,true})
        end
    end

    for i=1,3 do
        local bgNameStr = "acFgql_HeroBg1.png"
        if i == 3 then
            bgNameStr = "acFgql_HeroBg2.png"
        end
        local heroBg = CCSprite:createWithSpriteFrameName(bgNameStr)
        heroBg:setAnchorPoint(ccp(0.5,1))
        heroBg:setPosition(ccp((G_VisibleSizeWidth-40)/6*(2*i-1)+20,giftNumLb:getPositionY()-giftNumLb:getContentSize().height-gap2))
        heroBg:setScale(bgScale)
        self.node:addChild(heroBg)

        local adjIdTb = poolLimitList[i].jid
        
        local nameStr,nameColor,heroIcon,iconScale,adjId
        if #adjIdTb == 1 then
            adjId = adjIdTb[poolTb[i][1]]
            local adjCfgData = heroAdjutantVoApi:getAdjutantCfgData(adjId)
            nameStr = getlocal(adjCfgData.name)
            nameColor = G_ColorYellow
            heroIcon = heroAdjutantVoApi:getAdjutantIcon(adjId, nil, nil, showHeroDetil, nil)
            iconScale = 0.8
        else
            if self.selectPurpleId~=nil then
                adjId = self.selectPurpleId
                nameStr = getlocal(heroAdjutantVoApi:getAdjutantCfgData(self.selectPurpleId).name)
                nameColor = G_ColorYellow
                heroIcon = heroAdjutantVoApi:getAdjutantIcon(self.selectPurpleId, nil, nil, showHeroDetil, nil)
                iconScale = 0.8

                local function touch( ... )
                    local params = {adjIdTb = poolLimitList[3].jid  , callBack = refreshFun1, dialogWidth = G_VisibleSizeWidth-80, dialogHeight = 600, titleParams = poolLimitList[3].getNums}
                    acFgqlVoApi:showSelectHeroAdjutantDialog(self.layerNum+1,params)
                end
                local changeIcon = LuaCCSprite:createWithSpriteFrameName("acFgql_changeIcon.png",touch)
                changeIcon:setTouchPriority(-(self.layerNum-1)*20-3)
                changeIcon:setAnchorPoint(ccp(1,0))
                changeIcon:setPosition(ccp(heroIcon:getContentSize().width-20,20))
                heroIcon:addChild(changeIcon)
                changeIcon:setScale(1/iconScale)
            else
                adjId = 0
                nameStr = getlocal("ac_fgql_tab1_lb2")
                nameColor = G_ColorPurple
                heroIcon =  LuaCCSprite:createWithSpriteFrameName("acFgql_chooseHeroBg.png",showHeroDetil)
                iconScale = 1
            end
        end
        heroIdTb[i]=adjId
        local heroNameLb = GetTTFLabelWrap(nameStr,G_getLS(20,16),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        heroNameLb:setPosition(ccp(heroBg:getContentSize().width/2,heroBg:getContentSize().height-25))
        heroNameLb:setColor(nameColor)
        heroBg:addChild(heroNameLb)

        heroIcon:setAnchorPoint(ccp(0.5,0.5))
        heroIcon:setPosition(ccp(heroBg:getContentSize().width/2,heroBg:getContentSize().height-155))
        heroIcon:setTouchPriority(-(self.layerNum-1)*20-2)
        heroBg:addChild(heroIcon)
        heroIcon:setTag(i)
        heroIcon:setScale(iconScale)

        if adjId~=0 then
            local heroNum = GetTTFLabel("x"..(poolLimitList[i].getNums),25)
            heroNum:setAnchorPoint(ccp(0,0))
            heroNum:setPosition(ccp(25, 20))
            heroIcon:addChild(heroNum, 3)
        end

        --进度条
        local barSpStr,barBgStr="acFgql_progress.png","acFgql_progressBg1.png"
        if i==3 then
            barBgStr = "acFgql_progressBg2.png"
        end
        local likability,needNum = acFgqlVoApi:getPoolLikability(i)
        AddProgramTimer(heroBg,ccp(heroBg:getContentSize().width/2,80),11,12,getlocal("ac_fgql_tab1_lb3",{getlocal("activity_fqdzz_num",{likability,needNum}) }),barBgStr,barSpStr,13,1,1,nil,G_getLS(20,16))
        local per = acFgqlVoApi:getPoolPercent( i )
        local timerSpriteLv = heroBg:getChildByTag(11)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        
        --送礼物按钮
        local function btnFunction( ... )
            if i== 3 and self.selectPurpleId ==nil then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_fgql_tab1_lb16"),30)
                do return end
            end
            local maxNum = acFgqlVoApi:getGiftNum( )
            if maxNum == 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
            else
                if maxNum >(needNum-likability) then
                    maxNum = needNum-likability
                end

                local title2Params = needNum-likability
                local params = {callBack = refreshFun2,dialogWidth = G_VisibleSizeWidth-80, dialogHeight = 500, maxNum = maxNum ,minNum = 0, idx = i, title2Params = title2Params}
                acFgqlVoApi:showGiveGiftSmallDialog(self.layerNum+1,params)
            end
            
        end

        local btnItem=GetButtonItem("common_sy2_btn.png","common_sy2_btnDown.png","common_sy2_btnDown.png",btnFunction,nil,getlocal("ac_fgql_tab1_lb4"),G_getLS(22,16))
        btnItem:setAnchorPoint(ccp(0.5,0))
        local btn=CCMenu:createWithItem(btnItem)
        btn:setTouchPriority(-(self.layerNum-1)*20-2)
        btn:setPosition(ccp(heroBg:getContentSize().width/2, 10))
        heroBg:addChild(btn)
        
    end
    local distance = 0
    if G_isIphone5()==true  then
        distance=35
    elseif G_isIphoneX()== true then
        distance=75

    end
    local desLb = GetTTFLabelWrap(getlocal("ac_fgql_tab1_lb13"),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    desLb:setPosition(ccp(G_VisibleSizeWidth/2,lineBg:getPositionY()-lineBg:getContentSize().height-20-distance))
    desLb:setColor(G_ColorYellowPro)
    self.node:addChild(desLb)

    self.height = desLb:getPositionY()-desLb:getContentSize().height


    self.lPos = ccp(-G_VisibleSizeWidth/2,self.height)
    self.cPos = ccp(G_VisibleSizeWidth/2,self.height)
    self.rPos = ccp(G_VisibleSizeWidth/2*3,self.height)
end

function acFgqlTab1:initDown()
    self.pageTb = {}
    if self.node2 then
        self.node2:removeFromParentAndCleanup(true)
        self.node2=nil
    end
    self.node2 = CCNode:create()
    self.bgLayer:addChild(self.node2)

    local giftTb = acFgqlVoApi:getGiftList( )
    local giftList = (acFgqlVoApi:getGiftList( ))[self.curSelectedOrder]
    local boxGems = giftList.gems
    local haveBoxNum = (acFgqlVoApi:getBoxNum())[self.curSelectedOrder]
    local limitNum
    if giftList.limit then
        limitNum = giftList.limit
    end
    local giftBg
    for i=1,#giftTb do
        giftBg = self:initGiftUI(i,self.node2)
        if i~=self.curSelectedOrder then
            giftBg:setPosition(ccp(9999,0))
        end
        self.pageTb[i] = giftBg
    end


    local function leftFun(hd,fn,idx)
        PlayEffect(audioCfg.mouseClick)
        if self.curSelectedOrder then
            local turnPage
            if self.curSelectedOrder == 1 then
                turnPage = #giftTb
            else
                turnPage = self.curSelectedOrder-1
            end

            local newItem=self.pageTb[turnPage]
            local item=self.pageTb[self.curSelectedOrder]
            self.curSelectedOrder = turnPage

            newItem:setVisible(true)
            newItem:setPosition(self.lPos)

            local function playEndCallback( ... )
                item:setPosition(ccp(9999,self.height))
                self:playRefresh(self.curSelectedOrder)
            end

            local mvTo1=CCMoveTo:create(self.turnInterval,self.rPos)
            local mvTo2=CCMoveTo:create(self.turnInterval,self.cPos)
            local tempPos=ccp(self.cPos.x+50,self.cPos.y)
            local mvTo3=CCMoveTo:create(0.06,tempPos)
            local mvTo4=CCMoveTo:create(0.06,self.cPos)
            local callFunc=CCCallFuncN:create(playEndCallback)

            local acArr=CCArray:create()
            -- acArr:addObject(delay)
            acArr:addObject(mvTo1)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            item:runAction(seq)

            local acArr1=CCArray:create()
            acArr1:addObject(mvTo2)
            acArr1:addObject(mvTo3)
            acArr1:addObject(mvTo4)
            local seq1=CCSequence:create(acArr1)
            newItem:runAction(seq1)
        end
    end

    local function rightFun(hd,fn,idx)
        PlayEffect(audioCfg.mouseClick)
        if self.curSelectedOrder then
            local turnPage
            if self.curSelectedOrder == #giftTb then
                turnPage = 1
            else
                turnPage = self.curSelectedOrder+1
            end

            local newItem=self.pageTb[turnPage]
            local item=self.pageTb[self.curSelectedOrder]
            self.curSelectedOrder = turnPage

            newItem:setVisible(true)
            newItem:setPosition(self.rPos)

            local function playEndCallback( ... )
                item:setPosition(ccp(9999,self.height))
                self:playRefresh(self.curSelectedOrder)
            end

            local mvTo1=CCMoveTo:create(self.turnInterval,self.lPos)
            local mvTo2=CCMoveTo:create(self.turnInterval,self.cPos)
            local tempPos=ccp(self.cPos.x-50,self.cPos.y)
            local mvTo3=CCMoveTo:create(0.06,tempPos)
            local mvTo4=CCMoveTo:create(0.06,self.cPos)
            local callFunc=CCCallFuncN:create(playEndCallback)

            local acArr=CCArray:create()
            -- acArr:addObject(delay)
            acArr:addObject(mvTo1)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            item:runAction(seq)

            local acArr1=CCArray:create()
            acArr1:addObject(mvTo2)
            acArr1:addObject(mvTo3)
            acArr1:addObject(mvTo4)
            local seq1=CCSequence:create(acArr1)
            newItem:runAction(seq1)
        end
    end

    
    
    local arrowLeft = LuaCCSprite:createWithSpriteFrameName("ai_jb_arrow_up.png",leftFun)
    arrowLeft:setTouchPriority(-(self.layerNum-1)*20-6)
    arrowLeft:setRotation(-90)
    arrowLeft:setAnchorPoint(ccp(0,1))
    arrowLeft:setPosition(ccp(40,self.height-90))
    self.node2:addChild(arrowLeft,2)

    local arrowRight = LuaCCSprite:createWithSpriteFrameName("ai_jb_arrow_up.png",rightFun)
    arrowRight:setTouchPriority(-(self.layerNum-1)*20-6)
    arrowRight:setRotation(90)
    arrowRight:setAnchorPoint(ccp(1,1))
    arrowRight:setPosition(ccp(G_VisibleSizeWidth -arrowLeft:getPositionX(),arrowLeft:getPositionY()))
    self.node2:addChild(arrowRight,2)


    local function buyFunc()
        local giftList = (acFgqlVoApi:getGiftList( ))[self.curSelectedOrder]
        local boxGems = giftList.gems
        local haveBoxNum = (acFgqlVoApi:getBoxNum())[self.curSelectedOrder]
        local limitNum
        if giftList.limit then
            limitNum = giftList.limit
        end
        if limitNum then
            if haveBoxNum>=limitNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_bindrestricted_maxNum"),30)
                do return end
            end
        end
        if playerVoApi:getGems()<boxGems then
            local function buyGems()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end

            local num=boxGems-playerVoApi:getGems()
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{boxGems,playerVoApi:getGems(),num}),nil,self.layerNum+1)
        else
            local function callback( num )  
                local buyNum = num          
                local  function touchBuy()
                    local function callbackBuy()
                        self:initMiddle()
                        self:playRefresh()
                    end
                    local type = 1
                    -- local num = 1
                    acFgqlVoApi:buySocket( type,self.curSelectedOrder,buyNum,callbackBuy )
                    playerVoApi:setGems(playerVoApi:getGems()-boxGems*buyNum)
                end
                local smallD=smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_limitdiscount_buyPropTip",{boxGems*num,num,getlocal("ac_fgql_tab1_lb14")}),nil,self.layerNum+1)
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/bulkPurchaseSmallDialog"
            local td = bulkPurchaseSmallDialog:new()
            local maxNum = 99
            local maxNum1 = math.floor(playerVoApi:getGems()/boxGems)
            if limitNum then
                maxNum = limitNum-haveBoxNum
            end
            local finalMaxNum = math.min(maxNum,maxNum1)
            local params = {
                callBack = callback,
                maxNum = finalMaxNum,
                minNum = 1,
                dialogWidth = 600,
                dialogHeight = 400,
                titleStr1 = getlocal("newcontinuousRecruit"),
                fontSize1 = 23,
                titleStr2 = nil,
                fontSize2 = nil,
                btnStr = getlocal("confirm"),
                smallTitleStr = getlocal("ac_fgql_tab1_lb17"),
                tipStr = getlocal("ac_fgql_tab1_lb18"),
            }
            local dialog = td:init(self.layerNum+1,params)
            sceneGame:addChild(dialog, self.layerNum+1)
        end 
    end


    local buyItem=GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",buyFunc,nil,nil)
    buyItem:setAnchorPoint(ccp(0.5,1))
    -- buyItem:setScale(0.8)
    local buyBtn=CCMenu:createWithItem(buyItem);
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    buyBtn:setPosition(ccp(G_VisibleSizeWidth/2,self.pageTb[1]:getPositionY()-self.pageTb[1]:getContentSize().height+8))
    self.node2:addChild(buyBtn)

    local iconGold = CCSprite:createWithSpriteFrameName("IconGold.png")
    iconGold:setAnchorPoint(ccp(1,0.5))
    iconGold:setPosition(ccp(buyItem:getContentSize().width/2-20,buyItem:getContentSize().height/2))
    -- iconGold:setScale(0.6)
    buyItem:addChild(iconGold)

    local gemLb = GetTTFLabel(boxGems,25)
    gemLb:setAnchorPoint(ccp(0,0.5))
    gemLb:setPosition(ccp(buyItem:getContentSize().width/2,buyItem:getContentSize().height/2))
    buyItem:addChild(gemLb)

    self.gemLb = gemLb

    local fontSize = 16
    local positionY = self.pageTb[1]:getPositionY()-self.pageTb[1]:getContentSize().height+8
    local anchorPoint = ccp(0.5,0)
    if G_isIphone5() == true or G_isIphoneX()==true then
        fontSize = 22
        positionY = buyBtn:getPositionY() - buyItem:getContentSize().height
        anchorPoint = ccp(0.5,1)
    end
    
    if limitNum then
        local limitLb = GetTTFLabel(getlocal("ac_fgql_tab1_lb15",{getlocal("activity_fqdzz_num",{haveBoxNum,limitNum})} ),fontSize)
        limitLb:setAnchorPoint(anchorPoint)
        limitLb:setPosition(ccp(G_VisibleSizeWidth/2,positionY))
        limitLb:setColor(G_ColorYellowPro)
        self.node2:addChild(limitLb)

        self.limitLbTb = limitLb
    else
        if self.limitLbTb then
            self.limitLbTb:setVisible(false)
        end
    end

end

function acFgqlTab1:initGiftUI(index,parentBg)
    local function nilFunction( ... )
        -- body
    end
    local giftBg = LuaCCScale9Sprite:createWithSpriteFrameName("acFgql_giftBoxBg.png",CCRect(190, 60, 2, 2),nilFunction)
    giftBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,giftBg:getContentSize().height))
    giftBg:setAnchorPoint(ccp(0.5,1))
    giftBg:setPosition(ccp(G_VisibleSizeWidth/2,self.height))
    parentBg:addChild(giftBg)
    giftBg:setTag(3)

    local giftList = (acFgqlVoApi:getGiftList( ))[index]
    local boxGems = giftList.gems
    local limitNum
    if giftList.limit then
        limitNum = giftList.limit
    end
    local rewardTb = FormatItem(giftList.r,nil,true)
    self.rewardTb = rewardTb

    local boxNum = acFgqlVoApi:getBoxNum( )

    local boxTitle = GetTTFLabel(getlocal("ac_fgql_tab1_lb14"),G_getLS(22,18))
    boxTitle:setAnchorPoint(ccp(0.5,0.5))
    boxTitle:setPosition(ccp(giftBg:getContentSize().width/2,giftBg:getContentSize().height-15))
    giftBg:addChild(boxTitle)
    boxTitle:setColor(G_mainTitleColor)

    
    local midW = 5
    local iconSize = 65
    -- if (#self.rewardTb)/2==0 then
    local positionX = (giftBg:getContentSize().width-iconSize*(#self.rewardTb) -midW*(#self.rewardTb-1))/2
    -- else
    -- end
    for k,v in pairs(self.rewardTb) do
        local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        giftBg:addChild(icon)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(positionX, 30)
        local scale=iconSize/icon:getContentSize().width

        positionX = positionX + iconSize + midW

        local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-5, 5)
        numLabel:setScale(1/scale)
        icon:addChild(numLabel,1)
    end



    return giftBg
end

function acFgqlTab1:playRefresh( index )
    local giftList = (acFgqlVoApi:getGiftList( ))[self.curSelectedOrder]
    local boxGems = giftList.gems
    local haveBoxNum = (acFgqlVoApi:getBoxNum())[self.curSelectedOrder]
    local limitNum
    if giftList.limit then
        limitNum = giftList.limit
    end
    if tolua.cast(self.gemLb,"CCLabelTTF") then
        self.gemLb:setString(boxGems)
    end
    if limitNum then
        self.limitLbTb:setVisible(true)
        if tolua.cast(self.limitLbTb,"CCLabelTTF") then
            self.limitLbTb:setString(getlocal("ac_fgql_tab1_lb15",{getlocal("activity_fqdzz_num",{haveBoxNum,limitNum})}))
        end
    else
        self.limitLbTb:setVisible(false)
    end
end


function acFgqlTab1:updateUI()
    local acVo = acFgqlVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
          
        elseif self ~= nil and self.tv ~= nil then
          
        end
    end
end

function acFgqlTab1:tick( ... )
    if acFgqlVoApi:isToday()==false and self.isToday==true then
        self.isToday=false
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fgql then
                acFgqlVoApi:updateData(sData.data.fgql)
                self:initDown()
            end
        end
        socketHelper:fgql_refresh(realSwitchSubTab)
    end
end

function acFgqlTab1:dispose()
    self.isToday=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
