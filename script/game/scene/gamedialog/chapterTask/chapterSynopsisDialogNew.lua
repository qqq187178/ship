-- 剧情任务内容介绍面板
chapterSynopsisDialogNew={}

function chapterSynopsisDialogNew:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.dialogLayer = nil
    self.bgLayer = nil
    self.layerNum = nil
    self.step = 1
    self.maxStep = nil
    self.actionSpList = nil
    G_ap("public/chapterTask/chapterTaskImage")
    G_ap("boatImage/newUI2/newUI_chapterTask_img")
    G_ap("boatImage/newUI2/newGuide/newGuideImage3")
    G_ap("public/player/createRoleImage")
    return nc
end


--用户处理特殊需求,没有可以不写此方法
function chapterSynopsisDialogNew:init(layerNum,waitTime,gameOver)
    local function callback131()
        self.lockTb = TDSelectChapterVoApi:getTowerLockTb()
    end
    if base.towerDefence == 1 and G_checkSwitchOpen("chapterTaskTD")==false then
        TDSelectChapterVoApi:reqInit(callback131)
    end
    
    self.layerNum = layerNum
    self.gameOver = gameOver
    self.maxStep = chapterTaskVoApi:getChapterMaxStep()
    self.dialogLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function ()end)
    self.bgLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:setPosition(ccp(0,0))
    self.dialogLayer:addChild(self.bgLayer)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    
    if waitTime and waitTime > 0 then
        local function startFun()
            self.bgLayer:stopAllActions()
            self:gotoStart()
        end
        local seq=CCSequence:createWithTwoActions(CCDelayTime:create(waitTime),CCCallFunc:create(startFun))
        self.bgLayer:runAction(seq)
    else
        self:gotoStart()
    end
    return self.dialogLayer
end

