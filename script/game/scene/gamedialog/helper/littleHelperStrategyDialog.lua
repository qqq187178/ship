--新版小助手调研界面
littleHelperStrategyDialog=commonDialog:new()

function littleHelperStrategyDialog:new(cfgId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.cfgId = cfgId
    self.cfgData = nil
    self.maxNum = 0
    self.showLb = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist") 

    spriteController:addPlist("public/bestMixer/bestMixerImage.plist")
    spriteController:addTexture("public/bestMixer/bestMixerImage.pvr.ccz")
    return nc
end

--设置对话框里的tableView
function littleHelperStrategyDialog:initTableView()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight - 105))
    self.panelLineBg:setAnchorPoint(ccp(0,0))
    self.panelLineBg:setPosition(ccp(10,20))

    local cfg = littleHelperVoApi:getHelperCfgByIndex(3)
    for k,v in pairs(cfg) do
      if v and v.id == self.cfgId then
        self.cfgData = v
        do break end
      end
    end
    if self.cfgData and self.cfgData.sub then
      if type(self.cfgData.sub) == "table" then
        for k,v in pairs(self.cfgData.sub) do
          self.maxNum = self.maxNum + 1 + v
        end
      else
        self.maxNum = self.cfgData.sub
      end
    end

    local startY = G_VisibleSizeHeight - 170
    local rightX = 20
    local spriteIcon
    local scale = 1
    if self.cfgData.type == "herofeat2" then
      spriteIcon = heroVoApi:getHeroIcon("h15",6,true)
      scale = 0.9
      rightX = 40
    elseif self.cfgData.type == "armor" then
      spriteIcon = armorMatrixVoApi:getArmorMatrixIcon("m25",100,120)
      scale = 1.5
    elseif self.cfgData.type == "ocean" then
      spriteIcon = GetBgIcon("oe_main_icon.png",nil,"blueBg.png") 
      scale = 1.5  
    elseif self.cfgData.type == "bestMixer" then
        spriteIcon = GetBgIcon("bm_main_icon.png",nil,"blueBg.png") 
        scale = 1.5  
    elseif self.cfgData.type == "alienArms" then
        spriteIcon = GetBgIcon("alienArms_icon.png",nil,"blueBg.png") 
        scale = 1.5 
    elseif self.cfgData.type == "redEquip" then
        spriteIcon = GetBgIcon("superEquip_icon_e102.png",nil,"redBg.png",80,100) 
        scale = 1.5
    elseif self.cfgData.type == "boatSkin" then
        spriteIcon = GetBgIcon("boatSkin_buildIcon.png",nil,"blueBg.png",96,100) 
        scale = 1.5
    elseif self.cfgData.type == "tactical" then
        spriteIcon = GetBgIcon("tactical_main_eye.png",nil,"blueBg.png",80,100)
    elseif self.cfgData.type == "tacLottery" then
        spriteIcon = GetBgIcon("tacLottery_icon.png",nil,"blueBg.png",80,100)
    elseif self.cfgData.type == "planeOl" then
        spriteIcon = GetBgIcon("plane_OL_device_enterIcon.png",nil,"blueBg.png",80,100)
    else
      local pic
      if self.cfgData.type == "warStatue" then 
        pic = "warStatueMain.png"
      -- elseif self.cfgData.type == "ocean" then
      --   pic = "build_ocean_center.png"
      elseif self.cfgData.type == "achievement" then
        pic = "avtcup1_a1_3.png"
        scale = 1.2
      elseif self.cfgData.type == "medal" then
        pic = "medal_systemIcon.png"
      elseif self.cfgData.type == "baseSkin" then
        pic = "world_island_6.png"
      elseif self.cfgData.type == "warDirector" then
          pic = "warDirector_build.png"
          scale = 0.5
      end
      if pic then
        spriteIcon = CCSprite:createWithSpriteFrameName(pic)
      end
    end

    if spriteIcon then
      local spW = 200
      spriteIcon:setAnchorPoint(ccp(0.5,0.5))
      spriteIcon:setPosition(rightX+spW/2,startY)
      spriteIcon:setScale(scale)
      self.bgLayer:addChild(spriteIcon)
      rightX = rightX + spW + 20

        if self.cfgData.type == "warDirector" then
            local buildTopSp = CCSprite:createWithSpriteFrameName("warDirect_actionA_0.png")
            buildTopSp:setAnchorPoint(ccp(0.5,0.5))
            buildTopSp:setPosition(spriteIcon:getContentSize().width/2,spriteIcon:getContentSize().height/2+95)
            spriteIcon:addChild(buildTopSp)
        end
    end
    
    local rightW = G_VisibleSizeWidth-rightX - 20

    local openLv = littleHelperVoApi:getStrategyOpenLvByType(self.cfgData.type)  
    if openLv then
      local openLb = GetTTFLabelWrap(getlocal("equip_explore_unlock",{openLv}),G_t5,CCSizeMake(rightW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
      openLb:setAnchorPoint(ccp(0,0.5))
      openLb:setPosition(ccp(rightX,startY))
      self.bgLayer:addChild(openLb)
    else
      local descLb = GetTTFLabelWrap(getlocal("littleHelperNew_"..self.cfgData.type.."_desc"),G_t5,CCSizeMake(rightW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
      self.bgLayer:addChild(descLb)
      descLb:setAnchorPoint(ccp(0,0.5))
      descLb:setPosition(ccp(rightX,startY))
    end
    
    local tvHeight = G_VisibleSize.height-300-20
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-60,tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function littleHelperStrategyDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
      return self.maxNum
   elseif fn=="tableCellSizeForIndex" then
      local cellHeight = self:getCellHeight(idx+1)
      return  CCSizeMake(G_VisibleSizeWidth-60,cellHeight)
   elseif fn=="tableCellAtIndex" then
      local cell=CCTableViewCell:new()
      cell:autorelease()
      if self.showLb and self.showLb[idx+1] then
        local showLb = self.showLb[idx+1]
        showLb:setPosition(ccp(0,20))
        cell:addChild(showLb)
      end
      return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
      
   elseif fn=="ccScrollEnable" then
      if newGuidMgr:isNewGuiding()==true then
           return 0
      else
           return 1
      end    
   end
end

function littleHelperStrategyDialog:getCellHeight(index)
  if self.showLb == nil then
    self.showLb = {}
  end
  local subIndex,showIndex
  if self.cfgData.sub and type(self.cfgData.sub) == "table" then
    local num = 0
    for i=1,SizeOfTable(self.cfgData.sub) do
      local value = self.cfgData.sub[i]
      subIndex = i--当前第i子标题下内容
      if index <= num + 1 + value then
        showIndex = index - (num+1)
        do break end
      end
      num = num + 1 + value
    end
  end

  local cellHeight = 0
  local descLb
  if subIndex then 
    if showIndex == 0 then
      descLb = GetTTFLabelWrap(getlocal("littleHelperNew_"..self.cfgData.type.."_sub"..subIndex),G_t4,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    else
      local descStr
      local param = {}
      if self.cfgData.type == "warStatue" and subIndex == 1 and showIndex == 1 then
        param = {warStatueVoApi:getBuildingUnlockLevel()}
      elseif self.cfgData.type == "ocean" and subIndex == 1 then
        if showIndex == 2 then
            param = {oceanExpeditionVoApi:getPermitLevel(),oceanExpeditionVoApi:getApplyMax()}
        elseif showIndex == 4 then
            param = oceanExpeditionVoApi:getMarLimitParam()
        elseif showIndex == 5 then
            param = {oceanExpeditionVoApi:getTlLimit()}
        elseif showIndex == 9 then
            param = {oceanExpeditionVoApi:getformationLen()}
        end
      elseif self.cfgData.type == "tacLottery" and subIndex == 1 then
        if showIndex == 2 then
          param = {tacticalVoApi:getLotteryTimesEveryDay(),tacticalVoApi:getHelpTimesEveryDay()}
        elseif showIndex == 3 then
          param = {tacticalVoApi:getHelpTeamNumOneTime()}
        elseif showIndex == 4 then
          param = {tacticalVoApi:getLotteryTime()/60,tacticalVoApi:getSettleTime()/60}
        end
      elseif self.cfgData.type == "warDirector" and subIndex == 1 and showIndex == 3 then
          param = {(warDirectorCfg.main.attrReduceRate*100).."%%"}
      end
      if descStr == nil then
        descStr = getlocal("littleHelperNew_"..self.cfgData.type.."_"..subIndex.."_"..showIndex,param)
      end
      descLb = GetTTFLabelWrap(descStr,G_t5,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    end
  else
    descLb = GetTTFLabelWrap(getlocal("littleHelperNew_"..self.cfgData.type.."_"..index),G_t5,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
  end
  descLb:setAnchorPoint(ccp(0,0))
  cellHeight = descLb:getContentSize().height + 20
  self.showLb[index] = descLb
  return cellHeight
end

function littleHelperStrategyDialog:tick()
end

--用户处理特殊需求,没有可以不写此方法
function littleHelperStrategyDialog:doUserHandler()
end

function littleHelperStrategyDialog:dispose()
  CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/avtImages.plist")
  CCTextureCache:sharedTextureCache():removeTextureForKey("public/avtImages.png")
  self.cfgId = nil
  self.cfgData = nil
  self.maxNum = nil
  self.showLb = nil
  self=nil

  spriteController:removePlist("public/bestMixer/bestMixerImage.plist")
  spriteController:removeTexture("public/bestMixer/bestMixerImage.pvr.ccz")
end
