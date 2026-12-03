--公海领地建筑详情
aDDetailDialog=smallDialog:new()

function aDDetailDialog:new(bid,level)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth = 530
    nc.dialogHeight= 700 

    nc.buildId=bid -- 建筑ID
    nc.buildLv=level -- 建筑level
    nc.titleLb=nil
    G_ap("public/allianceDomain/allianceDomainImage2")

    G_ap("public/allianceDomain/allianceDomainMiniMap")

    return nc
end


function aDDetailDialog:init(layerNum)
  self.layerNum = layerNum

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

  local buildType = allianceDomainVoApi:getTypeByBid(self.buildId)

  self.titleLb=GetTTFLabel(allianceDomainVoApi:getBuildingNameByType(tonumber(RemoveFirstChar(self.buildId)),self.buildLv),titleFontSize)
  self.titleLb:setColor(titleFontColor)
  self.titleLb:setAnchorPoint(ccp(0.5,0.5))
  self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
  dialogBg:addChild(self.titleLb)

  local buildIcon = allianceDomainVoApi:getBuildingIconByTypeAndLv(buildType,self.buildLv)
  local buildSp = CCSprite:createWithSpriteFrameName(buildIcon)
  buildSp:setAnchorPoint(ccp(0,0.5))
  buildSp:setPosition(ccp(10,self.dialogHeight-46 - 80))
  self.bgLayer:addChild(buildSp)

  local descLbX = 20+buildSp:getContentSize().width
  if tonumber(buildType) == 1 then
    descLbX = descLbX - 40
  end
  local buildDes = allianceDomainVoApi:getBuildingDescByType(buildType)
  local descLb = GetTTFLabelWrap(buildDes,20,CCSizeMake(self.dialogWidth-descLbX - 10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  descLb:setAnchorPoint(ccp(0,0.5))
  descLb:setPosition(descLbX,self.dialogHeight-46 - 80)
  self.bgLayer:addChild(descLb)

  local showTb = {getlocal("alliance_scene_level")}
  if buildType == 1 then
    table.insert(showTb,getlocal("allianceDomain_areaRange"))
  elseif buildType == 2 then
    table.insert(showTb,getlocal("allianceDomain_resource_base"))
    table.insert(showTb,getlocal("allianceDomain_resource_special"))
  elseif buildType == 3 then
    table.insert(showTb,getlocal("allianceDomain_resLv"))   
  elseif buildType == 4 then--4铀矿
    table.insert(showTb,getlocal("allianceDomain_resColor"))
  elseif buildType == 5 then--5天然气
    table.insert(showTb,getlocal("allianceDomain_resColor"))
  elseif buildType == 6 then--6 炮台(未开放)
    table.insert(showTb,getlocal("BossBattle_damagePoint"))
  end

  local tvStartY = self.dialogHeight-46 - 160

  local function click(hd,fn,idx)
  end
  local tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),click)
  tvBg:setContentSize(CCSizeMake(self.dialogWidth-4, tvStartY - 30))
  tvBg:ignoreAnchorPointForPosition(false)
  tvBg:setAnchorPoint(ccp(0.5,0))
  tvBg:setPosition(ccp(self.dialogWidth/2, 30))
  self.bgLayer:addChild(tvBg)

  local oneWidth = (self.dialogWidth - 40)/SizeOfTable(showTb)

  local posX
  local fsiz=20
  if G_isLongLanguage()==true then
    fsiz=18
  end
  for i=1,SizeOfTable(showTb) do
    local titleLb = GetTTFLabelWrap(showTb[i],fsiz,CCSizeMake(oneWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    posX = 20 + (i - 1) * oneWidth + oneWidth/2
    titleLb:setPosition(posX,tvStartY - 20)
    titleLb:setColor(ccc3(101,227,254))
    self.bgLayer:addChild(titleLb)
  end

  local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
  lineSp:setScaleX((self.dialogWidth-40)/lineSp:getContentSize().width)
  lineSp:setPosition(ccp(self.dialogWidth/2,tvStartY - 40))
  self.bgLayer:addChild(lineSp)

  local function callBack(...)
     return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvStartY - 30 - 40),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setPosition(ccp(0,30))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(120)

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
function aDDetailDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return 10
   elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.dialogWidth,50)
         
        return tmpSize
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local buildType = allianceDomainVoApi:getTypeByBid(self.buildId)
        local level = self.buildLv
        local maxLv = allianceDomainVoApi:getBuildingMaxLvByType(buildType)
        local theLevel
        if level + 9 > maxLv then
          theLevel = level - ((level+9) - maxLv) + idx
        else
          theLevel = level + idx
        end
        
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

        local showValueTb = {theLevel}
        if buildType == 1 then
          local areaRanger = allianceDomainVoApi:getAreaRange(theLevel)
          table.insert(showValueTb,areaRanger.."*"..areaRanger)
        elseif buildType == 2 then
          local buildCfg = allianceDomainVoApi:getBuildingCfgByType(2)
          if theLevel > 0 and theLevel <= SizeOfTable(buildCfg.storageSteel) then
            table.insert(showValueTb,FormatNumber(buildCfg.storageSteel[theLevel]))
          end

          if theLevel > 0 and theLevel <= SizeOfTable(buildCfg.storageUr) then
            table.insert(showValueTb,FormatNumber(buildCfg.storageUr[theLevel]))
          end
        elseif buildType == 3 then
          local resLv = allianceDomainVoApi:getResLevel(theLevel)
          table.insert(showValueTb,resLv)
        elseif buildType == 4 or buildType == 5 then--4铀矿/天然气
          local colorTb = allianceDomainVoApi:getResColor(theLevel)
          table.insert(showValueTb,colorTb)
        elseif buildType == 6 then--6 炮台(未开放)
          local damage = allianceBuid.buildValue[buildType].dam[theLevel]
          table.insert(showValueTb,(damage*100).."%")
        end

        local oneWidth = (self.dialogWidth - 40)/SizeOfTable(showValueTb)

        local posX
        for i=1,SizeOfTable(showValueTb) do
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


function aDDetailDialog:update(bid,bLevel)
  if self.buildId == bid and self.buildLv ~= bLevel then
    self.buildLv = bLevel
    local buildType = allianceDomainVoApi:getTypeByBid(self.buildId)
    self.titleLb:setString(allianceDomainVoApi:getBuildingNameByType(buildType,self.buildLv))
    if self.tv then
      self.tv:reloadData()
    end
  end
end

function aDDetailDialog:tick()
    
end

function aDDetailDialog:dispose()
  allianceDomainVoApi.detailSDialog = nil
  G_rp("public/allianceDomain/allianceDomainImage2")
  G_rp("public/allianceDomain/allianceDomainMiniMap")
  self.dialogWidth = nil
  self.dialogHeight = nil
  self.buildId = nil -- 建筑ID
  self.buildLv = nil
  self.titleLb=nil
  self = nil
end




