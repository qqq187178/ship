newGuidMgr={
    curStep=1, --当前小步
    curTask=1, --当前大步
    bgLayer, --透明背景层
    panle, --对话框
    arrow, --箭头
    guidLabel, --引导文字
    isGuiding=false,
    selectSp, --选中框
    closeBtn,
    dArrowSp, --倒三角箭头
    isTextGoing=false,--新手引导文字是否动画
    waitToNext,
    waitSkip,-- 等待跳过
    waitFight,-- 等待战斗结果
    doItAlready,-- 已经执行过了需要等待
    path,--配置文件的路径
    bgLayerStory,
    storySp,
    wordLayer,--文字层
    wordLbTb,--文字集合
    storyChildren,
    addImageUrl,--所有加载过的图片的URL
    path,--配置路径


    storySkipShan,
    storySkipBtn,
    storyGuidPanel,--剧情引导
    storyGuidPanelEndFun,

    addImageUrl,--所有加载过的图片的URL
    showFlag=false, --教学是否已经显示的标记
    gnPath,--人物图片

    --战斗新加
    weatherLayer,
    LightningSp,
    whiteLightSp,
    bScene,
}

function newGuidMgr:setCurTask(cTask)
    if G_isIphone5()==true or G_isIphoneX() == true then
        require "luascript/script/config/gameconfig/newGuidCfg_i5"
        self.path = "luascript/script/config/gameconfig/newGuidCfg_i5"
    else
        require "luascript/script/config/gameconfig/newGuidCfg"
        self.path = "luascript/script/config/gameconfig/newGuidCfg"
    end
    local step
    local taskStepTb={1,2,5,8,14,19,24,24,24,31}-- 步骤的开始
    step = taskStepTb[cTask+1]
    if step > 14 and step < 31 then
        local unlockChapterNum = tonumber(checkPointVoApi:getUnlockChapterNum())--已解锁关卡数
        --打关卡对应步骤
        if unlockChapterNum < 2 then
            step = 14
        end
    end
    self:setCurStep(step)
    self:showGuid()
end

function newGuidMgr:setCurStep(cStep)
    self.curStep=cStep
    local guidCfg = newGuidCfg[self.curStep]
    if guidCfg and guidCfg.portFocus ~= nil then
       portScene:focus(guidCfg.portFocus.x,guidCfg.portFocus.y)
    end
end

function newGuidMgr:getGuidCfg()
    local oldGuidCfg = newGuidCfg[self.curStep]
    local guidCfg = G_clone(oldGuidCfg)

    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        if guidCfg.stepId==19 then -- 点击人物信息按钮
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX(),oldClickRect:getMinY()+52,oldClickRect.size.width-22,oldClickRect.size.height-52)
            guidCfg.clickRect = newClickRect

            local oldArrowPos = guidCfg.arrowPos
            local newArrowPos = CCPointMake(oldArrowPos.x-15,oldArrowPos.y+44)
            guidCfg.arrowPos = newArrowPos
        end
    elseif base.newMainUi==1 then
        if guidCfg.stepId==7 then -- 关闭按钮
        
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX()+3,oldClickRect:getMinY()+1,oldClickRect.size.width,oldClickRect.size.height)
            guidCfg.clickRect = newClickRect

            local oldArrowPos = guidCfg.arrowPos
            local newArrowPos = CCPointMake(oldArrowPos.x-15,oldArrowPos.y-8)
            guidCfg.arrowPos = newArrowPos

        elseif guidCfg.stepId==13 then -- 关闭按钮
            
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX()+3,oldClickRect:getMinY()+1,oldClickRect.size.width,oldClickRect.size.height)
            guidCfg.clickRect = newClickRect

            local oldArrowPos = guidCfg.arrowPos
            local newArrowPos = CCPointMake(oldArrowPos.x-15,oldArrowPos.y-8)
            guidCfg.arrowPos = newArrowPos

        elseif guidCfg.stepId==19 then -- 点击人物信息按钮

            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX(),oldClickRect:getMinY()+52,oldClickRect.size.width-22,oldClickRect.size.height-52)
            guidCfg.clickRect = newClickRect

            local oldArrowPos = guidCfg.arrowPos
            local newArrowPos = CCPointMake(oldArrowPos.x-15,oldArrowPos.y+44)
            guidCfg.arrowPos = newArrowPos

        elseif guidCfg.stepId==22 then -- 等待点击升级“命中”

            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX(),oldClickRect:getMinY()+12,oldClickRect.size.width,oldClickRect.size.height-3)
            guidCfg.clickRect = newClickRect

        elseif guidCfg.stepId==23 then -- 等待关闭玩家信息面板
            
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX()+3,oldClickRect:getMinY()+1,oldClickRect.size.width,oldClickRect.size.height)
            guidCfg.clickRect = newClickRect

            local oldArrowPos = guidCfg.arrowPos
            local newArrowPos = CCPointMake(oldArrowPos.x-15,oldArrowPos.y-8)
            guidCfg.arrowPos = newArrowPos
        end
    elseif base.nbSkillOpen == 1 and guidCfg.stepId==22 then -- 等待点击升级“命中”
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX() + 10,oldClickRect:getMinY()+24,oldClickRect.size.width,oldClickRect.size.height)
            guidCfg.clickRect = newClickRect
    end

    if base.raid == 1 then
        if guidCfg.stepId == 27 then--选择最大战力按钮
            local newArrowPos = ccp(guidCfg.arrowPos.x+72,guidCfg.arrowPos.y)
            guidCfg.arrowPos = newArrowPos
            
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX()+72,oldClickRect:getMinY(),oldClickRect.size.width,oldClickRect.size.height)
            guidCfg.clickRect = newClickRect

        elseif guidCfg.stepId == 28 then--选择进攻按钮
            local newArrowPos = ccp(guidCfg.arrowPos.x+20,guidCfg.arrowPos.y)
            guidCfg.arrowPos = newArrowPos
            
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX()+20,oldClickRect:getMinY(),oldClickRect.size.width,oldClickRect.size.height)
            guidCfg.clickRect = newClickRect
        end
    end

    -- 判断精英关卡（剧情战役）
    if elitePointVoApi and elitePointVoApi:getElitePointSwitch()==true then
        if guidCfg.stepId == 15 or guidCfg.stepId == 25 then
            local newArrowPos = ccp(guidCfg.arrowPos.x,guidCfg.arrowPos.y+350)
            guidCfg.arrowPos = newArrowPos
            guidCfg.arrowDirect = 1
            
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX(),oldClickRect:getMinY()-70,oldClickRect.size.width,oldClickRect.size.height)
            guidCfg.clickRect = newClickRect
        end
    end

    -- 战斗结算-2017
    if base.powerGuide2017==1 then
        if guidCfg.stepId==18 or guidCfg.stepId==30 then

            local diffY = -35
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                diffY = -75
            end

            local newArrowPos = ccp(guidCfg.arrowPos.x,guidCfg.arrowPos.y-28+diffY)
            guidCfg.arrowPos = newArrowPos
            guidCfg.arrowDirect = 1
            
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX(),oldClickRect:getMinY()-28+diffY,oldClickRect.size.width,oldClickRect.size.height)
            guidCfg.clickRect = newClickRect
        end
    end

    if base.medalSwitch == 1 then
        if guidCfg.stepId == 20 then
            guidCfg.panlePos = ccp(10,G_VisibleSizeHeight-760)
            guidCfg.arrowPos = ccp(171,G_VisibleSizeHeight-460)
            guidCfg.arrowDirect = 5
            guidCfg.clickRect = CCRectMake(320,G_VisibleSizeHeight-543,298,165)
        end
    end
    return guidCfg
end


function newGuidMgr:showGuid()
    self.isGuiding=true
    base:addNeedRefresh(self)
    print("self.curStep=",self.curStep)
    local guidCfg = self:getGuidCfg()

    if self.bgLayer==nil then

        local function tmpFunc()
            if self.curStep == nil then
                do return end
            end
            print("self.curStep",self.curStep,"clickToNext=",newGuidCfg[self.curStep].clickToNext)

            if newGuidCfg[self.curStep].clickToNext==true then --点击屏幕跳入下一步
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

                PlayEffect(audioCfg.mouseClick)
                self:toNextStep()
            else
                if self.showFlag==true then
                    self:playCircleEffect()
                end
            end
        end

        self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
        sceneGame:addChild(self.bgLayer,8)
        self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.bgLayer:setTouchPriority(-320)

        if self.curStep == 1 then
            if base.newGuidStorySwitch == 1 then
                self:showStoryNew()
            else
                self:showStory()
            end
        end
    end
    
    self.bgLayer:setOpacity(0)
    
    if self.selectSp~=nil then
        self.selectSp:setVisible(false)
    end
    if self.circleSp then
        self.circleSp:setVisible(false)
    end
    if self.shadeLayer~=nil then
        self.shadeLayer:setVisible(false)
    end
    if self.clipLayer~=nil then
        self.clipLayer:setVisible(false)
    end
    self.showFlag=false

    if guidCfg.clickRect~=nil then
        self.bgLayer:setNoSallowArea(guidCfg.clickRect) -- 设置可点击区域，响应点击事件区域
        self:showSelectSp() --显示引导选择框
    else
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end

    if guidCfg.hasPanle==true then --新手引导面板
           self:showPanle()
           self.panle=tolua.cast(self.panle,"CCNode")
           self.panle:setVisible(true)
    else
        if self.panle ~= nil then
            self.panle:stopAllActions()
            self.panle:setVisible(false) --对话框
        end
    end

    -- 指示箭头
    if self.arrow==nil then --箭头
        self.arrow=CCSprite:createWithSpriteFrameName("guidArrow.png")
        self.arrow:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(self.arrow,5)
    else
        self.arrow:stopAllActions()
    end

    if guidCfg.arrowPos==nil then
        self.arrow=tolua.cast(self.arrow,"CCNode")
        self.arrow:setVisible(false)
    else
        self.arrow=tolua.cast(self.arrow,"CCNode")
        self.arrow:setVisible(true)
        self.arrow:setOpacity(0)
    end


    if self.arrow~=nil and guidCfg.arrowPos~=nil then
        self.arrow:setPosition(guidCfg.arrowPos)
        if guidCfg.arrowDirect==1 then  --下
                self.arrow:setRotation(0)
        elseif guidCfg.arrowDirect==2 then  --上
                self.arrow:setRotation(180)
        elseif guidCfg.arrowDirect==3 then  --右上
                self.arrow:setRotation(-135)
        elseif guidCfg.arrowDirect==4 then  --从右往左动
                self.arrow:setRotation(90)
        elseif guidCfg.arrowDirect == 5 then -- 水平（从左往右）
                self.arrow:setRotation(-90)
        elseif guidCfg.arrowDirect==6 then  --左上
                self.arrow:setRotation(135)
        end

        local function showArrowAction()
                local aimPos
                if guidCfg.arrowDirect==1 then  --下
                        aimPos=ccp(guidCfg.arrowPos.x,guidCfg.arrowPos.y-100/2)
                elseif guidCfg.arrowDirect==2 then  --上
                        aimPos=ccp(guidCfg.arrowPos.x,guidCfg.arrowPos.y+100/2)
                elseif guidCfg.arrowDirect==3 then  --右上
                        aimPos=ccp(guidCfg.arrowPos.x+80/2,guidCfg.arrowPos.y+80/2)
                elseif guidCfg.arrowDirect==4 then  --从右往左动
                        aimPos=ccp(guidCfg.arrowPos.x-50,guidCfg.arrowPos.y)
                elseif guidCfg.arrowDirect == 5 then -- 水平（从左往右）
                        aimPos = ccp(guidCfg.arrowPos.x + 50, guidCfg.arrowPos.y)
                elseif guidCfg.arrowDirect==6 then  --左上
                        aimPos=ccp(guidCfg.arrowPos.x-80/2,guidCfg.arrowPos.y+80/2)
                end
                local mvTo=CCMoveTo:create(0.35,aimPos)
                local mvBack=CCMoveTo:create(0.35,guidCfg.arrowPos)
                local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
                self.arrow:runAction(CCRepeatForever:create(seq))
        end
        local fadeIn=CCFadeIn:create(0.1)
        local  ffunc=CCCallFuncN:create(showArrowAction)
        local  fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
        self.arrow:runAction(fseq)
    end
end

--theId 第几关
function newGuidMgr:allFight(theId)
    if self.waitFight == true or self.waitSkip == true then
        do
           return
        end
    end
    print("设置战力最大~~~")
    self.waitFight = true

    local type = 3
    local maxTb,heroTb=tankVoApi:getBestTanks(type)
    for k,v in pairs(maxTb) do

        local tnum = v[2]
        if self.curStep == 2 or self.curStep == 5 or self.curStep == 15 then
          tnum = 1
        end
        tankVoApi:setTanksByType(type,k,v[1],tnum)--type,id,tid,num
    end

    for k,v in pairs(heroTb) do
        heroVoApi:setTroopsByPos(k,v,type)
    end

    local tab=tankVoApi:getTanksTbByType(3)
    local retTb={}
    for kk=1,6 do
        if tab[kk]~=nil then
            retTb[kk]=tab[kk] 
        else
            retTb[kk]={}
        end
    end

    local t1={}
    local hTb=nil
    if heroVoApi:isHaveTroops() then
        hTb = heroVoApi:getMachiningHeroList(retTb)
    end
    t1={defender=theId,fleetinfo=retTb,hero=hTb}
    if newGuidMgr:isNewGuiding()==true then
        t1.isTutorial=1
    end

    local function serverResponse(fn,data)
        G_cancleLoginLoading()
        local cresult,retTb=base:checkServerData(data)
        self.waitFight = nil
        if cresult==true and self.waitSkip == nil then
                battleScene:initData(retTb)
                if newGuidMgr:isNewGuiding()==true then
                    print("新手引导：点击关卡图标后获取最大战力战斗结果")
                    newGuidMgr:toNextStep()
                end    
        end
    end
    G_showLoginLoading()
    socketHelper:startBattleForNPC(t1,serverResponse)-- 开始战斗 
end

function newGuidMgr:toNextStep(nextId,data)
    print("新手引导下一步~~~~~~")
    self:stopSound()
    -- 只要执行到下一步就不再等待
    self.waitToNext = false

    if self.bgLayer~=nil then
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end

    print("zhiqian=",self.curStep,nextId,playerVoApi:getTutorial())

    if nextId ~= nil then
        if nextId == self.curStep then
            do
              return
            end
        end
        self.curStep = nextId
    else
        local lastStep = self.curStep
        self.curStep=newGuidCfg[self.curStep].toStepId
    end
    
    if self.curStep == 55 and playerVoApi:getTutorial()==9 then -- 新手引导执行完成
        print("新手引导执行完成!!!!!!!")
        G_movgaTrackCompletedTutorialEvent()
        statisticsHelper:tutorial(55,31)
        self:endNewGuid()
        if (G_curPlatName()=="9005002" and G_Version>=12) or G_curPlatName()=="9005047" then
        else
            local tmpTb={}
            tmpTb["action"]="newPlayerGuidEnd"
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
        end
        do
            return
        end
    -- elseif self.curStep==32 then--模拟战斗不要了
    --     print("endTs: ", base.serverTime)

    --     local t1={[1]={"a10035",500},[2]={"a10005",500},[3]={"a10005",500},[4]={"a10015",500},[5]={"a10015",500},[6]={"a10025",500}}
    --     local t2={[1]={"a10082",1000},[2]={"a10093",1000},[3]={"a10123",1000},[4]={"a10053",1000},[5]={"a10113",1000},[6]={"a10063",1000}}
    --     local data={data={report={p={{getlocal("mysticalFleet"),60,1,1000},{playerVoApi:getPlayerName(),80,0,1000}},d={{"278438-981","278438-992","278438-988","0","0","278438-983"},{"1744302-0","2325736-103","2325736-103","3953752-0-1","1976876-0","5814340-0-1"},{"65962-976","57359-990","57359-986"},{"2831390-0","2831390-0"}},t={t1,t2}}}}
    --     battleScene:initData(data)
    elseif self.curStep==2 then
        battleScene:close()
        if self.battleBg then
            self.battleBg:removeFromParentAndCleanup(true)
            self.battleBg = nil
        end
    end
    

    
    statisticsHelper:tutorial(self.curStep,self.curStep-1)
    self:showGuid()

    if self.curStep == 2 or self.curStep == 5 or self.curStep == 8 then
        local delayTime = 0.5
        if self.curStep == 5 then
            delayTime = 0.1
        end
        local guidCfg=newGuidCfg[self.curStep]
        local moveTo = CCMoveTo:create(delayTime, ccp(guidCfg.portFocus.x,guidCfg.portFocus.y))
        local function doNext()
            local cStep=self.curStep
            if cStep == 2 or cStep == 5 or cStep == 8 then
                portScene:checkBound()
            end
        end
        local fun = CCCallFunc:create(doNext)
        local seq = CCSequence:createWithTwoActions(moveTo,fun)
        if portScene.clayer ~= nil then
            portScene.clayer:runAction(seq)
        end
    end
