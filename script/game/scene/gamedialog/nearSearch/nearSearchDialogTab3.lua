-- 探索异星怪兽
nearSearchDialogTab3={}

function nearSearchDialogTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.targetType = 1 -- 1=异星怪兽 2=狂暴海兽（精英异星怪兽）

    spriteController:addPlist("public/alienMonster/alienMonsterImage.plist")
    spriteController:addTexture("public/alienMonster/alienMonsterImage.pvr.ccz")
    return nc
end


--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function nearSearchDialogTab3:init(layerNum,parent,size)

    self.layerNum=layerNum
    self.parent=parent

    self.bgLayer=CCLayer:create()
    self.bgSize = CCSizeMake(size.width,size.height-50)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    self:initContent()

    return self.bgLayer
end

function nearSearchDialogTab3:initContent()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapBgSp =CCSprite:create("public/alienMonster/alienMonster_blueBg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mapBgSp:setAnchorPoint(ccp(0.5,1))
    mapBgSp:setPosition(self.bgSize.width/2,self.bgSize.height-68)
    self.bgLayer:addChild(mapBgSp)

    local bgWidth = mapBgSp:getContentSize().width
    local bgHeight = mapBgSp:getContentSize().height

    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(bgWidth,bgHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local mySelfPointSp = CCSprite:createWithSpriteFrameName("alienMonster_point.png")
            mySelfPointSp:setPosition(bgWidth*(playerVoApi:getMapX()/600),bgHeight*((600-playerVoApi:getMapY())/600))
            cell:addChild(mySelfPointSp)

            local circleSp1 = CCSprite:createWithSpriteFrameName("alienMonster_circle1.png")
            circleSp1:setPosition(mySelfPointSp:getPosition())
            circleSp1:setOpacity(204)
            cell:addChild(circleSp1)
            G_setBlendFunc(circleSp1,GL_SRC_ALPHA,GL_ONE)

            local c1Scale1 = CCScaleTo:create(1.4,2)
            local c1Scale2 = CCScaleTo:create(0.01,0)
            local c1Scale3 = CCScaleTo:create(1.4,1)
            local c1SeqScale = G_getActionSequence({c1Scale1,c1Scale2,c1Scale3})
            local c1Fade1 = CCFadeTo:create(1.4 + 0.01,0)
            local c1Fade2 = CCFadeTo:create(1,255)
            local c1Fade3 = CCFadeTo:create(0.4,204)
            local c1SeqFade = G_getActionSequence({c1Fade1,c1Fade2,c1Fade3})
            local c1Spawn = CCSpawn:createWithTwoActions(c1SeqScale,c1SeqFade)
            local c1Repeat = CCRepeatForever:create(c1Spawn)
            circleSp1:runAction(c1Repeat)

            local circleSp11 = CCSprite:createWithSpriteFrameName("alienMonster_circle1.png")
            circleSp11:setPosition(mySelfPointSp:getPosition())
            circleSp11:setScale(0)
            circleSp11:setOpacity(0)
            cell:addChild(circleSp11)
            G_setBlendFunc(circleSp11,GL_SRC_ALPHA,GL_ONE)

            local c11Scale1 = CCScaleTo:create(2.8,2)
            local c11Scale2 = CCScaleTo:create(0.01,0)
            local c11SeqScale = CCSequence:createWithTwoActions(c11Scale1,c11Scale2)
            local c11Fade1 = CCFadeTo:create(1 + 0.01,255)
            local c11Fade2 = CCFadeTo:create(1.8,0)
            local c11SeqFade = CCSequence:createWithTwoActions(c11Fade1,c11Fade2)
            local c11Spawn = CCSpawn:createWithTwoActions(c11SeqScale,c11SeqFade)
            local c11Repeat = CCRepeatForever:create(c11Spawn)
            circleSp11:runAction(c11Repeat)

            local circleSp2 = CCSprite:createWithSpriteFrameName("alienMonster_circle2.png")
            circleSp2:setPosition(mySelfPointSp:getPosition())
            circleSp2:setScale(0.5)
            circleSp2:setOpacity(171)
            cell:addChild(circleSp2)
            G_setBlendFunc(circleSp2,GL_SRC_ALPHA,GL_ONE)

            local c2Scale1 = CCScaleTo:create(2,2)
            local c2Scale2 = CCScaleTo:create(0.01,0)
            local c2Scale3 = CCScaleTo:create(0.8,0.5)
            local c2SeqScale = G_getActionSequence({c2Scale1,c2Scale2,c2Scale3})
            local c2Fade1 = CCFadeTo:create(0.34,255)
            local c2Fade2 = CCFadeTo:create(1.66+0.01,0)
            local c2Fade3 = CCFadeTo:create(0.8,171)
            local c2SeqFade = G_getActionSequence({c2Fade1,c2Fade2,c2Fade3})
            local c2Spawn = CCSpawn:createWithTwoActions(c2SeqScale,c2SeqFade)
            local c2Repeat = CCRepeatForever:create(c2Spawn)
            circleSp2:runAction(c2Repeat)

            local circleSp3 = CCSprite:createWithSpriteFrameName("alienMonster_circle3.png")
            circleSp3:setPosition(mySelfPointSp:getPosition())
            circleSp3:setOpacity(204)
            cell:addChild(circleSp3)
            G_setBlendFunc(circleSp3,GL_SRC_ALPHA,GL_ONE)

            local c3Scale1 = CCScaleTo:create(1.4,2)
            local c3Scale2 = CCScaleTo:create(0.01,0)
            local c3Scale3 = CCScaleTo:create(1.4,1)
            local c3SeqScale = G_getActionSequence({c3Scale1,c3Scale2,c3Scale3})
            local c3Fade1 = CCFadeTo:create(1.4 + 0.01,0)
            local c3Fade2 = CCFadeTo:create(1,255)
            local c3Fade3 = CCFadeTo:create(0.4,204)
            local c3SeqFade = G_getActionSequence({c3Fade1,c3Fade2,c3Fade3})
            local c3Spawn = CCSpawn:createWithTwoActions(c3SeqScale,c3SeqFade)
            local c3Repeat = CCRepeatForever:create(c3Spawn)
            circleSp3:runAction(c3Repeat)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(bgWidth,bgHeight),nil)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(0,0)
    listTv:setMaxDisToBottomOrTop(0)
    mapBgSp:addChild(listTv)    

    local numBgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png")
    numBgSp:setAnchorPoint(ccp(0.5,0.5))
    numBgSp:setPosition(self.bgSize.width/2+50,mapBgSp:getPositionY()-mapBgSp:getContentSize().height-15-numBgSp:getContentSize().height/2)
    self.bgLayer:addChild(numBgSp,1)

    if acKbhsVoApi and acKbhsVoApi:isEnd() == false then
        numBgSp:setPositionX(self.bgSize.width/2-50)

        local tabMenu = CCMenu:create()
        tabMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        tabMenu:setPosition(0,0)
        self.bgLayer:addChild(tabMenu,3)

        local smallTabTb = {}

        local function onClickTab(tag)
            PlayEffect(audioCfg.mouseClick)
            local tabIdx = tag-10
            for k,v in pairs(smallTabTb) do
                if v:getTag()==(tabIdx+10) then
                    v:setEnabled(false)
                    self.targetType=tabIdx
                    self:switchType(tabIdx)
                else
                    v:setEnabled(true)
                end
            end
        end

        local tabBtnBgSp = G_addSp(self.bgLayer, ccp(self.bgSize.width/2+35,G_getPy(numBgSp)), "alienMonster_tabBg.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})

        for k = 1, 2, 1 do
            
            local tabItem = CCMenuItemImage:create("alienMonster_tabBtn1.png", "alienMonster_tabBtn2.png","alienMonster_tabBtn2.png")
            tabItem:registerScriptTapHandler(onClickTab)
            tabItem:setAnchorPoint(ccp(0,0.5))
            tabItem:setPosition(G_getPx(tabBtnBgSp)+3+(k-1)*95,G_getPy(numBgSp)-1)
            -- tabItem:setScaleX(0.75)
            tabMenu:addChild(tabItem)
            tabItem:setTag(k+10)
            tabItem:setEnabled(k~=self.targetType)

            local lb = G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2,G_getH(tabItem)/2), getlocal("nearSearchMonster_tab"..k), G_getLS(20,16), 90,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
            -- lb:setScaleX(1/0.7)

            smallTabTb[k] = tabItem
        end

    end

    local posX = numBgSp:getPositionX()-numBgSp:getContentSize().width/2-8
    local targetLvLb = GetTTFLabelWrap(getlocal("alienMonster_searchLevel"),G_getLS(20,16),CCSizeMake(posX,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    targetLvLb:setAnchorPoint(ccp(1,0.5))
    targetLvLb:setPosition(posX,numBgSp:getPositionY())
    self.bgLayer:addChild(targetLvLb)

    self.maxNum = self.targetType == 2 and math.min(alienMonsterVoApi:getCanAttackMonsterLv_kbhs(), alienMonsterVoApi:getMapMonsterMaxLv_kbhs()) or math.min(alienMonsterVoApi:getMonsterMapLevelMax(),alienMonsterVoApi:getCanAttackMonsterLevel())
    self.selectLevelLb = GetTTFLabel(FormatNumber(self.maxNum),23)
    self.selectLevelLb:setAnchorPoint(ccp(0.5,0.5))
    self.selectLevelLb:setPosition(getCenterPoint(numBgSp))
    numBgSp:addChild(self.selectLevelLb)

    local costNumLb = nil
    local function showCostHandler()
        if costNumLb~=nil then
            local cost = showCost.getPrice(self.slider:getValue())
            costNumLb:setString(cost)
            if showCost.type=="gems" then
                if cost>playerVoApi:getGems() then
                    costNumLb:setColor(G_ColorRed)
                else
                    costNumLb:setColor(G_ColorWhite)
                end
            end
        end
    end

    -- 滑动条
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        self.selectLevelLb:setString(FormatNumber(count))
        showCostHandler()
    end

    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
    self.slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    self.slider:setTouchPriority(-(self.layerNum-1)*20-3)
    self.slider:setIsSallow(true)
    self.slider:setMinimumValue(1)    
    self.slider:setMaximumValue(self.maxNum)
    self.slider:setValue(self.maxNum)
    self.slider:setPosition(self.bgSize.width/2,numBgSp:getPositionY()-65)
    self.slider:setScale(0.8)
    self.bgLayer:addChild(self.slider,6)

    self.slider:setValue(self.maxNum)

    local function maxHandler()
        PlayEffect(audioCfg.mouseClick)
        if self.slider:getValue()<self.maxNum then
            self.slider:setValue(math.floor(self.slider:getValue()+1))
            self.selectLevelLb:setString(FormatNumber(math.floor(self.slider:getValue())))
            showCostHandler()
        end
    end
    local maxItem=GetButtonItem("newUI_moreBtn.png","newUI_moreBtn_Down.png","newUI_moreBtn_Down.png",maxHandler)
    maxItem:setAnchorPoint(ccp(0,0.5))
    maxItem:setPosition(self.bgSize.width/2+160,self.slider:getPositionY())

    local function minHandler()
        PlayEffect(audioCfg.mouseClick)
        if self.slider:getValue()>1 then
            self.slider:setValue(math.floor(self.slider:getValue()-1))
            self.selectLevelLb:setString(FormatNumber(math.floor(self.slider:getValue())))
            showCostHandler()
        end
    end
    local minItem=GetButtonItem("newUI_lessBtn.png","newUI_lessBtn_Down.png","newUI_lessBtn_Down.png",minHandler)
    minItem:setAnchorPoint(ccp(1,0.5))
    minItem:setPosition(self.bgSize.width/2-160,self.slider:getPositionY()) 

    self.bottomDescLb = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(self.bgSize.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.bottomDescLb:setAnchorPoint(ccp(0.5,1))
    self.bottomDescLb:setPosition(self.bgSize.width/2,minItem:getPositionY()-minItem:getContentSize().height/2-20)
    self.bottomDescLb:setColor(G_PropertyColor21)
    self.bgLayer:addChild(self.bottomDescLb)

    self:refreshBottomDescStr()

    local requestBtnBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_near_bottom_bg.png",CCRect(53,30,1,1),function()end)
    requestBtnBg:setContentSize(CCSizeMake(217,60))
    requestBtnBg:setAnchorPoint(ccp(0.5,1))
    requestBtnBg:setPosition(self.bgSize.width/2,7)
    self.bgLayer:addChild(requestBtnBg)

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if alienMonsterVoApi:checkOpen(true)==false then
            do return end
        end
        local function closeCallBack()
            self.parent:close()
        end
        alienMonsterVoApi:showMonsterListSmallDialog(self.layerNum+1,self,closeCallBack,math.floor(self.slider:getValue()),self.targetType)
    end
    local sureItem=GetButtonItem("newUI_near_change_btn.png","newUI_near_change_btn_down.png","newUI_near_change_btn_down.png",sureHandler,nil,getlocal("dimensionalWar_operateAct1"),26)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    sureItem:setPosition(self.bgSize.width/2,requestBtnBg:getPositionY()-requestBtnBg:getContentSize().height/2+4)

    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:addChild(maxItem)
    sureMenu:addChild(minItem)
    sureMenu:setPosition(0,0)
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(sureMenu)
end

function nearSearchDialogTab3:switchType(idx)
    if idx == 2 then -- 狂暴海兽
        self.maxNum = math.min(alienMonsterVoApi:getCanAttackMonsterLv_kbhs(), alienMonsterVoApi:getMapMonsterMaxLv_kbhs())
    else
        self.maxNum = math.min(alienMonsterVoApi:getMonsterMapLevelMax(),alienMonsterVoApi:getCanAttackMonsterLevel())
    end

    if G_isNull(self.slider) == false then
        self.slider:setMaximumValue(self.maxNum)
        self.slider:setValue(self.maxNum)
    end
    
    if G_isNull(self.selectLevelLb) == false then
        self.selectLevelLb:setString(FormatNumber(self.slider:getValue()))
    end

    self:refreshBottomDescStr()
end

function nearSearchDialogTab3:getTargetNameStr()
    return self.targetType == 1 and getlocal("alienMonster_title") or getlocal("activity_kbhs_title")
end

function nearSearchDialogTab3:refreshBottomDescStr()
    if G_isNull(self.bottomDescLb) == false then
        local bottomDestStr = nil
        if playerVoApi:getPlayerLevel()<alienMonsterVoApi:getConfig()["openLv"] then
            bottomDestStr = getlocal("tactical_lvNotEnought",{alienMonsterVoApi:getConfig()["openLv"]})
        else
            if self.targetType == 1 then
                if alienMonsterVoApi:getMonsterMapLevelMax()==self.maxNum then
                    bottomDestStr = getlocal("alienMonster_bottomDesc2",{self.maxNum,self:getTargetNameStr()})
                else
                    bottomDestStr = getlocal("alienMonster_bottomDesc1",{self.maxNum,self:getTargetNameStr()})
                end
            else
                if alienMonsterVoApi:getMapMonsterMaxLv_kbhs()==self.maxNum then
                    bottomDestStr = getlocal("alienMonster_bottomDesc2",{self.maxNum,self:getTargetNameStr()})
                else
                    bottomDestStr = getlocal("alienMonster_bottomDesc1",{self.maxNum,self:getTargetNameStr()})
                end
            end
        end
        self.bottomDescLb:setString(bottomDestStr)
    end
end

function nearSearchDialogTab3:dispose()

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/alienMonster/alienMonsterImage.plist")
    spriteController:removeTexture("public/alienMonster/alienMonsterImage.png")
end

