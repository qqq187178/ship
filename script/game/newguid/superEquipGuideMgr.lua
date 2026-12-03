superEquipGuideMgr=
{
    curStep, --当前小步
    bgLayer, --透明背景层
    panle, --对话框
    arrow, --箭头
    guidLabel, --引导文字
    selectSp, --选中框
    closeBtn,
    dArrowSp, --倒三角箭头
    isGuiding,
    require "luascript/script/config/gameconfig/superEquipGuidCfg",
}

function superEquipGuideMgr:setCurStep(cStep)
    self.curStep=cStep
    self:showGuid()
end

function superEquipGuideMgr:showGuid()
    self.isGuiding=true
    if redEquipVoApi:isOpen()==false then
        superEquipGuidCfg[2].panlePos = ccp(10,500)
        superEquipGuidCfg[2].arrowPos = ccp(515,400)
        if G_isIphoneX() == true then
            superEquipGuidCfg[2].clickRect = CCRectMake(420,243,180,90)
        elseif G_isIphone5()==false then
            superEquipGuidCfg[2].clickRect = CCRectMake(420,185,180,90)
        else
            superEquipGuidCfg[2].clickRect = CCRectMake(420,226,180,90)
        end
    end

    local function tmpFunc()
        if superEquipGuidCfg[self.curStep].clickToNext==true then --点击屏幕跳入下一步
            PlayEffect(audioCfg.mouseClick)
            self:toNextStep()
        end
    end
    if self.bgLayer==nil then
        self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
        self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.bgLayer:setTouchPriority(-320)
        self.bgLayer:setOpacity(0)
        sceneGame:addChild(self.bgLayer,8) --背景透明遮挡层，第7层    
    end

    local guidCfg=superEquipGuidCfg[self.curStep]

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
function superEquipGuideMgr:toNextStep(nextId)
    if self.isGuiding == nil then
        do return end
    end
    if self.bgLayer~=nil then
        self.bgLayer:setNoSallowArea(CCRect(-1000,-1000,1,1))
    end    
    if nextId~=nil then
        self.curStep=nextId
    else
        self.curStep=superEquipGuidCfg[self.curStep].toStepId
    end
    if(self.curStep~=nil)then
        self:showGuid()
    else
        self:endNewGuid()
    end
end

function superEquipGuideMgr:showPanle()
    local guidCfg=superEquipGuidCfg[self.curStep]
    if guidCfg.hasPanle==true then
        if self.panle==nil then
            self.panle=CCNode:create()
            self.bgLayer:addChild(self.panle)
            local rect = CCRect(0, 0, 50, 50);
            local capInSet = CCRect(20, 20, 10, 10);
            local function cellClick(hd,fn,idx)
            end
            self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",capInSet,cellClick)--对话背景
            self.headerSprie:setContentSize(CCSizeMake(G_VisibleSize.width-20,120))
            self.headerSprie:ignoreAnchorPointForPosition(false);
            self.headerSprie:setAnchorPoint(ccp(0,0));
            self.headerSprie:setTouchPriority(0)
            self.panle:addChild(self.headerSprie)

            self.guidLabel=GetTTFLabelWrap("",25,CCSize(G_VisibleSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            self.guidLabel:setAnchorPoint(ccp(0,0.5))
            self.guidLabel:setPosition(ccp(10,self.headerSprie:getContentSize().height/2))
            self.headerSprie:addChild(self.guidLabel) --添加文本框
        end
        if guidCfg.showGirl==true and self.gn == nil then
            if platCfg.platCfgChangeGuideUI[G_curPlatName()] then
                self.gn=CCSprite:create("boatImage/guide/guide.png")
            else
                self.gn=CCSprite:createWithSpriteFrameName("GuideCharacter.png") --姑娘
            end
            self.gn:setAnchorPoint(ccp(0,0))
            self.gn:setPosition(ccp(30,100))
            self.panle:addChild(self.gn)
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
                guidCfg=superEquipGuidCfg[self.curStep]
                if guidCfg.hasCloseBtn~=true then
                    do return end
                end
                local function callBack()
                    self:endNewGuid()
                end
                PlayEffect(audioCfg.mouseClick)   
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("guide_skip_prompt"),nil,100)
            end
            self.closeBtn= LuaCCSprite:createWithSpriteFrameName("GuideClose.png",closeBtnHandler)
            self.closeBtn:setPosition(self.headerSprie:getContentSize().width-self.closeBtn:getContentSize().width/2,self.headerSprie:getContentSize().height+self.closeBtn:getContentSize().height/2-3)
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
            self.dArrowSp=CCSprite:createWithSpriteFrameName("DownArow1.png")
            local spcArr=CCArray:create()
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
            self.guidLabel:setString(getlocal("superEquip_guide_tip_"..self.curStep))
            self.guidLabel:stopAllActions()
            self.guidLabel:setVisible(false)
        end

        if self.headerSprie~=nil then
            self.headerSprie:stopAllActions()
            self.headerSprie:setOpacity(0)
        end
        
        self.panle:setPosition(guidCfg.panlePos)
        self.panle:stopAllActions()
        local function showP()
            if self.headerSprie~=nil then
                local fadeIn=CCFadeIn:create(0.3)
                self.headerSprie:runAction(fadeIn)
            end            
            if guidCfg.showGirl==true and self.gn~=nil then
                local fadeIn=CCFadeIn:create(0.3)
                self.gn:setOpacity(0)
                self.gn:setVisible(true)
                self.gn:runAction(fadeIn)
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

function superEquipGuideMgr:endNewGuid()
    self.isGuiding=nil
    superEquipVoApi:setGuideFlag()
    if self.bgLayer~=nil then
        self.bgLayer:removeAllChildrenWithCleanup(true)
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.selectSp=nil
    self.panle=nil
    self.arrow=nil
    self.guidLabel=nil
    self.closeBtn=nil
    self.headerSprie=nil
    self.gn=nil
    self.dArrowSp=nil
    self.curStep=nil
end