newGuidMgr={
    curStep=1, --当前小步
    curTask=1, --当前大步
    bgLayer, --透明背景层
    -- bgLayer1, --透明背景层
    panle, --对话框
    arrow, --箭头
    guidLabel, --引导文字
    isGuiding=false,
    selectSp, --选中框
    closeBtn,
    dArrowSp, --倒三角箭头
    isTextGoing=false,--新手引导文字是否动画
    -- fastTickNum=0,
    waitToNext,
    waitSkip,-- 等待跳过
    waitFight,-- 等待战斗结果
    doItAlready,-- 已经执行过了需要等待
    stencilPoint,-- 遮盖窗口坐标
    storyMapDialog,-- 初始关卡面板
    path,--配置文件的路径
    bgLayerStory,
    storySp,
    wordLayer,--文字层
    wordLbTb,--文字集合
    storyChildren,
    addImageUrl,--所有加载过的图片的URL
    path,--配置路径
}

function newGuidMgr:setCurTask(cTask)
    if G_isIphone5()==true or G_isIphoneX() == true then
        require "luascript/script/config/gameconfig/newGuidCfg_i5"
        self.path = "luascript/script/config/gameconfig/newGuidCfg_i5"
    else
        require "luascript/script/config/gameconfig/newGuidCfg"
        self.path = "luascript/script/config/gameconfig/newGuidCfg"
    end
    --德国的新手引导任务框位置调整了
    -- if G_isGermony() then
    --     for k,v in pairs(newGuidCfg) do
    --         -- print("xxxxxxx......22",v.stepId)
    --         if v.stepId==38 then
    --             v.clickRect=CCRectMake(-25,150,140,140)
    --             v.arrowPos=ccp(60,380)
    --         end
    --     end
    -- end
    local step
    local dataKey="newGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if cTask > 0 and localData and localData ~= "" and tonumber(localData) ~= base.newGuid then
        playerVoApi:setTutorial(9)
        step = 31
    else
        if cTask == 0 then
            CCUserDefault:sharedUserDefault():setStringForKey(dataKey,base.newGuid)
            CCUserDefault:sharedUserDefault():flush()
            -- local musicSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")
            -- if musicSetting==2 then
                PlayBackGroundEffect(audioCfg.battleGround)
            --     SimpleAudioEngine:sharedEngine():setBackgroundMusicVolume(1)
            -- end
        end

        -- if base.newGuid == 1 then--带剧情版本
        --     newGuidCfg[1].toStepId = 32
        -- end

        local taskStepTb={1,2,5,8,14,19,24,24,24,31}-- 步骤的开始
        step = taskStepTb[cTask+1]
        if step > 14 and step < 31 then
            local unlockChapterNum = tonumber(checkPointVoApi:getUnlockChapterNum())--已解锁关卡数
            --打关卡对应步骤
            -- if unlockChapterNum < 2 and step > 14 then
            if unlockChapterNum < 2 then
                step = 14
            -- elseif unlockChapterNum < 3 and step > 24 then
            --     step = 24
            end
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


