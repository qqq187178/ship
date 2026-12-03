-- 王者之争 王者之证（战令）第2页 第一周任务
kingBattleOrderDialogTab2=commonDialog:new()

function kingBattleOrderDialogTab2:new(topSp)
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.topSp = topSp
    return nc
end 

function kingBattleOrderDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function kingBattleOrderDialogTab2:initTableView()
    local vo=kingBattleVoApi:getAcVo()
    local info=vo.acCfg.taskList[vo.t]
    self.tvH=125*#info+50
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.topSp:getPositionY()-self.topSp:getContentSize().height-70),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,30))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    local lbBkg1=LuaCCScale9Sprite:createWithSpriteFrameName("acSjbzl_titleDi.png",CCRect(0, 0, 0, 0),function()end)
    lbBkg1:setAnchorPoint(ccp(0,1))
    lbBkg1:setContentSize(CCSize(620,40))
    lbBkg1:setPosition(10,self.topSp:getPositionY()-self.topSp:getContentSize().height-40)
    self.bgLayer:addChild(lbBkg1)
    lbBkg1:setOpacity(0)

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

    local curWeekLb=GetTTFLabelWrap(getlocal("kingBattle_orderTaskPrompt",{vo.t}),G_getLS(18,16),CCSizeMake(600,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    curWeekLb:setAnchorPoint(ccp(0.5, 0.5))
    curWeekLb:setColor(G_weakWarningColor)
    curWeekLb:setPosition(G_VisibleSizeWidth*0.5,lbBkg1:getPositionY()-lbBkg1:getContentSize().height+65)
    self.bgLayer:addChild(curWeekLb)

    self:updateUI()
end

function kingBattleOrderDialogTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=kingBattleVoApi:getAcVo()
    local info=vo.acCfg.taskList[vo.t]

    local cellH=self.tvH-5
    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2), function () end)
    cellBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, cellH))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setOpacity(0)
    cellBkg:setPosition(10,5)
    cell:addChild(cellBkg)

    for k1,v1 in pairs(info) do
      local bg = "kingBattle_order_taskBg3.png"
      -- if k1%2 == 1 then
      --   bg = "acSjbzl_rwbg2.png"
      -- end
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

        local tkTb=vo.tk[k1] or {0,0}
        local p2=FormatNumber(v1.num)
        local pp1=math.min(tkTb[1]%v1.num, v1.num)
        local p1=FormatNumber(pp1)
        local p3 = 0
        local p4 = 0
        if v1.type == "cj3" then
          p2 = v1.rType
          p1 = FormatNumber(v1.num)
          p3 = FormatNumber(pp1)
        end
        if v1.type == "sz" then
          p2 = getlocal("alienArms_shipColor"..v1.quality)
          local shipTb = {1,2,0,3,0,0,0,4}
          p3 = v1.shipType == 0 and getlocal("ac_rcxl1_taskLb1") or getlocal("help4_t1_t"..shipTb[v1.shipType])
          p4 = FormatNumber(pp1)
          p1 = FormatNumber(v1.num)
        end
        local taskName=G_getTaskName(v1.type, {p1,p2,p3,p4})
        local taskLb=GetTTFLabelWrap(taskName,G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        taskLb:setAnchorPoint(ccp(0, 0.5))
        taskLb:setPosition(150,infoBg:getContentSize().height/2+10)
        infoBg:addChild(taskLb)

        local expLb = GetTTFLabel(getlocal("ac_ryml_lb21",{v1.reward.kingBattle[1].a1}),G_getLS(18,16))
        expLb:setAnchorPoint(ccp(0.5,0.5))
        expLb:setPosition(ccp(expIcon:getPositionX(),15))
        infoBg:addChild(expLb)
        expLb:setColor(G_orangeBtnColor)

        local maxLb=GetTTFLabel(getlocal("ac_ryml_task",{tkTb[2],v1.maxNum}),G_getLS(18,16))
        maxLb:setAnchorPoint(ccp(0.5, 0.5))
        maxLb:setPosition(infoBg:getContentSize().width-90,15)
        infoBg:addChild(maxLb)
        maxLb:setColor(G_orangeBtnColor)

        if tkTb[2]<v1.maxNum then
            local function gotoFun()
                G_goToDialog(v1.type,self.layerNum+1,true)
            end
            local gotoItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",gotoFun,2,getlocal("ac_lighttower_tab1_btn2"),G_getLS(20,16))
            gotoItem:setAnchorPoint(ccp(0.5,0.5))
            gotoItem:setPosition(infoBg:getContentSize().width-90,infoBg:getContentSize().height * 0.5+10)
            -- gotoItem:setScale(1.2)
            local gotoMenu=CCMenu:createWithItem(gotoItem)
            gotoMenu:setPosition(0,0)
            gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2);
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

function kingBattleOrderDialogTab2:updateUI()
    if self.parent and self.parent:checkCanRefresh() == true then
        if kingBattleVoApi:checkOrderIsActive() == true then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function kingBattleOrderDialogTab2:dispose()
    self.topSp = nil
end