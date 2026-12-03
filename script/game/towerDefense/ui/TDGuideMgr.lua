TDGuideMgr=
{
    stepNum1=2,
    stepNum2=5,

    stepNum_chapterStart=2,
    stepNum_chapterBuild=5,
    stepNum_end=6, --等于这个值就是引导结束了

    curStep, --当前小步
    preStep=0, --上一次到哪了
    bgLayer, --透明背景层
    panle, --对话框
    arrow, --箭头
    guidLabel, --引导文字
    titleLb,
    selectSp, --选中框
    closeBtn,
    dArrowSp, --倒三角箭头
    isGuiding,
    isFirst=false,
    require "luascript/script/config/gameconfig/TDGuidCfg",
}

function TDGuideMgr:setPreStep(preStep)
    self.preStep=preStep
end

function TDGuideMgr:getPreStep()
    return self.preStep
end

-- 引导是否结束了
function TDGuideMgr:isOver()
    if base.tdGuide>0 then
        return true
    end
    local stepStr=G_getCache("td_guid_step") or 0
    self.preStep=tonumber(stepStr) or 0

    return self.preStep>=self.stepNum_end
    -- return false
end

function TDGuideMgr:check()
    print("slfjdlsfjl", self.preStep)
    if self.preStep<self.stepNum1 then
        self.isGuiding=true
        G_closeAllCommonDialog()
        sceneController:changeSceneByIndex(0)
        if mainUiQuickBtn then
            mainUiQuickBtn:hideAllBtn()
        end
        local function callBack()
            TDSoundMag:stopAllSound()
            if self.maskSp then
                self.maskSp:removeFromParentAndCleanup(true)
                self.maskSp=nil
            end
            local pos=homeCfg.buildingUnlock[113].pos
            portScene:focus(-925, G_SH*0.5-1730.5)
            self.curStep=1
            self:showGuid()
        end
        self.maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
        self.maskSp:setAnchorPoint(ccp(0.5,0.5))
        self.maskSp:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.maskSp:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.maskSp:setTouchPriority(-320)
        self.maskSp:setOpacity(0)
        sceneGame:addChild(self.maskSp,8)


        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/towerDefence/tdEff.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        TDSoundMag:playSound(1)
        -- local playTb={1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18}
        local playTb={1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18}
        G_addOneEff(self.maskSp, ccp(G_SW*0.5, G_SH*0.6), 28, "td_boss_show_eff", {anchorCcp=ccp(0.5,0.5), delay=0.08, chilNum=100, isOne=true, isblend=false, playTb=playTb, scale=1.28, callBack=callBack})
    end
end

function TDGuideMgr:getCurStep()
    return self.curStep
end

function TDGuideMgr:canClose(chaperId)
    if self.curStep and self.curStep == 6 then
        return true
    end
    return self:isOver()==true or chaperId>1
end

function TDGuideMgr:showGuid()
    G_ap("boatImage/newUI2/newGuide/newGuideImage3")
    G_ap("public/player/createRoleImage")
    self.isGuiding=true
    local guidCfg=TDGuidCfg[self.curStep]

    -- 新旧版UI剧情按钮任务坐标不对，这里做个处理
    -- if self.curStep==22 then
    --     local cx=G_getPx(mainUI.chapterTaskBtn)
    --     local cy=G_getPy(mainUI.chapterTaskBtn)

    --     guidCfg.clickRect=CCRectMake(cx-50,cy-50,100,100)
    -- end

    local function tmpFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print("sjdlfjdslf.....", self.curStep, self.bgLayer)
        if self.curStep then
            if TDGuidCfg[self.curStep].clickToNext==true then --点击屏幕跳入下一步
                PlayEffect(audioCfg.mouseClick)
                self:toNextStep()
            end
        end
    end

    print("fjdslfjdslfjs...", self.bgLayer)
    if self.bgLayer==nil then
        self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
        self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.bgLayer:setTouchPriority(0)
        self.bgLayer:setOpacity(0)
        sceneGame:addChild(self.bgLayer,8) --背景透明遮挡层，第7层    
    end
    if self.tempBgLayer==nil then
        self.tempBgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
        self.tempBgLayer:setAnchorPoint(ccp(0.5,0.5))
        self.tempBgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.tempBgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.tempBgLayer:setTouchPriority(-320)
        self.tempBgLayer:setOpacity(0)
        sceneGame:addChild(self.tempBgLayer,8) --背景透明遮挡层，第7层    
    end
    if self.curStep == 6 then
        self.cleaned = true
        self.tempBgLayer:removeFromParentAndCleanup(true)
        self.tempBgLayer=nil
    end

    self:showQuan(guidCfg, guidCfg.clickRect~=nil)

    if guidCfg.hasPanle == true then
        if self.quan then
            self.quan:setVisible(false)
        end
        if self.quan_out then
            self.quan_out:setVisible(false)
        end
    end

    if guidCfg.clickRect~=nil and guidCfg.arrowPos ~= nil then
        if self.arrow == nil then
            self.arrow=CCSprite:createWithSpriteFrameName("guideHelperArrow.png")
            self.arrow:setAnchorPoint(ccp(0.5,0.5))
            self.arrow:setRotation(180)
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

