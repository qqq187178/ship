challengeGuideMgr=
{
    layerNum,
    curStep, --当前小步
    endCallBack,--引导结束后的回调
    wordLbTb,--文字lb集合
    wordPlaying,--文字正在播放中
    soudID,
    bgLayer, --透明背景层
    panle, --对话框
    arrow, --箭头
    selectSp, --选中框
    closeBtn,
    -- dArrowSp, --倒三角箭头
    isGuiding,
    isAddWoman,
    isAddMan,
    roleLb,--角色名字
    require "luascript/script/config/gameconfig/challengeGuideCfg",
}

function challengeGuideMgr:setCurStep(cStep,callBack,layerNum)
    self.curStep=cStep
    self.endCallBack = callBack
    self.layerNum = layerNum
    self:showGuid()
end

function challengeGuideMgr:showGuid()
    self.isGuiding=true

    local function tmpFunc()
        if self.wordPlaying == nil and challengeGuideCfg[self.curStep].clickToNext==true then --点击屏幕跳入下一步
            PlayEffect(audioCfg.mouseClick)
            self:toNextStep()
        elseif self.wordPlaying == true then
            PlayEffect(audioCfg.mouseClick)
            local guidCfg=challengeGuideCfg[self.curStep]
            if guidCfg.showRole and guidCfg.showRole==1 then
                self:showAllWorld(240)
            else
                self:showAllWorld(20)
            end
        end
    end
    if self.bgLayer==nil then
        self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
        self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.bgLayer:setTouchPriority(-320)
        self.bgLayer:setOpacity(0)
        sceneGame:addChild(self.bgLayer,self.layerNum) --背景透明遮挡层，第7层    
    end

    
    local guidCfg=challengeGuideCfg[self.curStep]
    if guidCfg.clickRect~=nil then
        if self.selectSp == nil then
            local function clickAreaHandler()                
            end
            self.selectSp=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),clickAreaHandler)
            self.selectSp:setAnchorPoint(ccp(0,0))
            self.selectSp:setTouchPriority(-1)
            self.selectSp:setIsSallow(false)
            self.bgLayer:addChild(self.selectSp)
        end
        self.selectSp:setPosition(ccp(guidCfg.clickRect:getMinX(),guidCfg.clickRect:getMinY()))
        self.selectSp:setContentSize(CCSizeMake(guidCfg.clickRect.size.width,guidCfg.clickRect.size.height))
    else
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end
    if self.selectSp~=nil then
        self.selectSp:stopAllActions()
        self.selectSp:setVisible(false)
    end

    if guidCfg.clickRect~=nil and guidCfg.arrowPos ~= nil then
        if self.arrow == nil then
            self.arrow=CCSprite:createWithSpriteFrameName("GuideArow.png")
            self.arrow:setAnchorPoint(ccp(0.5,0.5))
            self.bgLayer:addChild(self.arrow)
        end
        self.arrow:setPosition(guidCfg.arrowPos)
    end

    if self.arrow~=nil then --箭头
        self.arrow:setVisible(false)
        self.arrow:stopAllActions()
    end   

    self:showPanle()
end
function challengeGuideMgr:toNextStep(nextId)
    if self.isGuiding == nil then
        do return end
    end
    if self.bgLayer~=nil then
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end    
    if nextId~=nil then
        self.curStep=nextId
    else
        self.curStep=challengeGuideCfg[self.curStep].toStepId
    end
    if(self.curStep~=nil)then
        self:showGuid()
    else
        self:endNewGuid()
    end
end

