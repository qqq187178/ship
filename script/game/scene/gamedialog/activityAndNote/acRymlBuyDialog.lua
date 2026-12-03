acRymlBuyDialog = smallDialog:new()

function acRymlBuyDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.heroIconTb = {}
    return nc
end

function acRymlBuyDialog:init(layerNum,callback)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 600)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_ryml_lb17"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local curWeekLb=GetTTFLabelWrap(getlocal("ac_ryml_lb19"),G_getLS(22,18),CCSizeMake(visibleSizeWidth-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    curWeekLb:setAnchorPoint(ccp(0.5, 0.5))
    curWeekLb:setColor(ccc3(101,227,254))
    curWeekLb:setPosition(visibleSizeWidth*0.5,self.bgSize.height-75)
    self.bgLayer:addChild(curWeekLb)

    local vo=acRymlVoApi:getAcVo()
    local cfg=vo.acCfg
    self.tvLen=SizeOfTable(cfg.expShop)
    self.tvW=180
    self.tvH=250
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(visibleSizeWidth,self.bgSize.height-100),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,10)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)
end

function acRymlBuyDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return math.ceil(self.tvLen/3)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bgLayer:getContentSize().width,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local tw=self.bgLayer:getContentSize().width-20
    local posTb={tw*0.2,tw*0.5,tw*0.8}
    for i=1,3 do
      local ixs=idx*3+i-1
      if ixs<self.tvLen then
      else
        return cell
      end

      local cellSp = LuaCCSprite:createWithSpriteFrameName("acjtzksd_bkg.png",function()end)
      cellSp:setAnchorPoint(ccp(0.5,0))
      -- cellSp:setOpacity(0)
      cellSp:setPosition(posTb[i],0)
      cell:addChild(cellSp)
      self:initCell(cellSp,ixs)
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

function acRymlBuyDialog:initCell(cell,idx)
    local vo=acRymlVoApi:getAcVo()
    local cfg=vo.acCfg.expShop[idx+1]
    local itemInfo=FormatItem(cfg.r,true,true)[1]
    local canBuyNum=cfg.count-vo.bnum[idx+1]
    local ix=1
    local curPrice=cfg.cost

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        

        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function realSwitchSubTab(fn, data)
                local ret,sData=base:checkServerData(data)
                if sData.data and sData.data.alien then
                    alienTechVoApi:setTechData(sData.data.alien)
                    alienTechVoApi:setResFlag(0)
                end
                if ret==true and sData.data.ryml then
                    acRymlVoApi:updateData(sData.data.ryml)
                    -- FormatItem2(sData.data.ryml.r,nil,true)
                    playerVoApi:setGems(playerVoApi:getGems()-curPrice)
                    self:updateUI()

                    if self.callback then
                        self.callback()
                    end
                    G_dadian2("ac_ryml_gm_"..(idx+1),1)
                end
            end
            local function sureFun()
                socketHelper:ryml_buy(idx+1,1,realSwitchSubTab)
            end
            self:checkGem(curPrice,getlocal("ac_jhxg_lb4",{curPrice}),self.layerNum,sureFun)
        end
    end

    local icon, iconScale = G_getItemIcon(itemInfo, 80, true, self.layerNum)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(self.tvW*0.5,self.tvH-15)
    cell:addChild(icon)

    local picNumsStr = GetTTFLabel("x"..itemInfo.num,25)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()+40,icon:getPositionY()-80))
    cell:addChild(picNumsStr,2)

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{canBuyNum,cfg.count}),25)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(self.tvW*0.5,sy-25)
    cell:addChild(lastNumLb)
    
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(1.2)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(icon:getPositionX()-60,sy-75)
    cell:addChild(goldIcon,1)

    local costStr2 = GetTTFLabel(curPrice,25)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(goldIcon:getPositionX()+35,goldIcon:getPositionY())
    cell:addChild(costStr2,1)
    costStr2:setColor(G_ColorGreen)

    local btnItem1=GetButtonItem("acPdd_btn3.png","acPdd_btn4.png","acPdd_btn4.png",touch,idx+1,getlocal("buy"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    -- btnItem1:setScale(0.8)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(self.tvW*0.5,8))
    cell:addChild(btn1)

    if canBuyNum<1 then
      btnItem1:setEnabled(false)
    end
end

function acRymlBuyDialog:checkGem(costNum,tipStr,layerNum,callback)
    local function gotoChargeFun()
        G_goToDialog("gb",layerNum,true)
        self:close()
    end
    if playerVoApi:getGems()<costNum then
        smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costNum}), nil, layerNum + 1)
    else
        smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callback, getlocal("dialog_title_prompt"), tipStr , nil, layerNum + 1)
    end
end

function acRymlBuyDialog:updateUI()
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end
