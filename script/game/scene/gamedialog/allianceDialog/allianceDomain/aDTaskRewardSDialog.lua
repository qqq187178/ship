--公海领地任务奖励面板
aDTaskRewardSDialog=smallDialog:new()

function aDTaskRewardSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.dialogWidth = 530
    self.dialogHeight= 600
    self.aRewardTb = nil
    self.pRewardTb = nil
    return nc
end


function aDTaskRewardSDialog:init(layerNum,aRewardTb,pRewardTb,callback,showTip)
  self.layerNum = layerNum
  self.aRewardTb = aRewardTb
  self.pRewardTb = pRewardTb
  if showTip == true then
    self.dialogHeight= 640
  end

  local function nilFunc()
  end

  local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
  dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
  dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
  self.bgLayer=dialogBg

  self.dialogLayer=CCLayer:create()
  self.dialogLayer:addChild(self.bgLayer,2)
  self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
  self.dialogLayer:setBSwallowsTouches(true)
  self:show()

  local function close()
    PlayEffect(audioCfg.mouseClick)
    return self:close()
  end
  local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
  closeBtnItem:setPosition(0,0)
  closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
  self.closeBtn = CCMenu:createWithItem(closeBtnItem)
  self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
  self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
  dialogBg:addChild(self.closeBtn)

  local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

  local titleLb=GetTTFLabel(getlocal("allianceDomain_task_reward"),titleFontSize)
  titleLb:setColor(titleFontColor)
  titleLb:setAnchorPoint(ccp(0.5,0.5))
  titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
  dialogBg:addChild(titleLb)

  local function touchHander()
  end
  local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),touchHander)
  exBg:setAnchorPoint(ccp(0.5,0))
  dialogBg:addChild(exBg)

  local iconW = 90
  local textSize = 20
  local posY = self.dialogHeight-46 - 50
  local abg = CCSprite:createWithSpriteFrameName("aD_line3.png")
  abg:setAnchorPoint(ccp(0.5,0.5))
  abg:setPosition(ccp(self.dialogWidth/2,posY))
  dialogBg:addChild(abg)

  local aTitleLb = GetTTFLabel(getlocal("allianceDomain_task_reward_a"),20)
  aTitleLb:setAnchorPoint(ccp(0.5,0.5))
  aTitleLb:setPosition(ccp(self.dialogWidth/2,posY))
  dialogBg:addChild(aTitleLb)

  if showTip == true then
    posY = posY - 40

    local aTitleTipLb = GetTTFLabel(getlocal("allianceDomain_task_reward_aTip"),18)
    aTitleTipLb:setAnchorPoint(ccp(0.5,0.5))
    aTitleTipLb:setPosition(ccp(self.dialogWidth/2,posY))
    dialogBg:addChild(aTitleTipLb)
    aTitleTipLb:setColor(G_ColorYellowPro)
  end

  posY = posY - 40 - iconW/2
  --TODO 军团奖励
  local iconX = (self.dialogWidth - SizeOfTable(self.aRewardTb) * iconW)/2 + iconW/2
  for k,v in pairs(self.aRewardTb) do
      if v and v.pic and v.name and v.num then 
          local icon = G_getItemIcon(v,(iconW-20),nil,layerNum + 1,nil,nil,nil,nil,nil,nil,(iconW-10))
          icon:setAnchorPoint(ccp(0.5,0.5))
          icon:setPosition(ccp(iconX,posY))
          dialogBg:addChild(icon)

          local nameLable = GetTTFLabel(v.name,textSize)
          nameLable:setAnchorPoint(ccp(0.5,0.5))
          nameLable:setPosition(ccp(icon:getPositionX(),icon:getPositionY() - (iconW-10)/2 - 20))
          dialogBg:addChild(nameLable)

          local numLable = GetTTFLabel("x"..FormatNumber(v.num),textSize)
          numLable:setAnchorPoint(ccp(1,0))
          numLable:setPosition(ccp(icon:getPositionX()+(iconW-10)/2 - 5,icon:getPositionY()- (iconW-10)/2))
          dialogBg:addChild(numLable)

          iconX = iconX + iconW
      end
  end


  posY = posY - 60 - iconW/2
  local pbg = CCSprite:createWithSpriteFrameName("aD_line3.png")
  pbg:setAnchorPoint(ccp(0.5,0.5))
  pbg:setPosition(ccp(self.dialogWidth/2,posY))
  dialogBg:addChild(pbg)

  local pTitleLb = GetTTFLabel(getlocal("allianceDomain_task_reward_p"),20)
  pTitleLb:setAnchorPoint(ccp(0.5,0.5))
  pTitleLb:setPosition(ccp(self.dialogWidth/2,posY))
  dialogBg:addChild(pTitleLb)

  posY = posY - 40 - iconW/2
  --TODO 个人奖励
  iconX = (self.dialogWidth - SizeOfTable(self.pRewardTb) * iconW)/2 + iconW/2
  for k,v in pairs(self.pRewardTb) do
      if v and v.pic and v.name and v.num then 
          local icon = G_getItemIcon(v,(iconW-10),nil,layerNum + 1,nil,nil,nil,nil,nil,nil,(iconW-10))
          icon:setAnchorPoint(ccp(0.5,0.5))
          icon:setPosition(ccp(iconX,posY))
          dialogBg:addChild(icon)

          local nameLable = GetTTFLabel(v.name,textSize)
          nameLable:setAnchorPoint(ccp(0.5,0.5))
          nameLable:setPosition(ccp(icon:getPositionX(),icon:getPositionY() - (iconW-10)/2 - 20))
          dialogBg:addChild(nameLable)

          local numLable = GetTTFLabel("x"..FormatNumber(v.num),textSize)
          numLable:setAnchorPoint(ccp(1,0))
          numLable:setPosition(ccp(icon:getPositionX()+(iconW-10)/2 - 5,icon:getPositionY()- (iconW-10)/2))
          dialogBg:addChild(numLable)

          iconX = iconX + iconW
      end
  end
   
  posY = posY - 60 - iconW/2
  exBg:setContentSize(CCSize(self.dialogWidth-4,abg:getPositionY() + abg:getContentSize().height/2 - posY))
  exBg:setPosition(ccp(self.dialogWidth/2,posY))


  local function btnClick()
      if callback then
        callback()
      else
        PlayEffect(audioCfg.mouseClick)
        self:close()
      end
  end
  local theItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",btnClick,101,getlocal("ok"),24,11)
  local btnLb = tolua.cast(theItem:getChildByTag(11),"CCLabelTTF")
  if btnLb then
      btnLb:setColor(ccc3(205,253,255))
  end
  local theMenu=CCMenu:createWithItem(theItem)
  theMenu:setPosition(ccp(self.dialogWidth/2,60))
  theMenu:setTouchPriority(-(self.layerNum-1)*20-3)
  dialogBg:addChild(theMenu)

  --遮罩层
  local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
  touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
  touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
  touchDialogBg:setOpacity(180)
  touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:addChild(touchDialogBg,1)
      
  sceneGame:addChild(self.dialogLayer,self.layerNum)
  self.dialogLayer:setPosition(ccp(0,0))
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function aDTaskRewardSDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return 10
   elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.dialogWidth,50)
         
        return tmpSize
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local buildType = self.buildVo.type
        local level = self.buildVo.level
        local theLevel = level + idx
        
        if theLevel == level then
          local bg=CCSprite:createWithSpriteFrameName("aD_line3.png")
          bg:setAnchorPoint(ccp(0.5,0.5))
          bg:setScaleY(50/bg:getContentSize().height)
          bg:setPosition(ccp(self.dialogWidth/2,25))
          cell:addChild(bg)
        end


        local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
        lineSp:setScaleX((self.dialogWidth-40)/lineSp:getContentSize().width)
        lineSp:setPosition(ccp(self.dialogWidth/2,0))
        cell:addChild(lineSp)


        
        local showValueTb = {}
        local hp--耐久力
        if buildType == 1 or buildType == 2 or buildType == 3 then --主基地/仓库
          hp = allianceDomainVoApi:getBuildMaxDurable(buildType,theLevel)
          showValueTb = {theLevel,hp}--等级，耐久度
          if buildType == 1 then
            local areaRanger = allianceDomainVoApi:getAreaRange(theLevel)
            showValueTb[3] = areaRanger
          elseif buildType == 3 then
            local resLv = allianceDomainVoApi:getResLevel(theLevel)
            showValueTb[3] = resLv
          end
        elseif buildType == 3 then--控制台
          hp = allianceDomainVoApi:getBuildMaxDurable(buildType,theLevel)
          showValueTb = {theLevel,hp}--等级，耐久度,机动力，命中率
        elseif buildType == 4 or buildType == 5 then--4铀矿/天然气
          local colorTb = allianceDomainVoApi:getResColor(theLevel)
          showValueTb = {theLevel,colorTb}
        elseif buildType == 6 then--6 炮台
          showValueTb = {theLevel,hp}
        end

        local oneWidth = (self.dialogWidth - 40)/SizeOfTable(showValueTb)

        local posX
        for i=1,SizeOfTable(showValueTb) do
          -- print("~~~~~~~~showValueTb: ",i,showValueTb[i])
          posX = 20 + (i - 1) * oneWidth + oneWidth/2
          local showStr
          if type(showValueTb[i]) == "table" then
            for j=1,SizeOfTable(showValueTb[i]) do
              if showStr == nil then
                showStr = getlocal("color_"..showValueTb[i][j])
              else
                showStr = showStr.."、"..getlocal("color_"..showValueTb[i][j])
              end
            end
          else
            showStr = showValueTb[i]
          end
          local valueLb = GetTTFLabelWrap(showStr,20,CCSizeMake(oneWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
          valueLb:setAnchorPoint(ccp(0.5,0.5))
          valueLb:setPosition(posX,25)
          cell:addChild(valueLb,2)
          valueLb:setColor(ccc3(211,211,211))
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

function aDTaskRewardSDialog:tick()
    
end

function aDTaskRewardSDialog:dispose()
  self.dialogWidth = nil
  self.dialogHeight = nil
  self.aRewardTb = nil
  self.pRewardTb = nil
  self = nil
end