end

function newGuidMgr:showPanle()
    
    local guidCfg=newGuidCfg[self.curStep]
    if self.panle==nil then
        self.panle=CCNode:create()

        self.gn=CCSprite:create("public/optimize/storyGuidWoman.png") --姑娘
        self.gn:setAnchorPoint(ccp(0,0))

        local contentHeight = 100
        if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
        contentHeight = 130
        elseif G_getCurChoseLanguage()=="ru"  then
        contentHeight = 150
        end

        self.gn:setPosition(ccp(30,contentHeight-10))
        self.panle:addChild(self.gn,1)

        local function cellClick(hd,fn,idx)

        end
        self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("guidPanel.png",CCRect(70, 46, 1, 1),cellClick)--对话背景

        self.headerSprie:setContentSize(CCSizeMake(G_VisibleSize.width-20,contentHeight))
        self.headerSprie:ignoreAnchorPointForPosition(false);
        self.headerSprie:setAnchorPoint(ccp(0,0));
        self.headerSprie:setTouchPriority(0)

        self.panle:addChild(self.headerSprie,2)
        self.guidLabel=GetTTFLabelWrap("",22,CCSize(G_VisibleSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        self.guidLabel:setAnchorPoint(ccp(0,0.5))
        self.guidLabel:setPosition(ccp(20,self.headerSprie:getContentSize().height/2))
        self.headerSprie:addChild(self.guidLabel) --添加文本框
         
         ----以下面板上的倒三角----
        self.dArrowSp=CCSprite:createWithSpriteFrameName("DownArow1.png")
        self.dArrowSp:setAnchorPoint(ccp(1,0))
        self.dArrowSp:setPosition(ccp(self.headerSprie:getContentSize().width,2))
        self.panle:addChild(self.dArrowSp,3)
        local  spcArr=CCArray:create()    
        for kk=1,12 do
            local nameStr="DownArow"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                spcArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(spcArr)
        animation:setRestoreOriginalFrame(true);
        animation:setDelayPerUnit(0.08)
        local animate=CCAnimate:create(animation)
        local repeatForever=CCRepeatForever:create(animate)
        self.dArrowSp:runAction(repeatForever)
         ----以上面板上的倒三角----
        local function closeBtnHandler()
             --退出新手引导操作
             guidCfg=newGuidCfg[self.curStep]
             if  guidCfg.hasCloseBtn~=true then
                do
                    return
                end
             end
             print("点击跳过按钮~~~")
             self.waitSkip = true

             local function callBack()
                local function skipServerHandler(fn,data)
                    self:stopSound()
                    self.waitSkip = nil
                    if base:checkServerData(data)==true then
                        if portScene.clayer~=nil then
                            if sceneController.curIndex==0 then
                                portScene:setShow()
                            elseif sceneController.curIndex==1 then
                                mainLandScene:setShow()
                            elseif sceneController.curIndex==2 then
                                worldScene:setShow()
                            end
                            mainUI:setShow()
                        
                        end
                        for k,v in pairs(base.commonDialogOpened_WeakTb) do
                            v:close()
                        end
                        storyScene:close() 
                        self.curStep=31
                        playerVoApi:setTutorial(9)
                        self:showGuid()
                        statisticsHelper:tutorial(31,self.curStep)
                    end
                 end
                 socketHelper:skipNewGuid(skipServerHandler)
             end

             local function cancleCallBack()
                 self.waitSkip = nil
             end
             PlayEffect(audioCfg.mouseClick)   
             smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("guide_skip_prompt"),nil,100,nil,nil,cancleCallBack)
        end
        local closeBtnItem = GetButtonItem("guidBtn.png","guidBtn_down.png","guidBtn_down.png",closeBtnHandler)
        closeBtnItem:setAnchorPoint(ccp(1,0))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setPosition(self.headerSprie:getContentSize().width-30,self.headerSprie:getContentSize().height-6)
        self.closeBtn:setTouchPriority(-321)
        self.headerSprie:addChild(self.closeBtn)

        self.bgLayer:addChild(self.panle,4)
    end

    if self.dArrowSp~=nil then
        self.dArrowSp=tolua.cast(self.dArrowSp,"CCNode")
        if guidCfg.clickToNext==true then
            self.dArrowSp:setVisible(true)
            self.dArrowSp:setOpacity(0)
        else
            self.dArrowSp:setVisible(false)
        end
    end
    

    -- 旧版关闭按钮
    if guidCfg.hasCloseBtn==true then --面板上的关闭按钮
        self.closeBtn:setVisible(true)
        self.closeBtn:stopAllActions()
        self.closeBtn:setOpacity(0)
    else
        self.closeBtn:setVisible(false)
    end

    
    if self.headerSprie~=nil then
        self.headerSprie:stopAllActions()
        self.headerSprie:setOpacity(0)
    end
    
    if self.gn~=nil then
        self.gn:stopAllActions()
        if guidCfg.showGirl~=nil and guidCfg.showGirl==false then
            self.gn=tolua.cast(self.gn,"CCNode")
            self.gn:setVisible(false)
        else
            self.gn=tolua.cast(self.gn,"CCNode")
            self.gn:setVisible(true)
            self.gn:setOpacity(0)
        end
    end

    if self.guidLabel~=nil then
        self.guidLabel:setString(getlocal("newguide_tip_"..self.curStep))
        self.guidLabel:stopAllActions()
        self.guidLabel:setOpacity(0)
        self.isTextGoing=false
    end
    
    self.panle:setPosition(guidCfg.panlePos)
    self.panle:stopAllActions()

    local function showP()

        -- 需要点击屏幕执行下一步时等待6秒自动跳转
        if newGuidCfg[self.curStep].clickToNext==true and self.curStep~=1 then
           local delay = CCDelayTime:create(6)
           local function clickTmpFun()
               if self.waitToNext == true then
                    self.bgLayer:stopAllActions()
                    self:toNextStep()
               end
           end
           local nextFun = CCCallFuncN:create(clickTmpFun)
           local seq = CCSequence:createWithTwoActions(delay,nextFun)
           self.waitToNext = true
           self.bgLayer:runAction(seq)
        end

        if self.headerSprie~=nil then
            local fadeIn=CCFadeIn:create(0.1)
            self.headerSprie:runAction(fadeIn)
        end
        
        if self.gn~=nil and (guidCfg.showGirl==nil or guidCfg.showGirl==true)then
            local fadeIn=CCFadeIn:create(0.1)
            self.gn:runAction(fadeIn)
        end
        
        if self.dArrowSp~=nil and guidCfg.clickToNext==true then
            local fadeIn=CCFadeIn:create(0.1)
            self.dArrowSp:runAction(fadeIn)
        end

        if self.guidLabel~=nil then
            local function callBack()
                self.isTextGoing=true
            end
            local fadeIn=CCFadeIn:create(0.1)
            local  ffunc=CCCallFuncN:create(callBack)
            local seq=CCSequence:createWithTwoActions(fadeIn,ffunc)
            self.guidLabel:runAction(seq)
        end

        if self.closeBtn~=nil and self.closeBtn:isVisible()==true then
            local fadeIn=CCFadeIn:create(0.1)
            self.closeBtn:runAction(fadeIn)
        end

        -- if guidCfg.clickRect~=nil then
        --     self.bgLayer:setNoSallowArea(guidCfg.clickRect)
        -- end
    end
    local delay=CCDelayTime:create(guidCfg.delayTime==nil and 0.1 or guidCfg.delayTime)
    local  ffunc=CCCallFuncN:create(showP)
    local  fseq=CCSequence:createWithTwoActions(delay,ffunc)
    self.panle:runAction(fseq)
end

function newGuidMgr:playSound(storyStep)
    self:stopSound()
    if G_curPlatName()=="9005001" or G_curPlatName()=="9005002"  or G_curPlatName()=="9005047"  then
        local language=G_getCurChoseLanguage()
        if language and (language == "de" or language == "en" or language == "fr" or language == "nl") then
            -- local audioUrl = "audio/newGuid3/"..language.."/newguide3_tip_"..self.curStep..".mp3"
            local audioUrl = "audio/newGuid3/"..language.."/newguide3_story"..storyStep..".mp3"
            self.soundID = PlayEffect(audioUrl)
        end
    end
end
function newGuidMgr:stopSound()
    if self.soundID~=nil then
        SimpleAudioEngine:sharedEngine():stopEffect(self.soundID)
    end
end

function newGuidMgr:showSelectSp(callBack)
    if self.bgLayer==nil then
        do return end
    end
    local guidCfg = self:getGuidCfg()
    self:displayGuild()
    if self.selectSp==nil then
        local function clickAreaHandler()
        end
        self.selectSp=LuaCCSprite:createWithSpriteFrameName("guidExternal.png",clickAreaHandler)
        local scale=self:getSelectSpScale()
        self.selectSp:setScale(scale)
        self.selectSp:setAnchorPoint(ccp(0.5,0.5))
        local internalSp=CCSprite:createWithSpriteFrameName("guidInternal.png")
        internalSp:setPosition(getCenterPoint(self.selectSp))
        internalSp:setTag(1001)
        self.selectSp:addChild(internalSp)

        self.selectSp:setTouchPriority(-1)
        self.selectSp:setIsSallow(false)
        self.bgLayer:addChild(self.selectSp,4)
        self.selectSp:setVisible(false)

        local shadeLayer=CCClippingNode:create() --遮罩层
        shadeLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        shadeLayer:setAnchorPoint(ccp(0.5,0.5))
        shadeLayer:setInverted(true)
        shadeLayer:setPosition(G_VisibleSize.width/2,G_VisibleSize.height/2)
        shadeLayer:setVisible(false)

        local back=CCLayerColor:create(ccc4(0,0,0,125))
        back:setTag(1)
        shadeLayer:addChild(back)
        local circleSp=CCSprite:createWithSpriteFrameName("guidShade.png")
        circleSp:setScale(scale)
        shadeLayer:setStencil(circleSp)
        self.bgLayer:addChild(shadeLayer,3)

        local clipLayer=CCClippingNode:create() --裁切层
        clipLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        clipLayer:setAnchorPoint(ccp(0.5,0.5))
        clipLayer:setPosition(G_VisibleSize.width/2,G_VisibleSize.height/2)
        clipLayer:setVisible(false)

        local stencil=CCSprite:createWithSpriteFrameName("guidShade.png")
        stencil:setOpacity(0)
        stencil:setScale(scale)
        clipLayer:setStencil(stencil)

        local shadeSp=CCSprite:createWithSpriteFrameName("guidShade_big.png")
        shadeSp:setOpacity(125)
        shadeSp:setScale(scale)
        shadeSp:setPosition(getCenterPoint(clipLayer))
        clipLayer:addChild(shadeSp)

        self.bgLayer:addChild(clipLayer,2)

        self.shadeLayer=shadeLayer
        self.clipLayer=clipLayer
        self.circleSp=circleSp
        self.shadeSp=shadeSp
        self.stencil=stencil
    end     
    if self.selectSp~=nil then
        if guidCfg.clickRect~=nil then --添加点击区域图标
            self.selectSp:setVisible(true)
            if self.shadeLayer then
                self.shadeLayer:setVisible(true)
                local blackBg = tolua.cast(self.shadeLayer:getChildByTag(1),"CCLayerColor")
                if guidCfg.hideBlockBg and guidCfg.hideBlockBg == true then
                    blackBg:setOpacity(0)
                else
                    blackBg:setOpacity(125)
                end
            end
            if self.clipLayer then
                self.clipLayer:setVisible(true)
            end
            local sx=guidCfg.clickRect:getMinX()+guidCfg.clickRect.size.width/2
            local sy=guidCfg.clickRect:getMinY()+guidCfg.clickRect.size.height/2
            self.selectSp:setPosition(ccp(sx,sy))
            if self.circleSp and self.shadeSp and self.stencil then
                local x=self.selectSp:getPositionX()
                local y=self.selectSp:getPositionY()
                self.circleSp:setPosition(x,y)
                self.shadeSp:setPosition(x,y)
                self.stencil:setPosition(x,y)
                if guidCfg.hideBlockBg and guidCfg.hideBlockBg == true then
                    self.circleSp:setVisible(false)
                    self.shadeSp:setVisible(false)
                    self.stencil:setVisible(false)   
                end
            end
        else
            if self.shadeLayer then
                self.shadeLayer:setVisible(false)
            end
            if self.clipLayer then
                self.clipLayer:setVisible(false)
            end
            self.selectSp:setVisible(false)
        end
        local function playSelectEffect(target,angle,isScale)
            if target then
                local rotateAc=CCRotateBy:create(2,angle)
                if isScale and isScale==true then
                    local scale=self:getSelectSpScale()
                    local maxScale=1.3*scale
                    local scaleAc1=CCScaleTo:create(0.5,maxScale)
                    local scaleAc2=CCScaleTo:create(0.5,scale)
                    local scaleSeq=CCSequence:createWithTwoActions(scaleAc1,scaleAc2)
                    local effectArr=CCArray:create()
                    effectArr:addObject(rotateAc)
                    effectArr:addObject(scaleSeq)
                    local spawnAc=CCSpawn:create(effectArr)
                    target:runAction(CCRepeatForever:create(scaleSeq))
                    target:runAction(CCRepeatForever:create(rotateAc))
                else
                    target:runAction(CCRepeatForever:create(rotateAc))
                end
            end
        end

        local function realShowSelect()
            self.selectSp:setOpacity(255)
            local internalSp=tolua.cast(self.selectSp:getChildByTag(1001),"CCSprite")
            if internalSp then
                internalSp:setOpacity(255)
                playSelectEffect(internalSp,720)
            end
            playSelectEffect(self.selectSp,-360,true)
            if callBack then
                callBack()
            end
            self.showFlag=true
        end
  
        self:playCircleEffect(realShowSelect)
    end
end

function newGuidMgr:playCircleEffect(callBack)
    local function realPlay(target,callBack)
       if target then
            target:stopAllActions()
            local scale=self:getSelectSpScale()
            local maxScale=1.1*scale
            local beginScale=10*scale
            target:setScale(beginScale)
            local arr=CCArray:create()
            local scaleAc=CCScaleTo:create(0.3,scale)
            arr:addObject(scaleAc)
            local function scaleHandler()
                local scaleAc1=CCScaleTo:create(0.3,maxScale)
                local scaleAc2=CCScaleTo:create(0.3,scale)
                local scaleSeq=CCSequence:createWithTwoActions(scaleAc1,scaleAc2)
                -- target:runAction(CCRepeatForever:create(scaleSeq))
                if callBack then
                    callBack()
                end
            end
            local func=CCCallFuncN:create(scaleHandler)
            arr:addObject(func)
            local scaleSeq=CCSequence:create(arr)
            target:runAction(scaleSeq)
       end
    end
    if self.circleSp then
        realPlay(self.circleSp,callBack)
    end
    if self.shadeSp then
        self.shadeSp:setVisible(true)
        realPlay(self.shadeSp)
    end
    if self.stencil then
        realPlay(self.stencil)
    end
end

function newGuidMgr:displayGuild()
    local scale=self:getSelectSpScale()
    if self.selectSp~=nil then
        self.selectSp:setVisible(true)
        self.selectSp:stopAllActions()
        self.selectSp:setScale(scale)
        self.selectSp:setOpacity(0)
        local internalSp=tolua.cast(self.selectSp:getChildByTag(1001),"CCSprite")
        if internalSp then
            internalSp:stopAllActions()
            internalSp:setScale(1)
            internalSp:setOpacity(0)
        end
    end
    if self.circleSp then
        self.circleSp:setScale(scale)
        self.circleSp:stopAllActions()
        self.circleSp:setVisible(true)
    end
    if self.shadeSp then
        self.shadeSp:setVisible(true)
        self.shadeSp:setScale(scale)
        self.shadeSp:stopAllActions()
    end
    if self.shadeLayer~=nil then
        self.shadeLayer:setVisible(true)
    end
    if self.clipLayer~=nil then
        self.clipLayer:setVisible(true)
    end
    if self.stencil then
        self.stencil:setScale(scale)
        self.stencil:stopAllActions()
        self.stencil:setVisible(true)
    end
end

function newGuidMgr:getSelectSpScale()
    local guidCfg = self:getGuidCfg()
    if self.curStep and self.selectSp then
        if guidCfg and guidCfg.clickRect then
            local width=guidCfg.clickRect.size.width
            local height=guidCfg.clickRect.size.height
            if width<height then
                width=height
            end
            local spW=self.selectSp:getContentSize().width
            local scale=width/spW
            if scale>1.5 then
                scale=1.5
            end
            return scale
        end
    end
    return 1
end


function newGuidMgr:tick()
    if self.bScene then
        self.bScene:tick()
    end
end

function newGuidMgr:isNewGuiding()
    return self.isGuiding
end

function newGuidMgr:endNewGuid()
    base:removeFromNeedRefresh(self)
    G_getGMautoNote()
    --base.nextDay=1
    -- require "luascript/script/componet/popDialog"
    -- popDialog:createNewGuid(sceneGame,30,getlocal("newGiftTitle"))
    -- local musicSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")
    -- if musicSetting==2 then
        PlayBackGroundEffect(audioCfg.backGround)
    -- end
    self.isGuiding=false
    if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
        local tmpTb={}
        tmpTb["action"]="newGuideEnd"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    G_SyncData()
    self:clear()
    mainUI:showNewGiftsDialogAfterNewGuid(true)
end

function newGuidMgr:close()

end

function newGuidMgr:clear()
    if self.battleBg then
        self.battleBg:removeFromParentAndCleanup(true)
        self.battleBg = nil
    end
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    -- battleScene.battlePaused=false
    self.selectSp=nil
    self.panle=nil
    self.arrow=nil
    self.guidLabel=nil
    self.closeBtn=nil
    self.headerSprie=nil
    self.gn=nil
    self.dArrowSp=nil
    self.isTextGoing=false
    self.clipLayer=nil
    if self.path then
        package.loaded[self.path] = nil
        self.path = nil
    end
    self.stencil=nil
    self.shadeLayer=nil
    self.shadeSp=nil
    self.circleSp=nil
    self.showFlag=false
end

function newGuidMgr:getTaskID(cmd)
    local tb={2,4,7,11,16,20,20,20,28,31}
    local curTask=0
    for i=1,#tb do
        if self.curStep>=tb[i] then
             curTask=i
        end
    end
    print("curTaskcurTask=",curTask)
    return curTask
end

function newGuidMgr:toNextAfterOpenResourceDialog()
    if self:isNewGuiding()==true and self.curStep == 2 then
        self:toNextStep()
        return true
    end
    return false
end

--选择铁矿厂后执行下一步
function newGuidMgr:toNextAfterSelectMetal()
    if self:isNewGuiding()==true and self.curStep == 3 then
        self:toNextStep()
    end
end

--建造完铁矿厂后执行下一步
function newGuidMgr:toNextAfterBuildMetal()
    if self:isNewGuiding()==true and self.curStep == 4 then
        self:toNextStep()
    end
end

function newGuidMgr:toNextAfterSelectCommanderCenter()
    if self:isNewGuiding()==true and self.curStep == 5 then
        self:toNextStep()
    end
end

function newGuidMgr:toNextAfterUpgradeCommanderCenter()
    if self:isNewGuiding()==true and self.curStep == 6 then
        self:toNextStep()
    end
end

function newGuidMgr:toNextAfterOpenTankFactory()
    if self:isNewGuiding()==true and self.curStep == 8 then
        self:toNextStep()
    end
end

function newGuidMgr:toNextAfterAddTanks()
    if self:isNewGuiding()==true and self.curStep == 11 then
        self:toNextStep()
    end
end

function newGuidMgr:toNextAfterAddTanksSuccess()
    if self:isNewGuiding()==true and self.curStep == 12 then
        self:toNextStep()
        return true
    end
    return false
end

--判断新手引导当前步骤时是否禁止点击切换玩家信息面板页签
function newGuidMgr:checkIfForBidSelectPlayerTab()
    if self:isNewGuiding()==true and self.curStep ~= 21 then
        return true
    end
    return false
end

function newGuidMgr:toNextAfterSelectPlayerTab2()
    if self:isNewGuiding()==true and self.curStep == 21 then
        self:toNextStep()
    end
end




--判断新手引导当前步骤时是否可以点击该建筑  bid  建筑ID 
function newGuidMgr:checkIfForbidClickBuilding(bid)
    if newGuidMgr:isNewGuiding() ==true then
        if self.curStep==5 and bid==1 then--新手引导升级指挥中心
            return false
        end

        if self.curStep==2 and bid==20 then-- 新手引导建造铁矿厂
            return false
        end

        if self.curStep==8 and bid==11 then--新手引导点击造船厂
            return false
        end

        return true
    end
    return false
end

--新手引导期间是否限制点击主场景中的按钮（只能点击关卡和任务）
function newGuidMgr:checkIfForBidClickMainBtns(tag)
    if newGuidMgr:isNewGuiding()==true then
        -- 新手引导（限制只能点击关卡）
        if (newGuidMgr.curStep==14 or newGuidMgr.curStep==24) and tag==11 then
                return false
        end
        if newGuidMgr.curStep==31 and tag==13 then -- 新手引导（点击任务）
                return false
        end
        return true
    end
    return false
end



function newGuidMgr:checkIfToNextWhenCloseDialog()
    if self:isNewGuiding() ==true then --新手引导关闭面板的步骤
        local closeStep = {7,13,23}
        for k,v in pairs(closeStep) do
          if v == self.curStep then
             self:toNextStep()
             break
          end
        end
    end
end

function newGuidMgr:checkIfNeedAllFight(tag)
    if self:isNewGuiding() == true then
        if self.curStep == 16 and tag == 10001 then
            print("新手引导：点击关卡1")
            self:allFight(1) -- 新手引导（第3步,第6步）
            return true
        end
        return false
    end
    return false
end

function newGuidMgr:toNextAfterSelectTanks()
    if self:isNewGuiding()==true and self.curStep == 26 then
        self:toNextStep()
    end
end

--新手引导：领取战斗奖励完成，关闭关卡ui
function newGuidMgr:checkIfEndBattle()
    if self:isNewGuiding()==true and (self.curStep == 18 or  self.curStep == 30)then
        self:toNextStep()
        return true
    end
    return false
end

--打完一关关卡是否不关闭关卡面板直接打下一关
function newGuidMgr:checkIfBattleContinue()
    --该版新手引导没有这一步
    return false
end

--点击关卡按钮后是否直接打开世界地图（不经过章节选择）
function newGuidMgr:checkIfOpenStoryMap()
    return false
end


--是否统率升级成功
function newGuidMgr:checkIfTroopUp()
    if self:isNewGuiding()==true and self.curStep == 20 then
        self.doItAlready = nil
        self:toNextStep()
        return true
    end
    return false
end

--是否技能升级成功
function newGuidMgr:checkIfSkillUp()
    if self:isNewGuiding()==true and self.curStep == 22 then
        print("新手引导：命中技能升级")
        self:toNextStep()
        return true
    end
    return false
end

--判断在新手引导期间是否可以选择最大战力
function newGuidMgr:checkIfTouchBestFight()
    if self:isNewGuiding()==true then
        if self.curStep == 27 then
            return true
        else
            return false
        end
    end
    return true
end

--判断在新手引导期间是否可以选择进攻
function newGuidMgr:checkIfTouchFight()
    if self:isNewGuiding()==true then
        if self.curStep == 28 then
            return true
        else
            return false
        end
    end
    return true
end

--新手引导是否不显示战斗结果
function newGuidMgr:checkIfForBidBattleResuil()
    if self:isNewGuiding()==true then
        if self.curStep == 32 then
            return true
        else
            return false
        end
    end
    return false
end

function newGuidMgr:checkIfForBidPlayMusic()
    if self:isNewGuiding()==true then
        if self.curStep == 1 or self.curStep == 32 then
            return true
        else
            return false
        end
    end
    return false
end

function newGuidMgr:toNextAfterDone()
    if self:isNewGuiding()==true then --新手引导
        self:toNextStep()--新手引导（点击关卡图标）
        return true
    end
    return false
end

--是否在新手引导期间显示主线任务引导
function newGuidMgr:checkIfShowMainTask()
    if self:isNewGuiding()==true then
        return false
    end
    return true
end

function newGuidMgr:checkIfCanClickMainTask()
    if self.isGuiding==true then
        return false
    end
    return true
end

--旧版剧情
function newGuidMgr:showStory()
    statisticsHelper:tutorial(0,1)
    self.storyChildren = {}
    self.addImageUrl = {}
    self.bgLayerStory=CCLayerColor:create(ccc4(0,0,0,255))--CCLayer:create()
    self.bgLayer:addChild(self.bgLayerStory,40)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)   

    self.storySp =CCSprite:create("scene/newguid_start.jpg")
    table.insert(self.addImageUrl,"scene/newguid_start.jpg")
    self.storySp:setAnchorPoint(ccp(0.5,1))
    self.storySp:setScale(1.4)
    self.storySp:setOpacity(0)
    self.storySp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight))
    self.bgLayerStory:addChild(self.storySp,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    -- 图标加粒子特效
    local addParticle = CCParticleSystemQuad:create("scene/newGuidSmoke.plist")----public/player/createRoleSmoke.plist
    addParticle:setPositionType(kCCPositionTypeFree)
    addParticle:setScaleY(1.2)
    addParticle:setPosition(ccp(G_VisibleSizeWidth/2,-10))
    addParticle:setAutoRemoveOnFinish(true) -- 自动移除
    self.bgLayerStory:addChild(addParticle,2)
    table.insert(self.storyChildren,addParticle)

    --显示第二个页面
    local function showNextScene()
        local leftHscale = 0.6 --左边的遮盖点在全屏高度的0.7位置处
        local rightHscale = 0.4 --右边的遮盖点在全屏高度的0.3位置处

        local leftPosScale = rightHscale
        local rightPosScale = leftHscale
        
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 

        local picLeft = CCSprite:create("scene/newguid_1.jpg")
        table.insert(self.addImageUrl,"scene/newguid_1.jpg")
        local picRight = CCSprite:create("scene/newguid_2.jpg")
        table.insert(self.addImageUrl,"scene/newguid_2.jpg")

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        local lbSize=28
        if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="in" then
            lbSize=22
        end
        picLeft:setAnchorPoint(ccp(0,0))
        picLeft:setPosition(ccp(G_VisibleSizeWidth,G_VisibleSizeHeight * leftPosScale))
        self.bgLayerStory:addChild(picLeft,4)
        table.insert(self.storyChildren,picLeft)
        local leftLabel = GetTTFLabelWrap(getlocal("newguide_word1"),lbSize,CCSizeMake(170,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        picLeft:addChild(leftLabel)
        leftLabel:setPosition(ccp(160,490))--480
        leftLabel:setColor(ccc3(0, 0, 0))
        table.insert(self.storyChildren,leftLabel)

        local leftMoveTo1 = CCMoveTo:create(0.3, ccp(0, G_VisibleSizeHeight * leftPosScale))
        local leftMoveTo2 = CCMoveTo:create(2.0, ccp(G_VisibleSizeWidth - picLeft:getContentSize().width, G_VisibleSizeHeight * leftPosScale))
        local seq1 = CCSequence:createWithTwoActions(leftMoveTo1,leftMoveTo2)

        
        picRight:setAnchorPoint(ccp(1,1))
        picRight:setPosition(ccp(0,G_VisibleSizeHeight * rightPosScale))
        table.insert(self.storyChildren,picRight)
        local rightLabel = GetTTFLabelWrap(getlocal("newguide_word2"),lbSize,CCSizeMake(170,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        picRight:addChild(rightLabel)
        rightLabel:setPosition(ccp(540,520))
        rightLabel:setColor(ccc3(0, 0, 0))
        table.insert(self.storyChildren,rightLabel)
        local clipper=CCClippingNode:create()
        clipper:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight*rightPosScale))
        clipper:setAnchorPoint(ccp(0,0))
        clipper:setPosition(0,0)
        local stencil=CCDrawNode:getAPolygon(G_VisibleSize,leftHscale,rightHscale)
        clipper:setStencil(stencil) --遮罩
        clipper:addChild(picRight) --被遮罩
        self.bgLayerStory:addChild(clipper,5)
        table.insert(self.storyChildren,clipper)
        local function endFun()
            self:removeAllStoryChildren()
            self:endStorys()
        end

        local function addBattle1()
            -- battleScene.battlePaused = true
            -- self.battleBg = CCLayerColor:create(ccc4(0,0,0,255))
            -- self.battleBg:setContentSize(G_VisibleSize)
            -- sceneGame:addChild(self.battleBg,4)
            self:toNextStep()
        end

        local function toShowThirdScene()
            self.bgLayerStory:setOpacity(0)
            -- battleScene.battlePaused = false
            local leftMoveTo3 = CCMoveTo:create(0.2, ccp(-picLeft:getContentSize().width, G_VisibleSizeHeight * leftPosScale))
            picLeft:runAction(leftMoveTo3)

            local endCallRight = CCCallFuncN:create(endFun)
            local rightMoveTo3 = CCMoveTo:create(0.2, ccp(G_VisibleSizeWidth + picRight:getContentSize().width, G_VisibleSizeHeight * rightPosScale))
            picRight:runAction(CCSequence:createWithTwoActions(rightMoveTo3, endCallRight)) 
        end
        local rightMoveTo1 = CCMoveTo:create(0.3, ccp(G_VisibleSizeWidth, G_VisibleSizeHeight * rightPosScale))
        local rightMoveTo2 = CCMoveTo:create(2.0, ccp(picRight:getContentSize().width, G_VisibleSizeHeight * rightPosScale))
        local delay1 = CCDelayTime:create(0.1)
        local addBattleFun1 = CCCallFuncN:create(addBattle1)
        local nextScene = CCCallFuncN:create(toShowThirdScene)
        local actionArr = CCArray:create()

        actionArr:addObject(rightMoveTo1)
        actionArr:addObject(rightMoveTo2)

        actionArr:addObject(addBattleFun1)
        actionArr:addObject(delay1)

        actionArr:addObject(nextScene)

        local seq2 = CCSequence:create(actionArr)
        
        picLeft:runAction(seq1)
        picRight:runAction(seq2)
    end

    --跳过
    local function skipFunction()
        PlayEffect(audioCfg.mouseClick)
        self:removeAllStoryChildren()
        self:endStorys()
        if self.curStep == 1 then
            self:toNextStep()
        end
    end

    local skipItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",skipFunction,nil,getlocal("newguide_skip"),25)
    local skipBtn=CCMenu:createWithItem(skipItem)
    skipBtn:setTouchPriority(-321)
    skipBtn:setPosition(G_VisibleSizeWidth - 120,60)
    self.bgLayerStory:addChild(skipBtn,6)
    
    --打字效果
    local wordStr = getlocal("newguide_wordLong")
    local arr = Split(wordStr,"/")
    local len = SizeOfTable(arr)
    local word
    local posX = 40
    local posY = 300--G_VisibleSizeHeight - 40
    local showIndex = 1
    local lbSize=30
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="in" then
        lbSize=25
    end
    if G_isArab()==true then
        posX = G_VisibleSizeWidth-40
    end
    self.wordLayer = CCLayer:create()
    self.wordLayer:setContentSize(G_VisibleSize)
    self.bgLayerStory:addChild(self.wordLayer,3)
    self.wordLbTb = {}
    local function showWord()
        word = tostring(arr[showIndex])
        local wordLb = GetTTFLabel(word,lbSize)
        self.wordLayer:addChild(wordLb)
        table.insert(self.wordLbTb, wordLb)
        if G_isArab()==true then
            wordLb:setAnchorPoint(ccp(1,1))
            if posX - wordLb:getContentSize().width < 40 then
                posY = posY-35
                posX = G_VisibleSizeWidth-40
            end
            wordLb:setPosition(ccp(posX,posY))
            posX = posX - wordLb:getContentSize().width
            if posX<40 then
                posY = posY-35
                posX = G_VisibleSizeWidth-40
            end
        else
            wordLb:setAnchorPoint(ccp(0,1))
            wordLb:setPosition(ccp(posX,posY))
            posX = posX + wordLb:getContentSize().width
            if posX > G_VisibleSizeWidth-100 then
                posY = posY - 35
                posX = 40
            end
        end
        showIndex = showIndex + 1
        if showIndex > len then
            self.wordLayer:stopAllActions()
        end
    end
    local delay = CCDelayTime:create(0.1)
    local showFun = CCCallFuncN:create(showWord)
    local seq = CCSequence:createWithTwoActions(showFun,delay)
    self.wordLayer:runAction(CCRepeatForever:create(seq))


    local function toNextScene()
        self:removeAllStoryChildren()
        showNextScene()
    end
    
    local function doFadeOut()
        if self.wordLbTb then
            for k,v in pairs(self.wordLbTb) do
                local fadeOut2=CCFadeOut:create(1)
                v:runAction(fadeOut2)
            end
        end

        local fadeOut=CCFadeOut:create(1)
        local callFunc=CCCallFuncN:create(toNextScene)
        self.storySp:runAction(CCSequence:createWithTwoActions(fadeOut,callFunc))  
    end

    local fadeOut = CCFadeIn:create(1.3)
    local scaleSmall
    if G_isIphoneX() == true then
        scaleSmall = CCScaleTo:create(0.1 * len + 0.2,1.2,1.2)
    else
        scaleSmall = CCScaleTo:create(0.1 * len + 0.2,1,1)
    end
    local fadeOutFun = CCCallFuncN:create(doFadeOut)

    local acArr=CCArray:create()
    acArr:addObject(fadeOut)
    acArr:addObject(scaleSmall)
    acArr:addObject(fadeOutFun)
    local seq=CCSequence:create(acArr)
    self.storySp:runAction(seq)

end

function newGuidMgr:removeAllStoryChildren()
    if self.storySp then
        self.storySp:stopAllActions()
        self.storySp:removeFromParentAndCleanup(true)
        self.storySp = nil
    end
    
    if self.wordLbTb then
        for k,v in pairs(self.wordLbTb) do
            if v and v.parent then
                v:stopAllActions()
            end
        end
    end

    if self.wordLayer then
        self.wordLayer:stopAllActions()
        self.wordLayer:removeAllChildrenWithCleanup(true)
        self.wordLayer:removeFromParentAndCleanup(true)
        self.wordLayer = nil
    end

    if self.storyChildren then
        for k,v in pairs(self.storyChildren) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end
        end
    end
    self.storyChildren = {}
end

function newGuidMgr:endStorys()
    if self.addImageUrl then
        for k,v in pairs(self.addImageUrl) do
            CCTextureCache:sharedTextureCache():removeTextureForKey(tostring(v))
        end
    end
    self.addImageUrl = nil

    if self.bgLayerStory then
        self.bgLayerStory:stopAllActions()
        self.bgLayerStory:removeFromParentAndCleanup(true)
        self.bgLayerStory=nil
    end
    self.storyChildren = nil
end




--新版剧情
function newGuidMgr:showStoryNew()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acTankjianianhua.plist")
    --新版战斗图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage3.plist")
    --旧版战斗图片
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/new_image_battle.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/guidStoryImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/guidStoryImage2.plist")
    statisticsHelper:tutorial(0,1)

    mainUI:setHide()
    -- local x = (G_VisibleSize.width-portScene.sceneSp:boundingBox().size.width)/2 + 500
    -- local y = (G_VisibleSize.height-portScene.sceneSp:boundingBox().size.height)/2 - 200 
    local x = 0
    local y = G_VisibleSize.height-portScene.sceneSp:boundingBox().size.height
    portScene:focus(x,y)

    self.addImageUrl = {}
    self.bgLayerStory=CCLayerColor:create(ccc4(0,0,0,180))
    self.bgLayerStory:setContentSize(G_VisibleSize)
    self.bgLayer:addChild(self.bgLayerStory,4)


    self.bgLayerStoryMask=CCLayerColor:create(ccc4(0,0,0,255))
    self.bgLayerStoryMask:setContentSize(G_VisibleSize)
    self.bgLayer:addChild(self.bgLayerStoryMask,5)
    self.bgLayerStoryMask:setVisible(false)
    
    --跳过
    local function skipFunction(...)
        PlayEffect(audioCfg.mouseClick)
        self:endStorysNew()
    end

    local skipItem=GetButtonItem("newguid3_skip_btn.png","newguid3_skip_btnDown.png","newguid3_skip_btnDown.png",skipFunction,11,nil,12)--getlocal("newguide_skip")
    local skipBtn=CCMenu:createWithItem(skipItem)
    skipBtn:setTouchPriority(-330)
    skipBtn:setPosition(G_VisibleSizeWidth - skipItem:getContentSize().width/2-5,G_VisibleSizeHeight - skipItem:getContentSize().height/2-5)
    self.bgLayer:addChild(skipBtn,6)

    self.storySkipShan = CCSprite:createWithSpriteFrameName("newguid3_skip_shan.png")
    self.storySkipShan:setAnchorPoint(ccp(0,0.5))
    self.storySkipShan:setOpacity(0)

    local clipper=CCClippingNode:create()
    local clipperSize = CCSizeMake(skipItem:getContentSize().width-8,skipItem:getContentSize().height-10)
    clipper:setContentSize(clipperSize)

    local stencil=CCDrawNode:getAPolygon(clipperSize,1,1)
    clipper:addChild(self.storySkipShan) --被遮罩
    self.storySkipShan:setPosition(ccp(-self.storySkipShan:getContentSize().width,clipperSize.height/2))
    clipper:setStencil(stencil) --遮罩
    skipItem:addChild(clipper,7)
    clipper:setPosition(ccp(4,4))


    -- local skipXing = CCSprite:createWithSpriteFrameName("newguid3_skip_xing.png")
    -- skipXing:setAnchorPoint(ccp(0.5,0.5))
    -- skipXing:setPosition(skipItem:getContentSize().width-25,15)
    -- skipItem:addChild(skipXing,8)
    -- skipXing:setOpacity(0)

    local fadeIn = CCFadeIn:create(0.2)
    local moveTo = CCMoveTo:create(1,CCPointMake(clipperSize.width + self.storySkipShan:getContentSize().width,clipperSize.height/2))
    local delay = CCDelayTime:create(2)
    -- local function xingAc()
    --     local fadeIn = CCFadeIn:create(0.2)
    --     local fadeOut = CCFadeOut:create(0.2)
    --     local fadeSeq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
    --     local repeatForever=CCRepeatForever:create(fadeSeq)
    --     skipXing:runAction(repeatForever)
    -- end

    local function moveBack()
        -- skipXing:stopAllActions()
        self.storySkipShan:setOpacity(0)
        self.storySkipShan:setPosition(-self.storySkipShan:getContentSize().width,clipperSize.height/2)
    end
    -- local xingFun = CCCallFuncN:create(xingAc)
    local backFun = CCCallFuncN:create(moveBack)
    local acArr = CCArray:create()
    acArr:addObject(fadeIn)
    acArr:addObject(moveTo)
    -- acArr:addObject(xingFun)
    acArr:addObject(delay)
    acArr:addObject(backFun)
    local seq = CCSequence:create(acArr)
    self.storySkipShan:runAction(CCRepeatForever:create(seq))

    self.storySkipBtn = skipBtn

    -- self:showScene7() -- todo ceshi 
    -- do return end
    local function nextFun()
        self:showScene2()
    end
    self:readWord(getlocal("newguide3_story1"),nextFun)
end

function newGuidMgr:readWord(wordStr,endCallBack)
    --打字效果
    local arr = Split(wordStr,"/")
    local len = SizeOfTable(arr)
    local word,wordLayer,lineSp
    local wordLbTb = {}
    local posX = 40
    local posY = G_VisibleSizeHeight/2
    local showIndex = 1
    local lbSize=30
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="in" then
        lbSize=25
    end
    if G_isArab()==true then
        posX = G_VisibleSizeWidth-40
    end


    local dArrowSp = CCSprite:createWithSpriteFrameName("DownArow1.png")
    dArrowSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayerStory:addChild(dArrowSp,5)
    dArrowSp:setPosition(ccp(0,0))
    dArrowSp:setVisible(false)

    lineSp = CCSprite:createWithSpriteFrameName("jianianhua_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setRotation(90)
    self.bgLayerStory:addChild(lineSp,4)
    lineSp:setPosition(ccp(posX,posY))

    local fadeIn = CCFadeTo:create(0.2,255)
    local fadeOut = CCFadeTo:create(0.2,0)
    local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
    lineSp:runAction(CCRepeatForever:create(seq))

    local function showWord()
        word = tostring(arr[showIndex])
        local wordLb = GetTTFLabel(word,lbSize)
        self.bgLayerStory:addChild(wordLb,6)
        table.insert(wordLbTb, wordLb)
        if G_isArab()==true then
            wordLb:setAnchorPoint(ccp(1,1))
            if posX - wordLb:getContentSize().width < 40 then
                posY = posY-35
                posX = G_VisibleSizeWidth-40
            end
            wordLb:setPosition(ccp(posX,posY))
            posX = posX - wordLb:getContentSize().width
            if showIndex < len and posX<40 then
                posY = posY-35
                posX = G_VisibleSizeWidth-40
            end
            lineSp:setPosition(ccp(posX,posY))
        else
            wordLb:setAnchorPoint(ccp(0,0.5))
            if showIndex <= len and posX + wordLb:getContentSize().width > G_VisibleSizeWidth-80 then
                posY = posY - 35
                posX = 40
            end
            wordLb:setPosition(ccp(posX,posY))
            posX = posX + wordLb:getContentSize().width
            lineSp:setPosition(ccp(posX+5,posY))
        end
        showIndex = showIndex + 1
        if showIndex > len then
            self.bgLayerStory:stopAllActions()
            lineSp:stopAllActions()
            lineSp:removeFromParentAndCleanup(true)
            lineSp = nil

            dArrowSp:setPosition(ccp(G_VisibleSizeWidth-80,posY-35))
            dArrowSp:setVisible(true)
            local  spcArr=CCArray:create()    
            for kk=1,12 do
                local nameStr="DownArow"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    spcArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(spcArr)
            animation:setRestoreOriginalFrame(true);
            animation:setDelayPerUnit(0.08)
            local animate=CCAnimate:create(animation)
            local repeatForever=CCRepeatForever:create(animate)
            dArrowSp:runAction(repeatForever)

        end
    end
    local delay = CCDelayTime:create(0.1)
    local showFun = CCCallFuncN:create(showWord)
    local seq = CCSequence:createWithTwoActions(showFun,delay)
    self.bgLayerStory:runAction(CCRepeatForever:create(seq))

    local function toNextScene()
        print("点击文字空白地")
        self.bgLayerStory:stopAllActions()
        if showIndex > len then 
            dArrowSp:stopAllActions()
            if lineSp then
                lineSp:stopAllActions()    
            end
            self.bgLayerStory:removeAllChildrenWithCleanup(true)
            wordLayer = nil
            wordLbTb = nil
            lineSp = nil
            if endCallBack then
                endCallBack()
            end
        else
            for i=showIndex,len do
                showWord()
            end
        end
    end

    wordLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),toNextScene)
    wordLayer:setContentSize(G_VisibleSize)
    wordLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(wordLayer,3)
    wordLayer:setTouchPriority(-322)
    wordLayer:setOpacity(0)
end

--显示第二个页面
function newGuidMgr:showScene2()
    self.bgLayerStory:setOpacity(255)
    portScene:setHide()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local pic = "public/optimize/newguid3_1.jpg"
    local sp = CCSprite:create(pic)
    self:pushAddImageUrl(pic)
    local shipSp = CCSprite:create("public/optimize/newguid3_1_ship.png")
    self:pushAddImageUrl("public/optimize/newguid3_1_ship.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    
    local stencilW = 616
    local stencilH = 339
    local stencilX = (G_VisibleSizeWidth - stencilW)/2

    local clipper=CCClippingNode:create()
    local clipperSize = CCSizeMake(G_VisibleSizeWidth,stencilH)
    clipper:setContentSize(clipperSize)

    clipper:addChild(sp)
    sp:setAnchorPoint(ccp(0.5,0.5))
    sp:setRotation(-180)
    sp:setPosition(G_VisibleSizeWidth+sp:getContentSize().width/2,stencilH/2)

    sp:addChild(shipSp)
    shipSp:setAnchorPoint(ccp(0.5,0))
    shipSp:setPosition(ccp(sp:getContentSize().width/2,0))

    
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(stencilW,stencilH),262/stencilH,1)
    local clipperY = G_VisibleSizeHeight - 10
    if G_isIphoneX() == true then
        clipperY = G_VisibleSizeHeight - 60
    elseif(G_isIphone5()==false)then
        clipperY = G_VisibleSizeHeight + 70
    end

    stencil:setAnchorPoint(ccp(0,0))
    stencil:setPosition(stencilX,0)
    clipper:setStencil(stencil) --遮罩
    
    
    self.bgLayerStory:addChild(clipper,4)
    clipper:setAnchorPoint(ccp(0.5,0))
    clipper:setPosition(ccp(G_VisibleSizeWidth/2,clipperY))
    clipper:setRotation(180)



    local paoPos = {{ccp(572,180),0},{ccp(410,179),-5},{ccp(210,180),-35}}
    local smokeTb = {}
    local lightTb = {}
    for i=1,3 do
        local smokeSp = CCSprite:createWithSpriteFrameName("newguid3_1_smoke_9.png")
        smokeSp:setVisible(false)


        local lightSp = CCSprite:createWithSpriteFrameName("newguid3_1_light_4.png")
        lightSp:setVisible(false)

        sp:addChild(smokeSp) --被遮罩
        sp:addChild(lightSp) --被遮罩

        smokeSp:setPosition(paoPos[i][1])
        lightSp:setPosition(paoPos[i][1])

        smokeSp:setRotation(paoPos[i][2])
        lightSp:setRotation(paoPos[i][2])

        smokeTb[i] = smokeSp
        lightTb[i] = lightSp
    end

    
    
    local fireIndex = 1
    local function startFire()
        sp:stopAllActions()
        if fireIndex == 2 then
            local moveTo = CCMoveTo:create(0.05, ccp(sp:getContentSize().width/2-60, 0))
            local moveBack = CCMoveTo:create(0.05, ccp(sp:getContentSize().width/2, 0))
            local seq = CCSequence:createWithTwoActions(moveTo,moveBack)
            shipSp:runAction(seq)
        end

        if fireIndex == 5 then
            shipSp:stopAllActions()
            for k,v in pairs(smokeTb) do
                v:stopAllActions()
            end
            for k,v in pairs(lightTb) do
                v:stopAllActions()
            end
            self:showScene2_2()
        elseif fireIndex > 3 then
            local delay = CCDelayTime:create(0.15)
            local fireFun = CCCallFuncN:create(startFire)
            local seq = CCSequence:createWithTwoActions(delay,fireFun)
            fireIndex = 5
            sp:runAction(seq)
        else
            PlayEffect(audioCfg.tankHit)
            local lightSp = lightTb[fireIndex]
            lightSp:setVisible(true)
            local lightArr=CCArray:create()    
            for kk=1,12 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_1_light_"..kk..".png")
                if frame then
                    lightArr:addObject(frame)
                end
            end
            local lightAnimation=CCAnimation:createWithSpriteFrames(lightArr)
            -- lightAnimation:setRestoreOriginalFrame(true)--动画播放结束后，是否回到初始帧
            lightAnimation:setDelayPerUnit(0.05)
            local lightAnimate=CCAnimate:create(lightAnimation)
            lightSp:runAction(lightAnimate)

            local smokeSp = smokeTb[fireIndex]
            smokeSp:setVisible(true)
            local smokeArr=CCArray:create()    
            for kk=1,12 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_1_smoke_"..kk..".png")
                if frame then
                    smokeArr:addObject(frame)
                end
            end
            local smokeAnimation=CCAnimation:createWithSpriteFrames(smokeArr)
            -- smokeAnimation:setRestoreOriginalFrame(true)--动画播放结束后，是否回到初始帧
            smokeAnimation:setDelayPerUnit(0.05)
            local smokeAnimate=CCAnimate:create(smokeAnimation)
            smokeSp:runAction(smokeAnimate)

            fireIndex = fireIndex + 1
            local delay = CCDelayTime:create(0.1)
            local fireFun = CCCallFuncN:create(startFire)
            local seq = CCSequence:createWithTwoActions(delay,fireFun)
            sp:runAction(seq)
        end
    end
    local moveTo = CCMoveTo:create(0.5,ccp(G_VisibleSizeWidth/2, stencilH/2))
    local nextFun = CCCallFuncN:create(startFire)
    local actionArr = CCArray:create()
    actionArr:addObject(moveTo)
    actionArr:addObject(nextFun)

    local seq = CCSequence:create(actionArr)
    sp:runAction(seq)
end

function newGuidMgr:showScene2_2()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local pic = "public/optimize/newguid3_2.jpg"
    self:pushAddImageUrl(pic)
    local sp = CCSprite:create(pic)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    
    local stencilW = 616
    local stencilH = 456
    local stencilX = (G_VisibleSizeWidth - stencilW)/2
    local stencilY = (G_VisibleSizeHeight/2 + 55)

    local clipper=CCClippingNode:create()
    clipper:setContentSize(G_VisibleSize)

    clipper:addChild(sp) --被遮罩
    sp:setAnchorPoint(ccp(0.5,0.5))
    sp:setPosition(ccp(-sp:getContentSize().width/2,stencilY+stencilH/2))

    local smallBombCfg = {{1.5,440,320},{0.35,304,174},{0.85,144,242},{0.55,425,199},{1.2,312,357},{0.95,467,233},{0.9,136,300},{0.55,217,225},{1.2,220,297},{0.75,554,293},{0.7,270,212}}
    local smallBombTb = {}
    local playIndex = 1--动画播放序列
    for i=1,SizeOfTable(smallBombCfg) do
        local smallBombSp
        if i == 5 or i == 7 or i == 10 then
            smallBombSp = CCSprite:createWithSpriteFrameName("newguid3_2_water_1.png")
        else
            smallBombSp = CCSprite:createWithSpriteFrameName("newguid3_2_smallBomb_1.png")
        end
        
        smallBombSp:setVisible(false)

        smallBombSp:setScale(smallBombCfg[i][1])
        sp:addChild(smallBombSp) --被遮罩

        smallBombSp:setPosition(smallBombCfg[i][2], stencilH-smallBombCfg[i][3])

        smallBombTb[i] = smallBombSp
    end

    
    local function playOneSmallBomb()
        if playIndex <= SizeOfTable(smallBombTb) then
            local smallBombSp = smallBombTb[playIndex]
            smallBombSp:setVisible(true)
            local smallBombArr=CCArray:create() 
            local framePic
            if playIndex == 5 or playIndex == 7 or playIndex == 10 then
                framePic = "newguid3_2_water_"
            else
                framePic = "newguid3_2_smallBomb_"
            end

            for kk=1,12 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(framePic..kk..".png")
                if frame then
                    smallBombArr:addObject(frame)
                end
            end
            local smallBombAnimation=CCAnimation:createWithSpriteFrames(smallBombArr)
            smallBombAnimation:setDelayPerUnit(0.05)
            local smallBombAnimate=CCAnimate:create(smallBombAnimation)
            -- local repeatForever = CCRepeatForever:create(smallBombAnimate)
            smallBombSp:runAction(smallBombAnimate)
        end
        playIndex = playIndex + 1
    end


    local function playSmallBomb()
        local playFun = CCCallFuncN:create(playOneSmallBomb)
        -- 时序：1         2          3          4           5            6           7          8          9          10
        -- 间隔     0.05S     0.1S     0.15S    0.05S      0.2S       0.05S     0.05S    0.15S     0.1S
        local acArr = CCArray:create()
        acArr:addObject(playFun)
        local timeCfg = {0.05,0.1,0.15,0.01,0.05,0.2,0.05,0.05,0.15,0.1}
        for i=1,10 do
            local delay = CCDelayTime:create(timeCfg[i])
            acArr:addObject(delay)
            acArr:addObject(playFun)
        end
        local seq = CCSequence:create(acArr)
        self.bgLayerStory:runAction(seq)
    end

    local lineTb = {}
    for i=1,2 do
        local lineSp = CCSprite:createWithSpriteFrameName("newguid3_2_line_1.png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(ccp(G_VisibleSizeWidth/2,stencilY))
        clipper:addChild(lineSp)
        lineSp:setScale(1.25)
        lineSp:setVisible(false)
        lineTb[i] = lineSp
        if i == 2 then
            lineSp:setFlipX(true)
        end
    end

    local bombSp = CCSprite:createWithSpriteFrameName("newguid3_2_bomb_1.png")
    bombSp:setAnchorPoint(ccp(0.5,0.5))
    bombSp:setPosition(ccp(G_VisibleSizeWidth/2,stencilY))
    clipper:addChild(bombSp)
    bombSp:setScale(1.25)
    bombSp:setVisible(false)

    local stencil=CCDrawNode:getAPolygon(CCSizeMake(stencilW,stencilH),1,1)
    clipper:setStencil(stencil) --遮罩
    stencil:setAnchorPoint(ccp(0,0))
    stencil:setPosition(stencilX,stencilY - stencilH/2)
    
    self.bgLayerStory:addChild(clipper,2)

    local addMask = CCSprite:createWithSpriteFrameName("guidStory_mask.png")
    self.bgLayerStory:addChild(addMask,3)
    addMask:setAnchorPoint(ccp(0.5,0.5))
    addMask:setScale(2)
    addMask:setPosition(G_VisibleSizeWidth/2,stencilY)

    local actionIndex = 1
    local function playNextAction()
        if actionIndex == 1 then
            playSmallBomb()
            for i=1,2 do
                local lineSp = lineTb[i]
                lineSp:setVisible(true)
                local lineArr=CCArray:create()    
                for kk=1,5 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_2_line_"..kk..".png")
                    if frame then
                        lineArr:addObject(frame)
                    end
                end
                local lineAnimation=CCAnimation:createWithSpriteFrames(lineArr)
                lineAnimation:setDelayPerUnit(0.05)
                local lineAnimate=CCAnimate:create(lineAnimation)
                local repeatForever=CCRepeatForever:create(lineAnimate)
                local scaleBig = CCScaleTo:create(1.2,1.5)
                local seq = CCSpawn:createWithTwoActions(repeatForever,scaleBig)
                lineSp:runAction(lineAnimate)
            end

            local scaleBig1 = CCScaleTo:create(1.25,1.45)
            local scaleBig2 = CCScaleTo:create(1,13)
            local acArr = CCArray:create()
            acArr:addObject(scaleBig1)
            acArr:addObject(scaleBig2)
            local seq = CCSequence:create(acArr)
            actionIndex = actionIndex + 1
            sp:runAction(seq)
        elseif actionIndex == 2 then
            bombSp:setVisible(true)
            PlayEffect(audioCfg.battle_death)
            local bombArr=CCArray:create()    
            for kk=1,10 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_2_bomb_"..kk..".png")
                bombArr:addObject(frame)
            end
            local bombAnimation=CCAnimation:createWithSpriteFrames(bombArr)
            bombAnimation:setDelayPerUnit(0.05)
            local bombAnimate=CCAnimate:create(bombAnimation)
            local nextFun = CCCallFuncN:create(playNextAction)
            local seq = CCSequence:createWithTwoActions(bombAnimate,nextFun)
            actionIndex = actionIndex + 1
            bombSp:runAction(seq)
        else
            sp:stopAllActions()
            self.bgLayerStory:stopAllActions()
            if lineTb then
                for k,v in pairs(lineTb) do
                    v:stopAllActions()
                    v:removeFromParentAndCleanup(true)
                    v = nil
                end
                lineTb = nil
            end

            bombSp:stopAllActions()

            for k,v in pairs(smallBombTb) do
                v:stopAllActions()
                v:removeFromParentAndCleanup(true)
                v = nil
            end
            smallBombTb=nil
            self:showScene2_3()
        end
    end
    local moveTo = CCMoveTo:create(0.5, ccp(G_VisibleSizeWidth/2, stencilY))
    local nextFun = CCCallFuncN:create(playNextAction)
    local delay = CCDelayTime:create(1.85)
    local actionArr = CCArray:create()
    actionArr:addObject(moveTo)
    actionArr:addObject(nextFun)
    actionArr:addObject(delay)
    actionArr:addObject(nextFun)

    local seq = CCSequence:create(actionArr)
    sp:runAction(seq)
end

function newGuidMgr:showScene2_3()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local pic = "public/optimize/newguid3_3.jpg"
    local sp = CCSprite:create(pic)
    self:pushAddImageUrl(pic)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local spHeight = sp:getContentSize().height

    local onFireSp = CCSprite:createWithSpriteFrameName("newguid3_p2_3_onFire_1.png")
    onFireSp:setPosition(getCenterPoint(sp))
    sp:addChild(onFireSp) --被遮罩
    onFireSp:setOpacity(0)


    local plumCfg = {
    {3,ccp(38,176)},{2,ccp(116,152)},{1,ccp(203,130)},{2,ccp(297,137)},
    {3,ccp(106,227)},{3,ccp(234,221)},{1,ccp(344,215)},{1,ccp(462,189)},
    {2,ccp(568,216)},
    {3,ccp(530,260)},{3,ccp(433,281)}
    }--烟柱配置{类型,坐标}
    local plumNum = SizeOfTable(plumCfg)
    local plumTb = {}
    local picType,spScale
    for i=1,plumNum do
        picType = plumCfg[i][1]
        spScale = 1
        if picType == 3 then
            picType = 2
            spScale = 0.8
        end
        local str = "newguid3_p2_3_plume_t"..picType.."_1.png"
        local plumSp = CCSprite:createWithSpriteFrameName(str)
        sp:addChild(plumSp)

        plumSp:setPosition(plumCfg[i][2].x,448-plumCfg[i][2].y)
        plumSp:setOpacity(0)
        plumSp:setScale(spScale)

        plumTb[i] = plumSp
    end


    local stencilW = 616
    local stencilH = 448

    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_VisibleSizeWidth,stencilH))
    
    local stencilY = 10
    local stencilX = (G_VisibleSizeWidth - stencilW)/2
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(stencilW,stencilH),373/448,1)
    clipper:addChild(sp) --被遮罩
    sp:setAnchorPoint(ccp(0.5,1))
    sp:setPosition(ccp(-G_VisibleSizeWidth/2,stencilY + spHeight + spHeight/2))

    stencil:setAnchorPoint(ccp(0,0))
    stencil:setPosition(stencilX,stencilY)

    clipper:setStencil(stencil) --遮罩

    self.bgLayerStory:addChild(clipper,5)
    if G_isIphoneX() == true then
        clipper:setPosition(ccp(0,50))
    elseif(G_isIphone5()==false)then
        clipper:setPosition(ccp(0,-80))
    end
    local actionIndex = 1
    local function playNextAction()
        sp:stopAllActions()
        if actionIndex == 1 then
            actionIndex = 2
            for i=1,plumNum do
                local plumSp = plumTb[i]
                local fadeIn = CCFadeIn:create(0.2)
                if i == plumNum then
                    local nextFun = CCCallFuncN:create(playNextAction)
                    local seq = CCSequence:createWithTwoActions(fadeIn,nextFun)
                    plumSp:runAction(seq)
                else
                    plumSp:runAction(fadeIn)
                end
            end
            local fadeIn = CCFadeIn:create(0.2)
            onFireSp:runAction(fadeIn)
        elseif actionIndex == 2 then
            actionIndex = 3
            local onFireArr=CCArray:create()    
            for kk=1,10 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_p2_3_onFire_"..kk..".png")
                onFireArr:addObject(frame)
            end
            local onFireAnimation=CCAnimation:createWithSpriteFrames(onFireArr)
            onFireAnimation:setDelayPerUnit(0.05)
            local onFireAnimate=CCAnimate:create(onFireAnimation)
            local repeatForever = CCRepeatForever:create(onFireAnimate)
            onFireSp:runAction(repeatForever)

            for i=1,plumNum do
                local plumSp = plumTb[i]
                local plumArr=CCArray:create()
                local picType
                for kk=1,10 do
                    picType = plumCfg[i][1]
                    if picType == 3 then
                        picType = 2
                    end
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_p2_3_plume_t"..picType.."_"..kk..".png")
                    plumArr:addObject(frame)
                end
                local plumAnimation=CCAnimation:createWithSpriteFrames(plumArr)
                plumAnimation:setDelayPerUnit(0.05)
                local plumAnimate=CCAnimate:create(plumAnimation)
                local repeatForever = CCRepeatForever:create(plumAnimate)
                plumSp:runAction(repeatForever)
            end

            local delay = CCDelayTime:create(1.5)
            local nextFun = CCCallFuncN:create(playNextAction)
            local seq = CCSequence:createWithTwoActions(delay,nextFun)
            sp:runAction(seq)
        elseif actionIndex == 3 then
            onFireSp:stopAllActions()
            for i=1,plumNum do
                local plumSp = plumTb[i]
                plumSp:stopAllActions()
            end
            self:showScene3()
        end
    end
    local moveTo = CCMoveTo:create(0.5, ccp(G_VisibleSizeWidth/2, stencilY + spHeight))
    local nextFun = CCCallFuncN:create(playNextAction)
    local actionArr = CCArray:create()
    actionArr:addObject(moveTo)
    actionArr:addObject(nextFun)

    local seq = CCSequence:create(actionArr)
    sp:runAction(seq)
