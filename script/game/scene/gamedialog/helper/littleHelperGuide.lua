littleHelperGuide={
    curStep=1, --当前小步
    curTask=1, --当前大步
    bgLayer, --透明背景层
    bgLayer1, --透明背景层
    panle, --对话框
    arrow, --箭头
    guidLabel, --引导文字
    isGuiding=false,
    selectSp, --选中框
    closeBtn,
    dArrowSp, --倒三角箭头
    isTextGoing=false,--新手引导文字是否动画
    fastTickNum=0,
    tlabel,
    isAction,-- 是否点击屏幕跳过后正在执行动画 49步才用到
}

function littleHelperGuide:setCurStep(cStep)
    self.curStep=cStep
end

function littleHelperGuide:getCfgByStep(cStep)
    local guidCfg=G_clone(littleHelperCfg[cStep])
    if guidCfg and guidCfg.stepId == 17 and base.medalSwitch == 1 then
        if playerVoApi:getPlayerLevel() >= medalVoApi:getShowLevel() then
            guidCfg.panlePos = ccp(10,G_VisibleSizeHeight-460)
            guidCfg.arrowPos = ccp(420,G_VisibleSizeHeight-630)
            guidCfg.clickRect = CCRectMake(20,G_VisibleSizeHeight-720,298,175)
            guidCfg.arrowDirect = 4
        else
            guidCfg.panlePos = ccp(10,G_VisibleSizeHeight-760)
            guidCfg.arrowPos = ccp(171,G_VisibleSizeHeight-460)
            guidCfg.arrowDirect = 5
            guidCfg.clickRect = CCRectMake(320,G_VisibleSizeHeight-543,298,165)
            guidCfg.showGirl = false
        end
    elseif guidCfg and guidCfg.stepId == 26 and base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        guidCfg.clickRect = CCRectMake(120,82,520,50)
    end
    return guidCfg
end

