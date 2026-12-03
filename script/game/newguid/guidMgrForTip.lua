guidMgrForTip={
    bgLayer, --透明背景层
    panle, --对话框
    arrow, --箭头
    guidLabel, --引导文字
    dArrowSp, --倒三角箭头
    guidCfg,
    isShow,
    lastClickTaskBtnTime = nil,--上一次点击活动按钮的时间
    noShowDialog=false,--是否弹出提示点击活动按钮的ui
}



function guidMgrForTip:showGuid()
  do return end
    self.isShow = true
    if base.storyOptimizeSwitch == 1 then
      -- if G_isGermony() then
        -- self.guidCfg = {clickRect=CCRectMake(-25,150,140,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450),clickToNext=true,arrowDirect=1,arrowPos=ccp(60,380),showBlockBg = false}
      -- else
        self.guidCfg = {clickRect=CCRectMake(31,150,140,140),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,450),clickToNext=true,arrowDirect=1,arrowPos=ccp(101,380),showBlockBg = false}
      -- end
    else
      self.guidCfg = {clickRect=CCRectMake(295,-13,130,130),hasCloseBtn=true,hasPanle=true,panlePos=ccp(10,280),clickToNext=true,arrowDirect=1,arrowPos=ccp(365,200),showBlockBg = false}
    end
    local function tmpFunc()
           if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

                PlayEffect(audioCfg.mouseClick)
                self:clear()
    end

    self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
    sceneGame:addChild(self.bgLayer,8)
    self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
    self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
    self.bgLayer:setTouchPriority(-320)
    
    self.bgLayer:setOpacity(0)
    self.bgLayer:setNoSallowArea(self.guidCfg.clickRect) -- 设置可点击区域，响应点击事件区域

    if base.storyOptimizeSwitch == 1 then
      self.arrow=CCSprite:createWithSpriteFrameName("guidArrow.png")
      self:showSelectSp()
    else
      self.arrow=CCSprite:createWithSpriteFrameName("guideHelperArrow.png")
      self:showQuan()-- 显示操作需要圆圈
    end

    self:showPanle()

    self.arrow:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(self.arrow,5)
    self.arrow:setOpacity(0)


    self.arrow:setPosition(self.guidCfg.arrowPos)
    self.arrow:setRotation(0)

    local function showArrowAction()
            local aimPos=ccp(self.guidCfg.arrowPos.x,self.guidCfg.arrowPos.y-100/2)
            local mvTo=CCMoveTo:create(0.35,aimPos)
            local mvBack=CCMoveTo:create(0.35,self.guidCfg.arrowPos)
            local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
            self.arrow:runAction(CCRepeatForever:create(seq))
    end
    local fadeIn=CCFadeIn:create(0.1)
    local  ffunc=CCCallFuncN:create(showArrowAction)
    local  fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
    self.arrow:runAction(fseq)
end

function guidMgrForTip:showQuan()
    if self.quan_out == nil then
       self.quan_out = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_out.png")
       self.quan_out:setAnchorPoint(ccp(0.5,0.5))
       self.bgLayer:addChild(self.quan_out,6)
       self.quan_out:setPosition(0,0)
    end

    if self.quan == nil then 
        self.quan = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_in.png")
        self.quan:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(self.quan,6)
        self.quan:setPosition(0,0)
    end
    
    local hengLineMoveY = self.guidCfg.clickRect:getMinY() + self.guidCfg.clickRect.size.height/2
    local shuLineMoveX = self.guidCfg.clickRect:getMinX() + self.guidCfg.clickRect.size.width/2
    
    local xs = (self.guidCfg.clickRect.size.width-30)/self.quan:getContentSize().width
    local ys = (self.guidCfg.clickRect.size.height-30)/self.quan:getContentSize().height
    local scale = 1
    if xs > ys then
        scale=ys
    else
        scale=xs
    end
    
    self.quan:stopAllActions()
    local moveTo = CCMoveTo:create(0.2,CCPointMake(shuLineMoveX,hengLineMoveY))
    local scaleTo = CCScaleTo:create(0.2,scale)
    local arr = CCArray:create()
    arr:addObject(moveTo)
    arr:addObject(scaleTo)
    local seq = CCSpawn:create(arr)
    self.quan:runAction(seq)
    
    self.quan_out:stopAllActions()
    local moveTo1 = CCMoveTo:create(0.2,CCPointMake(shuLineMoveX,hengLineMoveY))
    local scaleTo1 = CCScaleTo:create(0.2,scale)
    local arr2 = CCArray:create()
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