function challengeGuideMgr:showPanle()
    local guidCfg=challengeGuideCfg[self.curStep]
    if guidCfg.hasPanle==true then
        if self.panle==nil then
            self.panle=CCNode:create()
            self.bgLayer:addChild(self.panle)
            local function cellClick(hd,fn,idx)
            end
            self.headerSprie =LuaCCSprite:createWithFileName("public/optimize/storyGuidPanel.png",cellClick)--对话背景
            self.headerSprie:setAnchorPoint(ccp(0.5,0));
            self.headerSprie:setTouchPriority(0)
            self.panle:addChild(self.headerSprie)
            self.headerSprie:setPosition(ccp(G_VisibleSizeWidth/2,0))
        end
        -- self.headerSprie:setContentSize(CCSizeMake(G_VisibleSize.width-20,self:getWorldsHeight()))
        if self.gn then
            self.gn:stopAllActions()
            self.gn:removeFromParentAndCleanup(true)
            self.gn = nil
        end

        
        if self.roleLb then
            self.roleLb:stopAllActions()
            self.roleLb:removeFromParentAndCleanup(true)
            self.roleLb = nil
        end

        local roleFontSize,roleFontColor = 24,ccc3(140,221,255)
        if guidCfg.showRole and guidCfg.showRole==1 then
            self.headerSprie:setFlipX(true)
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            self.gn=CCSprite:create("public/optimize/storyGuidWoman.png")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            self.isAddWoman = true
            self.gn:setAnchorPoint(ccp(0,0))
            self.gn:setPosition(ccp(0,15))
            self.panle:addChild(self.gn)
            self.gn:setVisible(false)

            self.roleLb=G_getRichTextLabel(getlocal("story_guid_role1"),nil,roleFontSize,220,nil,nil,0,true)
            self.panle:addChild(self.roleLb)
            self.roleLb:setPosition(ccp(300,self.headerSprie:getContentSize().height - 70))
            self.roleLb:setVisible(false)
        elseif guidCfg.showRole and guidCfg.showRole==2 then
            self.headerSprie:setFlipX(false)
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            self.gn=CCSprite:create("public/optimize/storyGuidMan.png")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            self.isAddMan = true
            self.gn:setAnchorPoint(ccp(1,0))
            self.gn:setPosition(ccp(G_VisibleSizeWidth,15))
            self.panle:addChild(self.gn)
            self.gn:setVisible(false)

            self.roleLb=G_getRichTextLabel(getlocal("story_guid_role2"),nil,roleFontSize,220,nil,nil,0,true)
            self.panle:addChild(self.roleLb)
            self.roleLb:setPosition(ccp(345,self.headerSprie:getContentSize().height - 70))
            self.roleLb:setVisible(false)
        end

        if guidCfg.hasCloseBtn==true and self.closeBtn == nil then --面板上的关闭按钮
            local function closeBtnHandler()
                local guidCfg2=challengeGuideCfg[self.curStep]
                if guidCfg2.hasCloseBtn~=true then
                    do return end
                end
                local function callBack()
                    self:endNewGuid()
                end
                PlayEffect(audioCfg.mouseClick)   
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("guide_skip_prompt"),nil,100)
            end
            self.closeBtn= LuaCCSprite:createWithSpriteFrameName("GuideClose.png",closeBtnHandler)
            self.closeBtn:setTouchPriority(-321)
            self.headerSprie:addChild(self.closeBtn)
        elseif guidCfg.hasCloseBtn==false and self.closeBtn ~= nil then
            self.closeBtn:removeFromParentAndCleanup(true)
            self.closeBtn = nil
        end
        if self.closeBtn ~= nil then
            self.closeBtn:stopAllActions()
            if guidCfg.showRole and guidCfg.showRole == 1 then
                self.closeBtn:setPosition(self.headerSprie:getContentSize().width-self.closeBtn:getContentSize().width/2,self.headerSprie:getContentSize().height+self.closeBtn:getContentSize().height/2-18)
            else
                self.closeBtn:setPosition(self.closeBtn:getContentSize().width/2,self.headerSprie:getContentSize().height+self.closeBtn:getContentSize().height/2-18)
            end
            self.closeBtn:setVisible(false)
        end

        -- if guidCfg.clickToNext==true and self.dArrowSp == nil then 
        --     ----以下面板上的倒三角----
        --     self.dArrowSp=CCSprite:createWithSpriteFrameName("DownArow1.png")
        --     local spcArr=CCArray:create()
        --     for kk=1,12 do
        --         local nameStr="DownArow"..kk..".png"
        --         local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        --         spcArr:addObject(frame)
        --     end
        --     local animation=CCAnimation:createWithSpriteFrames(spcArr)
        --     animation:setRestoreOriginalFrame(true);
        --     animation:setDelayPerUnit(0.08)
        --     local animate=CCAnimate:create(animation)
        --     local repeatForever=CCRepeatForever:create(animate)
        --     self.dArrowSp:runAction(repeatForever)
        --     self.dArrowSp:setAnchorPoint(ccp(1,0))
        --     self.dArrowSp:setPosition(ccp(self.headerSprie:getContentSize().width,2))
        --     self.panle:addChild(self.dArrowSp)
        --      ----以上面板上的倒三角----
        -- elseif guidCfg.clickToNext==false and self.dArrowSp ~= nil then  
        --    self.dArrowSp:stopAllActions()
        --    self.dArrowSp:removeFromParentAndCleanup(true)
        --    self.dArrowSp = nil   
        -- end
        -- if self.dArrowSp ~= nil then
        --     self.dArrowSp:setVisible(false)
        -- end

        if self.wordLbTb then
            for k,v in pairs(self.wordLbTb) do
                v:removeFromParentAndCleanup(true)
            end
        end
        self.wordLbTb = nil

        if self.headerSprie~=nil then
            self.headerSprie:stopAllActions()
            self.headerSprie:setOpacity(0)
        end
        
        self.panle:setPosition(guidCfg.panlePos)
        self.panle:stopAllActions()
        local function showP()
            if self.headerSprie~=nil then
                local function showWorlds()
                    if guidCfg.showRole and guidCfg.showRole==1 then
                        self:showWorlds(240)
                    else
                        self:showWorlds(20)
                    end
                end
                local fadeIn=CCFadeIn:create(0.3)
                local ffunc=CCCallFuncN:create(showWorlds)
                local fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
                self.headerSprie:runAction(fseq)
            end            
            if self.gn~=nil then
                local fadeIn=CCFadeIn:create(0.3)
                self.gn:setOpacity(0)
                self.gn:setVisible(true)
                self.gn:runAction(fadeIn)
            end

            if self.roleLb~=nil then
                self.roleLb:setVisible(true)
            end

            -- if guidCfg.clickToNext==true and self.dArrowSp~=nil then
            --     self.dArrowSp:setVisible(true)
            -- end

            if guidCfg.clickRect~=nil and guidCfg.arrowPos ~= nil and self.arrow~=nil then
                self.arrow:setPosition(guidCfg.arrowPos)
                local function showArrowAction()
                    local aimPos
                    if guidCfg.arrowDirect==1 then  --下
                        aimPos=ccp(guidCfg.arrowPos.x,guidCfg.arrowPos.y-100/2)
                        self.arrow:setRotation(0)
                    elseif guidCfg.arrowDirect==2 then  --上
                        aimPos=ccp(guidCfg.arrowPos.x,guidCfg.arrowPos.y+100/2)
                        self.arrow:setRotation(180)
                    elseif guidCfg.arrowDirect==3 then  --右上
                        aimPos=ccp(guidCfg.arrowPos.x+80/2,guidCfg.arrowPos.y+80/2)
                        self.arrow:setRotation(-135)
                    end
                    if guidCfg.clickRect~=nil then
                        self.arrow:setVisible(true)
                    end
                    local mvTo=CCMoveTo:create(0.35,aimPos)
                    local mvBack=CCMoveTo:create(0.35,guidCfg.arrowPos)
                    local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
                    self.arrow:runAction(CCRepeatForever:create(seq))
                end
                local fadeIn=CCFadeIn:create(0.3)
                self.arrow:setOpacity(0)
                self.arrow:setVisible(true)
                local ffunc=CCCallFuncN:create(showArrowAction)
                local fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
                self.arrow:runAction(fseq)
            end
               
            if guidCfg.clickRect~=nil and self.selectSp~=nil then
                local function sdHandler()
                    local fadeOut=CCTintTo:create(0.5,150,150,150)
                    local fadeIn=CCTintTo:create(0.5,255,255,255)
                    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
                    self.selectSp:runAction(CCRepeatForever:create(seq))
                end
                local fadeIn=CCFadeIn:create(0.3)
                local calFunc=CCCallFuncN:create(sdHandler)
                local fseq=CCSequence:createWithTwoActions(fadeIn,calFunc)
                self.selectSp:setOpacity(0)
                self.selectSp:setVisible(true)
                self.selectSp:runAction(fseq)
            end
            if guidCfg.hasCloseBtn==true and self.closeBtn~=nil then
                local fadeIn=CCFadeIn:create(0.3)
                self.closeBtn:setOpacity(0)
                self.closeBtn:setVisible(true)
                self.closeBtn:runAction(fadeIn)
            end
            if guidCfg.clickRect~=nil then
                self.bgLayer:setNoSallowArea(guidCfg.clickRect)
            end
        end
        local delay=CCDelayTime:create(guidCfg.delayTime==nil and 1 or guidCfg.delayTime)
        local ffunc=CCCallFuncN:create(showP)
        local fseq=CCSequence:createWithTwoActions(delay,ffunc)
        self.panle:runAction(fseq)
    elseif self.panle ~= nil then
        self.panle:setVisible(false)
    end
