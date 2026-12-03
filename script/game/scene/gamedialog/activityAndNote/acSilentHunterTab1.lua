acSilentHunterTab1 ={}
function acSilentHunterTab1:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()
    return nc
end


function acSilentHunterTab1:init()
  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)

  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 40,G_VisibleSizeHeight-430),nil)
  self.bgLayer:addChild(self.tv)
  self.tv:setPosition(ccp(20,30))
  self.tv:setAnchorPoint(ccp(0,0))
  self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  self.tv:setMaxDisToBottomOrTop(120)

  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprie =CCSprite:create("public/acSilentHunterBkg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
  self.bgLayer:addChild(backSprie)

  local lineSp1=CCSprite:createWithSpriteFrameName("battle_result_line.png")
  lineSp1:setAnchorPoint(ccp(0.5,0.5))
  lineSp1:setScaleX((G_VisibleSizeWidth-50)/lineSp1:getContentSize().width)
  lineSp1:setPosition(ccp(G_VisibleSizeWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+2))
  self.bgLayer:addChild(lineSp1,1)

  local function showInfo()
    local tabStr={"\n",getlocal("activity_silentHunter_info2"),getlocal("activity_silentHunter_info1"),"\n"};
    local tabColor={nil,nil,nil,nil,nil}
    PlayEffect(audioCfg.mouseClick)
    local td=smallDialog:new()
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
    sceneGame:addChild(dialog,self.layerNum+1)
  end
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,nil,nil,0)
  menuItemDesc:setScale(0.9)
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
  menuDesc:setPosition(ccp(G_VisibleSizeWidth-80, G_VisibleSizeHeight-190))
  self.bgLayer:addChild(menuDesc)
  
  local titileX=G_VisibleSizeWidth*0.7
  local titileH = G_VisibleSizeHeight - 160
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),30)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setPosition(ccp(titileX, titileH - 20))
  self.bgLayer:addChild(timeTime,3)
  local vo = acSilentHunterVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb =GetTTFLabel(timeStr,25)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titileX, titileH - 60)
      self.bgLayer:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellowPro)
  end

  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-330,120),getlocal("activity_silentHunter_desc"),25,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,1))
  desLabel:setPosition(ccp(300, titileH-220))
  self.bgLayer:addChild(desLabel,5)

  return self.bgLayer
end