end


function guidMgrForTip:showSelectSp()
    if self.quan_out == nil then
      self.quan_out = CCSprite:createWithSpriteFrameName("guidExternal.png")
      self.quan_out:setAnchorPoint(ccp(0.5,0.5))
      self.bgLayer:addChild(self.quan_out,6)
    else
      self.quan_out:stopAllActions()
    end

    if self.quan == nil then 
      self.quan = CCSprite:createWithSpriteFrameName("guidInternal.png")
      self.quan:setAnchorPoint(ccp(0.5,0.5))
      self.quan_out:addChild(self.quan)
      self.quan:setPosition(getCenterPoint(self.quan_out))
    else
      self.quan:stopAllActions()
    end
    
    local sy = self.guidCfg.clickRect:getMinY() + self.guidCfg.clickRect.size.height/2
    local sx = self.guidCfg.clickRect:getMinX() + self.guidCfg.clickRect.size.width/2
    self.quan_out:setPosition(sx,sy)
     
    local width=self.guidCfg.clickRect.size.width
    local height=self.guidCfg.clickRect.size.height
    if width<height then
        width=height
    end
    local spW=self.quan_out:getContentSize().width
    local scale=width/spW
    if scale>1.5 then
        scale=1.5
    end   

    local function playSelectEffect(target,angle,isScale)
        if target then
            local rotateAc=CCRotateBy:create(2,angle)
            if isScale and isScale==true then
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
    playSelectEffect(self.quan,720)
    playSelectEffect(self.quan_out,-360,true)
end

