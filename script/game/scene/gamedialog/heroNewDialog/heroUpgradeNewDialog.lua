
heroUpgradeNewDialog=smallDialog:new()

function heroUpgradeNewDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.heroIcon = nil

    self.expLb = nil
    self.adTb = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroUpgradeImages.plist")
    -- 新军团战的plist
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
   
    return nc
end

function heroUpgradeNewDialog:init(heroVo,layerNum,parent)
    self.layerNum=layerNum
    self.heroVo=heroVo
    self.parent=parent

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(540,814)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    -- 背景遮罩
    local function touchLuaSpr()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
           closeCallBack()
        end
        
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    -- 标题
    local titleLb=GetTTFLabel(getlocal("newhero_level_up"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb,2)
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(490,595))
    backSprie:setPosition(ccp(dialogBg:getContentSize().width/2,self.bgLayer:getContentSize().height-95))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    dialogBg:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0.5,1))

    local upBg=CCSprite:createWithSpriteFrameName("hero_new_info_up_bg.png")
    upBg:setAnchorPoint(ccp(0.5,0.5))
    upBg:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-250))
    self.bgLayer:addChild(upBg)

    self:initLayer()
    self:initTableView()
end

function heroUpgradeNewDialog:initLayer()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    self.heroIcon = heroVoApi:getHeroIcon(self.heroVo.hid,self.heroVo.productOrder)
    self.heroIcon:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-240))
    self.bgLayer:addChild(self.heroIcon)
    self.heroIcon:setScale(100/self.heroIcon:getContentSize().width)

    local color=heroVoApi:getHeroColor(self.heroVo.productOrder)
    local heroNameLb=GetTTFLabel(getlocal(heroListCfg[self.heroVo.hid].heroName),20)
    heroNameLb:setColor(color)
    heroNameLb:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-315-10))
    self.bgLayer:addChild(heroNameLb)
    heroNameLb:setAnchorPoint(ccp(0.5,0.5))
end