function newGuidMgr:showGuid()
    self.isGuiding=true
    base:addNeedRefresh(self)
    print("self.curStep=",self.curStep)
    local oldGuidCfg = newGuidCfg[self.curStep]
    local guidCfg = G_clone(oldGuidCfg)

    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        if guidCfg.stepId==19 then -- 点击人物信息按钮
            local oldClickRect = guidCfg.clickRect
            local newClickRect = CCRectMake(oldClickRect:getMinX(),oldClickRect:getMinY()+52,oldClickRect.size.width-15,oldClickRect.size.height-52)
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
            local addY = 30
            if G_isIphone5()==true then
                addY = 22
            elseif G_isIphoneX() == true then
                addY = 24
            end
            local newClickRect = CCRectMake(oldClickRect:getMinX() + 10,oldClickRect:getMinY()+addY,oldClickRect.size.width,oldClickRect.size.height)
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

    if self.clipper~=nil then
        self.clipper:removeFromParentAndCleanup(true)
        self.clipper=nil
    end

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
        if self.curStep == 1 then
            self:showStory()
        end
    end
    
    self.bgLayer:setOpacity(0)

    if guidCfg.clickRect~=nil then
        self.bgLayer:setNoSallowArea(guidCfg.clickRect) -- 设置可点击区域，响应点击事件区域
        self:showQuan(true)-- 显示操作需要圆圈
    else
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
        self:showQuan(false)-- 显示操作需要圆圈
    end

    if guidCfg.clickRect~=nil and guidCfg.showBlockBg == nil then --添加点击区域图标
           if self.blackFogSp then
            self.blackFogSp:setVisible(false)
           end
           if self.clipper~=nil then
                self.clipper:removeFromParentAndCleanup(true)
                self.clipper=nil
           end
            if self.stencilPoint == nil then
               self.stencilPoint = CCPointMake(0,0)
            end
            self.clipLayer=CCLayerColor:create(ccc4(0,0,0,100))

             -- 添加黑色迷雾效果
            local blackFogSp = CCSprite:createWithSpriteFrameName("story_scene_black1.png")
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
            self.stencil:setPosition(self.stencilPoint)
            -- self.stencil:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            self.clipper:setStencil(self.stencil) --遮罩
            self.clipper:addChild(self.clipLayer)
            self.bgLayer:addChild(self.clipper,2)
            -- self.clipper:setVisible(false)
            
            self.stencilPoint = CCPointMake(guidCfg.clickRect:getMinX()+6,guidCfg.clickRect:getMinY()+5)
            local moveTo = CCMoveTo:create(0.2,self.stencilPoint)
            self.stencil:runAction(moveTo)
    else
        if self.clipper~=nil then
                self.clipper:removeFromParentAndCleanup(true)
                self.clipper=nil
        end
        if self.blackFogSp then
            if guidCfg.showBlockBg == true then --true 不显示clip，显示黑色背景
                self.blackFogSp:setVisible(true)
            elseif guidCfg.showBlockBg == false then -- false 不显示clip 不显示黑色迷雾效果
                self.blackFogSp:setVisible(false)
            end
        end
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
        self.arrow=CCSprite:createWithSpriteFrameName("guideHelperArrow.png")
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
    -- 只要执行到下一步就不再等待
    self.waitToNext = false

    if self.bgLayer~=nil then
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end

    if self.clipper then
        self.clipper:removeFromParentAndCleanup(true)
        self.clipper=nil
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
        -- if base.newGuid == 1 and lastStep == 1 and self.curStep ~= 32 then
        --     self.curStep = 32 
        -- end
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
    elseif self.curStep==32 then
        print("endTs: ", base.serverTime)

        local t1={[1]={"a10035",500},[2]={"a10005",500},[3]={"a10005",500},[4]={"a10015",500},[5]={"a10015",500},[6]={"a10025",500}}
        local t2={[1]={"a10082",1000},[2]={"a10093",1000},[3]={"a10123",1000},[4]={"a10053",1000},[5]={"a10113",1000},[6]={"a10063",1000}}
        local data={data={report={p={{getlocal("mysticalFleet"),60,1,1000},{playerVoApi:getPlayerName(),80,0,1000}},d={{"278438-981","278438-992","278438-988","0","0","278438-983"},{"1744302-0","2325736-103","2325736-103","3953752-0-1","1976876-0","5814340-0-1"},{"65962-976","57359-990","57359-986"},{"2831390-0","2831390-0"}},t={t1,t2}}}}
        battleScene:initData(data)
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

function newGuidMgr:setHide()
    if self.panle ~= nil then
        self.panle:stopAllActions()
        self.panle:setVisible(false) --对话框
    end
    
    if self.arrow ~= nil then -- 指示箭头
        self.arrow:stopAllActions()
        self.arrow:setVisible(false)
    end

    if self.quan ~= nil then
        self.quan:setVisible(false)
    end
    if self.quan_out ~= nil then
        self.quan_out:setVisible(false)
    end
end

function newGuidMgr:showQuan(show)
    if show then  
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
            local addY = 30
            if G_isIphone5()==true then
                addY = 22
            elseif G_isIphoneX() == true then
                addY = 24
            end
            local newClickRect = CCRectMake(oldClickRect:getMinX() + 10,oldClickRect:getMinY()+addY,oldClickRect.size.width,oldClickRect.size.height)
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

        if self.quan_out == nil then
           self.quan_out = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_out.png")
           self.quan_out:setAnchorPoint(ccp(0.5,0.5))
           self.bgLayer:addChild(self.quan_out,6)
           self.quan_out:setPosition(0,0)
           self.quan_out:setOpacity(0)
        end

        if self.quan == nil then 
            self.quan = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_in.png")
            self.quan:setAnchorPoint(ccp(0.5,0.5))
            self.bgLayer:addChild(self.quan,6)
            self.quan:setPosition(0,0)
            self.quan:setOpacity(0)
        end
        
        local hengLineMoveY = guidCfg.clickRect:getMinY() + guidCfg.clickRect.size.height/2
        local shuLineMoveX = guidCfg.clickRect:getMinX() + guidCfg.clickRect.size.width/2
        
        local xs = (guidCfg.clickRect.size.width-30)/self.quan:getContentSize().width
        local ys = (guidCfg.clickRect.size.height-30)/self.quan:getContentSize().height
        local scale = 1
        if xs > ys then
            scale=ys
        else
            scale=xs
        end
        
        self.quan:stopAllActions()
        local fadeIn = CCFadeIn:create(0.2)
        local moveTo = CCMoveTo:create(0.2,CCPointMake(shuLineMoveX,hengLineMoveY))
        local scaleTo = CCScaleTo:create(0.2,scale)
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
        local moveTo1 = CCMoveTo:create(0.2,CCPointMake(shuLineMoveX,hengLineMoveY))
        local scaleTo1 = CCScaleTo:create(0.2,scale)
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

        local scaleto = CCScaleTo:create(0.5,scale-0.1,scale-0.1)
        local scaleBack = CCScaleTo:create(0.5,scale+0.1,scale+0.1)
        local seq=CCSequence:createWithTwoActions(scaleto,scaleBack)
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