function littleHelperGuide:showGuid()
    
    base:addNeedRefresh(self)
    print("self.curStep=",self.curStep)
    local guidCfg= self:getCfgByStep(self.curStep)
    if self.clipper~=nil then
        self.clipper:removeFromParentAndCleanup(true)
        self.clipper=nil
    end
    
    if self.bgLayer==nil then
        local function tmpFunc()
             if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

                PlayEffect(audioCfg.mouseClick)

               if guidCfg.clickToNext==true then --点击屏幕跳入下一步
                   
                    self:toNextStep()
               else

                    self:endNewGuid() --跳过指引
               end

        end
        self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
        sceneGame:addChild(self.bgLayer,8)
        self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.bgLayer:setTouchPriority(-320)

       

        -- sceneGame:addChild(self.bgLayer,8) --背景透明遮挡层，第7层

        self.blackFogSp = CCSprite:createWithSpriteFrameName("story_scene_black1.png")
        -- blackFogSp:setOpacity(200)
        self.blackFogSp:setScaleX(G_VisibleSizeWidth/self.blackFogSp:getContentSize().width)
        self.blackFogSp:setScaleY(G_VisibleSizeHeight/self.blackFogSp:getContentSize().height)
        self.blackFogSp:setAnchorPoint(ccp(0.5,0.5))
        self.blackFogSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        self.bgLayer:addChild(self.blackFogSp,1)
        
        local function clickAreaHandler()
             
        end
       self.selectSp=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),clickAreaHandler)
       -- self.selectSp=LuaCCSprite:createWithSpriteFrameName("guideHelperSelectSp.png",clickAreaHandler)
       self.selectSp:setAnchorPoint(ccp(0,0))
       self.selectSp:setTouchPriority(-1)
       self.selectSp:setIsSallow(false)
       self.bgLayer:addChild(self.selectSp,3)
       self.selectSp:setVisible(false)

       local function closeClick( ... )
       	if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        PlayEffect(audioCfg.mouseClick)
        self:endNewGuid()
       end
       self.closeBtnItem=GetButtonItem("guideHelperClose.png","guideHelperClose.png","guideHelperClose.png",closeClick,2,getlocal("litterHelper_SkipGuide"),25,101)
	   local lb = tolua.cast(self.closeBtnItem:getChildByTag(101),"CCLabelTTF")
       lb:setPositionY(lb:getPositionY()-20)
       self.closeBtnItem:setAnchorPoint(ccp(1,0))
	   self.closeBtn=CCMenu:createWithItem(self.closeBtnItem);
	   self.closeBtnItem:setScale(0.8)
	   self.closeBtn:setPosition(ccp(self.bgLayer:getContentSize().width,0))
	   self.closeBtn:setTouchPriority(-321);
	   self.bgLayer:addChild(self.closeBtn,10)

    end
   
    
    self.bgLayer:setOpacity(0)

    if guidCfg.clickRect~=nil then
        --self.bgLayer:setNoSallowArea(guidCfg.clickRect)
    else
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end
    if guidCfg.clickRect~=nil then --添加点击区域图标
           --local selectSp=CCSprite:createWithSpriteFrameName("guide_res.png")
           if self.blackFogSp then
            self.blackFogSp:setVisible(false)
           end
           self.selectSp:setVisible(false)
           self.selectSp:setPosition(ccp(guidCfg.clickRect:getMinX(),guidCfg.clickRect:getMinY()))
           self.selectSp:setContentSize(CCSizeMake(guidCfg.clickRect.size.width,guidCfg.clickRect.size.height))
           
          local hengLineMoveY = guidCfg.clickRect:getMinY() + guidCfg.clickRect.size.height/2
          local shuLineMoveX = guidCfg.clickRect:getMinX() + guidCfg.clickRect.size.width/2
           
           if self.quan ~= nil then
            self.quan:stopAllActions()
            self.quan:removeFromParentAndCleanup(true)
            self.quan = nil
          end

            self.quan = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_in.png")
            self.quan:setAnchorPoint(ccp(0.5,0.5))
            self.bgLayer:addChild(self.quan,6)
               -- self.quan:setOpacity(120)
               -- local xs = guidCfg.clickRect.size.width/self.quan:getContentSize().width
               -- local ys = guidCfg.clickRect.size.height/self.quan:getContentSize().height

            local xs = (guidCfg.clickRect.size.width-30)/self.quan:getContentSize().width
            local ys = (guidCfg.clickRect.size.height-30)/self.quan:getContentSize().height
            local scale = 1
            if xs > ys then
                scale=ys
                
            else
                scale=xs
            end
            self.quan:setScale(scale)
            self.quan:setPosition(ccp(shuLineMoveX,hengLineMoveY))

           local rotate = CCRotateBy:create(1, 90)
           local repeatRotate = CCRepeatForever:create(rotate)
           self.quan:runAction(repeatRotate)



           if self.quan_out~=nil then
            self.quan_out:stopAllActions()
            self.quan_out:removeFromParentAndCleanup(true)
            self.quan_out = nil
           end
           self.quan_out = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_out.png")
           self.quan_out:setAnchorPoint(ccp(0.5,0.5))
           self.bgLayer:addChild(self.quan_out,6)

           self.quan_out:setPosition(ccp(shuLineMoveX,hengLineMoveY))
           self.quan_out:setScale(scale)
           local scaleto = CCScaleTo:create(0.5,scale-0.1,scale-0.1)
           local scaleBack = CCScaleTo:create(0.5,scale+0.1,scale+0.1)
           local seq=CCSequence:createWithTwoActions(scaleto,scaleBack)
           local repeatRotate = CCRepeatForever:create(seq)
           self.quan_out:runAction(repeatRotate)


           if self.clipper~=nil then
                self.clipper:removeFromParentAndCleanup(true)
                self.clipper=nil
           end
           	self.clipLayer=CCLayerColor:create(ccc4(0,0,0,100))

             -- 添加黑色迷雾效果
            local blackFogSp = CCSprite:createWithSpriteFrameName("story_scene_black1.png")
            -- blackFogSp:setOpacity(200)
            blackFogSp:setScaleX(G_VisibleSizeWidth/blackFogSp:getContentSize().width)
            blackFogSp:setScaleY(G_VisibleSizeHeight/blackFogSp:getContentSize().height)
            blackFogSp:setAnchorPoint(ccp(0.5,0.5))
            blackFogSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            self.clipLayer:addChild(blackFogSp,1)

            self.clipper=CCClippingNode:create()
            self.clipper:setContentSize(G_VisibleSize)
            self.clipper:setAnchorPoint(ccp(0,0))
            self.clipper:setPosition(0,0)
            self.clipper:setInverted(true)
            self.stencil=CCDrawNode:getAPolygon(CCSizeMake(guidCfg.clickRect.size.width-10,guidCfg.clickRect.size.height-10),1,1)
            self.stencil:setAnchorPoint(ccp(0.5,0.5))
            self.stencil:setPosition(ccp(guidCfg.clickRect:getMinX()+6,guidCfg.clickRect:getMinY()+5))
            -- self.stencil:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            self.clipper:setStencil(self.stencil) --遮罩
            self.clipper:addChild(self.clipLayer)
            self.bgLayer:addChild(self.clipper,2)
            self.clipper:setVisible(false)

    else

        if self.clipper~=nil then
                self.clipper:removeFromParentAndCleanup(true)
                self.clipper=nil
        end
        if self.quan ~= nil then
            self.quan:removeFromParentAndCleanup(true)
            self.quan = nil
        end
        if self.quan_out ~= nil then
            self.quan_out:removeFromParentAndCleanup(true)
            self.quan_out = nil
        end
        if self.blackFogSp then
            self.blackFogSp:setVisible(true)
        end
        self.selectSp:setVisible(false)
         -- 添加黑色迷雾效果
        
    end
    
    if guidCfg.hasPanle==true then --新手引导面板
           self:showPanle()
           self.panle=tolua.cast(self.panle,"CCNode")
           self.panle:setVisible(true)
    else
           if self.panle~=nil then
                self.panle=tolua.cast(self.panle,"CCNode")
                self.panle:setVisible(false)
           end
           if self.arrow~=nil then
                self.arrow=tolua.cast(self.arrow,"CCNode")
                self.arrow:setVisible(false)
           end
    end

