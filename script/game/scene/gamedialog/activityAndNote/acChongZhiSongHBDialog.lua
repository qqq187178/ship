acChongZhiSongHBDialog=commonDialog:new()

function acChongZhiSongHBDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.lastTime = 0
    self.flickTb={}

    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end


function acChongZhiSongHBDialog:initTableView()
  if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local acVo = acChongZhiSongHBVoApi:getAcVo()

    local labBkg=G_addSp_noPlist(self.bgLayer, "public/acChongZhiSongHB_bkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
    G_addSp_noPlist(labBkg, "public/acChongZhiSongHB_bkg2.png", ccp(0,0), {anchorCcp=ccp(0,0), childNum=5})
    local bw = G_getW(labBkg)
    local bh = G_getH(labBkg)

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight - 335),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(0,30))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  self.tv:setMaxDisToBottomOrTop(120)

  -- G_addOneEff(labBkg, ccp(222,110), 10, "acChongZhiSongHongBao_eff" ,{delay=0.1, scale=1.25})

  self.imgSp2=G_addSp(labBkg, ccp(0,0), "acChongZhiSongHongBao_sg.png", {anchorCcp=ccp(1,0), scale=2, childNum=20})
  local function moveFun()
      self.imgSp2:setPosition(0,0)
  end
  local mvTo=CCMoveTo:create(3,ccp(G_SW+G_getW(self.imgSp2),0))
  local callFunc=CCCallFunc:create(moveFun)
  local seq=CCSequence:createWithTwoActions(mvTo,callFunc)
  self.imgSp2:runAction(CCRepeatForever:create(seq))

  self.proBkg = G_addScale9Sp(labBkg, ccp(280,5), "acChongZhiSongHongBao_bkg.png", CCRect(200, 2, 1, 1), CCSizeMake(355, 15), {anchorCcp=ccp(0,0), childNum=5})
  self.proPre = G_addScale9Sp(self.proBkg, ccp(5,G_getH(self.proBkg)*0.5), "acChongZhiSongHongBao_pro.png", CCRect(20, 2, 1, 1), CCSizeMake(345, 11), {anchorCcp=ccp(0,0.5)})

  self.proLab = GetTTFLabel("",20)
  self.proLab:setAnchorPoint(ccp(0,0.5))
  self.proLab:setPosition(ccp(55, self.proBkg:getContentSize().height*0.5+25))
  self.proBkg:addChild(self.proLab,3)

  self.gemSp=CCSprite:createWithSpriteFrameName("IconGold.png")
  self.gemSp:setAnchorPoint(ccp(0,0.5))
  self.gemSp:setPosition(ccp(self.proLab:getPositionX()+self.proLab:getContentSize().width,self.proLab:getPositionY()))
  self.proBkg:addChild(self.gemSp)

  self:updataProgress()
end

function acChongZhiSongHBDialog:doUserHandler()
  if(self.panelLineBg) then
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
    self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-120))
  end
  -- self:resetPanelLineBgForActivity(2,G_VisibleSizeHeight - 325, nil, true)
  
  local titileH = G_VisibleSizeHeight - 80
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),20)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setPosition(ccp(G_VisibleSizeWidth*0.7, titileH))
  timeTime:setColor(G_ColorYellowPro)
  self.bgLayer:addChild(timeTime,3)
  local vo = acChongZhiSongHBVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      self.timeLb=GetTTFLabel(timeStr,20)
      self.timeLb:setAnchorPoint(ccp(0.5,1))
      self.timeLb:setPosition(G_VisibleSizeWidth*0.7, titileH - 20)
      self.bgLayer:addChild(self.timeLb,3)
  end

  local desLabel = G_LabelTableView(CCSizeMake(320,100),getlocal("activity_rechargeredbag_des"),20,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,1))
  desLabel:setPosition(ccp(300, titileH-150))
  self.bgLayer:addChild(desLabel,5)

end

function acChongZhiSongHBDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acChongZhiSongHBVoApi:getAcCfg().reward)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,200)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acChongZhiSongHongBao_cellBkg.png",CCRect(12, 12, 1, 1),cellClick)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,180))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,10))
    cell:addChild(backSprie)

    local canReward = acChongZhiSongHBVoApi:canDraw(idx + 1)
    local hadReward = acChongZhiSongHBVoApi:isDrawed(idx + 1)
    local cfg = acChongZhiSongHBVoApi:getCfgById(idx+1)
    
    local cellW = G_VisibleSizeWidth - 20
    local sy = backSprie:getContentSize().height-37
    local function nilFunc( ... )
    end
    local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("acChongZhiSongHongBao_titleBkg.png",CCRect(30, 22, 1, 1),nilFunc)
    subTitleSp:setContentSize(CCSizeMake(350,44))
    subTitleSp:setAnchorPoint(ccp(0,0))
    subTitleSp:setPosition(ccp(15,sy))
    cell:addChild(subTitleSp)
    -- subTitleSp:setVisible(false)

    local gsize = G_getLS(22, 18)
    local cy = sy + subTitleSp:getContentSize().height*0.5
    local targetNum = acChongZhiSongHBVoApi:getTargetNumByIdx(idx+1)
    local titleLabel = GetTTFLabel(getlocal("activity_rechargeredbag_small_title",{targetNum}),gsize)
    titleLabel:setAnchorPoint(ccp(0,0.5))
    titleLabel:setPosition(ccp(30,cy))
    cell:addChild(titleLabel)

    local curN = acChongZhiSongHBVoApi:getNumByIdx(idx+1)
    local maxN = targetNum
    local labC
    if(curN >= maxN) then
      labC = G_ColorGreenNew
    else
      labC = G_ColorRed
    end

    -- local proLab=GetTTFLabel(getlocal("activity_jinjiezhuangbei_2"),gsize)
    -- proLab:setAnchorPoint(ccp(0,0.5))
    -- proLab:setPosition(cellW-proLab:getContentSize().width, cy)
    -- cell:addChild(proLab)
    -- proLab:setColor(labC)

    local proLab2=GetTTFLabel(curN.."/"..maxN,gsize)
    proLab2:setAnchorPoint(ccp(0,0.5))
    proLab2:setPosition(cellW-proLab2:getContentSize().width, cy)
    cell:addChild(proLab2)
    proLab2:setColor(labC)

    local proLab3=GetTTFLabel(getlocal("activity_jinjiezhuangbei_1"),gsize)
    proLab3:setAnchorPoint(ccp(1,0.5))
    proLab3:setPosition(cellW-proLab2:getContentSize().width - 10, cy)
    cell:addChild(proLab3)
    
    local endY = 20
    if hadReward == true then
        local drawBtn=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",function()end,idx + 1,getlocal("activity_hadReward"),25)
        drawBtn:setAnchorPoint(ccp(0.5,0))
        local drawMenu=CCMenu:createWithItem(drawBtn)
        drawMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        drawMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(drawMenu)
        drawBtn:setEnabled(false)
      -- local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
      -- rightIcon:setAnchorPoint(ccp(0.5,0))
      -- rightIcon:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
      -- backSprie:addChild(rightIcon)
      -- proLab:setVisible(true)
      proLab2:setVisible(false)
      proLab3:setVisible(false)
    else
      -- proLab:setVisible(false)
      proLab2:setVisible(true)
      proLab3:setVisible(true)
      if canReward == true then 
        local function rewardHandler(tag,object)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          else
            return false
          end
          PlayEffect(audioCfg.mouseClick)
          self:getReward(tag)
        end   
        self.rewardBtn=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",rewardHandler,idx + 1,getlocal("daily_scene_get"),25)
        self.rewardBtn:setAnchorPoint(ccp(0.5,0))
        local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
        rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(rewardMenu)
      else
        local function goHandler(tag,object)
          vipVoApi:showRechargeDialog(self.layerNum)
        end   
        self.goBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goHandler,idx + 1,getlocal("activity_heartOfIron_goto"),25)
        self.goBtn:setAnchorPoint(ccp(0.5,0))
        local goMenu=CCMenu:createWithItem(self.goBtn)
        goMenu:setPosition(ccp(backSprie:getContentSize().width - 100,endY))
        goMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(goMenu)
      end
    end

    local curRewardList = FormatItem(cfg,true)
    local rewardVd = self:initRewarListDialog(curRewardList,idx+1);
    rewardVd:setAnchorPoint(ccp(0,0))
    rewardVd:setPosition(ccp(20,20))
    cell:addChild(rewardVd)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acChongZhiSongHBDialog:initRewarListDialog(curRewardList,index)
    local function touch()
        
    end
    local sw = 380
    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(42, 26, 10, 10),touch)
    rewardBg:setContentSize(CCSizeMake(sw,110))
    -- rewardBg:setVisible(false)
    rewardBg:setPosition(ccp(0,0))
    rewardBg:setAnchorPoint(ccp(0,0))
    rewardBg:setOpacity(0)
    local function callBack2(handler,fn,idx,cell)
        return self:eventHandler2(handler,fn,idx,cell,curRewardList,index)
    end
    -- self.layerNum=self.layerNum+1
    local hd2= LuaEventHandler:createHandler(callBack2)
    local tv=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(sw-20,125),nil)
    -- tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    tv:setAnchorPoint(ccp(0,1))
    tv:setPosition(ccp(8,-5))
    rewardBg:addChild(tv,self.layerNum)
    -- self.layerNum=self.layerNum+1
    return rewardBg
