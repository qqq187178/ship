guidMgrForTask={
    bgLayer, --透明背景层
    panle, --对话框
    arrow, --箭头
    guidLabel, --引导文字
    guidCfg,
    isShow,
    step,
    bg,
}

function guidMgrForTask:getGuidCfg()
  local theGuidCfg
  if G_isIphoneX()==true then
      theGuidCfg = {-- 5机型的高度+114
        -- 引导主线任务，task={任务id,任务状态（1完成等待领奖，0未完成，出现在面板上等待完成）}
        {stepId=1,task = {375,1},clickRect=CCRectMake(G_SW-160,G_SH-360,150,150),panlePos=ccp(10,651-200),arrowPos=ccp(G_SW-85,871-200)},
        {stepId=2,task = {232,1},clickRect=CCRectMake(G_SW-160,G_SH-360,150,150),panlePos=ccp(10,651-200),arrowPos=ccp(G_SW-85,871-200)},
        {stepId=3,task = {8,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=4,task = {9,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=5,task = {9,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=6,task = {10,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=7,task = {10,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=8,task = {11,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=9,task = {11,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=10,task = {12,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=11,task = {12,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},
        {stepId=12,task = {375,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,396),arrowPos=ccp(G_SW-85,616)},-- 提示玩家领奖
        }
  elseif G_isIphone5()==true then
      theGuidCfg = {
        -- 引导主线任务，task={任务id,任务状态（1完成等待领奖，0未完成，出现在面板上等待完成）}
        {stepId=1,task = {375,1},clickRect=CCRectMake(G_SW-160,G_SH-360,150,150),panlePos=ccp(10,537-200),arrowPos=ccp(G_SW-85,757-200)},
        {stepId=2,task = {232,1},clickRect=CCRectMake(G_SW-160,G_SH-360,150,150),panlePos=ccp(10,537-200),arrowPos=ccp(G_SW-85,757-200)},
        {stepId=3,task = {8,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=4,task = {9,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=5,task = {9,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=6,task = {10,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=7,task = {10,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=8,task = {11,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=9,task = {11,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=10,task = {12,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=11,task = {12,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},
        {stepId=12,task = {375,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,282),arrowPos=ccp(G_SW-85,502)},-- 提示玩家领奖
        }
  else
      theGuidCfg = {-- 5机型的高度-175
        -- 引导主线任务，task={任务id,任务状态（1完成等待领奖，0未完成，出现在面板上等待完成）}
        {stepId=1,task = {375,1},clickRect=CCRectMake(G_SW-160,G_SH-360,150,150),panlePos=ccp(10,362-200),arrowPos=ccp(G_SW-85,582-200)},
        {stepId=2,task = {232,1},clickRect=CCRectMake(G_SW-160,G_SH-360,150,150),panlePos=ccp(10,362-200),arrowPos=ccp(G_SW-85,582-200)},
        {stepId=3,task = {8,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=4,task = {9,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=5,task = {9,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=6,task = {10,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=7,task = {10,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=8,task = {11,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=9,task = {11,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=10,task = {12,0},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=11,task = {12,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},
        {stepId=12,task = {375,1},clickRect=CCRectMake(G_SW-160,G_SH-520,150,150),panlePos=ccp(10,67),arrowPos=ccp(G_SW-85,287)},-- 提示玩家领奖
        }
  end
  return theGuidCfg
end

function guidMgrForTask:getCurrentStep()
    --taskVoApi:isCompletedTask(v.task[1],false)  判断该任务是否已经完成
    --taskVoApi:getCurrentTaskBySid(v.task[1]) ~= nil 判断该任务是否显示在面板上等待完成
    local theGuidCfg = guidMgrForTask:getGuidCfg()
    self.guidId = nil
    for k,v in pairs(theGuidCfg) do
      if v.task[2] == 1 and taskVoApi:isCompletedTask(v.task[1],false) == true then
        self.guidId = v.task[1]
         return v.stepId
      elseif v.task[2] == 0 and taskVoApi:isCompletedTask(v.task[1],false) == false and taskVoApi:getCurrentTaskBySid(v.task[1]) ~= nil then
        --   if taskVoApi:getCompletedTasksLen() > 0 then
        --     return 12 
        --   else
        self.guidId = v.task[1]
            return v.stepId
        --   end
      end
    end
    return nil
end

function guidMgrForTask:showGuid(layerNum,step)
    if self.isShow == true then
      self:clear()
    end
    self.isShow = true
    self.step = step
    if self.step == nil then
        do
         return
        end
    end
    print("~~~~~~~~~显示任务引导~~~~~~~~~",self.step)
    local theGuidCfg = guidMgrForTask:getGuidCfg()
    self.guidCfg = G_clone(theGuidCfg[self.step])
    local mainTask = taskVoApi:getMainTask()
    if mainTask == nil and self.step > 2 then
        if G_isIphoneX()==true then
            self.guidCfg = {stepId=self.step,task = self.guidCfg.task,clickRect=CCRectMake(G_SW-160,G_SH-370,150,150),panlePos=ccp(10,525-50),arrowPos=ccp(G_SW-85,745-50)}
        elseif G_isIphone5()==true then
            self.guidCfg = {stepId=self.step,task = self.guidCfg.task,clickRect=CCRectMake(G_SW-160,G_SH-370,150,150),panlePos=ccp(10,525-50),arrowPos=ccp(G_SW-85,745-50)}
        else
            self.guidCfg = {stepId=self.step,task = self.guidCfg.task,clickRect=CCRectMake(G_SW-160,G_SH-370,150,150),panlePos=ccp(10,350-50),arrowPos=ccp(G_SW-85,570-50)}
        end
    end

    local movePosY = 0
    local numType1 = taskVoApi:getCurrentNumByType(1)
	local numType2 = taskVoApi:getCurrentNumByType(2)
    local showTasks = taskVoApi:getCurrentTasks()
    for k, v in pairs(showTasks) do
        if self.guidId and v.sid==self.guidId and self.step > 2 then
            if k > numType1+numType2 then
                self.guidCfg.clickRect = CCRectMake(self.guidCfg.clickRect:getMinX(),self.guidCfg.clickRect:getMinY()-50-(k-1)*119,self.guidCfg.clickRect.size.width,self.guidCfg.clickRect.size.height)
                self.guidCfg.arrowPos.y = self.guidCfg.arrowPos.y - 50-(k-1)*119
                self.guidCfg.panlePos.y = self.guidCfg.panlePos.y - 50-(k-1)*119
            elseif k > numType1 then
                self.guidCfg.clickRect = CCRectMake(self.guidCfg.clickRect:getMinX(),self.guidCfg.clickRect:getMinY()-25-(k-1)*119,self.guidCfg.clickRect.size.width,self.guidCfg.clickRect.size.height)
                self.guidCfg.arrowPos.y = self.guidCfg.arrowPos.y - 25-(k-1)*119
                self.guidCfg.panlePos.y = self.guidCfg.panlePos.y - 25-(k-1)*119
            else
                self.guidCfg.clickRect = CCRectMake(self.guidCfg.clickRect:getMinX(),self.guidCfg.clickRect:getMinY()-(k-1)*119,self.guidCfg.clickRect.size.width,self.guidCfg.clickRect.size.height)
                self.guidCfg.arrowPos.y = self.guidCfg.arrowPos.y -(k-1)*119
                self.guidCfg.panlePos.y = self.guidCfg.panlePos.y -(k-1)*119
            end
        end
    end

    


    if self.bgLayer == nil then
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
        sceneGame:addChild(self.bgLayer,layerNum)
        self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.bgLayer:setTouchPriority(-320)
        self.bgLayer:setNoSallowArea(CCRectMake(0,0,G_VisibleSize.width,G_VisibleSize.height))
        
        self.bgLayer:setOpacity(0)


        self.arrow=CCSprite:createWithSpriteFrameName("guideHelperArrow.png")
        self.arrow:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(self.arrow,5)
        
        self.arrow:setRotation(180)
    end

    -- self.bgLayer:setNoSallowArea(self.guidCfg.clickRect) -- 设置可点击区域，响应点击事件区域
    
    self:showQuan()-- 显示操作需要圆圈

    self:showPanle()

    
    self.arrow:stopAllActions()
    self.arrow:setPosition(self.guidCfg.arrowPos)
    -- self.arrow:setOpacity(0)

    local function showArrowAction()
            local aimPos=ccp(self.guidCfg.arrowPos.x,self.guidCfg.arrowPos.y-100/2)
            local mvTo=CCMoveTo:create(0.35,aimPos)
            local mvBack=CCMoveTo:create(0.35,self.guidCfg.arrowPos)
            local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
            self.arrow:runAction(CCRepeatForever:create(seq))
    end
    showArrowAction()
    -- local fadeIn=CCFadeIn:create(0.1)
    -- local  ffunc=CCCallFuncN:create(showArrowAction)
    -- local  fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
    -- self.arrow:runAction(fseq)
end

function guidMgrForTask:showQuan()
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
    self.quan:setPosition(shuLineMoveX,hengLineMoveY)
    self.quan:setScale(scale)
    -- self.quan:setOpacity(0)
    
    self.quan_out:stopAllActions()
    self.quan_out:setPosition(shuLineMoveX,hengLineMoveY)
    self.quan_out:setScale(scale)
    -- self.quan_out:setOpacity(0)
    
    local function showQuanAction()
            local rotate = CCRotateBy:create(1, 90)
            local repeatRotate = CCRepeatForever:create(rotate)
            self.quan:runAction(repeatRotate)
    end
    -- local fadeIn=CCFadeIn:create(0.1)
    -- local  ffunc=CCCallFuncN:create(showQuanAction)
    -- local  fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
    -- self.quan:runAction(fseq)
    showQuanAction()

    
    local function showQuanOutAction()
            local scaleto = CCScaleTo:create(0.5,scale-0.1,scale-0.1)
            local scaleBack = CCScaleTo:create(0.5,scale+0.1,scale+0.1)
            local seq=CCSequence:createWithTwoActions(scaleto,scaleBack)
            local repeatRotate = CCRepeatForever:create(seq)
            self.quan_out:runAction(repeatRotate)
    end
    -- local fadeIn2=CCFadeIn:create(0.1)
    -- local  ffunc2=CCCallFuncN:create(showQuanOutAction)
    -- local  fseq2=CCSequence:createWithTwoActions(fadeIn2,ffunc2)
    -- self.quan_out:runAction(fseq2)
    showQuanOutAction()
end

function guidMgrForTask:showPanle()
    if self.panle == nil then
       self.panle=CCNode:create()

       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(20, 20, 10, 10);
       local function cellClick(hd,fn,idx)

       end
       self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("GuidePanel.png",capInSet,cellClick)--对话背景
       self.headerSprie:setContentSize(CCSizeMake(G_VisibleSize.width-20,100))
       self.headerSprie:ignoreAnchorPointForPosition(false);
       self.headerSprie:setAnchorPoint(ccp(0,0));
       self.headerSprie:setTouchPriority(0)

       


       self.panle:addChild(self.headerSprie,1)
       self.guidLabel=GetTTFLabelWrap("",25,CCSize(G_VisibleSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
       self.guidLabel:setAnchorPoint(ccp(0,0.5))
       self.guidLabel:setPosition(ccp(10,self.headerSprie:getContentSize().height/2))
       self.headerSprie:addChild(self.guidLabel) --添加文本框

       
       
       self.bgLayer:addChild(self.panle,4)
       self.panle:setPosition(self.guidCfg.panlePos)
    end
    
    -- self.headerSprie:stopAllActions()
    -- self.headerSprie:setOpacity(0)
    -- local fadeIn=CCFadeIn:create(0.1)
    -- self.headerSprie:runAction(fadeIn)
    
    -- self.guidLabel:stopAllActions()
    self.guidLabel:setString(getlocal("guidMgrForTask_"..self.step))
    -- self.guidLabel:setOpacity(0)
    -- local fadeIn=CCFadeIn:create(0.1)
    -- self.guidLabel:runAction(fadeIn)

    self.panle:setPosition(self.guidCfg.panlePos)
end

function guidMgrForTask:tick()
end


function guidMgrForTask:clear()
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
    if self.arrow ~= nil then
      self.arrow:stopAllActions()
      self.arrow=nil
    end
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.panle=nil
    self.guidLabel=nil
    self.headerSprie=nil
    self.isShow = nil
    self.step = nil
end