function newGuidMgr:showPanle()
    
    local guidCfg=newGuidCfg[self.curStep]
    if base.medalSwitch == 1 then
        if guidCfg.stepId == 20 then
            guidCfg.panlePos = ccp(10,G_VisibleSizeHeight-760)
            guidCfg.arrowPos = ccp(171,G_VisibleSizeHeight-460)
            guidCfg.arrowDirect = 5
            guidCfg.clickRect = CCRectMake(320,G_VisibleSizeHeight-543,298,165)
        end
    end
    if self.panle==nil then
         self.panle=CCNode:create()

         self.gn=CCSprite:create("boatImage/guide/guide.png") --姑娘
         self.gn:setAnchorPoint(ccp(0,0))

         local contentHeight = 100
         if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
            contentHeight = 130
         elseif G_getCurChoseLanguage()=="ru"  then
            contentHeight = 150
         end

         self.gn:setPosition(ccp(30,contentHeight))
         self.panle:addChild(self.gn,2)
         
         local rect = CCRect(0, 0, 50, 50);
         local capInSet = CCRect(20, 20, 10, 10);
         local function cellClick(hd,fn,idx)

         end
         self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",capInSet,cellClick)--对话背景
         
         self.headerSprie:setContentSize(CCSizeMake(G_VisibleSize.width-20,contentHeight))
         self.headerSprie:ignoreAnchorPointForPosition(false);
         self.headerSprie:setAnchorPoint(ccp(0,0));
         self.headerSprie:setTouchPriority(0)

         self.panle:addChild(self.headerSprie,1)
         self.guidLabel=GetTTFLabelWrap("",25,CCSize(G_VisibleSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
         self.guidLabel:setAnchorPoint(ccp(0,0.5))
         self.guidLabel:setPosition(ccp(10,self.headerSprie:getContentSize().height/2))
         self.headerSprie:addChild(self.guidLabel) --添加文本框
         
         ----以下面板上的倒三角----
        self.dArrowSp=CCSprite:createWithSpriteFrameName("DownArow1.png")
        self.dArrowSp:setAnchorPoint(ccp(1,0))
        self.dArrowSp:setPosition(ccp(self.headerSprie:getContentSize().width,2))
        self.panle:addChild(self.dArrowSp,2)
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
        self.closeBtn= LuaCCSprite:createWithSpriteFrameName("GuideClose.png",closeBtnHandler)
        self.closeBtn:setPosition(self.headerSprie:getContentSize().width-self.closeBtn:getContentSize().width/2,self.headerSprie:getContentSize().height+self.closeBtn:getContentSize().height/2-3)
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


function newGuidMgr:tick()
end

function newGuidMgr:isNewGuiding()
    return self.isGuiding
end

function newGuidMgr:endNewGuid()
    base:removeFromNeedRefresh(self)
    G_getGMautoNote()
    --base.nextDay=1
    require "luascript/script/componet/popDialog"
    popDialog:createNewGuid(sceneGame,30,getlocal("newGiftTitle"))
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

    if self.clipper~=nil then
        self.clipper:removeFromParentAndCleanup(true)
        self.clipper=nil
    end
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
    self.stencilPoint = nil
    self.storyMapDialog = nil
    if self.path then
        package.loaded[self.path] = nil
        self.path = nil
    end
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


function newGuidMgr:showStory()
    statisticsHelper:tutorial(0,1)
    self.storyChildren = {}
    self.addImageUrl = {}
    self.bgLayerStory=CCLayerColor:create(ccc4(0,0,0,255))--CCLayer:create()
    self.bgLayer:addChild(self.bgLayerStory,4)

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