function guidMgrForTip:showPanle()

     self.panle=CCNode:create()

     local function cellClick(hd,fn,idx)

     end
     if base.storyOptimizeSwitch == 1 then
       self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("guidPanel.png",CCRect(70, 46, 1, 1),cellClick)
     else
       self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",CCRect(20, 20, 10, 10),cellClick)--对话背景
     end
     local contentSize = 100
     if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" then
        contentSize = 130
     elseif  G_getCurChoseLanguage()=="ru" then
        contentSize = 150
     end
     self.headerSprie:setContentSize(CCSizeMake(G_VisibleSize.width-20,contentSize))
     self.headerSprie:ignoreAnchorPointForPosition(false);
     self.headerSprie:setAnchorPoint(ccp(0,0));
     self.headerSprie:setTouchPriority(0)

     self.headerSprie:setOpacity(0)
    local fadeIn=CCFadeIn:create(0.1)
    self.headerSprie:runAction(fadeIn)


     self.panle:addChild(self.headerSprie,1)
     local tipStr
     if base.storyOptimizeSwitch == 1 then
       tipStr = getlocal("task_tip2")
     else
        tipStr = getlocal("task_tip")
      end
     self.guidLabel=GetTTFLabelWrap(tipStr,25,CCSize(G_VisibleSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
     self.guidLabel:setAnchorPoint(ccp(0,0.5))
     self.guidLabel:setPosition(ccp(20,self.headerSprie:getContentSize().height/2))
     self.headerSprie:addChild(self.guidLabel) --添加文本框

     self.guidLabel:setOpacity(0)
     local fadeIn=CCFadeIn:create(0.1)
     self.guidLabel:runAction(fadeIn)
     
     ----以下面板上的倒三角----
    self.dArrowSp=CCSprite:createWithSpriteFrameName("DownArow1.png")
    self.dArrowSp:setAnchorPoint(ccp(1,0))
    self.dArrowSp:setPosition(ccp(self.headerSprie:getContentSize().width,2))
    self.panle:addChild(self.dArrowSp,2)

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

    self.dArrowSp:setOpacity(0)
    local fadeIn=CCFadeIn:create(0.1)
    self.dArrowSp:runAction(fadeIn)
     ----以上面板上的倒三角----
    
    local function closeBtnHandler()

         local function callBack()
            self:clear()
            guidMgrForTip.noShowDialog = true
         end

         local function cancleCallBack()

         end
         PlayEffect(audioCfg.mouseClick)  
         local closeStr
         if base.storyOptimizeSwitch == 1 then
           closeStr = getlocal("task_tip2_close")
         else
            closeStr = getlocal("task_tip_close")
          end 
         smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),closeStr,nil,100,nil,nil,cancleCallBack)
    end
    if base.storyOptimizeSwitch == 1 then
      local closeBtnItem = GetButtonItem("guidBtn.png","guidBtn_down.png","guidBtn_down.png",closeBtnHandler)
      closeBtnItem:setAnchorPoint(CCPointMake(1,0))
      self.closeBtn = CCMenu:createWithItem(closeBtnItem)
      self.closeBtn:setPosition(self.headerSprie:getContentSize().width-30,self.headerSprie:getContentSize().height-6)
    else
      self.closeBtn= LuaCCSprite:createWithSpriteFrameName("GuideClose.png",closeBtnHandler)
      self.closeBtn:setPosition(self.headerSprie:getContentSize().width-self.closeBtn:getContentSize().width/2,self.headerSprie:getContentSize().height+self.closeBtn:getContentSize().height/2-3)
    end
    self.closeBtn:setTouchPriority(-321)
    self.headerSprie:addChild(self.closeBtn)
    self.closeBtn:setOpacity(0)
    local fadeIn=CCFadeIn:create(0.1)
    self.closeBtn:runAction(fadeIn)

    self.bgLayer:addChild(self.panle,4)
    self.panle:setPosition(self.guidCfg.panlePos)

    -- 需要点击屏幕执行下一步时等待6秒自动跳转
    local delay = CCDelayTime:create(6)
    local function clickTmpFun()
        self:clear()
    end
    local nextFun = CCCallFuncN:create(clickTmpFun)
    local seq = CCSequence:createWithTwoActions(delay,nextFun)
    self.bgLayer:runAction(seq)

end

function guidMgrForTip:tick()
      if newGuidMgr:isNewGuiding() == true or playerVoApi:getPlayerLevel() >6 or guidMgrForTip.noShowDialog == true then
        if guidMgrForTip.isShow == true then
            guidMgrForTip:clear(false)
        end
        do
          return
        end
      end

      local hasDialog = true
      if (base.allShowedCommonDialog==0 and base.allShowedSmallDialog==0 and SizeOfTable(G_SmallDialogDialogTb)==0) then
          hasDialog = false
      end
      --print("guidMgrForTip: ",hasDialog,guidMgrForTip.isShow,base.allShowedCommonDialog,base.allShowedSmallDialog,SizeOfTable(G_SmallDialogDialogTb))
      if hasDialog and guidMgrForTip.isShow == true then
         guidMgrForTip:clear(false)
      end
end


function guidMgrForTip:clear(resetTime)
    print("清理任务提示相关ui")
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
    self.panle=nil
    self.arrow=nil
    self.guidLabel=nil
    self.headerSprie=nil
    self.dArrowSp=nil
    if resetTime ~= false then
        self.lastClickTaskBtnTime = base.serverTime
    end
    self.isShow = nil
    self.closeBtn = nil
end