end
function littleHelperGuide:toNextStep(nextId,homeBuild)
    self.isGuiding=true
    if self.bgLayer~=nil then
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end

    if self.clipper then
        self.clipper:removeFromParentAndCleanup(true)
        self.clipper=nil
    end

     
    if nextId~=nil then
        self.curStep=nextId
    else
    	self.curStep=littleHelperCfg[self.curStep].toStepId
    end
    
    if self.curStep==nil then
    	self:endNewGuid()

    	do return end
    end

    local function doNext()
        if portScene.clayer ~= nil and portScene.clayer:isVisible() == true and portScene.isMoved==true then
           portScene:checkBound()
           portScene.isMoved=false
        end
        if self.curStep == 9 or self.curStep == 11 or self.curStep == 24 then
            mainUI:openAllBtnSwitch()
        end
        self:showGuid()
    end
    local skinVersion = G_getSkinVersion()
    local doMoveToZao = false -- 是否需要手动移动到造船厂
    local doMoveToTech = false -- 是否需要移动到科研中心
    if skinVersion == 1 and (self.curStep == 3 or self.curStep == 13) then
       doMoveToZao = true
    end

    if (self.curStep == 7 or self.curStep == 21) then
        doMoveToTech = true
    end

    if self.curStep == 5 or self.curStep == 44 or self.curStep == 40 or doMoveToTech == true or doMoveToZao == true then -- 定位到对应建筑所在的区域
        littleHelperGuide:setHide()
        local moveX = -1465 -- 默认是self.curStep == 5的区域
        local moveY
        if G_isIphone5()==true then
            moveY = -415
        elseif G_isIphoneX()==true then
            moveY = -295
        else
            moveY = -505
        end
        
        if doMoveToZao == true then -- 造船厂
           print("新ui单独处理造船厂")
           moveX = -400
           moveY = moveY + 100
        end

        if doMoveToTech == true then -- 科研中心
            moveX = -230
            moveY = moveY - 50
        end

        if self.curStep == 40 then -- 军团
            moveX = -220
            moveY = moveY - 50
        end

        if self.curStep == 44 then -- 火线补给建筑
            moveX = -120
            moveY = moveY + 40
        end

        local moveTo = CCMoveTo:create(0.8, ccp(moveX,moveY))
        local fun = CCCallFunc:create(doNext)
        local seq = CCSequence:createWithTwoActions(moveTo,fun)
        if portScene.clayer ~= nil then
            portScene.clayer:runAction(seq)
            if self.panle ~= nil then
                self.panle:setVisible(false) --对话框
            end
        else
            doNext()
        end
    elseif homeBuild and portScene.clayer ~= nil then
        local endPos = ccp(0,-470)
        if G_isIphoneX()==true then
           endPos = ccp(0,-350)
        elseif G_isIphone5() == true then
            endPos = ccp(0,-470)
        elseif homeBuild == 1 then
            endPos = ccp(0,-646)   
        end
        portScene.clayer:setPosition(endPos)
        portScene.sceneSp:setPosition(ccp(0,0))
        portScene.sceneSp:setScale(portScene.minScale)
        portScene:checkBound()

        if (portScene.clayer:getPositionX()~=endPos.x or portScene.clayer:getPositionY()~=endPos.y) then
            littleHelperGuide:setHide()
            local moveTo = CCMoveTo:create(0.5,endPos)
            local fun = CCCallFunc:create(doNext)
            local seq = CCSequence:createWithTwoActions(moveTo,fun)
            portScene.clayer:runAction(seq)
            if self.panle ~= nil then
                self.panle:setVisible(false) --对话框
            end
        else
            doNext()
        end
    else
        doNext()
    end

    