--设置对话框里的tableView
function heroUpgradeNewDialog:initTableView()
    -- 设置按钮
    self:showBtns()
    -- 当前经验
    self:showCurrentExp()
    self.adTb = {}
    for k,v in pairs(heroListCfg[self.heroVo.hid].heroAtt) do
        table.insert( self.adTb, k )
    end

    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(210,200+50))
    backSprie:setPosition(ccp(30,visibleSizeHeight-402))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0,1))

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(210,200+50))
    backSprie:setPosition(ccp(296,visibleSizeHeight-402))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0,1))

    local midArrow=CCSprite:createWithSpriteFrameName("hero_new_level_up_arrow.png")
    midArrow:setAnchorPoint(ccp(0.5,0.5))
    midArrow:setPosition(ccp(visibleSizeWidth/2,visibleSizeHeight-508))
    self.bgLayer:addChild(midArrow)

    local midLeftTitleLb=GetTTFLabel(getlocal("newhero_level_up_cur"),20)
    midLeftTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midLeftTitleLb:setPosition(ccp(130,visibleSizeHeight-420))
    self.bgLayer:addChild(midLeftTitleLb)
    -- midLeftTitleLb:setColor(ccc3(101,227,254))

    local midRightTitleLb=GetTTFLabel(getlocal("newhero_level_up_next"),20)
    midRightTitleLb:setAnchorPoint(ccp(0.5,0.5))
    midRightTitleLb:setPosition(ccp(402,visibleSizeHeight-420))
    self.bgLayer:addChild(midRightTitleLb)
    -- midRightTitleLb:setColor(ccc3(101,227,254))

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(456,145+50),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(40-10,visibleSizeHeight-590-50))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroUpgradeNewDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.adTb)+1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(600,45)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease() 
        local cellCenterY = 40
        
        local maxLv=heroCfg.heroLevel[self.heroVo.productOrder]

        local fontSizes=18
        local xOffset = 0
        if G_isLongLanguage()==true then
          fontSizes=16
          xOffset = 20
        end

        if idx == 0 then
            -- 当前属性名字
            local strLb1=GetTTFLabel(getlocal("newhero_level_up_lv_name"),18)
            strLb1:setAnchorPoint(ccp(0,0))
            strLb1:setPosition(ccp(0,cell:getContentSize().height))
            cell:addChild(strLb1)

            -- 当前属性数值
            local strLb2=GetTTFLabel(self.heroVo.level,18)
            strLb2:setAnchorPoint(ccp(0,0))
            strLb2:setPosition(ccp(58-5,cell:getContentSize().height))
            cell:addChild(strLb2)

            -- 属性变化
            local strNameLb=GetTTFLabel(getlocal("newhero_level_up_lv_name"),18)
            strNameLb:setAnchorPoint(ccp(0,0))
            strNameLb:setPosition(ccp(276,cell:getContentSize().height))
            cell:addChild(strNameLb)

            local nextLv=self.heroVo.level+1
            if(self.heroVo.level==heroCfg.heroLevel[self.heroVo.productOrder])then
                nextLv=self.heroVo.level
            end

            local strLb3=GetTTFLabel(nextLv,18)
            strLb3:setAnchorPoint(ccp(0,0))
            strLb3:setPosition(ccp(332,cell:getContentSize().height))
            strLb3:setColor(G_ColorGreen)
            cell:addChild(strLb3)
           
            -- 满级属性
            local strLb4=GetTTFLabel("/"..heroCfg.heroLevel[self.heroVo.productOrder],18)
            strLb4:setAnchorPoint(ccp(0,0))
            strLb4:setPosition(ccp(136+xOffset,cell:getContentSize().height))
            cell:addChild(strLb4)
        else
            local lbW = 300
            local i = idx
            local atb1,atb2=heroVoApi:getAddBuffTb(self.heroVo)
            local maxTb=heroVoApi:getMaxBuffTb(self.heroVo)

            local tb={
                atk={icon="attributeARP.png",lb={getlocal("dmg"),}},
                hlp={icon="attributeArmor.png",lb={getlocal("hlp"),}},
                hit={icon="skill_01.png",lb={getlocal("sample_skill_name_101"),}},
                eva={icon="skill_02.png",lb={getlocal("sample_skill_name_102"),}},
                cri={icon="skill_03.png",lb={getlocal("sample_skill_name_103"),}},
                res={icon="skill_04.png",lb={getlocal("sample_skill_name_104"),}},
            }

            -- 当前属性名字
            local strLb1=GetTTFLabel(tb[self.adTb[i]].lb[1]..":",fontSizes)
            strLb1:setAnchorPoint(ccp(0,0))
            strLb1:setPosition(ccp(0,cell:getContentSize().height))
            cell:addChild(strLb1)

            -- 当前属性数值
            local strLb2=GetTTFLabel(atb1[self.adTb[i]].."%",fontSizes)
            strLb2:setAnchorPoint(ccp(0,0))
            strLb2:setPosition(ccp(0+strLb1:getContentSize().width,cell:getContentSize().height))
            cell:addChild(strLb2)

            local strNameLb=GetTTFLabel(tb[self.adTb[i]].lb[1]..":",fontSizes)
            strNameLb:setAnchorPoint(ccp(0,0))
            strNameLb:setPosition(ccp(276,cell:getContentSize().height))
            cell:addChild(strNameLb)

            local strLb3=GetTTFLabel(atb2[self.adTb[i]].."%",fontSizes)
            strLb3:setAnchorPoint(ccp(0,0))
            strLb3:setPosition(ccp(276+strNameLb:getContentSize().width,cell:getContentSize().height))
            strLb3:setColor(G_ColorGreen)
            cell:addChild(strLb3)
           
            -- 满级属性
            local strLb4=GetTTFLabel("/"..maxTb[self.adTb[i]].."%",fontSizes)
            strLb4:setAnchorPoint(ccp(0,0))
            strLb4:setPosition(ccp(136+xOffset,cell:getContentSize().height))
            -- strLb4:setColor(G_ColorGreen)
            cell:addChild(strLb4)
            -- strLb4:setScale(iconScale)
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