function chapterSynopsisDialogNew:showEnd()
    local function closeFun()
        self:gotoNext()
    end
    local pic="boatImage/newUI2/newGuide/chapter/guide3_chapter_3.jpg"
    local bkgSp=G_addSp_noPlist(self.bgLayer, pic, ccp(0,0), {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=3, childNum=1, callFun=closeFun})
    bkgSp:setScaleY(G_SH / G_getH(bkgSp))

    local sx=320
    local sy=500
    local chapterNameBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    chapterNameBg:setContentSize(CCSizeMake(G_SW / 2, 80))
    chapterNameBg:setAnchorPoint(ccp(0, 1))
    chapterNameBg:setPosition(sx, sy)
    chapterNameBg:setOpacity(120)
    self.bgLayer:addChild(chapterNameBg, self.layerNum + 1)
    
    local chapterNameLb = GetTTFLabelWrap(getlocal("newguide3_chapter_name"), G_getLS(40, 30), CCSizeMake(chapterNameBg:getContentSize().width - 10, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    chapterNameLb:setAnchorPoint(ccp(0, 0.5))
    chapterNameLb:setPosition(20, chapterNameBg:getContentSize().height / 2)
    chapterNameBg:addChild(chapterNameLb)
    
    local chapterTextLb = GetTTFLabelWrap(getlocal("newguide3_chapter_text"), G_getLS(24, 20), CCSizeMake(chapterNameLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    chapterTextLb:setAnchorPoint(ccp(0, 1))
    chapterTextLb:setPosition(chapterNameBg:getPositionX() + chapterNameLb:getPositionX(), chapterNameBg:getPositionY() - chapterNameBg:getContentSize().height - 20)
    chapterTextLb:setColor(G_newGuideFontColor)
    self.bgLayer:addChild(chapterTextLb, self.layerNum + 1)
    
    local skipSp = CCSprite:createWithSpriteFrameName("guide3_next_btn.png")
    skipSp:setAnchorPoint(ccp(1, 0.5))
    skipSp:setPosition(G_SW - 20, 100)
    self.bgLayer:addChild(skipSp, self.layerNum + 1)
    
    local skipLb = GetTTFLabel(getlocal("newGuide3_btn_skip"), G_getLS(30, 28))
    skipLb:setAnchorPoint(ccp(1, 0.5))
    skipLb:setPosition(skipSp:getPositionX() - skipSp:getContentSize().width - 5, skipSp:getPositionY())
    skipLb:setColor(G_newGuideFontColor)
    self.bgLayer:addChild(skipLb, self.layerNum + 1)


    local px=G_getPx(chapterNameBg)
    local py=G_getPy(chapterNameBg)
    chapterNameBg:setPosition(G_SW,py)
    E_moveTo(chapterNameBg, ccp(px, py), 0.3)

    local px=G_getPx(chapterTextLb)
    local py=G_getPy(chapterTextLb)
    chapterTextLb:setPosition(G_SW,py)
    E_moveTo(chapterTextLb, ccp(px, py), 0.2, nil, 0.1)

    local px=G_getPx(skipSp)
    local py=G_getPy(skipSp)
    skipSp:setPosition(px,py-10)
    E_moveTo(skipSp, ccp(px, py), 0.2)

    local px=G_getPx(skipLb)
    local py=G_getPy(skipLb)
    skipLb:setPosition(px,py-10)
    E_moveTo(skipLb, ccp(px, py), 0.2)

end

function chapterSynopsisDialogNew:gotoStart()
    if self.gameOver==true then
        self:showEnd()
        return
    end

    local curCix=chapterTaskVoApi:getChapterIndex()
    if self.curIdx then
        curCix=self.curIdx
    end

    local sy=G_SH-200
    local descStr=getlocal("chapterTask_chapterDesc_"..curCix)
    local descLb=G_addWrapLb(self.bgLayer, ccp(-G_SW, sy), descStr, G_getLS(25,20), 600, {anchorCcp=ccp(0,0), childNum=2, lbType="left", fColor=G_ColorRed})
    E_moveTo(descLb, ccp(20,sy), 0.5)

    sy=sy-16
    local pic="guide3_chapterSmall_"..curCix..".jpg"
    local bkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, sy), pic, {anchorCcp=ccp(0.5,1)})
    bkg:setPositionX(G_SW*1.5)
    E_moveTo(bkg, ccp(G_SW*0.5,sy), 0.5)

    sy=sy-30-G_getH(bkg)
    local nameNode=CCNode:create()
    self.bgLayer:addChild(nameNode)
    local nameStr=getlocal("chapterTask_chapterName_"..curCix)
    local nameLb=G_addLb(nameNode, ccp(20, 0), curCix<10 and "0"..curCix or curCix, 35, {anchorCcp=ccp(0,0.5), childNum=2, fColor=ccc3(161,140,98)})
    local lineSp=G_addSp(nameNode, ccp(36+G_getW(nameLb), 0), "chapterTask_line.png", {anchorCcp=ccp(0,0.5)})
    G_addLb(nameNode, ccp(G_getPx(lineSp)+25, 0), nameStr, 35, {anchorCcp=ccp(0,0.5), fColor=ccc3(161,140,98)})
    nameNode:setPosition(ccp(-G_SW, sy))
    E_moveTo(nameNode, ccp(0,sy), 0.5)

    local function clkFun()
        self:gotoNext()
    end
    G_addSp(self.bgLayer, ccp(G_SW*0.5,200), "chapterTask_quan1.png", {anchorCcp=ccp(0.5,0.5), opacity=0, layerNum=self.layerNum, touchNum=2, callFun=clkFun})
    
    local quan1=G_addSp(self.bgLayer, ccp(G_SW*0.5, 100), "chapterTask_quan1.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(quan1, 360, 10, {isForever=true})
    E_moveTo(quan1, ccp(G_SW*0.5,200), 0.5)
    E_fadeIn(quan1, 0.5)

    local quan2=G_addSp(self.bgLayer, ccp(G_SW*0.5, 100), "chapterTask_quan2.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(quan2, 360, 10, {isForever=true, isRevert=true})
    E_moveTo(quan2, ccp(G_SW*0.5,200), 0.5)
    E_fadeIn(quan2, 0.5)

    local quan3=G_addSp(self.bgLayer, ccp(G_SW*0.5, 100), "chapterTask_quan3.png", {anchorCcp=ccp(0.5,0.5)})
    -- E_rotateBy(quan3, 360, 10, {isForever=true, isRevert=true})
    E_moveTo(quan3, ccp(G_SW*0.5,200), 0.5)
    E_fadeIn(quan3, 0.5)

end

--出现美女+描述文字
function chapterSynopsisDialogNew:gotoNext()
    self.step = self.step + 1

    if self.actionSpList then
        for k,v in pairs(self.actionSpList) do
            if v and v:getParent() ~= nil then
                v:stopAllActions()
            end
        end
        self.actionSpList = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.step == 2 then
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/chapterTask/chapterTask_synopsisBg.jpg")
    end

    local function showTaskDialog()
        local layerNum = self.layerNum
        
        if chapterTaskVoApi:getChapterIndex() == 3 and (self.lockTb and self.lockTb[6] == 0) and base.towerDefence==1 and G_checkSwitchOpen("chapterTaskTD")==false then
            chapterTaskVoApi:setCurIdx("specialTask")
            chapterTaskGuide:toNextStep({index=1,havePanel=true},113,curStep,curIdx)
        elseif chapterTaskVoApi:getChapterIndex() == 6 and playerVoApi:getVipLevel() < 1 then
            chapterTaskVoApi:setCurIdx("specialTask")
            chapterTaskGuide:toNextStep({index=2,havePanel=true},"bag",curStep,curIdx)
        elseif chapterTaskVoApi:getChapterIndex() == 9 and baseSkinVoApi:getSkinDataById(25) == nil then
            chapterTaskVoApi:setCurIdx("specialTask")
            chapterTaskGuide:toNextStep({index=3,havePanel=true},1,curStep,curIdx)
        else
            chapterTaskVoApi:showDialog(layerNum)
        end
        self:close()
    end

    if self.step > self.maxStep then
        chapterTaskVoApi:finishSynopsis(showTaskDialog,self.curIdx)
        do return end
    end

    local guidLabel
    local acTime = 0.15

    local titleLb = GetTTFLabel(getlocal("newUI_speed_lb39"),G_getLS(20,16))
    local girlSp=CCSprite:createWithSpriteFrameName("guide3_hero_man1.png")
    local girlSp2=G_addSp(girlSp, ccp(G_getW(girlSp)*0.5-10, G_getH(girlSp)*0.5), "createRole_man.png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale=0.5, opacity=0})
    
    local function resetGuidLabel( ... )
        titleLb:setString(getlocal("newUI_speed_lb39"))
        girlSp:setOpacity(255)
        girlSp2:setOpacity(0)
        if chapterTaskVoApi:getChapterIndex()==16 then
            if self.step==3 or self.step==5 then
                girlSp:setOpacity(0)
                girlSp2:setOpacity(255)
                titleLb:setString(playerVoApi:getPlayerName())
            end
        end
        guidLabel:setString(getlocal("chapterTask_synopsis_"..chapterTaskVoApi:getChapterIndex().."_"..(self.step-1)))
    end

    local function callback( ... )
        PlayEffect(audioCfg.mouseClick)
        --前一句的文字都显示出来之后才能调到下一句
        if guidLabel and guidLabel:getOpacity() == 255 then
            self.step = self.step + 1
            if self.step > self.maxStep then
                if chapterTaskVoApi:getChapterIndex() == nil or chapterTaskVoApi:getChapterIndex() > chapterTaskVoApi:getChapterNum() then
                    self:close()
                    do return end
                end
                chapterTaskVoApi:finishSynopsis(showTaskDialog)
                do return end
            end
            local acArr = CCArray:create()
            acArr:addObject(CCFadeTo:create(acTime,0))
            acArr:addObject(CCCallFuncN:create(resetGuidLabel))
            acArr:addObject(CCFadeTo:create(acTime,255))
            guidLabel:runAction(CCSequence:create(acArr))
        end
    end

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),callback)
    self.bgLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.bgLayer:setPosition(ccp(0,0))
    self.dialogLayer:addChild(self.bgLayer)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    guidLabel=GetTTFLabelWrap(getlocal("chapterTask_synopsis_"..chapterTaskVoApi:getChapterIndex().."_"..(self.step-1)),G_getLS(20,16),CCSize(G_SW-girlSp:getContentSize().width+10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    
    local guidBar = LuaCCScale9Sprite:createWithSpriteFrameName("chapterTask_syPanel.png",CCRect(3, 180, 1, 1),function ()end)--对话背景
    -- guidBar:setContentSize(CCSizeMake(G_SW,math.max(guidLabel:getContentSize().height+90,guidBar:getContentSize().height)))
    guidBar:setContentSize(CCSizeMake(G_SW,guidBar:getContentSize().height))
    guidBar:setAnchorPoint(ccp(0,0))
    guidBar:setPosition(ccp(0,300))
    self.bgLayer:addChild(guidBar)
    guidBar:setScaleY(0.1)

    local titleBg = CCSprite:createWithSpriteFrameName("chapterTask_syGuidBg.png")
    titleBg:setAnchorPoint(ccp(0,1))
    titleBg:setPosition(ccp(-titleBg:getContentSize().width,guidBar:getContentSize().height - 2))
    guidBar:addChild(titleBg)

    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(girlSp:getContentSize().width-10,titleBg:getPositionY()-titleBg:getContentSize().height * 0.5))
    guidBar:addChild(titleLb)
    titleLb:setOpacity(0)

    guidLabel:setAnchorPoint(ccp(0,1))
    guidBar:addChild(guidLabel) --添加文本框
    guidLabel:setColor(G_ColorBlue)
    guidLabel:setOpacity(0)
    guidLabel:setPosition(ccp(girlSp:getContentSize().width-20,titleBg:getPositionY() - titleBg:getContentSize().height - 10))
    
    girlSp:setAnchorPoint(ccp(0,0))
    guidBar:addChild(girlSp)
    girlSp:setPosition(ccp(-girlSp:getContentSize().width-20,0))

    local arrowSp = CCSprite:createWithSpriteFrameName("chapterTask_syArrow2.png")
    arrowSp:setAnchorPoint(ccp(0.5,0.5))
    arrowSp:setPosition(ccp(G_SW-50,30))
    guidBar:addChild(arrowSp)
    arrowSp:setOpacity(0)

    self.actionSpList = {}
    
    local function girlSpAc( ... )
        girlSp:runAction(CCMoveTo:create(acTime,ccp(0,girlSp:getPositionY())))
        table.insert(self.actionSpList, girlSp)

        local moveTo = CCMoveTo:create(0.5,CCPointMake(arrowSp:getPositionX(),arrowSp:getPositionY()+5))
        local moveBack = CCMoveTo:create(0.5,CCPointMake(arrowSp:getPositionX(),arrowSp:getPositionY()-5))
        arrowSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(moveTo,moveBack)))
        arrowSp:setOpacity(255)

        table.insert(self.actionSpList, arrowSp)
    end

    local function titleBgAc( ... )
        titleBg:runAction(CCMoveTo:create(acTime,ccp(girlSp:getContentSize().width-30,titleBg:getPositionY())))
        table.insert(self.actionSpList, titleBg)
    end

    local function otherAc( ... )
        titleLb:runAction(CCFadeTo:create(acTime,255))
        table.insert(self.actionSpList, titleLb)

        guidLabel:runAction(CCFadeTo:create(acTime,255))
        table.insert(self.actionSpList, guidLabel)
    end
    local acArr = CCArray:create()
    acArr:addObject(CCScaleTo:create(acTime,1))
    acArr:addObject(CCCallFuncN:create(girlSpAc))
    acArr:addObject(CCDelayTime:create(acTime))
    acArr:addObject(CCCallFuncN:create(titleBgAc))
    acArr:addObject(CCDelayTime:create(acTime))
    acArr:addObject(CCCallFuncN:create(otherAc))
    guidBar:runAction(CCSequence:create(acArr))
    self.actionSpList[1] = guidBar
end

function chapterSynopsisDialogNew:close()
    if self.actionSpList then
        for k,v in pairs(self.actionSpList) do
            if v and v:getParent() ~= nil then
                v:stopAllActions()
            end
        end
        self.actionSpList = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    if self.dialogLayer and tolua.cast(self.dialogLayer,"CCLayer") then
      self.dialogLayer:removeFromParentAndCleanup(true)
    end
    self.dialogLayer = nil

    G_rp("public/chapterTask/chapterTaskImage")
    G_rp("boatImage/newUI2/newUI_chapterTask_img")
    G_rp("boatImage/newUI2/newGuide/newGuideImage3")
    G_rp("public/player/createRoleImage")
    
    self.lockTb=nil
    self.layerNum=nil
    self.step = nil
    self.maxStep = nil
    self = nil
end