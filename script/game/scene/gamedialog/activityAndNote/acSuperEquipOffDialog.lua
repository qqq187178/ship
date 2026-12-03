acSuperEquipOffDialog=commonDialog:new()

function acSuperEquipOffDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.goldLab = nil
    self.tuLab = nil
    return nc
end


function acSuperEquipOffDialog:initTableView()
    local sy = G_VisibleSizeHeight - 420

    local descLab=GetTTFLabel(getlocal("activity_superEquipOff_des1"),30)
    descLab:setAnchorPoint(ccp(0, 0))
    descLab:setPosition(ccp(G_VisibleSizeWidth*0.5-descLab:getContentSize().width*0.5, sy+50))
    self.bgLayer:addChild(descLab)

    local goldSp =CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setAnchorPoint(ccp(0,0.5))
    goldSp:setPosition(ccp(descLab:getPositionX(), sy))
    goldSp:setScale(1.5)
    self.bgLayer:addChild(goldSp)

    local tuSp =CCSprite:createWithSpriteFrameName("resource_gold.png")
    tuSp:setAnchorPoint(ccp(0,0.5))
    tuSp:setPosition(ccp(descLab:getPositionX(), sy-50))
    tuSp:setScale(1.5)
    self.bgLayer:addChild(tuSp)

    local saveGoldNum = acSuperEquipOffVoApi:getSaveGold()
    self.goldLab=GetTTFLabel(getlocal("activity_superEquipOff_des_gold",{saveGoldNum}),30)
    self.goldLab:setAnchorPoint(ccp(0,0.5))
    self.goldLab:setPosition(ccp(goldSp:getPositionX()+50, sy))
    self.bgLayer:addChild(self.goldLab)
    self.goldLab:setColor(G_ColorGreenNew)

    local saveXiTuNum = acSuperEquipOffVoApi:getSaveXiTu()
    self.tuLab=GetTTFLabel(getlocal("activity_superEquipOff_des_tu",{saveXiTuNum}),30)
    self.tuLab:setAnchorPoint(ccp(0,0.5))
    self.tuLab:setPosition(ccp(tuSp:getPositionX()+50, tuSp:getPositionY()))
    self.bgLayer:addChild(self.tuLab)
    self.tuLab:setColor(G_ColorGreenNew)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,sy-200),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(10,110))
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)

    local function goBtnHandler(...)
      G_goToDialog2New("superEquip",self.layerNum+1)

      -- local function showHandler()
        superEquipVoApi:showGetEquipDialog(self.layerNum+2,self)
        -- superEquipGuideMgr:toNextStep() 
      -- end

      -- local callFunc1=CCCallFuncN:create(showHandler)
      -- local delay=CCDelayTime:create(0.2)

      -- local acArr=CCArray:create()
      -- acArr:addObject(delay)
      -- acArr:addObject(callFunc1)

      -- local seq=CCSequence:create(acArr)
      -- self.bgLayer:runAction(seq)
    end
    local goBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",goBtnHandler,"110",getlocal("activity_superEquipOff_des_btnLab"),25)
    goBtn:setAnchorPoint(ccp(0.5,0))
    local goMenu=CCMenu:createWithItem(goBtn)
    goMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,20))
    goMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(goMenu)
end

function acSuperEquipOffDialog:doUserHandler()
  self:showActivityBg(100)
  local titleW = G_VisibleSizeWidth - 20
  
  local backSprie =CCSprite:createWithSpriteFrameName("acsuperEquipOff_bkg.jpg")
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90))
  self.bgLayer:addChild(backSprie)

  local girlSp =CCSprite:createWithSpriteFrameName("GuideCharacter.png")
  girlSp:setAnchorPoint(ccp(0,1))
  girlSp:setScale(0.9)
  girlSp:setPosition(ccp(10, G_VisibleSizeHeight - 85))
  self.bgLayer:addChild(girlSp)

  local titileH = backSprie:getContentSize().height
  local function touch(tag,object)
    self:openInfo()
  end
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titleW - 50, titileH - 20))
  backSprie:addChild(menuDesc,1)
  
  
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(titleW * 0.7, titileH -10))
  backSprie:addChild(timeTime,3)
  local vo = acSuperEquipOffVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.7, titileH - 50)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
  end

  -- if getType == 1 then
  --     cfg = superEquipCfg.goldCost --钻石的抽取消耗
  -- elseif getType == 2 then
  --     cfg = superEquipCfg.r5cost --稀土的抽取消耗
  -- end
  -- require "luascript/script/config/gameconfig/superEquipCfg"
  -- return superEquipCfg.equipGetNumCfg

  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-350,140),getlocal("activity_superEquipOff_desc"),24,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(300, titileH/2-100))
  backSprie:addChild(desLabel,5)

  local function refreshHandler(fn,data)
    local ret,sData = base:checkServerData(data)
  end
  socketHelper:acSuperEquipOffRefresh(refreshHandler)
end