end

function newGuidMgr:showScene3()
    self.bgLayerStory:removeAllChildrenWithCleanup(true)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/optimize/newguid3_p3_bg.jpg")
    local lampSp = CCSprite:create("public/optimize/newguid3_p3_lamp.png")
    local manSp = CCSprite:create("public/optimize/newguid3_p3_man.png")
    self:pushAddImageUrl("public/optimize/newguid3_p3_bg.jpg")
    self:pushAddImageUrl("public/optimize/newguid3_p3_lamp.png")
    self:pushAddImageUrl("public/optimize/newguid3_p3_man.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5,0.5))
    bg:setScale(math.max(G_VisibleSizeWidth/bg:getContentSize().width,G_VisibleSizeHeight/bg:getContentSize().height))
    bg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(bg)


    local moveline = CCSprite:createWithSpriteFrameName("newguid3_p3_lightOnScreen.png")
    moveline:setAnchorPoint(ccp(0.5,1))
    local clipper=CCClippingNode:create()
    local clipperSize = CCSizeMake(331,345)
    clipper:setContentSize(clipperSize)
    
    local stencil=CCDrawNode:getAPolygon(clipperSize,1,1)
    clipper:addChild(moveline) --被遮罩
    moveline:setPosition(ccp(clipperSize.width/2,0))
    clipper:setStencil(stencil) --遮罩
    bg:addChild(clipper)
    clipper:setPosition(ccp(163,564))


    local moveTo = CCMoveTo:create(1.5,CCPointMake(clipperSize.width/2,clipperSize.height+50))
    local function moveBack()
        moveline:setPosition(ccp(clipperSize.width/2,0))
    end
    local moveBackFun = CCCallFuncN:create(moveBack)
    local seq = CCSequence:createWithTwoActions(moveTo,moveBackFun)
    moveline:runAction(CCRepeatForever:create(seq))

    
    lampSp:setAnchorPoint(ccp(0.5,1))
    lampSp:setPosition(ccp(G_VisibleSizeWidth/2,bg:getContentSize().height))
    bg:addChild(lampSp)

    local lightLeft = CCSprite:createWithSpriteFrameName("newguid3_p3_lightLeft.png")
    lightLeft:setAnchorPoint(ccp(0.5,0.5))
    lightLeft:setPosition(ccp(160,bg:getContentSize().height-300))
    bg:addChild(lightLeft)
    -- local blendFunc = ccBlendFunc:new()
    -- blendFunc.src = GL_ONE--GL_DST_COLOR
    -- blendFunc.dst = GL_ONE--GL_ONE_MINUS_SRC_ALPHA
    -- lightLeft:setBlendFunc(blendFunc)

    local fadeOut = CCFadeTo:create(0.2,50)
    local fadeIn = CCFadeTo:create(0.2,255)
    -- 渐显渐隐
    local fadeSeq = CCSequence:createWithTwoActions(fadeOut,fadeIn)
    lightLeft:runAction(CCRepeatForever:create(fadeSeq))


    local lightRight = CCSprite:createWithSpriteFrameName("newguid3_p3_lightRight.png")
    lightRight:setAnchorPoint(ccp(0.5,0.5))
    lightRight:setPosition(ccp(500,bg:getContentSize().height-300))
    bg:addChild(lightRight)
    -- local blendFunc = ccBlendFunc:new()
    -- blendFunc.src = GL_ONE--GL_DST_COLOR
    -- blendFunc.dst = GL_ONE--GL_ONE_MINUS_SRC_ALPHA
    -- lightRight:setBlendFunc(blendFunc)

    local fadeOut = CCFadeTo:create(0.3,50)
    local fadeIn = CCFadeTo:create(0.3,255)
    -- 渐显渐隐
    local fadeSeq = CCSequence:createWithTwoActions(fadeOut,fadeIn)
    lightRight:runAction(CCRepeatForever:create(fadeSeq))

    local ballX = bg:getContentSize().width/2
    local ballY = bg:getContentSize().height/2
    local ballSp = CCSprite:createWithSpriteFrameName("newguid3_p3_ball.png")
    ballSp:setAnchorPoint(ccp(0.5,0.5))
    ballSp:setPosition(ballX,ballY-5)
    bg:addChild(ballSp)

    local fadeOut = CCFadeTo:create(1,120)
    local fadeIn = CCFadeTo:create(1,255)
    -- 渐显渐隐
    local fadeSeq = CCSequence:createWithTwoActions(fadeOut,fadeIn)

    local moveTo = CCMoveTo:create(1,CCPointMake(ballX,ballY+5))
    local moveBack = CCMoveTo:create(1,CCPointMake(ballX,ballY-5))

    local moveSeq = CCSequence:createWithTwoActions(moveTo,moveBack)
    local moveAndFade = CCSpawn:createWithTwoActions(fadeSeq,moveSeq)

    ballSp:runAction(CCRepeatForever:create(moveAndFade))

    
    manSp:setAnchorPoint(ccp(1,0))
    manSp:setPosition(bg:getContentSize().width,0)
    bg:addChild(manSp)

    local function joinFunction()
        self:stopSound()
        -- PlayEffect(audioCfg.mouseClick)
        PlayEffect(audioCfg.build_audio_12)
        -- self:showScene4()
        self:showScene5()
    end

    local joinItem=GetButtonItem("newguid3_join_btn.png","newguid3_join_btnDown.png","newguid3_join_btnDown.png",joinFunction,nil,getlocal("newguide3_join"),25)
    local joinBtn=CCMenu:createWithItem(joinItem)
    joinBtn:setTouchPriority(-321)
    joinBtn:setPosition(G_VisibleSizeWidth/2,100)
    self.bgLayerStory:addChild(joinBtn)


    local function nilFunc()
    end
    local msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("newguid3_p3_panel.png",CCRect(55, 55, 1, 1),nilFunc)
    msgBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,96))
    msgBg:setAnchorPoint(ccp(0.5,0))
    msgBg:setPosition(G_VisibleSizeWidth/2,140)
    self.bgLayerStory:addChild(msgBg)

    local msgStr = getlocal("newguide3_story2")
    local msgLb = GetTTFLabelWrap(msgStr,24,CCSizeMake(msgBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    msgLb:setPosition(ccp(msgBg:getContentSize().width/2,(msgBg:getContentSize().height-15)/2+15))
    msgBg:addChild(msgLb)
    self:playSound(2)
end


function newGuidMgr:showScene4()
    self.bgLayerStory:removeAllChildrenWithCleanup(true)
    self.bgLayerStory:setOpacity(180)
    local function nextFun()
        self:showScene5()
    end
    self:readWord(getlocal("newguide3_story3"),nextFun)
end

function newGuidMgr:showScene5()
    self.bgLayerStory:removeAllChildrenWithCleanup(true)
    self.bgLayerStory:setOpacity(180)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/optimize/newguid3_p4_bg.jpg")
    local woman = CCSprite:create("public/optimize/storyGuidWoman.png") --姑娘
    self:pushAddImageUrl("public/optimize/newguid3_p4_bg.jpg")
    self:pushAddImageUrl("public/optimize/storyGuidWoman.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5,0.5))
    bg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(bg,1)
    bg:setScaleY(0.1)

    local radar = CCSprite:createWithSpriteFrameName("newguid3_p4_radar.png")
    radar:setAnchorPoint(ccp(0.5,0.5))
    radar:setPosition(ccp(286,441))
    bg:addChild(radar)

    local scanSp = CCSprite:createWithSpriteFrameName("newguid3_p4_radarScan.png")
    scanSp:setAnchorPoint(ccp(0.5,0.5))
    scanSp:setPosition(ccp(286,441))
    bg:addChild(scanSp)

    local lightCfg = {{ccp(27,612-456),0.6,80},{ccp(138,612-461),0.5,100},{ccp(202,612-454),0.4,120},{ccp(286,612-460),0.7,150},{ccp(365,612-451),1,100},{ccp(447,612-453),0.9,160},{ccp(559,612-456),0.8,100}}
    local lightTb = {}
    for i=1,SizeOfTable(lightCfg) do
        local lightSp = CCSprite:createWithSpriteFrameName("newguid3_p4_light_"..i..".png")
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        lightSp:setPosition(lightCfg[i][1])
        bg:addChild(lightSp)
        lightTb[i] = lightSp
    end


    local pointCfg = {
        {ccp(286+10,441-50),1.3},
        {ccp(286-10,441-40),1.7},
        {ccp(286-20,441-20),1.5},
        {ccp(286-50,441-10),1.6},
        {ccp(286-20,441+5),2.2}
    }
    local pointTb = {}
    local showIndex = 1
    for i=1,SizeOfTable(pointCfg) do
        local pointSp = CCSprite:createWithSpriteFrameName("newguid3_p4_radarPoint.png")
        pointSp:setAnchorPoint(ccp(0.5,0.5))
        pointSp:setPosition(pointCfg[i][1])
        bg:addChild(pointSp)
        pointSp:setOpacity(0)
        pointTb[i] = pointSp
    end

    local function toNextScene()
        bg:stopAllActions()
        for k,v in pairs(pointTb) do
            v:stopAllActions()
        end
        self:showScene6()
    end

    local function clickBg()
        if self.storyGuidPanel and self.storyGuidPanelEndFun then
            PlayEffect(audioCfg.mouseClick)
            self.storyGuidPanelEndFun()
        end
    end

    local blackBg =LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),clickBg)
    blackBg:setContentSize(G_VisibleSize)
    blackBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(blackBg,2)
    blackBg:setTouchPriority(-322)
    blackBg:setVisible(false)

    local function showPoint()
        if showIndex > SizeOfTable(pointTb) then
            bg:stopAllActions()
        elseif showIndex > 0 then
            local pointSp = pointTb[showIndex]
            local actionArr = CCArray:create()
            local fadeIn = CCFadeIn:create(0.5)
            local function pointShowAc()
                pointSp:stopAllActions()
                local scaleTo = CCScaleTo:create(0.3,pointCfg[showIndex][2])
                local scaleBack = CCFadeTo:create(0.3,1.2)
                local seq = CCSequence:createWithTwoActions(scaleTo,scaleBack)
                pointSp:runAction(CCRepeatForever:create(seq))
                showIndex = showIndex + 1
                showPoint()
            end
            local nextFun = CCCallFuncN:create(pointShowAc)
            actionArr:addObject(fadeIn)
            actionArr:addObject(nextFun)
            local seq = CCSequence:create(actionArr)
            pointSp:runAction(seq)
        end
    end


    local function showAc()
        local rotate = CCRotateBy:create(5,360)
        local repeatForever1 = CCRepeatForever:create(rotate)
        scanSp:runAction(repeatForever1)

        for k,v in pairs(lightTb) do
            local fadeTo = CCFadeTo:create(lightCfg[k][2],lightCfg[k][3])
            local fadeBack = CCFadeTo:create(lightCfg[k][2],255)
            local seq = CCSequence:createWithTwoActions(fadeTo,fadeBack)
            v:runAction(CCRepeatForever:create(seq))
        end
        showPoint()
        blackBg:setOpacity(120)
        blackBg:setVisible(true)
        self:showLeaderPanelRight(getlocal("newguide3_story4"),toNextScene,4)
        PlayEffect(audioCfg.build_audio_16)
    end

    local scaleTo = CCScaleTo:create(0.2, 1)
    local showFun = CCCallFuncN:create(showAc)
    local acArr = CCArray:create()
    acArr:addObject(scaleTo)
    acArr:addObject(showFun)
    local seq = CCSequence:create(acArr)
    bg:runAction(seq)
end


function newGuidMgr:showScene6()
    self.bgLayerStory:removeAllChildrenWithCleanup(true)
    self.bgLayerStory:setOpacity(120)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bar = CCSprite:create("public/optimize/newguid3_p5_bar.png")
    self:pushAddImageUrl("public/optimize/newguid3_p5_bar.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bar:setAnchorPoint(ccp(0.5,0.5))
    bar:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(bar)

    local leftClipper=CCClippingNode:create()
    local clipperSize = CCSizeMake(17,171)
    local leftStencil=CCDrawNode:getAPolygon(clipperSize,150/171,1)--
    leftClipper:setContentSize(clipperSize)

    local leftMoveBar = CCSprite:createWithSpriteFrameName("newguid3_p5_moveBar.png")
    leftMoveBar:setAnchorPoint(ccp(0,0))
    leftMoveBar:setPosition(ccp(clipperSize.width,clipperSize.height))
    leftClipper:addChild(leftMoveBar)--被遮罩
    leftMoveBar:setRotation(-90)

    local leftMoveTo = CCMoveTo:create(2,CCPointMake(clipperSize.width,0))

    local function leftResetPos()
        leftMoveBar:setPosition(ccp(clipperSize.width,clipperSize.height))
    end

    local leftResetFun = CCCallFuncN:create(leftResetPos)
    local leftSeq = CCSequence:createWithTwoActions(leftMoveTo,leftResetFun)
    leftMoveBar:runAction(CCRepeatForever:create(leftSeq))


    local leftMoveBar2 = CCSprite:createWithSpriteFrameName("newguid3_p5_moveBar.png")
    leftMoveBar2:setAnchorPoint(ccp(1,0))
    leftMoveBar2:setPosition(ccp(clipperSize.width,clipperSize.height+2))
    leftClipper:addChild(leftMoveBar2)--被遮罩
    leftMoveBar2:setRotation(-90)

    local leftMoveTo2 = CCMoveTo:create(2,CCPointMake(clipperSize.width,2))

    local function leftResetPos2()
        leftMoveBar2:setPosition(ccp(clipperSize.width,clipperSize.height+2))
    end

    local leftResetFun2 = CCCallFuncN:create(leftResetPos2)
    local leftSeq2 = CCSequence:createWithTwoActions(leftMoveTo2,leftResetFun2)
    leftMoveBar2:runAction(CCRepeatForever:create(leftSeq2))

    leftStencil:setAnchorPoint(ccp(0,0))
    leftStencil:setPosition(0,0)

    leftClipper:setStencil(leftStencil) --遮罩
    
    bar:addChild(leftClipper)
    leftClipper:setPosition(ccp(0,bar:getContentSize().height - 12))
    leftClipper:setRotation(90)


    local rightClipper=CCClippingNode:create()
    clipperSize = CCSizeMake(17,171)
    local rightStencil=CCDrawNode:getAPolygon(clipperSize,150/171,1)--
    rightClipper:setContentSize(clipperSize)

    local rightMoveBar = CCSprite:createWithSpriteFrameName("newguid3_p5_moveBar.png")
    rightMoveBar:setAnchorPoint(ccp(0,0))
    rightMoveBar:setPosition(ccp(clipperSize.width,clipperSize.height))
    rightClipper:addChild(rightMoveBar)--被遮罩
    rightMoveBar:setRotation(-90)

    local rightMoveTo = CCMoveTo:create(2,CCPointMake(clipperSize.width,0))

    local function rightResetPos()
        rightMoveBar:setPosition(ccp(clipperSize.width,clipperSize.height))
    end

    local rightResetFun = CCCallFuncN:create(rightResetPos)
    local rightSeq = CCSequence:createWithTwoActions(rightMoveTo,rightResetFun)
    rightMoveBar:runAction(CCRepeatForever:create(rightSeq))


    local rightMoveBar2 = CCSprite:createWithSpriteFrameName("newguid3_p5_moveBar.png")
    rightMoveBar2:setAnchorPoint(ccp(1,0))
    rightMoveBar2:setPosition(ccp(clipperSize.width,clipperSize.height+2))
    rightClipper:addChild(rightMoveBar2)--被遮罩
    rightMoveBar2:setRotation(-90)

    local rightMoveTo2 = CCMoveTo:create(2,CCPointMake(clipperSize.width,2))

    local function rightResetPos2()
        rightMoveBar2:setPosition(ccp(clipperSize.width,clipperSize.height+2))
    end

    local rightResetFun2 = CCCallFuncN:create(rightResetPos2)
    local rightSeq2 = CCSequence:createWithTwoActions(rightMoveTo2,rightResetFun2)
    rightMoveBar2:runAction(CCRepeatForever:create(rightSeq2))


    rightStencil:setAnchorPoint(ccp(0,0))
    rightStencil:setPosition(0,0)

    rightClipper:setStencil(rightStencil) --遮罩
    
    bar:addChild(rightClipper)
    rightClipper:setPosition(ccp(bar:getContentSize().width,12))
    rightClipper:setRotation(-90)

    local circle = CCSprite:createWithSpriteFrameName("newguid3_p5_circle.png")
    circle:setAnchorPoint(ccp(0.5,0.5))
    circle:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(circle)

    local rotateAc=CCRotateBy:create(2,-360)
    circle:runAction(CCRepeatForever:create(rotateAc))


    local circle2 = CCSprite:createWithSpriteFrameName("newguid3_p5_circle2.png")
    circle2:setAnchorPoint(ccp(0.5,0.5))
    circle2:setPosition(getCenterPoint(circle))
    circle:addChild(circle2)

    local rotateAc2=CCRotateBy:create(2,720)
    circle2:runAction(CCRepeatForever:create(rotateAc2))

    local wordBg = CCSprite:createWithSpriteFrameName("newguid3_p5_bg.png")
    wordBg:setAnchorPoint(ccp(0.5,0.5))
    wordBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(wordBg)

    local shine = CCSprite:createWithSpriteFrameName("newguid3_p5_shine.png")
    shine:setAnchorPoint(ccp(0.5,0.5))
    shine:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(shine)

    local fadeTo = CCFadeTo:create(1, 100)
    local fadeBack = CCFadeTo:create(1, 255)
    local acArr = CCArray:create()
    acArr:addObject(fadeTo)
    acArr:addObject(fadeBack)
    local seq = CCSequence:create(acArr)
    shine:runAction(CCRepeatForever:create(seq))


    local word = CCSprite:createWithSpriteFrameName("newguid3_p5_world.png")
    word:setAnchorPoint(ccp(0.5,0.5))
    word:setPosition(getCenterPoint(shine))
    shine:addChild(word)

    local delay = CCDelayTime:create(1)
    local function showNextScene() 
        circle:stopAllActions()
        shine:stopAllActions()

        self:showScene7()
    end

    local function showBlackBg()
        self.bgLayerStory:stopAllActions()

        self.bgLayerStoryMask:setVisible(true)
        self.bgLayerStoryMask:setOpacity(0)

        local fadeIn = CCFadeIn:create(0.5)
        local nextFun = CCCallFuncN:create(showNextScene)
        local seq = CCSequence:createWithTwoActions(fadeIn,nextFun)
        self.bgLayerStoryMask:runAction(seq)
    end
    local nextFun = CCCallFuncN:create(showBlackBg)
    local seq = CCSequence:createWithTwoActions(delay,nextFun)
    self.bgLayerStory:runAction(seq)

    PlayEffect(audioCfg.attack_alert)
end

function newGuidMgr:showScene7()
    self.bgLayerStory:removeAllChildrenWithCleanup(true)
    self:disposeAddImageUrl()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local fightBg = CCSprite:create("public/optimize/newguid3_fightBg.jpg")
    self:pushAddImageUrl("public/optimize/newguid3_fightBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    fightBg:setAnchorPoint(ccp(0.5,0.5))
    fightBg:setScale(math.max(G_VisibleSizeWidth/fightBg:getContentSize().width,G_VisibleSizeHeight/fightBg:getContentSize().height))
    fightBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(fightBg,1)

    local actionIndex = 1

    local function toNextScene()
        if self.storyGuidPanel and self.storyGuidPanelEndFun then
            PlayEffect(audioCfg.mouseClick)
            self.storyGuidPanelEndFun()
        end
    end

    local blackBg =LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),toNextScene)
    blackBg:setContentSize(G_VisibleSize)
    blackBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.bgLayerStory:addChild(blackBg,2)
    blackBg:setTouchPriority(-322)
    blackBg:setOpacity(0)
    blackBg:setVisible(false)

    require "luascript/script/game/scene/scene/battleSceneForGuid"
    self.bScene = battleSceneForGuid:new()
    self.bScene:init(fightBg)

    
    local function showNextScene()
        if self.bgLayerStory == nil or self.bScene == nil then
            do return end
        end
        if actionIndex == 1 then
            self.bScene:initEnemy()--海德拉进场
        elseif actionIndex == 2 then
            self:showLeaderPanelLeft(getlocal("newguide3_story8"),showNextScene,8)
        elseif actionIndex == 3 then
            self:showSceneBeforeBattle(showNextScene)
        elseif actionIndex == 4 then
            self.bgLayerStoryMask:stopAllActions()
            self.bScene:startBattle(showNextScene)--开始战斗
        elseif actionIndex == 5 then
            blackBg:setVisible(true)
            local fadeIn = CCFadeTo:create(0.2,180)
            local nextFun = CCCallFuncN:create(showNextScene)
            local seq = CCSequence:createWithTwoActions(fadeIn,nextFun)
            blackBg:runAction(seq)
        elseif actionIndex == 6 then
            self:showScene8(showNextScene)--对话
        elseif actionIndex == 7 then
            blackBg:stopAllActions()
            local fadeIn = CCFadeTo:create(0.2,255)
            local nextFun = CCCallFuncN:create(showNextScene)
            local seq = CCSequence:createWithTwoActions(fadeIn,nextFun)
            blackBg:runAction(seq)
        elseif actionIndex == 8 then
            self:showScene9(showNextScene)--火箭升空
        elseif actionIndex == 9 then
            blackBg:stopAllActions()
            local fadeOut = CCFadeOut:create(0.2)
            local nextFun = CCCallFuncN:create(showNextScene)
            local seq = CCSequence:createWithTwoActions(fadeOut,nextFun)
            blackBg:runAction(seq)
        elseif actionIndex == 10 then
            self.bScene:t9999BeAttackedByRocket(showNextScene)
        elseif actionIndex == 11 then
            self:showLeaderPanelLeft(getlocal("newguide3_story9"),showNextScene,9)
        elseif actionIndex == 12 then
            print("海德拉退场")
            self.bScene:quitEnemy(showNextScene)--海德拉退场
        elseif actionIndex == 13 then
            blackBg:stopAllActions()
            local fadeOut = CCFadeTo:create(0.2,180)
            local nextFun = CCCallFuncN:create(showNextScene)
            local seq = CCSequence:createWithTwoActions(fadeOut,nextFun)
            blackBg:runAction(seq)
        elseif actionIndex == 14 then
            print("最后对话")
            self:showLeaderPanelRight(getlocal("newguide3_story7"),showNextScene,7)
        elseif actionIndex == 15 then
            blackBg:stopAllActions()
            blackBg:removeFromParentAndCleanup(true)
            blackBg = nil
            self.bgLayerStoryMask:setOpacity(180)
            self:endStorysNew()
        end
        actionIndex = actionIndex + 1
    end

    local fadeOut = CCFadeOut:create(0.5)
    local delay = CCDelayTime:create(1)
    local nextFun = CCCallFuncN:create(showNextScene)
    local delay2 = CCDelayTime:create(3)

    local acArr = CCArray:create()
    acArr:addObject(fadeOut)
    acArr:addObject(delay)
    acArr:addObject(nextFun)
    acArr:addObject(delay2)
    acArr:addObject(nextFun)
    local seq = CCSequence:create(acArr)
    self.bgLayerStoryMask:runAction(seq)
end

function newGuidMgr:showSceneBeforeBattle(endCallBack)
    local leftPlayerSp=CCSprite:createWithSpriteFrameName("VS_leftInfo.png")
    local rightPlayerSp=CCSprite:createWithSpriteFrameName("VS_rightInfo.png")
    leftPlayerSp:setAnchorPoint(ccp(0,0))
    rightPlayerSp:setAnchorPoint(ccp(0,0))

    local nameHeight = 70
    if platCfg.platUseUIWindow[G_curPlatName()]~=nil and platCfg.platUseUIWindow[G_curPlatName()]==2 then
        nameHeight = 65
    end

    local leftPlayerLb=GetTTFLabel(getlocal("newguide3_story_battle_right"),22)
    leftPlayerLb:setAnchorPoint(ccp(0,1))
    leftPlayerLb:setPosition(ccp(110,40))
    leftPlayerSp:addChild(leftPlayerLb)
    local rightPlayerLb=GetTTFLabel(getlocal("newguide3_story_battle_left"),22)
    rightPlayerLb:setAnchorPoint(ccp(1,1))
    rightPlayerLb:setPosition(rightPlayerSp:getContentSize().width-110,40)
    rightPlayerSp:addChild(rightPlayerLb)

    local leftPlayerLvLb=GetTTFLabel("100",20)
    leftPlayerLvLb:setAnchorPoint(ccp(0,1))
    leftPlayerLvLb:setPosition(ccp(20,nameHeight))
    leftPlayerSp:addChild(leftPlayerLvLb)
    leftPlayerLvLb:setColor(G_ColorYellow)
    local rightPlayerLvLb=GetTTFLabel("100",20)
    rightPlayerLvLb:setAnchorPoint(ccp(1,1))
    rightPlayerLvLb:setPosition(rightPlayerSp:getContentSize().width-20,nameHeight)
    rightPlayerSp:addChild(rightPlayerLvLb)

    leftPlayerSp:setPosition(ccp(-leftPlayerSp:getContentSize().width,G_VisibleSizeHeight/2))
    rightPlayerSp:setPosition(ccp(G_VisibleSizeWidth,G_VisibleSizeHeight/2))

    self.bgLayerStory:addChild(leftPlayerSp,3)
    self.bgLayerStory:addChild(rightPlayerSp,4)


    local BadgeSp=CCSprite:createWithSpriteFrameName("BadgeSp.png")
    BadgeSp:setAnchorPoint(ccp(0.5,0))
    BadgeSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayerStory:addChild(BadgeSp,5)
    BadgeSp:setVisible(false)


    local VSp=CCSprite:createWithSpriteFrameName("V.png")
    local SSp=CCSprite:createWithSpriteFrameName("S.png")
    VSp:setAnchorPoint(ccp(0.5,0))
    SSp:setAnchorPoint(ccp(0.5,0))
    VSp:setPosition(ccp(-VSp:getContentSize().width/2,G_VisibleSizeHeight))
    SSp:setPosition(ccp(G_VisibleSizeWidth+VSp:getContentSize().width/2,0))
    self.bgLayerStory:addChild(VSp,6)
    self.bgLayerStory:addChild(SSp,7)
    VSp:setVisible(false)
    SSp:setVisible(false)

    local function moveToUp()
        local function vMoveEnd( ... )
            if VSp then
                VSp:stopAllActions()
            end
        end 
        local  vFunc=CCCallFuncN:create(vMoveEnd);
        local delay=CCDelayTime:create(0.5)
        local vMvTo=CCMoveTo:create(0.3,ccp(VSp:getPositionX(),G_VisibleSizeHeight+20))
        local vArray=CCArray:create()
        vArray:addObject(delay)
        vArray:addObject(vMvTo)
        vArray:addObject(vFunc)
        local upVSeq=CCSequence:create(vArray)
        VSp:runAction(upVSeq)

        local function sMoveEnd( ... )
            if SSp then
              SSp:stopAllActions()
            end
        end 
        local  sFunc=CCCallFuncN:create(sMoveEnd)
        local sMvTo=CCMoveTo:create(0.3,ccp(SSp:getPositionX(),G_VisibleSizeHeight+20))
        local sArray=CCArray:create()
        sArray:addObject(delay)
        sArray:addObject(sMvTo)
        sArray:addObject(sFunc)
        local upSSeq=CCSequence:create(sArray)
        SSp:runAction(upSSeq)

        local function leftMoveEnd( ... )
            if leftPlayerSp then
              leftPlayerSp:stopAllActions()
            end
        end 
        local  leftFunc=CCCallFuncN:create(leftMoveEnd)
        local leftMvTo=CCMoveTo:create(0.3,ccp(leftPlayerSp:getPositionX(),G_VisibleSizeHeight-leftPlayerSp:getContentSize().height-3 + 100))
        local leftArray=CCArray:create()
        leftArray:addObject(delay)
        leftArray:addObject(leftMvTo)
        leftArray:addObject(leftFunc)
        local upLeftSeq=CCSequence:create(leftArray)
        leftPlayerSp:runAction(upLeftSeq)

        local function RightMoveEnd( ... )
            if rightPlayerSp then
                rightPlayerSp:stopAllActions()
            end
        end 
        local rightFunc=CCCallFuncN:create(RightMoveEnd)
        local rightMvTo=CCMoveTo:create(0.3,ccp(rightPlayerSp:getPositionX(),G_VisibleSizeHeight-rightPlayerSp:getContentSize().height-3+100))
        local rightArray=CCArray:create()
        rightArray:addObject(delay)
        rightArray:addObject(rightMvTo)
        rightArray:addObject(rightFunc)
        local upRightSeq=CCSequence:create(rightArray)
        rightPlayerSp:runAction(upRightSeq)

        local function BadgeSpMoveEnd( ... )
            if BadgeSp then
                BadgeSp:stopAllActions()
                if endCallBack then
                    endCallBack()
                end
            end
        end 
        local BadgeSpFunc=CCCallFuncN:create(BadgeSpMoveEnd)
        local BadgeMvTo=CCMoveTo:create(0.3,ccp(BadgeSp:getPositionX(),G_VisibleSizeHeight+20))
        local BadgeSpArray=CCArray:create()
        BadgeSpArray:addObject(delay)
        BadgeSpArray:addObject(BadgeMvTo)
        BadgeSpArray:addObject(BadgeSpFunc)
        local upBadgeSpSeq=CCSequence:create(BadgeSpArray)
        BadgeSp:runAction(upBadgeSpSeq)
    end

    local function vsMoveAction()
        --VS动画
        VSp:setVisible(true)
        SSp:setVisible(true)

        local VaimPos=ccp(G_VisibleSizeWidth/2-VSp:getContentSize().width/2+5,G_VisibleSizeHeight/2)
        local SaimPos=ccp(G_VisibleSizeWidth/2+SSp:getContentSize().width/2-5,G_VisibleSizeHeight/2)
        local function reSetV()
            --vs碰撞动画
            if self.bgLayerStory==nil then
              do return end
            end
            local pzFrameName="vs1.png" --碰撞动画
            local vsPzSp=CCSprite:createWithSpriteFrameName(pzFrameName)
            local pzArr=CCArray:create()
            for kk=1,10 do
                local nameStr="vs"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.05)
            local animate=CCAnimate:create(animation)
            vsPzSp:setAnchorPoint(ccp(0.5,0.5))
            vsPzSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            self.bgLayerStory:addChild(vsPzSp,10)
            vsPzSp:setScale(5)
            local function removePzSp()
                vsPzSp:removeFromParentAndCleanup(true)
            end
            local  animEnd=CCCallFuncN:create(removePzSp)
            local  pzSeq=CCSequence:createWithTwoActions(animate,animEnd)
            vsPzSp:runAction(pzSeq)
        end
        local  VFunc=CCCallFuncN:create(reSetV)
        local VMoveTo=CCMoveTo:create(0.3,VaimPos)
        local Vseq = CCSequence:createWithTwoActions(VMoveTo,VFunc)
        VSp:runAction(Vseq)
        
        local function reSetS()
            moveToUp()
        end
        local  SFunc=CCCallFuncN:create(reSetS)
        local SMoveTo=CCMoveTo:create(0.3,SaimPos)
        local Sseq = CCSequence:createWithTwoActions(SMoveTo,SFunc)
        SSp:runAction(Sseq)    
    end


    local function reSetRight()
        if self.bgLayerStory==nil then
          do return end
        end
        rightPlayerSp:stopAllActions()
        BadgeSp:setVisible(true)

        vsMoveAction()
    end
    local rightFunc=CCCallFuncN:create(reSetRight)
    local rightMoveTo=CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth-rightPlayerSp:getContentSize().width-3,G_VisibleSizeHeight/2))
    local rightseq = CCSequence:createWithTwoActions(rightMoveTo,rightFunc)
    rightPlayerSp:runAction(rightseq)


    local function reSetLeft()
        leftPlayerSp:stopAllActions()
    end
    local leftFunc=CCCallFuncN:create(reSetLeft)
    local leftMoveTo=CCMoveTo:create(0.2,ccp(3,G_VisibleSizeHeight/2))
    local leftseq = CCSequence:createWithTwoActions(leftMoveTo,leftFunc)
    leftPlayerSp:runAction(leftseq)
