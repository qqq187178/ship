acSpeedUpDiscDialog=commonDialog:new()

function acSpeedUpDiscDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.notOpendTypeTb=nil
    self.openNum=nil
    return nc
end

function acSpeedUpDiscDialog:initTableView()
  local function tmpFunc()
  end

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.panelLineBg=LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscTitleBg.png",CCRect(32, 32, 1, 1),tmpFunc)
  self.bgLayer:addChild(self.panelLineBg)
  self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
  self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, G_VisibleSizeHeight - 375))
  self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
 
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 40,G_VisibleSizeHeight - 380-50),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(20,20))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setMaxDisToBottomOrTop(120)
  
  self.openNum = acSpeedUpDiscVoApi:getOpenedNum()
  local maxOrderNum = acSpeedUpDiscVoApi:getMaxOrderNum()
  local openNumLabel = GetTTFLabel(getlocal("activity_speedupdisc_openNum",{self.openNum,maxOrderNum}),30)
  openNumLabel:setColor(ccc3(255, 198, 255))
  openNumLabel:setAnchorPoint(ccp(0.5,0.5))
  openNumLabel:setPosition(G_VisibleSizeWidth/2,20 + G_VisibleSizeHeight - 380 - 25)
  openNumLabel:setTag(100)
  self.bgLayer:addChild(openNumLabel)
end

function acSpeedUpDiscDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    local speedCfg = acSpeedUpDiscVoApi:getSpeedCfg()
    if speedCfg ~= nil then
      return  SizeOfTable(speedCfg)
    end
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,140)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local index = idx + 1

    local speedType = acSpeedUpDiscVoApi:getOrderCfgByIndex(index)
    
    local backSpriteW = G_VisibleSizeWidth - 60
    local backSpriteH = 133
    local backSpriteY = 7
    local function cellClick(hd,fn,index)
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 20, 1, 1),cellClick)
    backSprie:setContentSize(CCSizeMake(backSpriteW, backSpriteH))
    backSprie:setScaleX(backSpriteW/backSprie:getContentSize().width)
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10, backSpriteY))
    cell:addChild(backSprie)

    

    local buildSpW = 130

    local speedName = GetTTFLabel(getlocal("activity_speedupdisc_type_"..tostring(speedType)),26)
    speedName:setAnchorPoint(ccp(0,0.5))
    speedName:setPosition(60,backSpriteY+backSpriteH-21)
    cell:addChild(speedName)
    speedName:setColor(ccc3(30, 255, 0))

    local buildPic
    if speedType == "tech" then
        buildPic = "ke_ji_zhong_xin_building.png"
    elseif speedType == "troop" then
        buildPic = "info_TankLv5.png"
    elseif speedType == "tankadd" then
        buildPic = "tan_ke_gong_chang_bulding.png"
    elseif speedType == "tankdiy" then
        buildPic = "gai_zhuang_chang_building.png"
    elseif speedType == "building" then
        buildPic = "zhu_ji_di_building.png"
    elseif speedType == "prop" then
        buildPic = "dao_ju_building.png"
    end
    local buildSp = CCSprite:createWithSpriteFrameName(buildPic)
    local buildScale = buildSpW/buildSp:getContentSize().width
    buildSp:setScale(buildScale)
    buildSp:setAnchorPoint(ccp(0.5,0.5))
    buildSp:setPosition((buildSpW)/2 + 20, backSpriteY + (backSpriteH-40)/2)
    cell:addChild(buildSp)
    
    local acVo = acSpeedUpDiscVoApi:getAcVo()
    if acVo ~= nil then
      local openTs = G_getWeeTs(acVo.st) + 86400 * (index-1)
      if base.serverTime >= openTs then
        
        local discountSp = CCSprite:createWithSpriteFrameName("speedupDiscArea.png")
        discountSp:setAnchorPoint(ccp(0,0))
        discountSp:setPosition(buildSpW+10,30)
        cell:addChild(discountSp)

        local discountIcon = CCSprite:createWithSpriteFrameName("speedupDiscOff.png")
        discountIcon:setAnchorPoint(ccp(0,0))
        discountIcon:setPosition(buildSpW+20+discountSp:getContentSize().width,30)
        cell:addChild(discountIcon)

        local function gotoHandler(tag,object)
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end
          PlayEffect(audioCfg.mouseClick)
          local spType = acSpeedUpDiscVoApi:getOrderCfgByIndex(tag)
          if spType == "tech" then
              activityAndNoteDialog:gotoByTag(1, self.layerNum+1)
          elseif spType == "troop" then
              activityAndNoteDialog:closeAllDialog()
              require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
              local td=tankDefenseDialog:new(3)
              local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
              local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetInfoTitle2"),true,3)
              td:tabClick(1)
              sceneGame:addChild(dialog,3)
          elseif spType == "tankadd" then
              local bid=11
              local type=6
              local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
              if buildVo and buildVo.status>0 then
                activityAndNoteDialog:closeAllDialog()
                G_goto(GT_tankfactory, 3, 2)
              else
                local td=smallDialog:new()
                local tabStr = {"\n",getlocal("noBuilding",{getlocal("shipBuilding")}),"\n"}
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum + 1,tabStr,28,nil)
                sceneGame:addChild(dialog,self.layerNum + 1)
              end
          elseif spType == "tankdiy" then
              activityAndNoteDialog:gotoByTag(7, self.layerNum+1)
          elseif spType == "building" then
              activityAndNoteDialog:closeAllDialog()
              playerVoApi:showPlayerDialog(3,3,true)
          elseif spType == "prop" then
              local tabbuildings=buildingVoApi:getBuildingVoByBtype(9)
              local nbid=0
              for k,v in pairs(tabbuildings) do
                  nbid=v.id
              end
              local buildVo=buildingVoApi:getBuildiingVoByBId(nbid)
              if buildVo and buildVo.status>0 then
                activityAndNoteDialog:closeAllDialog()
                require "luascript/script/game/scene/gamedialog/portbuilding/workshopDialog"
                local td=workshopDialog:new(nbid)
                local tbArr={getlocal("buildingTab"),getlocal("startProduceProp"),getlocal("chuanwu_scene_process")}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("propBuilding"),true,3)
                sceneGame:addChild(dialog,3)
                td:tabClick(2)
              else
                local td=smallDialog:new()
                local tabStr = {"\n",getlocal("noBuilding",{getlocal("propBuilding")}),"\n"}
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum + 1,tabStr,28,nil)
                sceneGame:addChild(dialog,self.layerNum + 1)
              end
          end
          
        end   
        local gotoBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoHandler,idx+1,getlocal("activity_heartOfIron_goto"),25)
        gotoBtn:setAnchorPoint(ccp(1,0.5))
        local gotoMenu=CCMenu:createWithItem(gotoBtn)
        gotoMenu:setPosition(backSpriteW - 10,30+(gotoBtn:getContentSize().height * 0.8)/2)
        gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(gotoMenu)
        gotoBtn:setScale(0.8)
      else
        if self.notOpendTypeTb == nil then
            self.notOpendTypeTb = {}
        end
        local cdTs = G_getTimeStr(openTs - base.serverTime)
        local openCD = GetTTFLabel(getlocal("activity_speedupdisc_openTime",{cdTs}),30)
        openCD:setAnchorPoint(ccp(0,0))
        openCD:setPosition(buildSpW+10,30)
        openCD:setColor(ccc3(255, 198, 255))
        cell:addChild(openCD)
        table.insert(self.notOpendTypeTb,{speedType,openCD})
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


function acSpeedUpDiscDialog:updateOpenTsCD()
    local acVo = acSpeedUpDiscVoApi:getAcVo()
    if acVo ~= nil and self.notOpendTypeTb ~= nil then
        for k,v in pairs(self.notOpendTypeTb) do
            if v and type(v) == "table" and SizeOfTable(v) == 2 then
              local speedType = tostring(v[1])
              local openCD = tolua.cast(v[2],"CCLabelTTF")
              local index = acSpeedUpDiscVoApi:getTypeIndex(speedType)
              local openTs = G_getWeeTs(acVo.st) + 86400 * (index-1)
              if base.serverTime >= openTs then
                  return true
              else
                local cdTs = G_getTimeStr(openTs - base.serverTime)
                openCD:setString(getlocal("activity_speedupdisc_openTime",{cdTs}))
              end
            end
        end
    end
    return false