end

-- function challengeGuideMgr:getWorldsHeight()
--     --打字效果
--     local wordStr = getlocal("story_guide_tip_"..self.curStep)
--     local arr = Split(wordStr,"/")
--     local len = SizeOfTable(arr)
--     local word
--     local posX = 40
--     local posY = 80
--     local lbSize=30
--     if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="in" then
--         lbSize=25
--     end
--     if G_isArab()==true then
--         posX = G_VisibleSize.width-60
--     end
--     for i=1,len do
--         word = tostring(arr[i])
--         local wordLb = GetTTFLabel(word,lbSize)
--         if G_isArab()==true then
--             if posX - wordLb:getContentSize().width < 40 then
--                 posY = posY+35
--                 posX = G_VisibleSize.width-60
--             end
--             posX = posX - wordLb:getContentSize().width
--             if posX<40 then
--                 posY = posY+35
--                 posX = G_VisibleSize.width-60
--             end
--         else
--             posX = posX + wordLb:getContentSize().width
--             if posX > G_VisibleSize.width-120 then
--                 posY = posY + 35
--                 posX = 40
--             end
--         end
--     end
--     posY = posY + 35
--     if posY < 120 then
--         posY = 120
--     end
--     return posY
-- end

function challengeGuideMgr:showWorlds(startX)
    self.wordPlaying = true
    --打字效果
    local wordStr = getlocal("story_guide_tip_"..self.curStep)
    local arr = Split(wordStr,"/")
    local len = SizeOfTable(arr)
    local word
    local posX = startX
    local posY = self.headerSprie:getContentSize().height-65--G_VisibleSizeHeight - 40
    local showIndex = 1
    if G_isArab()==true then
        posX = self.headerSprie:getContentSize().width-startX
    end
    self.wordLbTb = {}
    local wordFontSize,wordFontColor = 20,ccc3(211,211,211)
    local function showWord()
        word = tostring(arr[showIndex])
        local wordLb = GetTTFLabel(word,wordFontSize)
        wordLb:setColor(wordFontColor)
        self.headerSprie:addChild(wordLb)
        table.insert(self.wordLbTb, wordLb)
        if G_isArab()==true then
            wordLb:setAnchorPoint(ccp(1,1))
            if posX - wordLb:getContentSize().width < 40 then
                posY = posY-35
                posX = self.headerSprie:getContentSize().width-40
            end
            wordLb:setPosition(ccp(posX,posY))
            posX = posX - wordLb:getContentSize().width
            if posX<40 then
                posY = posY-35
                posX = self.headerSprie:getContentSize().width-40
            end
        else
            wordLb:setAnchorPoint(ccp(0,1))
            wordLb:setPosition(ccp(posX,posY))
            posX = posX + wordLb:getContentSize().width
            if posX > startX+350 then
                posY = posY - 25
                posX = startX
            end
        end
        showIndex = showIndex + 1
        if showIndex > len then
            self.wordPlaying = nil
            self.headerSprie:stopAllActions()
        end
    end
    local delay = CCDelayTime:create(0.05)
    local showFun = CCCallFuncN:create(showWord)
    local seq = CCSequence:createWithTwoActions(showFun,delay)
    self.headerSprie:runAction(CCRepeatForever:create(seq))
    self.soudID = PlayEffect(audioCfg.attack_alert)--todo 测试数据
