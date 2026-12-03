
heroUpgrade2Dialog=smallDialog:new()

function heroUpgrade2Dialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.heroIcon = nil

    self.expLb = nil
    self.adTb = nil
    G_ap("public/allianceWar2/allianceWar2")
    G_ap("public/hero/heroUpgradeImages")
    return nc
end

function heroUpgrade2Dialog:init(heroVo,parent,layerNum)
    self.layerNum=layerNum
    self.heroVo=heroVo
    self.parent=parent

    self.isTouch=nil
    self.isUseAmi=isuseami
    bgSrc = "newUI_bkg2.png"
    self.thisW=540
    self.thisH=800
    size = CCSizeMake(self.thisW, self.thisH)
    inRect = CCRect(266, 60, 1, 1)
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function close()
        self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-12))
    self.bgLayer:addChild(self.closeBtn,2)
    
    local titleLb=GetTTFLabel(getlocal("heroUpgrade"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width*0.5,self.bgSize.height-titleLb:getContentSize().height/2-10))
    dialogBg:addChild(titleLb)

    self:initLayer()

    -- sceneGame:addChild(self.bgLayer,self.layerNum+1)
    -- self.bgLayer::setPosition

    -- return self.bgLayer

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);
    -- self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function heroUpgrade2Dialog:initLayer()
    local heroBkg=heroVoApi:getHeroIcon2(self.heroVo.hid,self.heroVo.productOrder, self.bgLayer)
    heroBkg:setAnchorPoint(ccp(0.5,0.5))
    heroBkg:setPosition(self.thisW*0.5, self.thisH-G_getH(heroBkg)*0.5-50)
    heroBkg:setScale(0.8)
    self.heroIcon=heroBkg

    local exp,per,haveExp=heroVoApi:getHeroLeftExp(self.heroVo)
    local lbx=250
    local color=heroVoApi:getHeroColor(self.heroVo.productOrder)

    local sy=G_getPy(heroBkg)-G_getH(heroBkg)*0.5
    AddProgramTimer(self.bgLayer,ccp(self.thisW*0.5, sy),10,nil,nil,"hero_info_proBkg.png","hero_info_pro.png",11)
    self.timerSprite = tolua.cast(self.bgLayer:getChildByTag(10),"CCProgressTimer")
    self.timerSprite:setPercentage(per)

    local perStr=haveExp .. "/" .. exp
    local perLb=GetTTFLabel(perStr,G_t11)
    self.timerSprite:addChild(perLb)
    perLb:setPosition(self.timerSprite:getContentSize().width/2,self.timerSprite:getContentSize().height/2)
    self.perLb=perLb

    sy=sy-35
    local currentExp=heroVoApi:getExp() or 0
    local hasLb=G_addLb(self.bgLayer, ccp(self.thisW*0.5-80, sy), getlocal("propOwned"), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    local expSp=G_addSp(self.bgLayer, ccp(G_getPx(hasLb)+G_getW(hasLb), sy), "hero_exp.png", {anchorCcp=ccp(0,0.5), scale=0.4})
    self.expLb=G_addLb(self.bgLayer, ccp(G_getPx(expSp)+G_getW(expSp)*0.4, sy), FormatNumber(currentExp), 22, {anchorCcp=ccp(0,0.5)})

    self.adTb = {}
    for k,v in pairs(heroListCfg[self.heroVo.hid].heroAtt) do
        table.insert( self.adTb, k )
    end

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, sy-135),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,120))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self:showBtns()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroUpgrade2Dialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return SizeOfTable(self.adTb) + 1
   elseif fn=="tableCellSizeForIndex" then
       return CCSizeMake(600,50)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease() 
        local sy=25
        local maxLv=heroCfg.heroLevel[self.heroVo.productOrder]

        if idx == 0 then
          local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(10, 10, 1, 1),function ()end)
          titleBg:setContentSize(CCSizeMake(self.thisW,40))
          titleBg:setAnchorPoint(ccp(0,0.5))
          titleBg:setPosition(ccp(0,sy))
          cell:addChild(titleBg)

          local lb1=G_addLb(cell, ccp(20, sy), getlocal("current_attribute"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
          local lb2=G_addLb(cell, ccp(self.thisW*0.5, sy), getlocal("accessory_attChange"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
          local lb3=G_addLb(cell, ccp(self.thisW-20, sy), getlocal("top_attribute"), G_getLS(20,16), {anchorCcp=ccp(1,0.5)})
          
        else
            local lineSp=G_addSp(cell, ccp(self.thisW*0.5,0), "newUI_line4.png", {anchorCcp=ccp(0.5,0.5)})
            lineSp:setScaleX((self.thisW-10)/G_getW(lineSp))
            local lbW = 300
            local i = idx
            local atb1,atb2=heroVoApi:getAddBuffTb(self.heroVo)
            local maxTb=heroVoApi:getMaxBuffTb(self.heroVo)

            local tb={atk={icon="attributeARP.png",lb={getlocal("dmg"),}},
                    hlp={icon="attributeArmor.png",lb={getlocal("hlp"),}},
                    hit={icon="skill_01.png",lb={getlocal("sample_skill_name_101"),}},
                    eva={icon="skill_02.png",lb={getlocal("sample_skill_name_102"),}},
                    cri={icon="skill_03.png",lb={getlocal("sample_skill_name_103"),}},
                    res={icon="skill_04.png",lb={getlocal("sample_skill_name_104"),}},
                    first={icon="positiveHead.png",lb={getlocal("firstValue"),}},
                    critDmg={icon="skill_110.png",lb={getlocal("property_critDmg"),}},
                    decritDmg={icon="skill_111.png",lb={getlocal("property_decritDmg"),}},
                   }
          
            G_addSp(cell, ccp(15, sy), tb[self.adTb[i]].icon, {anchorCcp=ccp(0,0.5), scale=0.4})
            G_addLb(cell, ccp(60, sy), tb[self.adTb[i]].lb[1], G_getLS(20,14), {anchorCcp=ccp(0,0.5)})

            local sx=G_getLS(self.thisW*0.5, self.thisW*0.6)
            if tonumber(self.heroVo.level)<tonumber(maxLv) then
                G_addLb(cell, ccp(sx-20, sy), atb1[self.adTb[i]].."%", 20, {anchorCcp=ccp(1,0.5)})
                G_addSp(cell, ccp(sx, sy), "hero_levelup_arrow.png", {anchorCcp=ccp(0.5,0.5), scale=0.9})
                G_addLb(cell, ccp(sx+20, sy), atb2[self.adTb[i]].."%", 20, {anchorCcp=ccp(0,0.5), fColor=G_ownedColor})
            else
                G_addLb(cell, ccp(sx, sy), atb1[self.adTb[i]].."%", 20, {anchorCcp=ccp(0.5,0.5)})
            end
              
            G_addLb(cell, ccp(self.thisW-60, sy), maxTb[self.adTb[i]].."%", 20, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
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


function heroUpgrade2Dialog:showBtns()
    if self.showBtnTb then
       for k,v in pairs(self.showBtnTb) do
          v:removeFromParentAndCleanup(true)
       end
    end
    local btnY = 30
    local lbW = self.bgLayer:getContentSize().width/2
    self.showBtnTb = {}
    local currentExp=heroVoApi:getExp() or 0
    local maxLv=heroCfg.heroLevel[self.heroVo.productOrder]
    if tonumber(self.heroVo.level)<tonumber(maxLv) then
        local upLv,allExp,oneNeedExp=heroVoApi:canMaxUpLevel(self.heroVo,currentExp)
        if upLv>1 then
            local function upgradeHero()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                    local function callback(fn,data)
                      local ret,sData=base:checkServerData(data)
                      if ret==true then
                        self:upgradeSuccess()
                        self:refresh()
                      end
                    end
                    local level=self.heroVo.level+1
                    local hid=self.heroVo.hid
                    socketHelper:oneUpgradeHero(level,hid,callback)
                end
              
            end
            local oneItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",upgradeHero,nil,getlocal("hero_upgrade_x",{1}),22)
            oneItem:setAnchorPoint(ccp(0.5,0))
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW-150,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.showBtnTb, oneBtn)

            local numLb=GetTTFLabel(FormatNumber(oneNeedExp),G_t11)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(oneItem:getContentSize().width/2-25,oneItem:getContentSize().height+20)
            oneItem:addChild(numLb)

            local bookSp=CCSprite:createWithSpriteFrameName("hero_exp.png")
            bookSp:setScale(40/bookSp:getContentSize().width)
            bookSp:setAnchorPoint(ccp(0,0.5))
            bookSp:setPosition(numLb:getContentSize().width+10,numLb:getContentSize().height/2)
            numLb:addChild(bookSp)

            local function upgradeHero()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                    local function callback(fn,data)
                      local ret,sData=base:checkServerData(data)
                      if ret==true then
                        self:upgradeSuccess()
                        self:refresh()
                      end
                    end
                    local level=self.heroVo.level+upLv
                    local hid=self.heroVo.hid
                    socketHelper:oneUpgradeHero(level,hid,callback)
                end
            end
            local XItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",upgradeHero,nil,getlocal("hero_upgrade_x",{upLv}),22)
            XItem:setAnchorPoint(ccp(0.5,0))
            local XBtn=CCMenu:createWithItem(XItem);
            XBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            XBtn:setPosition(ccp(lbW+150,btnY))
            self.bgLayer:addChild(XBtn)
            table.insert(self.showBtnTb, XBtn)

            local numLb=GetTTFLabel(FormatNumber(allExp),G_t11)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(XItem:getContentSize().width/2-45,XItem:getContentSize().height+20)
            XItem:addChild(numLb)

            local bookSp=CCSprite:createWithSpriteFrameName("hero_exp.png")
            bookSp:setScale(40/bookSp:getContentSize().width)
            bookSp:setAnchorPoint(ccp(0,0.5))
            bookSp:setPosition(numLb:getContentSize().width+10,numLb:getContentSize().height/2)
            numLb:addChild(bookSp)
        elseif upLv==1 then
            local function upgradeHero()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                    local function callback(fn,data)
                      local ret,sData=base:checkServerData(data)
                      if ret==true then
                        self:upgradeSuccess()
                        self:refresh()
                      end
                    end
                    local level=self.heroVo.level+1
                    local hid=self.heroVo.hid
                    socketHelper:oneUpgradeHero(level,hid,callback)
                end
            end
            local oneItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",upgradeHero,nil,getlocal("hero_upgrade_x",{1}),22)
            oneItem:setAnchorPoint(ccp(0.5,0))
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.showBtnTb, oneBtn)

            local numLb=GetTTFLabel(FormatNumber(oneNeedExp),G_t11)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(oneItem:getContentSize().width/2-25,oneItem:getContentSize().height+20)
            oneItem:addChild(numLb)

            local bookSp=CCSprite:createWithSpriteFrameName("hero_exp.png")
            bookSp:setScale(40/bookSp:getContentSize().width)
            bookSp:setAnchorPoint(ccp(0,0.5))
            bookSp:setPosition(numLb:getContentSize().width+10,numLb:getContentSize().height/2)
            numLb:addChild(bookSp)
        else
          oneNeedExp=heroVoApi:getHeroLeftExp(self.heroVo)

            local function upgradeHero()
              if currentExp>=oneNeedExp then
                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage11014"),30)
                  do
                      return
                  end
              elseif heroVoApi:isHaveBookChangeExp() == true then
                  local function updateCurrentExp()
                      self:refresh()
                  end
                  smallDialog:showUseHeroExpBookDialog(self.layerNum+1, updateCurrentExp)
              end
            end
            local oneItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",upgradeHero,nil,getlocal("hero_upgrade_x",{1}),22)
            oneItem:setAnchorPoint(ccp(0.5,0))
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.showBtnTb, oneBtn)
            
            if currentExp<oneNeedExp and heroVoApi:isHaveBookChangeExp() == false then
              oneItem:setEnabled(false)
            end
            
            local numLb=GetTTFLabel(FormatNumber(oneNeedExp),G_t11)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(oneItem:getContentSize().width/2-25,oneItem:getContentSize().height+20)
            oneItem:addChild(numLb)

            local bookSp=CCSprite:createWithSpriteFrameName("hero_exp.png")
            bookSp:setScale(40/bookSp:getContentSize().width)
            bookSp:setAnchorPoint(ccp(0,0.5))
            bookSp:setPosition(numLb:getContentSize().width+10,numLb:getContentSize().height/2)
            numLb:addChild(bookSp)
        end
    else
      -- 已经升到顶级
        local function touchSure()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
                self:close()
            end
        end
        local oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touchSure,nil,getlocal("confirm"),22)
        oneItem:setAnchorPoint(ccp(0.5,0))
        local oneBtn=CCMenu:createWithItem(oneItem);
        oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
        oneBtn:setPosition(ccp(lbW,btnY))
        self.bgLayer:addChild(oneBtn)
        table.insert(self.showBtnTb, oneBtn)

        local maxLb=GetTTFLabelWrap(getlocal("hero_retchTop"),G_t5,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        maxLb:setAnchorPoint(ccp(0.5,0))
        maxLb:setPosition(oneItem:getContentSize().width/2,80)
        oneItem:addChild(maxLb,1)

        self.perLb:setString("")
    end
end

function heroUpgrade2Dialog:refresh()
   self.heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)
   if self.heroIcon then
        self.heroIcon:removeFromParentAndCleanup(true)
        self.heroIcon=nil
    end
    local heroBkg=heroVoApi:getHeroIcon2(self.heroVo.hid,self.heroVo.productOrder, self.bgLayer)
    heroBkg:setAnchorPoint(ccp(0.5,0.5))
    heroBkg:setPosition(self.thisW*0.5, self.thisH-G_getH(heroBkg)*0.5-50)
    heroBkg:setScale(0.8)
    self.heroIcon=heroBkg

   local exp,per,haveExp=heroVoApi:getHeroLeftExp(self.heroVo)
   self.timerSprite:setPercentage(per)

   local perStr=haveExp .. "/" .. exp

    local maxLv=heroCfg.heroLevel[self.heroVo.productOrder]
       if tonumber(self.heroVo.level)==tonumber(maxLv) then
         perStr=""
      end
   self.perLb:setString(perStr)
  
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    self:showBtns()
    self.expLb:setString(heroVoApi:getExp() or 0)

end


function heroUpgrade2Dialog:upgradeSuccess()
    local frameName="hero_upgrade_1.png"
    local maxNum,spScale,addX,addY
    maxNum = 15
    spScale = 3
    addX = 15
    addY = 15

    local nameStr,frame
    local animArr = CCArray:create()
    local playSpeed = 0.1
    for kk=1,maxNum do
        nameStr="hero_upgrade_"..kk..".png"
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        animArr:addObject(frame)
    end

    local successSp=CCSprite:createWithSpriteFrameName(frameName)
    successSp:setAnchorPoint(ccp(0.5,0.5))
    successSp:setScale(spScale)

    self.bgLayer:addChild(successSp)
    successSp:setPosition(ccp(self.heroIcon:getPositionX()+addX,self.heroIcon:getPositionY()+addY))

    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(playSpeed)
    local animate=CCAnimate:create(animation)

    local function removeSuccessSp()
      successSp:stopAllActions()
      successSp:removeFromParentAndCleanup(true)
      successSp = nil
    end
    local clearFun = CCCallFuncN:create(removeSuccessSp)

    local acArr = CCArray:create()
    acArr:addObject(animate)
    acArr:addObject(clearFun)

    successSp:runAction(CCSequence:create(acArr))

    if chapterTaskVoApi then
        chapterTaskVoApi:addTaskProgressByType("jq30")
    end
end


function heroUpgrade2Dialog:tick()

end

function heroUpgrade2Dialog:dispose()
    self.parent:refresh()
    self.expandIdx=nil
    self.heroIcon = nil
    self.expLb = nil
    self.adTb = nil
    self=nil
    G_rp("public/allianceWar2/allianceWar2")
    G_rp("public/hero/heroUpgradeImages")
end