end

function acSpeedUpDiscDialog:doUserHandler()
  local function cellClick(hd,fn,index)
  end

  local backSpriteW = G_VisibleSizeWidth - 40 -- 背景框的宽度
  local backSpriteH = 250
  local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscTitleBg.png",CCRect(32, 32, 1, 1),cellClick)
  backSprie:setContentSize(CCSizeMake(backSpriteW, backSpriteH))
  backSprie:setAnchorPoint(ccp(0,0))
  backSprie:setPosition(ccp(20, G_VisibleSizeHeight - 100 - backSpriteH))
  self.bgLayer:addChild(backSprie)
  
  local girlSp = CCSprite:createWithSpriteFrameName("guideHelperGirl.png")
  girlSp:setAnchorPoint(ccp(0.5,0.5))
  local girlScale = 0.7
  girlSp:setScale(girlScale)
  local girlSpW = girlSp:getContentSize().width * girlScale
  girlSp:setPosition((girlSpW)/2-10,(girlSp:getContentSize().height * girlScale)/2)
  backSprie:addChild(girlSp)
  
  local jiange = 10--间隔距离
  local rightJiange = 10--右侧间距

  local function touch(tag,object)
    self:openInfo()
  end

  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(backSpriteW-35, backSpriteH-35))
  backSprie:addChild(menuDesc)
  
  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),26)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(girlSpW+(backSpriteW - girlSpW-rightJiange)/2-4, backSpriteH - jiange)
  backSprie:addChild(acLabel)
  acLabel:setColor(G_ColorYellow)

  local acVo = acSpeedUpDiscVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,26)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(girlSpW+(backSpriteW - girlSpW-rightJiange)/2-4, backSpriteH - acLabel:getContentSize().height- 2*jiange)
  backSprie:addChild(messageLabel)
  messageLabel:setColor(G_ColorYellow)

  local desLb = getlocal("activity_speedupdisc_desc")
  local desLbW = backSpriteW - girlSpW - rightJiange
  local desLbH = backSpriteH - acLabel:getContentSize().height - messageLabel:getContentSize().height - 3*jiange
  local descTv =  G_LabelTableView(CCSizeMake(desLbW,desLbH),desLb,28,kCCTextAlignmentLeft)
  descTv:setAnchorPoint(ccp(0,0))
  descTv:setPosition(ccp(girlSpW, 10))
  backSprie:addChild(descTv)
  descTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  descTv:setMaxDisToBottomOrTop(50)
end

function acSpeedUpDiscDialog:openInfo()
  local td=smallDialog:new()
  local tabStr = {"\n",getlocal("activity_speedupdisc_desc5"),"\n",getlocal("activity_speedupdisc_desc4"),"\n",getlocal("activity_speedupdisc_desc3"),"\n",getlocal("activity_speedupdisc_desc2"),"\n", getlocal("activity_speedupdisc_desc1"),"\n"}
  local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,nil)
  sceneGame:addChild(dialog,self.layerNum+1)
end

function acSpeedUpDiscDialog:tick()
    if self then
      local reload = self:updateOpenTsCD()
      if reload == true then
        self.notOpendTypeTb = nil
        self.tv:reloadData()
      end

      local num = acSpeedUpDiscVoApi:getOpenedNum()
      if self.openNum ~= num then
          self.openNum = num
          local maxOrderNum = acSpeedUpDiscVoApi:getMaxOrderNum()
          local openNumLabel = tolua.cast(self.bgLayer:getChildByTag(100),"CCLabelTTF")
          openNumLabel:setString(getlocal("activity_speedupdisc_openNum",{self.openNum,maxOrderNum}))
      end
    end
end

function acSpeedUpDiscDialog:update()
  local acVo = acSpeedUpDiscVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    end
  end
end

function acSpeedUpDiscDialog:dispose()
  self.todayMoneyLabel = nil
  self.rewardBtn = nil
  self=nil
end