end

function littleHelperGuide:setHide()
    if self.panle ~= nil then
        self.panle:setVisible(false) --对话框
    end
    
    if self.arrow ~= nil then -- 指示箭头
        self.arrow:setVisible(false)
    end

    if self.selectSp ~= nil then
        self.selectSp:setVisible(false) -- 操作区域指示框
    end
    if self.quan ~= nil then
        self.quan:setVisible(false)
    end
    if self.quan_out ~= nil then
        self.quan_out:setVisible(false)
    end

    if self.lableSP~=nil then
        self.lableSP:setVisible(false)
    end
end

function littleHelperGuide:showPanle()
    
    local guidCfg=self:getCfgByStep(self.curStep)
    if self.panle==nil then
         self.panle=CCNode:create()
         -- if platCfg.platCfgChangeGuideUI[G_curPlatName()] then
         --    self.gn=CCSprite:create("boatImage/guide/guide.png") --姑娘
         -- else
            -- self.gn=CCSprite:createWithSpriteFrameName("GuideCharacter.png") --姑娘
         -- end
         self.gn=CCSprite:create("boatImage/guide/guide.png") --姑娘
         self.gn:setAnchorPoint(ccp(0,0))
         self.gn:setPosition(ccp(30,120))
         self.panle:addChild(self.gn,2)
         
         local rect = CCRect(0, 0, 50, 50);
         local capInSet = CCRect(20, 20, 10, 10);
         local function cellClick(hd,fn,idx)

         end
         self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",capInSet,cellClick)--对话背景
         self.headerSprie:setContentSize(CCSizeMake(G_VisibleSize.width-20,120))
         self.headerSprie:ignoreAnchorPointForPosition(false);
         self.headerSprie:setAnchorPoint(ccp(0,0));
         self.headerSprie:setTouchPriority(0)
         -- self.headerSprie:setPosition(ccp(30,self.panle:getContentSize().height/2));
         self.panle:addChild(self.headerSprie,1)


         
         
         ----以下面板上的倒三角----
         self.dArrowSp=CCSprite:createWithSpriteFrameName("DownArow1.png")
         local  spcArr=CCArray:create()
                   
        for kk=1,12 do
            local nameStr="DownArow"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(spcArr)
        animation:setRestoreOriginalFrame(true);
        animation:setDelayPerUnit(0.08)
        local animate=CCAnimate:create(animation)
        local repeatForever=CCRepeatForever:create(animate)
        self.dArrowSp:runAction(repeatForever)
        self.dArrowSp:setAnchorPoint(ccp(1,0))
        self.dArrowSp:setPosition(ccp(self.headerSprie:getContentSize().width,2))
        self.panle:addChild(self.dArrowSp,2)
         ----以上面板上的倒三角----
         self.bgLayer:addChild(self.panle,4)
    end

    if self.guidLabel then
        self.guidLabel:removeFromParentAndCleanup(true)
        self.guidLabel=nil
    end
    
    if  self.lableSP==nil then
        local function lableClick( ... )
        
        end
         self.lableSP =LuaCCScale9Sprite:createWithSpriteFrameName("guideHelper_select.png",CCRect(43, 43, 1, 1),lableClick)--对话背景
         self.lableSP:ignoreAnchorPointForPosition(false);
         self.lableSP:setAnchorPoint(ccp(0,0));
         self.lableSP:setTouchPriority(0)
         self.bgLayer:addChild(self.lableSP,5)
         self.lableSP:setVisible(false)
    end
    local lbSize=G_getLS(25,18)
    if guidCfg.showGirl and guidCfg.showGirl==true then
         self.guidLabel=GetTTFLabelWrap("",lbSize,CCSize(G_VisibleSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
         self.guidLabel:setAnchorPoint(ccp(0,0.5))
         self.guidLabel:setPosition(ccp(10,self.headerSprie:getContentSize().height/2))
         self.headerSprie:addChild(self.guidLabel) --添加文本框
    else
        local tempLb=GetTTFLabel("",lbSize)
        if self.curStep then
            tempLb:setString(getlocal("littleHelper_guide_tip_"..self.curStep))
        end
        -- if G_getLS(1,0)==0 then
            self.guidLabel=GetTTFLabelWrap("",lbSize,CCSize(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        -- else
        --     self.guidLabel=GetTTFLabel("",lbSize)
        -- end
        self.guidLabel:setAnchorPoint(ccp(0,0))
        self.guidLabel:setPosition(ccp(20,20))

        self.lableSP:addChild(self.guidLabel) --添加文本框
    end
    if self.dArrowSp~=nil then
        self.dArrowSp=tolua.cast(self.dArrowSp,"CCNode")
        self.dArrowSp:setVisible(false)
    end
    if self.arrow==nil then --箭头
            self.arrow=CCSprite:createWithSpriteFrameName("guideHelperArrow.png")
            self.arrow:setAnchorPoint(ccp(0.5,0.5))
            self.arrow:setScale(0.7)
            self.bgLayer:addChild(self.arrow,5)
    end
    if self.arrow~=nil then --箭头
        self.arrow:setPosition(guidCfg.arrowPos)
    end

    if guidCfg.hasCloseBtn==true then --面板上的关闭按钮
        -- self.closeBtn:setVisible(true)
    else
        -- self.closeBtn:setVisible(false)
    end
    self.guidLabel:setString(getlocal("littleHelper_guide_tip_"..self.curStep))

    if self.lableSP~=nil then
        self.lableSP:setContentSize(CCSizeMake(self.guidLabel:getContentSize().width+40,self.guidLabel:getContentSize().height+40))
    end
    if guidCfg.panleAnchor then
        self.lableSP:setAnchorPoint(guidCfg.panleAnchor)
        local posX = guidCfg.panlePos.x
        local posY = guidCfg.panlePos.y
        if G_getCurChoseLanguage()=="ar" and self.curStep==11 then
            posX = posX - 60
        end
        self.lableSP:setPosition(ccp(posX,posY))
    end
    self.panle:setPosition(guidCfg.panlePos)
    self.panle:stopAllActions()
    
    if self.headerSprie~=nil then
        self.headerSprie:stopAllActions()
        self.headerSprie:setOpacity(0)
    end
    
    if self.gn~=nil then
        self.gn:stopAllActions()
        self.gn:setOpacity(0)
    end

    if self.arrow~=nil then
        self.arrow:stopAllActions()
        self.arrow:setOpacity(0)
    end
    if self.guidLabel~=nil then
        self.guidLabel:stopAllActions()
        -- if platCfg.platBeimeiNewGuide[G_curPlatName()]~=nil then
        --    self.guidLabel:setString("")
        -- end
        self.guidLabel:setOpacity(0)
        self.isTextGoing=false
        if guidCfg.showGirl~=nil and guidCfg.showGirl==true then
            self.gn=tolua.cast(self.gn,"CCNode")
            self.gn:setVisible(true)
            self.headerSprie:setVisible(true)
            self.lableSP:setVisible(false)
        else
            self.gn=tolua.cast(self.gn,"CCNode")
            self.gn:setVisible(false)
            self.headerSprie:setVisible(false)
            self.lableSP:setVisible(true)
        end
        
        if guidCfg.clickRect==nil then
            self.arrow=tolua.cast(self.arrow,"CCNode")
            self.arrow:setVisible(false)
        else
            self.arrow=tolua.cast(self.arrow,"CCNode")
            self.arrow:setVisible(true)
        end
    end
    
    if self.selectSp~=nil then
        self.selectSp:stopAllActions()
        self.selectSp:setOpacity(0)
    end

    -- if self.closeBtn~=nil and self.closeBtn:isVisible()==true then
    --     self.closeBtn:stopAllActions()
    --     self.closeBtn:setOpacity(0)
    -- end
    

    local function showP()
            if self.headerSprie~=nil then
                self.headerSprie:stopAllActions()
                local fadeIn=CCFadeIn:create(0.1)
                self.headerSprie:setOpacity(0)
                self.headerSprie:runAction(fadeIn)
                
            end
            
            if self.gn~=nil then
                 self.gn:stopAllActions()
                local fadeIn=CCFadeIn:create(0.1)
                self.gn:setOpacity(0)
                self.gn:runAction(fadeIn)
            end
            
            
            if self.dArrowSp~=nil then
                if guidCfg.clickToNext==true then
                    self.dArrowSp:setVisible(true)
                else
                    self.dArrowSp:setVisible(false)
                end
            end
            

            if self.arrow~=nil then
                self.arrow:stopAllActions()
                self.arrow:setVisible(false)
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
                        elseif guidCfg.arrowDirect==4 then  --从右往左动
                                -- aimPos=ccp(guidCfg.arrowPos.x+50,guidCfg.arrowPos.y)
                                aimPos=ccp(guidCfg.arrowPos.x-50,guidCfg.arrowPos.y)
                                self.arrow:setRotation(90)
                        elseif guidCfg.arrowDirect == 5 then -- 水平（从左往右）
                                aimPos = ccp(guidCfg.arrowPos.x + 50, guidCfg.arrowPos.y)
                                self.arrow:setRotation(-90)
                        elseif guidCfg.arrowDirect==6 then  --左上
                                aimPos=ccp(guidCfg.arrowPos.x-80/2,guidCfg.arrowPos.y+80/2)
                                self.arrow:setRotation(135)
                        end
                        if guidCfg.clickRect~=nil then
                            self.arrow:setVisible(true)
                        end
                        local mvTo=CCMoveTo:create(0.35,aimPos)
                        local mvBack=CCMoveTo:create(0.35,guidCfg.arrowPos)
                        local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
                        self.arrow:runAction(CCRepeatForever:create(seq))
                end
                local fadeIn=CCFadeIn:create(0.1)
                self.arrow:setOpacity(0)
                local  ffunc=CCCallFuncN:create(showArrowAction)
                local  fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
                self.arrow:runAction(fseq)

            end
            if self.guidLabel~=nil then
                self.guidLabel:stopAllActions()
                local function callBack()
                    self.isTextGoing=true
                end
                local fadeIn=CCFadeIn:create(0.1)
                local  ffunc=CCCallFuncN:create(callBack)
                local seq=CCSequence:createWithTwoActions(fadeIn,ffunc)
                self.guidLabel:setOpacity(0)
                self.guidLabel:runAction(seq)
            end
            
            if self.clipper ~= nil then
                self.clipper:setVisible(false)
            end

            if self.selectSp~=nil then
                local function sdHandler()
                        local fadeOut=CCTintTo:create(0.5,150,150,150)
                        local fadeIn=CCTintTo:create(0.5,255,255,255)
                        local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
                        self.selectSp:runAction(CCRepeatForever:create(seq))
                        if self.clipper ~= nil then
                            self.clipper:setVisible(true)
                            self.bgLayer:setOpacity(0)
                        end
                end
                self.selectSp:stopAllActions()
                local fadeIn=CCFadeIn:create(0.1)
                local calFunc=CCCallFuncN:create(sdHandler)
                local  fseq=CCSequence:createWithTwoActions(fadeIn,calFunc)
                self.selectSp:setOpacity(0)
                self.selectSp:runAction(fseq)

            end
            if guidCfg.clickRect~=nil then
                self.bgLayer:setNoSallowArea(guidCfg.clickRect)
            end
    end
    local  delay=CCDelayTime:create(guidCfg.delayTime==nil and 1 or guidCfg.delayTime)
    local  ffunc=CCCallFuncN:create(showP)
    local  fseq=CCSequence:createWithTwoActions(delay,ffunc)
    self.panle:runAction(fseq)
    -- showP()
    

end

function littleHelperGuide:tickShowText()
    local string=getlocal("littleHelper_guide_tip_"..self.curStep)
    if self.strIndex==nil then
      self.strIndex=1
    end
    self.strIndex=self.strIndex+1
    self.guidLabel=tolua.cast(self.guidLabel,"CCLabelTTF")
    if string and string~="" and self.guidLabel and self.guidLabel:getOpacity()~=0 then
      local lenNum=string.len(string)
      if self.strIndex>lenNum then
        self.strIndex=lenNum
      end
      --for i=1,self.strIndex do
        local subStr=string.sub(string,1,self.strIndex)
        --print("subStr",subStr)
        self.guidLabel:setString(subStr)
      --end
      if self.strIndex>=lenNum then
        self.isTextGoing=false
        self.strIndex=1
      end
    end

end
function littleHelperGuide:tick()

end
function littleHelperGuide:fastTick()

end
function littleHelperGuide:JudgeNewStageGuid()

end
function littleHelperGuide:showNewStageEndGuid()
    
end
function littleHelperGuide:isNewGuiding()
    return self.isGuiding
end
function littleHelperGuide:endNewGuid()
    base:removeFromNeedRefresh(self)
    -- G_SyncData()
    if self.clipper~=nil then
        self.clipper:removeFromParentAndCleanup(true)
        self.clipper=nil
    end
    if self.quan ~= nil then
        self.quan:removeFromParentAndCleanup(true)
        self.quan = nil
    end
    if self.quan_out ~= nil then
        self.quan_out:removeFromParentAndCleanup(true)
        self.quan_out = nil
    end
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.selectSp=nil
    self.panle=nil
    self.arrow=nil
    self.guidLabel=nil
    self.isGuiding=false
    self.headerSprie=nil
    self.gn=nil
    self.dArrowSp=nil
    self.isTextGoing=false
    self.clipper=nil
    self.clipLayer=nil
    self.tlabel = nil
    self.isAction = nil
    self.closeBtnItem=nil
    self.closeBtn=nil
    self.lableSP=nil
end

function littleHelperGuide:close()

end

function littleHelperGuide:clear()

end
