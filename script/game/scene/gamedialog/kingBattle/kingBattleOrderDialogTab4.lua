-- 王者之争 王者之证（战令）第4页 成就任务
kingBattleOrderDialogTab4=commonDialog:new()

function kingBattleOrderDialogTab4:new(topSp)
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.topSp = topSp
    return nc
end 

function kingBattleOrderDialogTab4:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function kingBattleOrderDialogTab4:initTableView()
    local vo=kingBattleVoApi:getAcVo()
    local info=vo.acCfg.taskList2
    self.tvH=125*#info+50
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.topSp:getPositionY()-self.topSp:getContentSize().height-40),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,30))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    -- local lbBkg1=LuaCCScale9Sprite:createWithSpriteFrameName("acSjbzl_titleDi.png",CCRect(0, 0, 0, 0),function()end)
    -- lbBkg1:setAnchorPoint(ccp(0,1))
    -- lbBkg1:setContentSize(CCSize(600,40))
    -- lbBkg1:setPosition(20,self.topSp:getPositionY()-self.topSp:getContentSize().height-20)
    -- self.bgLayer:addChild(lbBkg1)

    -- local lb1=GetTTFLabel(getlocal("ac_ryml_lb10"),G_getLS(22,18))
    -- lb1:setAnchorPoint(ccp(0.5, 0.5))
    -- lb1:setPosition(lbBkg1:getContentSize().width*0.2,lbBkg1:getContentSize().height*0.5)
    -- lbBkg1:addChild(lb1)
    -- -- lb1:setColor(G_subTitleColor)

    -- local lb2=GetTTFLabel(getlocal("ac_ryml_lb11"),G_getLS(22,18))
    -- lb2:setAnchorPoint(ccp(0.5, 0.5))
    -- lb2:setPosition(lbBkg1:getContentSize().width*0.6,lbBkg1:getContentSize().height*0.5)
    -- lbBkg1:addChild(lb2)
    -- -- lb2:setColor(G_subTitleColor)

    -- local curWeekLb=GetTTFLabelWrap(getlocal("ac_ryml_lb20",{vo.t}),18,CCSizeMake(600,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- curWeekLb:setAnchorPoint(ccp(0.5, 0.5))
    -- curWeekLb:setColor(ccc3(58,96,83))
    -- curWeekLb:setPosition(G_VisibleSizeWidth*0.5,lbBkg1:getPositionY()-lbBkg1:getContentSize().height-5)
    -- self.bgLayer:addChild(curWeekLb)

    self:updateUI()
end

function kingBattleOrderDialogTab4:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=kingBattleVoApi:getAcVo()
    local info=vo.acCfg.taskList2

    local cellH=self.tvH-5
    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2), function () end)
    cellBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, cellH))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setOpacity(0)
    cellBkg:setPosition(20,5)
    cell:addChild(cellBkg)

    for k1,v1 in pairs(info) do
      local bg = "kingBattle_order_taskBg3.png"
        local infoBg =LuaCCScale9Sprite:createWithSpriteFrameName(bg, CCRect(0, 0, 0, 0),function()end)
        infoBg:setContentSize(CCSizeMake(cellBkg:getContentSize().width,120))
        infoBg:setAnchorPoint(ccp(0.5,0))
        infoBg:setPosition(cellBkg:getContentSize().width*0.5,cellH-125*k1+5)
        cellBkg:addChild(infoBg,1)

        local expIcon = CCSprite:createWithSpriteFrameName("ac_ryml_exp.png")
        expIcon:setAnchorPoint(ccp(0.5,0.5))
        expIcon:setScale(90/expIcon:getContentSize().width)
        expIcon:setPosition(ccp(55,infoBg:getContentSize().height*0.5+10))
        infoBg:addChild(expIcon)

        local tkTb=vo.tk2[k1] or {0,0}
        local p2=FormatNumber(v1.value)
        local pp1=math.min(tkTb[1], v1.value)
        local p1=FormatNumber(pp1)
        local p3 = 0
        if v1.type == "cj3" then
          p2 = v1.rType
          p1 = FormatNumber(v1.value)
          p3 = FormatNumber(pp1)
        end
        local taskName=G_getTaskName(v1.type, {p1,p2,p3})
        local taskLb=GetTTFLabelWrap(taskName,G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        taskLb:setAnchorPoint(ccp(0, 0.5))
        taskLb:setPosition(150,infoBg:getContentSize().height/2+10)
        infoBg:addChild(taskLb)

        local expLb = GetTTFLabel(getlocal("ac_ryml_lb21",{v1.reward.kingBattle[1].a1}),G_getLS(18,16))
        expLb:setAnchorPoint(ccp(0.5,0.5))
        expLb:setPosition(ccp(expIcon:getPositionX(),16))
        infoBg:addChild(expLb)
        expLb:setColor(G_orangeBtnColor)

        local maxLb=GetTTFLabel(getlocal("ac_ryml_task",{tkTb[2],1}),G_getLS(18,16))
        maxLb:setAnchorPoint(ccp(0.5, 0.5))
        maxLb:setPosition(infoBg:getContentSize().width-90,15)
        infoBg:addChild(maxLb)
        maxLb:setColor(G_orangeBtnColor)

        if tkTb[2]<1 then
            local function gotoFun()
                G_goToDialog(v1.type,self.layerNum+1,true)
            end
            local gotoItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",gotoFun,2,getlocal("ac_lighttower_tab1_btn2"),G_getLS(20,16))
            gotoItem:setAnchorPoint(ccp(0.5,0.5))
            gotoItem:setPosition(infoBg:getContentSize().width-90,infoBg:getContentSize().height * 0.5+10)
            local gotoMenu=CCMenu:createWithItem(gotoItem)
            gotoMenu:setPosition(0,0)
            gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            infoBg:addChild(gotoMenu)
        else
            local overLb=GetTTFLabel(getlocal("activity_wanshengjiedazuozhan_complete"),G_getLS(22,18))
            overLb:setAnchorPoint(ccp(0.5, 0.5))
            overLb:setPosition(infoBg:getContentSize().width-90,infoBg:getContentSize().height * 0.5+10)
            infoBg:addChild(overLb)
        end
    end

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function kingBattleOrderDialogTab4:updateUI()
    if self.parent and self.parent:checkCanRefresh() == true then
        if kingBattleVoApi:checkOrderIsActive() == true then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function kingBattleOrderDialogTab4:dispose()
    self.topSp = nil
end