end

function newGuidMgr:showScene8(endCallBack)    
    local btnBottom = CCSprite:createWithSpriteFrameName("newguid3_p7_btn_bottom.png")
    btnBottom:setAnchorPoint(ccp(0.5,0.5))
    btnBottom:setPosition(ccp(G_VisibleSizeWidth/2,350))
    self.bgLayerStory:addChild(btnBottom,4)
    btnBottom:setVisible(false)

    local btnAc = CCSprite:createWithSpriteFrameName("newguid3_p7_btn_1.png")
    btnAc:setAnchorPoint(ccp(0.5,0.5))
    btnAc:setPosition(ccp(btnBottom:getContentSize().width/2,btnBottom:getContentSize().height/2))
    btnBottom:addChild(btnAc,1)
    btnAc:setVisible(false)


    local btnPoint = CCSprite:createWithSpriteFrameName("newguid3_p7_btn_point.png")

    local function fightFunction() 
        PlayEffect(audioCfg.mouseClick)       
        btnPoint:stopAllActions()
        btnAc:stopAllActions()
        btnPoint:removeFromParentAndCleanup(true)
        btnPoint = nil

        btnAc:removeFromParentAndCleanup(true)
        btnAc = nil
        
        btnBottom:removeFromParentAndCleanup(true)
        btnBottom = nil
        endCallBack()
    end

    local fightItem=GetButtonItem("newguid3_p7_btn.png","newguid3_p7_btnDown.png","newguid3_p7_btn.png",fightFunction)
    local fightBtn=CCMenu:createWithItem(fightItem)
    fightBtn:setTouchPriority(-323)
    fightBtn:setPosition(ccp(btnBottom:getContentSize().width/2,btnBottom:getContentSize().height/2 + 25))
    btnBottom:addChild(fightBtn,2)

    btnPoint:setAnchorPoint(ccp(0.5,0.5))
    btnPoint:setPosition(ccp(btnBottom:getContentSize().width/2,btnBottom:getContentSize().height/2 + 25))
    btnBottom:addChild(btnPoint,3)
    btnPoint:setVisible(false)

    local showIndex = 1
    local function showNextWord()
        if showIndex == 1 then
            showIndex = 2
            self:showLeaderPanelRight(getlocal("newguide3_story6"),showNextWord,6)
        elseif showIndex == 2 then
            btnBottom:setVisible(true)
            btnAc:setVisible(true)
            btnPoint:setVisible(true)
            btnPoint:setOpacity(0)
            
            local acArr=CCArray:create()    
            for kk=1,12 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_p7_btn_"..kk..".png")
                acArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(acArr)
            animation:setDelayPerUnit(0.05)
            local animate=CCAnimate:create(animation)
            btnAc:runAction(CCRepeatForever:create(animate))
            
            local fadeIn = CCFadeIn:create(0.2)
            local fadeOut = CCFadeOut:create(0.4)
            local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
            btnPoint:runAction(CCRepeatForever:create(seq))
        end
    end

    self:showLeaderPanelLeft(getlocal("newguide3_story5"),showNextWord,5)