end

function acChongZhiSongHBDialog:eventHandler2(handler,fn,idx,cel,curRewardList,index)

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(curRewardList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(110,120)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rewardItem = curRewardList[idx+1]
        if rewardItem then 
            local function showTip()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  return true
                else
                  return false
                end
            end
            local iconSize=90
            local iconSp,iconSl= G_getItemIcon(rewardItem,nil,true,self.layerNum,showTip)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(ccp(10,10))
            iconSp:setTouchPriority(-(self.layerNum-1)*20-4)
            cell:addChild(iconSp)
            iconSp:setScale(iconSize/iconSp:getContentSize().width)

            local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),20)
            numLb:setPosition(ccp(iconSp:getContentSize().width-8,4));
            numLb:setAnchorPoint(ccp(1,0));
            numLb:setScale(1/iconSl*1.2)
            iconSp:addChild(numLb)

            local flickList={}
            local flickCfg = acChongZhiSongHBVoApi:getAcCfg().flick
            if flickCfg[index] and flickCfg[index].p and flickCfg[index].p[1] then
              flickList = flickCfg[index].p[1]
            end
            for x,y in pairs(flickList) do
              if x==rewardItem.key then
                -- G_addRectFlicker2(iconSp,1.2,1.2,y,"b",nil,10)
                G_addRectFlicker3(iconSp,y,iconSize+10,iconSize+10,ccp(G_getPx(iconSp)+iconSize/2-5,G_getPy(iconSp)+iconSize/2-5),5)    
                table.insert(self.flickTb, iconSp)
              end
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

function acChongZhiSongHBDialog:getReward(idx)
  if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
    local function getRewardCallback(fn,data)
      local ret,sData=base:checkServerData(data)
      if ret==true then
        local cfg = acChongZhiSongHBVoApi:getCfgById(idx)
        if cfg and cfg then
          local award=FormatItem(cfg,true)
          -- for k,v in pairs(award) do
          --   G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
          -- end
          G_showRewardTip(award,true)
          acChongZhiSongHBVoApi:getAcVo():updateSpecialData(sData.data.rechargeredbag)
          local recordPoint = self.tv:getRecordPoint()
          self.tv:reloadData()
          self.tv:recoverToRecordPoint(recordPoint)
          self:updataProgress()
        end
      end
    end
    socketHelper:chongzhisonghongbao(idx,getRewardCallback)
  end
end

function acChongZhiSongHBDialog:updataProgress()
  local cfg=acChongZhiSongHBVoApi:getAcCfg()
  local curPro=acChongZhiSongHBVoApi:getNumByIdx()
  local costLen = SizeOfTable(cfg.cost)
  local maxPro=cfg.cost[costLen]
  for k,v in pairs(cfg.cost) do
    if curPro<v then
      maxPro=v
      do break end
    end
  end
  local scaleNum=curPro/maxPro
  if scaleNum>1 then
    scaleNum=1
  end
  local curW=345*scaleNum
  if curW<39 then
    self.proPre:setContentSize(CCSizeMake(39,11))
    self.proPre:setScaleX(curW/39)
  else
    self.proPre:setScaleX(1)
    self.proPre:setContentSize(CCSizeMake(curW,11))
  end
  self.proLab:setString(getlocal("activity_rechargeredbag_pro_lab",{curPro}))
  self.gemSp:setPosition(ccp(self.proLab:getPositionX()+self.proLab:getContentSize().width,self.proLab:getPositionY()))
end

function acChongZhiSongHBDialog:tick()
  local acVo = acChongZhiSongHBVoApi:getAcVo()
  if acVo ~= nil then
    if G_isToday(acVo.t) == false then
      acVo.gems = 0
      acVo.t = base.serverTime
      acVo.c = 0
      acVo.rs={}
      acVo.refreshTs = G_getWeeTs(base.serverTime) + 86400
      self:update()
    end
  end
end

function acChongZhiSongHBDialog:update()
  local acVo = acChongZhiSongHBVoApi:getAcVo()
  if acVo ~= nil then
    if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
      if self ~= nil then
        self:close()
      end
    elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      local recordPoint = self.tv:getRecordPoint()
      self.tv:reloadData()
      self.tv:recoverToRecordPoint(recordPoint)
      self:updataProgress()
    end
  end
end

function acChongZhiSongHBDialog:dispose()
G_rp("boatImage/newUI2/newUI_iconFlicker")
  for i=1,#self.flickTb do
      G_removeFlicker2(self.flickTb)
  end
  self.flickTb={}
  self=nil
end