function TDGuideMgr:showQuan(guidCfg, show)
    print("fjdslfjsldfjd....", show)
    if show then
        if self.quan_out == nil then
            self.quan_out = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_out.png")
            self.quan_out:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(self.quan_out, 6)
            self.quan_out:setPosition(0, 0)
            self.quan_out:setOpacity(0)
        end
        
        if self.quan == nil then
            self.quan = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_in.png")
            self.quan:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(self.quan, 6)
            self.quan:setPosition(0, 0)
            self.quan:setOpacity(0)
        end
        
        local hengLineMoveY = guidCfg.clickRect:getMinY() + guidCfg.clickRect.size.height / 2
        local shuLineMoveX = guidCfg.clickRect:getMinX() + guidCfg.clickRect.size.width / 2
        
        local xs = (guidCfg.clickRect.size.width +20) / self.quan:getContentSize().width
        local ys = (guidCfg.clickRect.size.height + 20) / self.quan:getContentSize().height
        local scale = 1
        if xs > ys then
            scale = ys
        else
            scale = xs
        end
        
        self.quan:stopAllActions()
        local fadeIn = CCFadeIn:create(0.2)
        local moveTo = CCMoveTo:create(0.2, CCPointMake(shuLineMoveX, hengLineMoveY))
        local scaleTo = CCScaleTo:create(0.2, scale)
        local arr = CCArray:create()
        if self.quan:getOpacity() == 0 then
            arr:addObject(fadeIn)
        end
        arr:addObject(moveTo)
        arr:addObject(scaleTo)
        local seq = CCSpawn:create(arr)
        self.quan:runAction(seq)
        
        self.quan_out:stopAllActions()
        local fadeIn1 = CCFadeIn:create(0.2)
        local moveTo1 = CCMoveTo:create(0.2, CCPointMake(shuLineMoveX, hengLineMoveY))
        local scaleTo1 = CCScaleTo:create(0.2, scale)
        local arr2 = CCArray:create()
        if self.quan_out:getOpacity() == 0 then
            arr2:addObject(fadeIn1)
        end
        arr2:addObject(moveTo1)
        arr2:addObject(scaleTo1)
        local seq2 = CCSpawn:create(arr2)
        self.quan_out:runAction(seq2)
        
        local rotate = CCRotateBy:create(1, 90)
        local repeatRotate = CCRepeatForever:create(rotate)
        self.quan:runAction(repeatRotate)
        
        local scaleto = CCScaleTo:create(0.5, scale - 0.1, scale - 0.1)
        local scaleBack = CCScaleTo:create(0.5, scale + 0.1, scale + 0.1)
        local seq = CCSequence:createWithTwoActions(scaleto, scaleBack)
        local repeatRotate = CCRepeatForever:create(seq)
        self.quan_out:runAction(repeatRotate)
    else
        if self.quan ~= nil then
            self.quan:stopAllActions()
            self.quan:removeFromParentAndCleanup(true)
            self.quan = nil
        end
        if self.quan_out ~= nil then
            self.quan_out:stopAllActions()
            self.quan_out:removeFromParentAndCleanup(true)
            self.quan_out = nil
        end
        
    end
    
end

function TDGuideMgr:sendStep(step)
    if step == nil then
        return
    end
    G_setCache("td_guid_step", tostring(step))
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.towerDefence then
            TDSelectChapterVoApi:update(sData.data.towerDefence)
        end
    end
    socketHelper:towerDefence_guide(step, realSwitchSubTab)
end

function TDGuideMgr:toNextStep(nextId)
    print("tonext......", nextId, self.curStep)
    self:sendStep(self.curStep)
    if self.curStep==self.stepNum2 then
        self.preStep=self.stepNum2
        TDMapSceneVoApi:getMapSceneSp().going=true
    end
    
    if self.isGuiding == nil then
        do return end
    end
    if self.bgLayer~=nil then
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end    
    if self.tempBgLayer~=nil then
        self.tempBgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end    

    print("...s..ss....", self.curStep)
    if nextId~=nil then
        self.curStep=nextId
    else
        self.curStep=TDGuidCfg[self.curStep].toStepId
    end
    if(self.curStep~=nil)then
        self.preStep=self.curStep
        self:showGuid()
    else
        self:endNewGuid()
    end
end