function heroUpgradeNewDialog:showBtns()
    if self.showBtnTb then
        for k,v in pairs(self.showBtnTb) do
            v:removeFromParentAndCleanup(true)
        end
    end
    local btnY = 20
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
            local oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",upgradeHero,nil,getlocal("hero_upgrade_x",{1}),25)
            oneItem:setAnchorPoint(ccp(0.5,0))
            oneItem:setScale(0.9)
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW-150,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.showBtnTb, oneBtn)

            local numLb=GetTTFLabel(oneNeedExp,20)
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
            local XItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",upgradeHero,nil,getlocal("hero_upgrade_x",{upLv}),25)
            XItem:setAnchorPoint(ccp(0.5,0))
            XItem:setScale(0.9)
            local XBtn=CCMenu:createWithItem(XItem);
            XBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            XBtn:setPosition(ccp(lbW+150,btnY))
            self.bgLayer:addChild(XBtn)
            table.insert(self.showBtnTb, XBtn)

            local numLb=GetTTFLabel(allExp,20)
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
            local oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",upgradeHero,nil,getlocal("hero_upgrade_x",{1}),25)
            oneItem:setAnchorPoint(ccp(0.5,0))
            oneItem:setScale(0.9)
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.showBtnTb, oneBtn)

            local numLb=GetTTFLabel(oneNeedExp,20)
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
            local oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",upgradeHero,nil,getlocal("hero_upgrade_x",{1}),25)
            oneItem:setAnchorPoint(ccp(0.5,0))
            oneItem:setScale(0.9)
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.showBtnTb, oneBtn)
            
            if currentExp<oneNeedExp and heroVoApi:isHaveBookChangeExp() == false then
              oneItem:setEnabled(false)
            end
            
            local numLb=GetTTFLabel(oneNeedExp,20)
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
        local oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touchSure,nil,getlocal("confirm"),25)
        oneItem:setAnchorPoint(ccp(0.5,0))
        oneItem:setScale(0.9)
        local oneBtn=CCMenu:createWithItem(oneItem);
        oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
        oneBtn:setPosition(ccp(lbW,btnY))
        self.bgLayer:addChild(oneBtn)
        table.insert(self.showBtnTb, oneBtn)

        local maxLb=GetTTFLabelWrap(getlocal("hero_retchTop"),20,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        maxLb:setAnchorPoint(ccp(0.5,0))
        maxLb:setPosition(oneItem:getContentSize().width/2,80)
        oneItem:addChild(maxLb,1)
    end
end

function heroUpgradeNewDialog:showCurrentExp()
    -- 当前拥有经验点
    -- 多语言修改lb长度CCSizeMake(360,0)
    local currentExp=heroVoApi:getExp() or 0
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    self.expLb = GetTTFLabel(getlocal("current_expPoint",{currentExp}),20)
    self.expLb:setAnchorPoint(ccp(0,0.5))
    self.expLb:setPosition(30,visibleSizeHeight-120)
    self.bgLayer:addChild(self.expLb)
end

function heroUpgradeNewDialog:refresh()
    self.heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)

    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    self:showBtns()
    self.expLb:setString(getlocal("current_expPoint",{heroVoApi:getExp() or 0}))

    self.parent:refreshUI(1)
end

function heroUpgradeNewDialog:upgradeSuccess()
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
    successSp:setScale(spScale*100/self.heroIcon:getContentSize().width)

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
end

function heroUpgradeNewDialog:dispose()
    self.parent:refreshUI(1)
    self.heroIcon = nil
    self.expLb = nil
    self.adTb = nil
    self=nil
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.pvr.ccz")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroUpgradeImages.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroUpgradeImages.pvr.ccz")
end