function acSuperEquipOffDialog:openInfo()
  local sd=smallDialog:new()
  local labelTab={"",getlocal("activity_superEquipOff_info3"),"\n",getlocal("activity_superEquipOff_info2"),"\n",getlocal("activity_superEquipOff_info1")}
  local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25,nil,getlocal("activity_baseLeveling_ruleTitle"))
  sceneGame:addChild(dialogLayer,self.layerNum+1)
  dialogLayer:setPosition(ccp(0,0))

end

function acSuperEquipOffDialog:eventHandler(handler,fn,idx,cel)
  local cellW = G_VisibleSizeWidth - 40
  local cellH = 220
  if fn=="numberOfCellsInTableView" then
    return 2
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(cellW, cellH)--120
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 196))--116
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,4))
    cell:addChild(backSprie)

    local tLab=GetTTFLabel(getlocal("activity_superEquipOff_st_"..(idx+1)),25)
    tLab:setAnchorPoint(ccp(0, 1))
    tLab:setPosition(ccp(60, backSprie:getContentSize().height-5))
    cell:addChild(tLab)

    local sx = cellW*0.5-60
    local sy = backSprie:getContentSize().height*0.5

    local iconStr = ""
    local z1 = 0
    local z2 = 0
    local lnum = 1
    if idx==0 then
      iconStr = "resourse_normal_gem.png"
      z1 = acSuperEquipOffVoApi:getGoldZ()*100
      z2 = acSuperEquipOffVoApi:getGoldZ2()*100
      lnum = acSuperEquipOffVoApi:getGoldMore()
    elseif idx==1 then
      iconStr = "resourse_normal_gold.png"
      z1 = acSuperEquipOffVoApi:getXiTuZ()*100
      z2 = acSuperEquipOffVoApi:getXiTuZ2()*100
      lnum = acSuperEquipOffVoApi:getXiTuMore()
    end

    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" then
      z1=100-z1
      z2=100-z2
    end

    local goldSp =CCSprite:createWithSpriteFrameName(iconStr)
    goldSp:setAnchorPoint(ccp(0,0.5))
    goldSp:setPosition(ccp(sx-200, sy-10))
    cell:addChild(goldSp)

    local midx = 20
    if G_getCurChoseLanguage() == "de" or G_getCurChoseLanguage() == "en" then
        midx = 60
    elseif G_getCurChoseLanguage() == "fr" then
        midx = 120
    end

    local lab1=GetTTFLabel(getlocal("activity_superEquipOff_lab_1"),25)
    lab1:setAnchorPoint(ccp(0.5, 0.5))
    lab1:setPosition(ccp(sx, sy+20))
    cell:addChild(lab1)

    local lab2=GetTTFLabel(getlocal("activity_superEquipOff_lab_3",{z1}),25)
    lab2:setAnchorPoint(ccp(0.5, 0.5))
    lab2:setPosition(ccp(lab1:getPositionX()+lab1:getContentSize().width+midx, sy+20))
    lab2:setColor(G_ColorGreenNew)
    cell:addChild(lab2)

    local lab3=GetTTFLabel(getlocal("activity_superEquipOff_lab_2"),25)
    lab3:setAnchorPoint(ccp(0.5, 0.5))
    lab3:setPosition(ccp(sx, sy-20))
    cell:addChild(lab3)

    local lab4=GetTTFLabel(getlocal("activity_superEquipOff_lab_3",{z2}),25)
    lab4:setAnchorPoint(ccp(0.5, 0.5))
    lab4:setPosition(ccp(lab1:getPositionX()+lab1:getContentSize().width+midx, sy-20))
    lab4:setColor(G_ColorGreenNew)
    cell:addChild(lab4)

    local dcolor = G_ColorWhite
    local dstr = getlocal("activity_superEquipOff_sd_"..(idx+1),{lnum})
    if lnum==0 then
      dstr = getlocal("activity_superEquipOff_lab_4")
      -- dcolor = G_ColorRed
    end
    local dLab=GetTTFLabel(dstr,20)
    dLab:setAnchorPoint(ccp(0.5, 0))
    dLab:setPosition(ccp(cellW*0.5, 10))
    dLab:setColor(dcolor)
    cell:addChild(dLab)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acSuperEquipOffDialog:update()
  local acVo = acSuperEquipOffVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      self:updateNumLabels()
      local recordPoint = self.tv:getRecordPoint()
      self.tv:reloadData()
      self.tv:recoverToRecordPoint(recordPoint)
    end
  end
end

function acSuperEquipOffDialog:updateNumLabels()
  local saveGoldNum = acSuperEquipOffVoApi:getSaveGold()
  local saveXiTuNum = acSuperEquipOffVoApi:getSaveXiTu()
  self.goldLab:setString(getlocal("activity_superEquipOff_des_gold",{saveGoldNum}))
  self.tuLab:setString(getlocal("activity_superEquipOff_des_tu",{saveXiTuNum}))

  self.tv:reloadData()
end

function acSuperEquipOffDialog:dispose()
  self=nil
end