function TDGuideMgr:showPanle()
    local guidCfg=TDGuidCfg[self.curStep]
    -- if guidCfg.hasPanle==true then
        if self.panle==nil then
            self.panle=CCNode:create()
            self.bgLayer:addChild(self.panle)
            local rect = CCRect(0, 0, 50, 50);
            local capInSet = CCRect(20, 20, 10, 10);
            local function cellClick(hd,fn,idx)
            end
            self.headerSprie =LuaCCSprite:createWithSpriteFrameName("guide3_panel_bg.png",cellClick)--对话背景
            self.headerSprie:ignoreAnchorPointForPosition(false);
            self.headerSprie:setAnchorPoint(ccp(0,0));
            self.headerSprie:setTouchPriority(0)
            self.headerSprie:setFlipX(true)
            self.panle:addChild(self.headerSprie)

            self.guidLabel=GetTTFLabelWrap("",G_getLS(20,16),CCSize(self.headerSprie:getContentSize().width - 200 - 10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            self.guidLabel:setAnchorPoint(ccp(0,1))
            self.guidLabel:setPosition(ccp(200,self.headerSprie:getContentSize().height - 45))
            self.guidLabel:setColor(G_littleBtnColor)
            self.headerSprie:addChild(self.guidLabel) --添加文本框
        end
        if guidCfg.showGirl==true and self.gn == nil then
            self.gn=CCSprite:createWithSpriteFrameName("guide3_hero_man1.png") --姑娘
            self.gn:setAnchorPoint(ccp(0,0))
            self.gn:setPosition(ccp(guidCfg.girlPosX or 0,0))
            self.panle:addChild(self.gn)

            self.titleLb = GetTTFLabel(getlocal("newUI_speed_lb39"),G_getLS(20,16))
            self.titleLb:setAnchorPoint(ccp(0,0.5))
            self.titleLb:setPosition(ccp(200,self.headerSprie:getContentSize().height - 20))
            self.titleLb:setColor(G_littleBtnColor)
            self.headerSprie:addChild(self.titleLb)
        elseif guidCfg.showGirl==false and self.gn ~= nil then
            self.gn:removeFromParentAndCleanup(true)
            self.gn = nil
        end

        if self.gn ~= nil then
            self.gn:stopAllActions()
            self.gn:setVisible(false)
        end
        if guidCfg.hasCloseBtn==true and self.closeBtn == nil then --面板上的关闭按钮
            local function closeBtnHandler()
                guidCfg=TDGuidCfg[self.curStep]
                if guidCfg.hasCloseBtn~=true then
                    do return end
                end
                PlayEffect(audioCfg.mouseClick)   
                local function callBack()
                    local preStepNum=self.preStep
                    self.preStep=self.stepNum_end
                    self:endNewGuid()

                    if TDMapSceneVoApi and TDMapSceneVoApi:getMapSceneSp() then
                        TDMapSceneVoApi:getMapSceneSp().going=true
                    end

                    if preStepNum<2 and playerVoApi:getTutorial()<10 then
                        self:startNewGuid()
                    end
                end
                G_showSureAndCancle(100,getlocal("guide_skip_prompt"),callBack)
            end
            self.closeBtn= LuaCCSprite:createWithSpriteFrameName("guide3_close_btn.png",closeBtnHandler)
            self.closeBtn:setPosition(self.headerSprie:getContentSize().width-self.closeBtn:getContentSize().width/2-10,self.headerSprie:getContentSize().height-20)
            self.closeBtn:setTouchPriority(-321)
            self.headerSprie:addChild(self.closeBtn)
        elseif guidCfg.hasCloseBtn==false and self.closeBtn ~= nil then
            self.closeBtn:removeFromParentAndCleanup(true)
            self.closeBtn = nil
        end
        if self.closeBtn ~= nil then
            self.closeBtn:stopAllActions()
            self.closeBtn:setVisible(false)
        end

        if guidCfg.clickToNext==true and self.dArrowSp == nil then 
            ----以下面板上的倒三角----
            self.dArrowSp=CCSprite:createWithSpriteFrameName("guide3_next_btn.png")
            self.dArrowSp:setOpacity(150)
            -- local spcArr=CCArray:create()
            -- for kk=1,12 do
            --     local nameStr="DownArow"..kk..".png"
            --     local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            --     spcArr:addObject(frame)
            -- end
            -- local animation=CCAnimation:createWithSpriteFrames(spcArr)
            -- animation:setRestoreOriginalFrame(true);
            -- animation:setDelayPerUnit(0.08)
            -- local animate=CCAnimate:create(animation)
            local repeatForever=CCRepeatForever:create(G_getActionSequence({CCFadeTo:create(0.5, 255), CCFadeTo:create(0.5, 150)}))
            self.dArrowSp:runAction(repeatForever)
            self.dArrowSp:setAnchorPoint(ccp(1,0))
            self.dArrowSp:setPosition(ccp(self.headerSprie:getContentSize().width - 10,10))
            self.panle:addChild(self.dArrowSp)
             ----以上面板上的倒三角----
        elseif guidCfg.clickToNext==false and self.dArrowSp ~= nil then  
           self.dArrowSp:stopAllActions()
           self.dArrowSp:removeFromParentAndCleanup(true)
           self.dArrowSp = nil   
        end
        if self.dArrowSp ~= nil then
            self.dArrowSp:setVisible(false)
        end
        
        
        if self.guidLabel~=nil then
            local lbCode = self.curStep
            if self.curStep == 6 then
                lbCode = 90
            elseif self.curStep > 6 then
                lbCode = lbCode - 1
            end
            self.guidLabel:setString(getlocal("td_guide_tip_"..lbCode))
            self.guidLabel:stopAllActions()
            self.guidLabel:setVisible(false)
            if lbCode == 90 then
                self.guidLabel:setColor(G_PropertyColor23)
            end
        end

        if self.titleLb~=nil then
            self.titleLb:stopAllActions()
            self.titleLb:setVisible(false)
        end

        if self.headerSprie~=nil then
            self.headerSprie:stopAllActions()
            self.headerSprie:setOpacity(0)
        end
        
        self.panle:setPosition(0, guidCfg.panlePos.y)
        self.panle:stopAllActions()

        local function showP()
            if self.quan then
                self.quan:setVisible(true)
            end
            if self.quan_out then
                self.quan_out:setVisible(true)
            end
            if self.headerSprie~=nil then
                local fadeIn=CCFadeIn:create(0.3)
                self.headerSprie:runAction(fadeIn)
            end            
            if guidCfg.showGirl==true and self.gn~=nil then
                local fadeIn=CCFadeIn:create(0.3)
                self.gn:setOpacity(0)
                self.gn:setVisible(true)
                self.gn:runAction(fadeIn)
                self.gn:setPosition(ccp(0,0))
            end
            if guidCfg.clickToNext==true and self.dArrowSp~=nil then
                self.dArrowSp:setVisible(true)
            end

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
            if self.guidLabel~=nil then
                local fadeIn=CCFadeIn:create(0.3)
                self.guidLabel:setOpacity(0)
                self.guidLabel:setVisible(true)
                self.guidLabel:runAction(fadeIn)
            end    
            if self.titleLb~=nil then
                local fadeIn=CCFadeIn:create(0.3)
                self.titleLb:setOpacity(0)
                self.titleLb:setVisible(true)
                self.titleLb:runAction(fadeIn)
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
            if self.tempBgLayer and self.curStep < 6 then
                self.tempBgLayer:setNoSallowArea(guidCfg.clickRect)
            end
        end
        end
        local delay=CCDelayTime:create(guidCfg.delayTime==nil and 1 or guidCfg.delayTime)
        local ffunc=CCCallFuncN:create(showP)
        local fseq=CCSequence:createWithTwoActions(delay,ffunc)
        self.panle:runAction(fseq)
    if self.panle ~= nil then
        self.panle:setVisible(guidCfg.hasPanle)
    end
end

-- 跳转主界面，开始新手引导
function TDGuideMgr:startNewGuid()
    TDGuideMgr.isFirst=false
    -- if mainUI and mainUI.btnBar3 and mainUI.btnBar3.isGuid then
    --     mainUI.btnBar3.isGuid=true
    -- end
    newGuidMgr.isGuiding=true
    newGuidMgr:setCurTask(math.max(0, playerVoApi:getTutorial()))


    local tmpTb={}
    tmpTb["action"]="newPlayerGuidStart"
    local cjson=G_Json.encode(tmpTb)
    content=G_accessCPlusFunction(cjson)
end

function TDGuideMgr:endNewGuid()
    print("end.......")
    self.isGuiding=nil

    self.selectSp=nil
    self.panle=nil
    self.arrow=nil
    self.guidLabel=nil
    self.titleLb=nil
    self.closeBtn=nil
    self.headerSprie=nil
    self.gn=nil
    self.dArrowSp=nil
    self.curStep=nil
    self.quan = nil
    self.quan_out = nil

    self:sendStep(self.stepNum_end)

    if self.bgLayer~=nil then
        self.bgLayer:removeAllChildrenWithCleanup(true)
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    if self.tempBgLayer~=nil and tolua.cast(self.tempBgLayer,"CCSprite") then
        self.tempBgLayer:removeFromParentAndCleanup(true)
        self.tempBgLayer=nil
    end
    self.tempBgLayer=nil


    G_rp("boatImage/newUI2/newGuide/newGuideImage3")
    G_rp("public/player/createRoleImage")
end