end

function newGuidMgr:showScene9(endCallBack)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg1 = CCSprite:create("public/optimize/newguid3_p6_bg1.jpg")
    local bg2 = CCSprite:create("public/optimize/newguid3_p6_bg2.jpg")
    self:pushAddImageUrl("public/optimize/newguid3_p6_bg1.jpg")
    self:pushAddImageUrl("public/optimize/newguid3_p6_bg2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg1:setAnchorPoint(ccp(0.5,0))
    self.bgLayerStory:addChild(bg1,3)

    local bg1H = bg1:getContentSize().height

    local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    mask:setContentSize(CCSizeMake(G_VisibleSizeWidth,bg1H))
    mask:setAnchorPoint(ccp(0.5,0.5))
    mask:setPosition(getCenterPoint(bg1))
    bg1:addChild(mask)


    bg2:setAnchorPoint(ccp(0.5,1))
    bg2:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2-5))
    self.bgLayerStory:addChild(bg2,4)
    bg2:setOpacity(0)


    bg1:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2 + 5))

    local showIndex = 1
    local delay = CCDelayTime:create(0.5)
    local function updateMask()
        if showIndex == 1 or showIndex == 2 then
            -- bg1:stopAllActions()
            if mask then
                mask:removeFromParentAndCleanup(true)
            end
            if showIndex == 1 then
                local blueLight = CCSprite:createWithSpriteFrameName("newguid3_p6_blue_lightEnd.png")
                blueLight:setAnchorPoint(ccp(0.5,0.5))
                blueLight:setPosition(ccp(287,bg1H-303))
                bg1:addChild(blueLight)

                local orangeLight = CCSprite:createWithSpriteFrameName("newguid3_p6_orange_lightEnd.png")
                orangeLight:setAnchorPoint(ccp(0.5,0.5))
                orangeLight:setPosition(ccp(306,bg1H-180))
                bg1:addChild(orangeLight)

                local orangeCfg = {ccp(200,bg1H-190),ccp(430,bg1H-199)}
                for i=1,2 do
                    local orangeLight1 = CCSprite:createWithSpriteFrameName("newguid3_p6_orange_lightHigh.png")
                    orangeLight1:setAnchorPoint(ccp(0.5,0.5))
                    orangeLight1:setPosition(orangeCfg[i])
                    bg1:addChild(orangeLight1)

                    local fadeOut = CCFadeOut:create(1)
                    local function removeLight1()
                        orangeLight1:stopAllActions()
                        orangeLight1:removeFromParentAndCleanup(true)
                        orangeLight1 = nil
                    end
                    local removeFun = CCCallFuncN:create(removeLight1)
                    local seq = CCSequence:createWithTwoActions(fadeOut,removeFun)
                    orangeLight1:runAction(seq)

                    local orangeLight2 = CCSprite:createWithSpriteFrameName("newguid3_p6_orange_light.png")
                    orangeLight2:setAnchorPoint(ccp(0.5,0.5))
                    orangeLight2:setPosition(orangeCfg[i])
                    bg1:addChild(orangeLight2)

                    local rotateAc = CCRotateBy:create(5,-360)
                    local fadeTo = CCFadeTo:create(0.5,100)
                    local fadeBack = CCFadeTo:create(0.5,255)
                    orangeLight2:runAction(CCRepeatForever:create(rotateAc))
                    local seq = CCSequence:createWithTwoActions(fadeTo,fadeBack)
                    orangeLight2:runAction(CCRepeatForever:create(seq))
                end
            elseif showIndex == 2 then
                local blueCfg = {ccp(72,bg1H-103),ccp(498,bg1H-84),ccp(544,bg1H-304)}
                for i=1,3 do
                    local blueLight1 = CCSprite:createWithSpriteFrameName("newguid3_p6_blue_lightHigh.png")
                    blueLight1:setAnchorPoint(ccp(0.5,0.5))
                    blueLight1:setPosition(blueCfg[i])
                    bg1:addChild(blueLight1)

                    local fadeOut = CCFadeOut:create(1)
                    local function removeLight1()
                        blueLight1:stopAllActions()
                        blueLight1:removeFromParentAndCleanup(true)
                        blueLight1 = nil
                    end
                    local removeFun = CCCallFuncN:create(removeLight1)
                    local seq = CCSequence:createWithTwoActions(fadeOut,removeFun)
                    blueLight1:runAction(seq)

                    local blueLight2 = CCSprite:createWithSpriteFrameName("newguid3_p6_blue_light.png")
                    blueLight2:setAnchorPoint(ccp(0.5,0.5))
                    blueLight2:setPosition(blueCfg[i])
                    bg1:addChild(blueLight2)

                    local rotateAc = CCRotateBy:create(5,-360)
                    local fadeTo = CCFadeTo:create(0.5,100)
                    local fadeBack = CCFadeTo:create(0.5,255)
                    blueLight2:runAction(CCRepeatForever:create(rotateAc))
                    local seq = CCSequence:createWithTwoActions(fadeTo,fadeBack)
                    blueLight2:runAction(CCRepeatForever:create(seq))
                end
            end
            mask=CCSprite:createWithSpriteFrameName("newguid3_p6_mask"..showIndex..".png")
            mask:setAnchorPoint(ccp(0.5,0.5))
            mask:setScale(2)
            mask:setPosition(getCenterPoint(bg1))
            bg1:addChild(mask)
            local updateFun = CCCallFuncN:create(updateMask)
            local seq = CCSequence:createWithTwoActions(delay,updateFun)
            bg1:runAction(seq)
        elseif showIndex == 3 then
            -- bg1:stopAllActions()
            if mask then
                mask:removeFromParentAndCleanup(true)
            end
            local steamCfg = {{ccp(116,78),30},{ccp(462,107),160}}
            for i=1,2 do
                local steam = CCSprite:createWithSpriteFrameName("newguid3_p6_steam_1.png")
                steam:setAnchorPoint(ccp(0.5,0.5))
                steam:setPosition(steamCfg[i][1])
                steam:setRotation(steamCfg[i][2])
                bg1:addChild(steam)
                local steamArr=CCArray:create()    
                for kk=1,14 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_p6_steam_"..kk..".png")
                    steamArr:addObject(frame)
                end
                local steamAnimation=CCAnimation:createWithSpriteFrames(steamArr)
                steamAnimation:setDelayPerUnit(0.05)
                local steamAnimate=CCAnimate:create(steamAnimation)
                if i == 1 then
                    steam:runAction(steamAnimate)
                else
                    local updateFun = CCCallFuncN:create(updateMask)
                    local seq = CCSequence:createWithTwoActions(steamAnimate,updateFun)
                    steam:runAction(seq)
                end
            end
        elseif showIndex == 4 then
            local fadeIn = CCFadeTo:create(0.3,255)
            local updateFun = CCCallFuncN:create(updateMask)
            local seq = CCSequence:createWithTwoActions(fadeIn,updateFun)
            bg2:runAction(seq)

        elseif showIndex == 5 then
            local clipperForBg2 = CCClippingNode:create()
            clipperForBg2:setContentSize(bg2:getContentSize())

            local rocket = CCSprite:createWithSpriteFrameName("newguid3_p6_rocket.png")
            rocket:setAnchorPoint(ccp(0.5,0))
            rocket:setPosition(ccp(bg2:getContentSize().width/2 + 80,150))
            clipperForBg2:addChild(rocket)
            local moveTo = CCMoveTo:create(1.3,CCPointMake(rocket:getPositionX(),rocket:getPositionY()+139))
            rocket:runAction(moveTo)

            local acArr=CCArray:create()
            local frame,animation,animate 

            local wakeFlame = CCSprite:createWithSpriteFrameName("newguid3_p6_wakeFlame_1.png")
            wakeFlame:setAnchorPoint(ccp(0.5,0))
            wakeFlame:setPosition(ccp(rocket:getPositionX(),rocket:getPositionY()-102))
            clipperForBg2:addChild(wakeFlame)
             

            for kk=1,10 do
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_p6_wakeFlame_"..kk..".png")
                acArr:addObject(frame)
            end
            animation=CCAnimation:createWithSpriteFrames(acArr)
            animation:setDelayPerUnit(0.13)
            animate=CCAnimate:create(animation)
            -- local moveAndAc=CCArray:create()
            -- moveAndAc:addObject(animate)
            -- moveAndAc:addObject(moveTo)
            -- local spawn=CCSpawn:create(moveAndAc)
            wakeFlame:runAction(animate)


            local smokeSp = CCSprite:createWithSpriteFrameName("newguid3_p6_smoke_1.png")
            smokeSp:setAnchorPoint(ccp(0.5,0.5))
            smokeSp:setScale(1.25)
            smokeSp:setPosition(ccp(bg2:getContentSize().width/2,75))
            clipperForBg2:addChild(smokeSp)

            acArr=CCArray:create() 
            
              
            for kk=1,10 do
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newguid3_p6_smoke_"..kk..".png")
                acArr:addObject(frame)
            end
            animation=CCAnimation:createWithSpriteFrames(acArr)
            animation:setDelayPerUnit(0.13)
            animate=CCAnimate:create(animation)
            local updateFun = CCCallFuncN:create(updateMask)
            local seq = CCSequence:createWithTwoActions(animate,updateFun)
            smokeSp:runAction(seq)

            local stencil=CCDrawNode:getAPolygon(bg2:getContentSize(),1,1)
            stencil:setAnchorPoint(ccp(0,0))
            stencil:setPosition(0,0)
            clipperForBg2:setStencil(stencil) --遮罩 
            bg2:addChild(clipperForBg2)
        elseif showIndex == 6 then
            local fadeOut = CCFadeOut:create(0.3)
            bg1:runAction(fadeOut)

            local fadeOut2 = CCFadeOut:create(0.3)
            local updateFun = CCCallFuncN:create(updateMask)
            local seq = CCSequence:createWithTwoActions(fadeOut2,updateFun)
            bg2:runAction(seq)
        elseif showIndex == 7 then
            bg1:removeAllChildrenWithCleanup(true)
            bg1:removeFromParentAndCleanup(true)
            bg1 = nil

            bg2:removeAllChildrenWithCleanup(true)
            bg2:removeFromParentAndCleanup(true)
            bg2 = nil

            endCallBack()
        end
        showIndex = showIndex + 1
    end
    local updateFun = CCCallFuncN:create(updateMask)
    local seq = CCSequence:createWithTwoActions(delay,updateFun)
    bg1:runAction(seq)