end

--立刻显示所有的文字
function challengeGuideMgr:showAllWorld(startX)
    if self.soudID~=nil then
        SimpleAudioEngine:sharedEngine():stopEffect(self.soudID)
    end
    self.headerSprie:stopAllActions()
    if self.wordLbTb then
        for k,v in pairs(self.wordLbTb) do
            v:removeFromParentAndCleanup(true)
        end
    end
    self.wordLbTb = {}

    --打字效果
    local wordStr = getlocal("story_guide_tip_"..self.curStep)
    local arr = Split(wordStr,"/")
    local len = SizeOfTable(arr)
    local word
    local posX = startX
    local posY = self.headerSprie:getContentSize().height-65--G_VisibleSizeHeight - 40
    if G_isArab()==true then
        posX = self.headerSprie:getContentSize().width-40
    end
    local wordFontSize,wordFontColor = 20,ccc3(211,211,211)
    for i=1,len do
        word = tostring(arr[i])
        local wordLb = GetTTFLabel(word,wordFontSize)
        self.headerSprie:addChild(wordLb)
        wordLb:setColor(wordFontColor)
        table.insert(self.wordLbTb, wordLb)
        if G_isArab()==true then
            wordLb:setAnchorPoint(ccp(1,1))
            if posX - wordLb:getContentSize().width < 40 then
                posY = posY-35
                posX = self.headerSprie:getContentSize().width-40
            end
            wordLb:setPosition(ccp(posX,posY))
            posX = posX - wordLb:getContentSize().width
            if posX<40 then
                posY = posY-35
                posX = self.headerSprie:getContentSize().width-40
            end
        else
            wordLb:setAnchorPoint(ccp(0,1))
            wordLb:setPosition(ccp(posX,posY))
            posX = posX + wordLb:getContentSize().width
            if posX > startX+350 then
                posY = posY - 25
                posX = startX
            end
        end
    end
    self.wordPlaying = nil
end

function challengeGuideMgr:endNewGuid()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/storyGuidPanel.png")
    if self.isAddWoman == true then
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/storyGuidWoman.png")
        self.isAddWoman = nil
    end
    if self.isAddMan == true then
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/storyGuidMan.png")
        self.isAddMan=nil
    end

    self.isGuiding=nil
    if self.endCallBack ~= nil then
        self.endCallBack()
    end
    if self.bgLayer~=nil then
        self.bgLayer:removeAllChildrenWithCleanup(true)
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.soudID = nil
    self.endCallBack = nil
    self.wordLbTb = nil
    self.layerNum = nil
    self.selectSp=nil
    self.panle=nil
    self.arrow=nil
    self.closeBtn=nil
    self.headerSprie=nil
    self.gn=nil
    -- self.dArrowSp=nil
    self.curStep=nil
    self.roleLb = nil
end