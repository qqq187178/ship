acLabordayTab1 ={}
function acLabordayTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acLabordayTab1:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self:initTableView()
    return self.bgLayer
end

function acLabordayTab1:initTableView()
    self:initTitle()

    local acVo=acLabordayVoApi:getAcVo()
    local showBuffTb = acLabordayVoApi:getShowBuff()
    self.cellLen=SizeOfTable(showBuffTb)
    self.cellH=140

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-350),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acLabordayTab1:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acLabordayVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local descStr="ac_laborday_desc1"
    local version = acLabordayVoApi:getAcVo().cfg
    if version and version>1 and version == 2 then
        descStr="ac_laborday_desc1_v"..version
    end
    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal(descStr),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_laborday_tab1_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acLabordayTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acLabordayVoApi:getAcVo()
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH-5))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(0,0))
    cell:addChild(backSprie)

    local iconTb={"taskTab3_cjzb.png", "icon_supply_lines.png", "taskTab3_fb.png", "taskTab3_zbts.png","arenaIcon.png"}
    local iconSp = CCSprite:createWithSpriteFrameName(iconTb[idx+1])
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(ccp(20,backSprie:getContentSize().height*0.5))
    backSprie:addChild(iconSp)

    local showBuffTb = acLabordayVoApi:getShowBuff() -- 实际展示的buff
    local descKey = "ac_laborday_tab1_lab"..(idx+1)
    if idx > 0 then -- 第二个buff 不展示，需要一个特殊处理
      descKey = "ac_laborday_tab1_lab"..(idx+2)
    end
    
    local descStr= getlocal(descKey,{showBuffTb[idx+1]*100})
    local descLb = GetTTFLabelWrap(descStr,G_getLS(25,20),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(ccp(150,backSprie:getContentSize().height*0.5))
    backSprie:addChild(descLb)

    -- local function gotoFun(tag,object)
    --     if idx==0 then
    --         G_goToDialog("pp",self.layerNum,true)
    --     elseif idx==1 then
    --         G_closeAllCommonDialog()
    --     elseif idx==2 then
    --         G_goToDialog("cn",self.layerNum,true)
    --     elseif idx==3 then
    --         G_goToDialog("pp",self.layerNum,true)
    --     elseif idx==4 then
    --         G_goToDialog("ms",self.layerNum,true)
    --     end
    -- end

    local function gotoFun(tag,object)
      if idx==0 then
          G_goToDialog("pp",self.layerNum,true)
      elseif idx==1 then
          G_goToDialog("cn",self.layerNum,true)
      elseif idx==2 then
          G_goToDialog("pp",self.layerNum,true)
      elseif idx==3 then
          G_goToDialog("ms",self.layerNum,true)
      end
  end

    local buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,idx+1,getlocal("ac_lighttower_tab1_btn2"),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,self.cellH*0.5))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acLabordayTab1:updateUI()
    local vo = acLabordayVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.tv then
              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acLabordayTab1:dispose()
end