end

--向右移动
function newGuidMgr:showLeaderPanelRight(storyStr,endCallBack,storyStep)
    if self.storyGuidPanel then
        self.storyGuidPanel:removeFromParentAndCleanup(true)
        self.storyGuidPanel = nil
    end
    local lbFontSize,lbFontColor = 22,ccc3(205,253,255)
    local function nilFun(...)
    end
    self.storyGuidPanel = LuaCCScale9Sprite:createWithSpriteFrameName("guidPanel.png",CCRect(70, 46, 1, 1),nilFun)--对话背景
    self.bgLayerStory:addChild(self.storyGuidPanel,3)


    local contentWidth = G_VisibleSizeWidth - 40
    local contentHeight
    local personSp = CCSprite:create("public/optimize/storyGuidWoman.png") --姑娘
    self:pushAddImageUrl("public/optimize/storyGuidWoman.png")
    personSp:setAnchorPoint(ccp(0,0))
    personSp:setPosition(ccp(0,5))
    self.storyGuidPanel:addChild(personSp)


    local leaderName = GetTTFLabel(getlocal("newguide3_story_role1"),lbFontSize)
    leaderName:setAnchorPoint(ccp(0,1))
    self.storyGuidPanel:addChild(leaderName)

    contentHeight = leaderName:getContentSize().height+ 30

    local contentStartX = 20 + personSp:getContentSize().width

    
    local lbMaxWidth = contentWidth - contentStartX - 20 -- 文字的最大可显示区域
    local guidLabel= GetTTFLabelWrap(storyStr,lbFontSize,CCSize(lbMaxWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    
    guidLabel:setAnchorPoint(ccp(0,1))
    self.storyGuidPanel:addChild(guidLabel) --添加文本框
    guidLabel:setColor(lbFontColor)

    contentHeight = contentHeight + guidLabel:getContentSize().height + 20
    if contentHeight < 100 then
        contentHeight = 100
    end

    self.storyGuidPanel:setContentSize(CCSizeMake(contentWidth,contentHeight))
    self.storyGuidPanel:setPosition(ccp(-G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 305))
    leaderName:setPosition(ccp(contentStartX,contentHeight - 20))
    guidLabel:setPosition(ccp(contentStartX,leaderName:getPositionY() - leaderName:getContentSize().height - 10))

    local dArrowSp = CCSprite:createWithSpriteFrameName("DownArow1.png")
    dArrowSp:setAnchorPoint(ccp(1,0))
    self.storyGuidPanel:addChild(dArrowSp)
    dArrowSp:setPosition(ccp(contentWidth,0))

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
    dArrowSp:runAction(repeatForever)


    local moveTo = CCMoveTo:create(0.5, CCPointMake(G_VisibleSizeWidth/2,self.storyGuidPanel:getPositionY()))
    local function playSoundFun()
        if storyStep then
            self:playSound(storyStep)
        end
    end
    local playFun = CCCallFuncN:create(playSoundFun)
    local seq = CCSequence:createWithTwoActions(moveTo,playFun)
    self.storyGuidPanel:runAction(seq)

    local function showNextScene()
        self.storyGuidPanelEndFun = nil

        self.storyGuidPanel:stopAllActions()
        self.storyGuidPanel:removeAllChildrenWithCleanup(true)
        self.storyGuidPanel:removeFromParentAndCleanup(true)
        self.storyGuidPanel = nil

        self:disposeAddImageUrl()
        if endCallBack then
            endCallBack()
        end
    end

    local function finishListenerFun()
        local moveTo2 = CCMoveTo:create(0.5, CCPointMake(-G_VisibleSizeWidth/2,self.storyGuidPanel:getPositionY()))
        local nextFun = CCCallFuncN:create(showNextScene)
        local seq = CCSequence:createWithTwoActions(moveTo2,nextFun)
        self.storyGuidPanel:runAction(seq)
        self:stopSound()
    end
    self.storyGuidPanelEndFun = finishListenerFun
end

--向左移动
function newGuidMgr:showLeaderPanelLeft(storyStr,endCallBack,storyStep)
    if self.storyGuidPanel then
        self.storyGuidPanel:removeFromParentAndCleanup(true)
        self.storyGuidPanel = nil
    end
    
    local lbFontSize,lbFontColor = 22,ccc3(205,253,255)

    local function nilFun(...)
    end
    self.storyGuidPanel = LuaCCScale9Sprite:createWithSpriteFrameName("guidPanel.png",CCRect(70, 46, 1, 1),nilFun)--对话背景
    self.bgLayerStory:addChild(self.storyGuidPanel,3)

    local contentWidth = G_VisibleSizeWidth - 40
    local contentHeight
    local personSp = CCSprite:create("public/optimize/storyGuidMan2.png") --姑娘
    self:pushAddImageUrl("public/optimize/storyGuidMan2.png")
    personSp:setAnchorPoint(ccp(1,0))
    self.storyGuidPanel:addChild(personSp)


    local leaderName = GetTTFLabel(getlocal("newguide3_story_role2"),lbFontSize)
    leaderName:setAnchorPoint(ccp(0,1))
    self.storyGuidPanel:addChild(leaderName)

    contentHeight = leaderName:getContentSize().height+ 30

    local contentStartX = 20 + personSp:getContentSize().width

    
    local lbMaxWidth = contentWidth - contentStartX - 20 -- 文字的最大可显示区域
    local guidLabel= GetTTFLabelWrap(storyStr,lbFontSize,CCSize(lbMaxWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    guidLabel:setAnchorPoint(ccp(0,1))
    self.storyGuidPanel:addChild(guidLabel) --添加文本框
    guidLabel:setColor(lbFontColor)

    contentHeight = contentHeight + guidLabel:getContentSize().height + 20
    if contentHeight < 100 then
        contentHeight = 100
    end

    self.storyGuidPanel:setContentSize(CCSizeMake(contentWidth,contentHeight))
    self.storyGuidPanel:setPosition(ccp(G_VisibleSizeWidth+G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 305))
    
    personSp:setPosition(ccp(contentWidth,5))
    leaderName:setPosition(ccp(20,contentHeight - 20))
    guidLabel:setPosition(ccp(20,leaderName:getPositionY() - leaderName:getContentSize().height - 10))

    local dArrowSp = CCSprite:createWithSpriteFrameName("DownArow1.png")
    dArrowSp:setAnchorPoint(ccp(1,0))
    self.storyGuidPanel:addChild(dArrowSp)
    dArrowSp:setPosition(ccp(contentWidth,0))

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
    dArrowSp:runAction(repeatForever)

    local moveTo = CCMoveTo:create(0.5, CCPointMake(G_VisibleSizeWidth/2,self.storyGuidPanel:getPositionY()))
    local function playSoundFun()
        if storyStep then
            self:playSound(storyStep)
        end
    end
    local playFun = CCCallFuncN:create(playSoundFun)
    local seq = CCSequence:createWithTwoActions(moveTo,playFun)
    self.storyGuidPanel:runAction(seq)

    local function showNextScene()
        self.storyGuidPanelEndFun = nil

        self.storyGuidPanel:stopAllActions()
        self.storyGuidPanel:removeAllChildrenWithCleanup(true)
        self.storyGuidPanel:removeFromParentAndCleanup(true)
        self.storyGuidPanel = nil

        self:disposeAddImageUrl()
        if endCallBack then
            endCallBack()
        end
    end

    local function finishListenerFun()
        local moveTo2 = CCMoveTo:create(0.5, CCPointMake(G_VisibleSizeWidth+G_VisibleSizeWidth/2,self.storyGuidPanel:getPositionY()))
        local nextFun = CCCallFuncN:create(showNextScene)
        local seq = CCSequence:createWithTwoActions(moveTo2,nextFun)
        self.storyGuidPanel:runAction(seq)
        self:stopSound()
    end
    self.storyGuidPanelEndFun = finishListenerFun
end

function newGuidMgr:pushAddImageUrl(url)
    if self.addImageUrl == nil then
        self.addImageUrl = {}
    end
    for k,v in pairs(self.addImageUrl) do
        if v == url then
           do return end
        end
    end
    table.insert(self.addImageUrl,url)
end

function newGuidMgr:disposeAddImageUrl()
    if self.addImageUrl then
        for k,v in pairs(self.addImageUrl) do
            CCTextureCache:sharedTextureCache():removeTextureForKey(v)
        end
        self.addImageUrl = nil
    end
end

function newGuidMgr:endStorysNew()
    self:disposeAddImageUrl()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/activity/acTankjianianhua.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/acTankjianianhua.pvr.ccz")

    --新版战斗图片
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage2.png")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage3.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage3.png")
    --旧版战斗图片
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/new_image_battle.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/new_image_battle.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimize/guidStoryImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/guidStoryImage.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimize/guidStoryImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimize/guidStoryImage2.pvr.ccz")
    
    if self.storyGuidPanel then
        self.storyGuidPanel:removeFromParentAndCleanup(true)
        self.storyGuidPanel = nil
    end
    self.storyGuidPanelEndFun = nil
    
    if self.bScene then
        self.bScene:dispose()
        self.bScene = nil
    end

    if self.bgLayerStory then
        self.bgLayerStory:stopAllActions()
        self.bgLayerStory:removeAllChildrenWithCleanup(true)
        self.bgLayerStory:removeFromParentAndCleanup(true)
        self.bgLayerStory=nil
    end
    if self.storySkipShan then
        self.storySkipShan:stopAllActions()
    end
    if self.storySkipBtn then
        self.storySkipBtn:removeFromParentAndCleanup(true)
        self.storySkipBtn = nil
    end

    if self.bgLayerStoryMask then
        self.bgLayerStoryMask:stopAllActions()
        self.bgLayerStoryMask:removeFromParentAndCleanup(true)
        self.bgLayerStoryMask = nil
    end
    portScene:setShow()
    mainUI:setShow()
    self:toNextStep()
end