function acSilentHunterTab1:eventHandler(handler,fn,idx,cel)
  local cellW = G_VisibleSizeWidth - 40
  local cellH = 520

  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(cellW,cellH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("newAlliance_contentBg.png",CCRect(289, 150, 2, 2),function ()end)
    bkg1:setAnchorPoint(ccp(0.5,1))
    bkg1:setPosition(ccp(cellW*0.5,cellH))
    -- bkg1:setScaleY(1.2)
    bkg1:setContentSize(CCSizeMake(cellW,250))
    cell:addChild(bkg1)

    local reNum=acSilentHunterVoApi:getRecharge()
    local maxNum=acSilentHunterVoApi:getLimit()
    local drawEdNum=acSilentHunterVoApi:getDrawEdNum()
    local totalGoldNum=acSilentHunterVoApi:getPayGoldNum()
    local curGoldNum=totalGoldNum-reNum*drawEdNum

    local tdSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        tdSize =19
    end
    local titleLb1 =GetTTFLabel(getlocal("activity_silentHunter_small_title1",{reNum}),tdSize)
    titleLb1:setAnchorPoint(ccp(0.5,1))
    titleLb1:setPosition(cellW*0.5, cellH-10)
    cell:addChild(titleLb1,2)

    local descLb1 =GetTTFLabel(getlocal("activity_silentHunter_small_desc1",{drawEdNum,maxNum}),25)
    descLb1:setAnchorPoint(ccp(0,0))
    descLb1:setPosition(20, cellH-bkg1:getContentSize().height+10)
    cell:addChild(descLb1,2)

    local reward = FormatItem(acSilentHunterVoApi:getRward1(),false,true)
    local len = SizeOfTable(reward)
    local sx = (cellW-(len-1)*100)*0.5
    local flashTb1=acSilentHunterVoApi:getFlash1()

    for k,v in pairs(reward) do
      local picIcon =G_getItemIcon(v,80,true,self.layerNum,function()end)
      picIcon:setAnchorPoint(ccp(0.5,0.5))
      picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
      picIcon:setPosition(ccp(sx+100*(k-1), bkg1:getPositionY()-bkg1:getContentSize().height*0.5+20))
      cell:addChild(picIcon,1)
      local iconNum = v.num
      local iconLabel = GetTTFLabel("x"..iconNum,25)
      iconLabel:setAnchorPoint(ccp(1,0))
      iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
      picIcon:addChild(iconLabel,1)
      iconLabel:setScale(picIcon:getContentSize().width*0.2/25)

      local scale=80/picIcon:getContentSize().width
      G_addRectFlicker2(picIcon,1/scale,1/scale,flashTb1[k],"b",nil,10)
    end
  
    AddProgramTimer(cell,ccp(150,descLb1:getPositionY()+50),21,22,"","player_barBgGreen.png","player_barGreen.png",23,nil,nil,nil,22)

    local timePro = cell:getChildByTag(21);
    timePro=tolua.cast(timePro,"CCProgressTimer")
    timePro:setPercentage((curGoldNum/reNum)*100);

    local lableExp = timePro:getChildByTag(22);
    lableExp=tolua.cast(lableExp,"CCLabelTTF")
    lableExp:setString(curGoldNum.."/"..reNum)

    local drawNum=math.floor(curGoldNum/reNum)
    if drawNum+drawEdNum>maxNum then
      drawNum=maxNum-drawEdNum
    end

    local function goTiantang()
      if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end

          local function callBack(fn,data)
              local ret,sData = base:checkServerData(data)
              if ret==true then
                  if sData and sData.data then
                      if sData.data.silentHunter then
                        acSilentHunterVoApi:updateSpecialData(sData.data.silentHunter)
                      end

                      if sData.data.reward then
                        local reward={}
                        for k,v in pairs(sData.data.reward) do
                            local item=FormatItem(v)
                            table.insert(reward,item[1])
                            G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num,nil,true)
                        end
                        G_showRewardTip(reward,true)
                      end
                  end
                  self:update()
              end
          end
          socketHelper:acSilentHunterReq_pay(drawNum,callBack)        
      end
    end
    local btnStr = ""
    
    if drawNum>0 then
      btnStr=getlocal("activity_silentHunter_drawBtn",{drawNum})
    else
      btnStr=getlocal("daily_scene_get")
    end
    local getItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",goTiantang,nil,btnStr,25)
    getItem:setScale(0.8)
    local getBtn=CCMenu:createWithItem(getItem);
    getBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    getBtn:setAnchorPoint(ccp(1,0))
    getBtn:setPosition(ccp(cellW-100,descLb1:getPositionY()+30))
    cell:addChild(getBtn)

    if drawNum>0 then
      getItem:setEnabled(true)
    else
      getItem:setEnabled(false)
    end

    local bkg2 = LuaCCScale9Sprite:createWithSpriteFrameName("newAlliance_contentBg.png",CCRect(289, 150, 2, 2),function ()end)
    bkg2:setAnchorPoint(ccp(0.5,0))
    bkg2:setPosition(ccp(cellW/2,0))
    bkg2:setContentSize(CCSizeMake(cellW,250))
    cell:addChild(bkg2)

    local titleLb2 =GetTTFLabel(getlocal("activity_silentHunter_small_title2"),25)
    titleLb2:setAnchorPoint(ccp(0.5,1))
    titleLb2:setPosition(cellW*0.5, bkg2:getContentSize().height-10)
    cell:addChild(titleLb2,2)

    local reward2 = FormatItem(acSilentHunterVoApi:getGoods(),false,true)
    local len = SizeOfTable(reward2)
    local sx = (cellW-(len-1)*100)*0.5-100
    local flashTb2=acSilentHunterVoApi:getFlash2()

    for k,v in pairs(reward2) do
      local picIcon =G_getItemIcon(v,80,true,self.layerNum,function()end)
      picIcon:setAnchorPoint(ccp(0.5,0.5))
      picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
      picIcon:setPosition(ccp(sx+100*(k-1), bkg2:getContentSize().height*0.5))
      cell:addChild(picIcon,1)
      local iconNum = v.num
      local iconLabel = GetTTFLabel("x"..iconNum,25)
      iconLabel:setAnchorPoint(ccp(1,0))
      iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
      picIcon:addChild(iconLabel,1)
      iconLabel:setScale(picIcon:getContentSize().width*0.2/25)

      local scale=80/picIcon:getContentSize().width
      G_addRectFlicker2(picIcon,1/scale,1/scale,flashTb2[k],"b",nil,10)
    end

    local canBuyNum=acSilentHunterVoApi:getCanBuyNum()
    local price1=acSilentHunterVoApi:getPrice()
    local price2=acSilentHunterVoApi:getCost()

    
    local descLb2 =GetTTFLabel(getlocal("activity_silentHunter_small_desc2",{canBuyNum}),tdSize)
    descLb2:setAnchorPoint(ccp(0,0))
    descLb2:setPosition(20, 30)
    cell:addChild(descLb2,2)

    local function buyHandler()
      if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end

          if price2>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,price2-playerVoApi:getGems(),self.layerNum+1,price2,nil)
            return
          end

          local function callBack(fn,data)
              local ret,sData = base:checkServerData(data)
              if ret==true then
                  local reward={}
                  if sData and sData.data then
                      if sData.data.silentHunter then
                        acSilentHunterVoApi:updateSpecialData(sData.data.silentHunter)
                      end

                      local gems = playerVoApi:getGems()
                      playerVoApi:setGems(gems-price2)

                      if sData.data.reward then
                        local reward={}
                        for k,v in pairs(sData.data.reward) do
                            local item=FormatItem(v)
                            table.insert(reward,item[1])
                            G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num,nil,true)
                        end
                        G_showRewardTip(reward,true)
                      end
                  end
                  self:update()
              end
          end
          local function touchBuy()
            socketHelper:acSilentHunterReq_buy(callBack)        
          end
          local smallD=smallDialog:new()
          smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_silentHunter_buyTip",{price2}),nil,self.layerNum+1)
      end
    end
    local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",buyHandler,nil,getlocal("buy"),25)
    buyItem:setScale(0.8)
    local buyBtn=CCMenu:createWithItem(buyItem);
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    buyBtn:setAnchorPoint(ccp(1,0))
    buyBtn:setPosition(ccp(cellW-100,descLb2:getPositionY()+30))
    cell:addChild(buyBtn)

    if canBuyNum>0 then
      buyItem:setEnabled(true)
    else
      buyItem:setEnabled(false)
    end

    local hPos = buyBtn:getPositionY()+50
    local sx=cellW-180

    local gemIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon2:setAnchorPoint(ccp(0,0.5))
    gemIcon2:setPosition(ccp(sx,hPos))
    cell:addChild(gemIcon2,2)

    local costLb2=GetTTFLabel(price1,22)
    costLb2:setAnchorPoint(ccp(0,0.5))
    costLb2:setPosition(ccp(gemIcon2:getPositionX()+gemIcon2:getContentSize().width,hPos))
    cell:addChild(costLb2,2)
    costLb2:setColor(G_ColorYellowPro)

    local gemIcon3 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon3:setAnchorPoint(ccp(0,0.5))
    gemIcon3:setPosition(ccp(costLb2:getPositionX()+costLb2:getContentSize().width,hPos))
    cell:addChild(gemIcon3,2)

    local costLb3=GetTTFLabel(price2,22)
    costLb3:setAnchorPoint(ccp(0,0.5))
    costLb3:setPosition(ccp(gemIcon3:getPositionX()+gemIcon3:getContentSize().width,hPos))
    cell:addChild(costLb3,2)
    costLb3:setColor(G_ColorYellowPro)

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((costLb2:getContentSize().width+30)/line:getContentSize().width)
    line:setAnchorPoint(ccp(0,0.5))
    line:setPosition(ccp(gemIcon2:getPositionX(),hPos))
    cell:addChild(line,5)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acSilentHunterTab1:update()
  local acVo = acSilentHunterVoApi:getAcVo()
  if acVo ~= nil then
    if self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
      local recordPoint = self.tv:getRecordPoint()
      self.tv:reloadData()
      self.tv:recoverToRecordPoint(recordPoint)
    end
  end
end

function acSilentHunterTab1:dispose()
  self=nil
end





