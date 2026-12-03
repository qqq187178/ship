alienWeaponUpgradeTab1={}

function alienWeaponUpgradeTab1:new(wID)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil

    self.weaponID = wID
    
    self.strongLb = nil
    self.strongArrow = nil
    self.nextStrongLb = nil
    self.lvLb = nil
    self.lvArrow = nil
    self.nextLvLb = nil
    self.tv = nil

    self.updateBottomTb = nil
    
    self.expLb = nil
    self.expSp = nil
    self.rightStartX = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWar3.plist")
    return nc
end

function alienWeaponUpgradeTab1:init(layerNum,parent,topStartY, topHeight, rightStartX)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self.rightStartX = rightStartX

    local weaponVo = alienWeaponVoApi:getWeaponVoById(self.weaponID)
    if weaponVo then
        local startY = topStartY - topHeight/2

        -- 武器强度
        self.strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{alienWeaponVoApi:getWeaponStrong(self.weaponID)}),G_t11)
        self.strongLb:setAnchorPoint(ccp(0.5,0.5))
        self.strongLb:setPosition(ccp(rightStartX + self.strongLb:getContentSize().width/2, startY + 10+self.strongLb:getContentSize().height/2))
        self.bgLayer:addChild(self.strongLb,2)

        self.strongArrow = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
        self.strongArrow:setAnchorPoint(ccp(0,0.5))
        self.strongArrow:setPosition(ccp(self.strongLb:getPositionX() + self.strongLb:getContentSize().width/2+3,self.strongLb:getPositionY()))
        self.bgLayer:addChild(self.strongArrow,1)

        self.nextStrongLb = GetTTFLabel(alienWeaponVoApi:getWeaponStrong(self.weaponID,nil,true),G_t11)
        self.nextStrongLb:setAnchorPoint(ccp(0,0.5))
        self.nextStrongLb:setPosition(ccp(self.strongArrow:getPositionX() + self.strongArrow:getContentSize().width+3, self.strongLb:getPositionY()))
        self.bgLayer:addChild(self.nextStrongLb)

        startY =  startY - 40
        self.lvLb = GetTTFLabel(G_LV()..weaponVo.lv,G_t11)
        self.lvLb:setAnchorPoint(ccp(0,0.5))
        self.lvLb:setPosition(ccp(rightStartX,startY + 10 + self.lvLb:getContentSize().height/2))
        self.bgLayer:addChild(self.lvLb)


        self.lvArrow = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
        self.lvArrow:setAnchorPoint(ccp(0,0.5))
        self.lvArrow:setPosition(ccp(rightStartX + self.lvLb:getContentSize().width+3,self.lvLb:getPositionY()))
        self.bgLayer:addChild(self.lvArrow)

        self.nextLvLb = GetTTFLabel(G_LV()..(weaponVo.lv+1),G_t11)
        self.nextLvLb:setAnchorPoint(ccp(0,0.5))
        self.nextLvLb:setPosition(ccp(self.lvArrow:getPositionX() + self.lvArrow:getContentSize().width+3, self.lvLb:getPositionY()))
        self.bgLayer:addChild(self.nextLvLb)

        local maxLv,limitType,upLv,allExp,oneNeedExp=alienWeaponVoApi:canMaxUpLevel(self.weaponID)
        if upLv and upLv > 0 then
            self.strongArrow:setVisible(true)
            self.nextStrongLb:setVisible(true)
            
            self.lvArrow:setVisible(true)
            self.nextLvLb:setVisible(true)
        else
            self.strongArrow:setVisible(false)
            self.nextStrongLb:setVisible(false)
            
            self.lvArrow:setVisible(false)
            self.nextLvLb:setVisible(false)
        end


        self:showBottom(weaponVo)


        local function nilFunc(hd,fn,idx)
        end
        local attInfoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
        attInfoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, topStartY - topHeight - 260))
        attInfoLayer:ignoreAnchorPointForPosition(false)
        attInfoLayer:setTouchPriority(-(self.layerNum-1)*20-1)
        attInfoLayer:setAnchorPoint(ccp(0,0))
        attInfoLayer:setPosition(ccp(30,250))
        self.bgLayer:addChild(attInfoLayer)

        local attStartY = attInfoLayer:getContentSize().height
        local titleBg = LuaCCSprite:createWithSpriteFrameName("attribute_title.png",nilFunc)
        titleBg:setAnchorPoint(ccp(0.5,1))
        titleBg:setPosition(ccp((G_VisibleSizeWidth-60)/2,attStartY))
        attInfoLayer:addChild(titleBg)

        local titleLb=GetTTFLabel(getlocal("alienWeapon_addPro"),G_t11)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(attInfoLayer:getContentSize().width/2,attStartY-titleBg:getContentSize().height/2))
        attInfoLayer:addChild(titleLb)

        attStartY = attStartY-titleBg:getContentSize().height - 10

        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(attInfoLayer:getContentSize().width,attStartY),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setAnchorPoint(ccp(0,0))
        self.tv:setPosition(ccp(0,5))
        attInfoLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(120)
    end
    return self.bgLayer
end

function alienWeaponUpgradeTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local weaponAttUpCfg = alienWeaponVoApi:getWeaponAttUpCfgById(self.weaponID)
        if weaponAttUpCfg then
            return math.ceil(SizeOfTable(weaponAttUpCfg)/2)
        end
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgLayer:getContentSize().width-60,80)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width-60
        local cellHeight = 80
        local weaponAttUpCfg = alienWeaponVoApi:getWeaponAttUpCfgById(self.weaponID,true)
        if weaponAttUpCfg then
            local attIndex,attCfg
            for k=1,2 do
                attIndex = idx * 2 + k
                attCfg = weaponAttUpCfg[attIndex]
                if attCfg then
                    -- 描述文字
                    local detailStr = getlocal(attCfg[4])

                    -- 属性图标
                    local function iconClick()
                    end
                    local attackSp = LuaCCSprite:createWithSpriteFrameName(attCfg[3],iconClick)
                    local iconScale= 50/attackSp:getContentSize().width
                    attackSp:setAnchorPoint(ccp(0,0.5))
                    attackSp:setPosition(ccp(20 + (cellWidth - 40)/2 * (k-1),cellHeight/2))
                    attackSp:setScale(iconScale)
                    attackSp:setTouchPriority(-(self.layerNum-1)*20-4)
                    cell:addChild(attackSp)

                    -- 加成文字  GetTTFLabelWrap
                    local detailLb=GetTTFLabel(detailStr,G_t4)
                    detailLb:setAnchorPoint(ccp(0,0))
                    detailLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2+4))
                    cell:addChild(detailLb)

                    local addValue = alienWeaponVoApi:getAttValueByType(self.weaponID,attCfg[1])
                    local attLb
                    if attCfg[1] == "arp" or attCfg[1] == "armor" then 
                        attLb=GetTTFLabel("+"..addValue,G_t11)
                    else
                        attLb=GetTTFLabel("+"..(addValue * 100).."%",G_t11)
                    end
                    attLb:setAnchorPoint(ccp(0,1))
                    attLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2-4))
                    cell:addChild(attLb)

                    local nextAddValue = alienWeaponVoApi:getAttValueByTypeNextLv(self.weaponID,attCfg[1])
                    if nextAddValue  then
                        local startX = attLb:getPositionX() + attLb:getContentSize().width+3
                        local startY = attLb:getPositionY() - attLb:getContentSize().height/2
                        local aIcon = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
                        aIcon:setAnchorPoint(ccp(0,0.5))
                        aIcon:setPosition(ccp(startX,startY))
                        cell:addChild(aIcon)

                        startX = startX + aIcon:getContentSize().width + 3

                        local nextAttLb
                        if attCfg[1] == "arp" or attCfg[1] == "armor" then 
                            nextAttLb=GetTTFLabel("+"..nextAddValue,G_t13)
                        else
                            nextAttLb=GetTTFLabel("+"..(nextAddValue * 100).."%",G_t13)
                        end
                        nextAttLb:setAnchorPoint(ccp(0,0.5))
                        nextAttLb:setPosition(ccp(startX,startY))
                        cell:addChild(nextAttLb)
                        -- nextAttLb:setColor(G_ColorGreenLine)
                    end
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
        
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
             return 0
        else
             return 1
        end
    end
end


function alienWeaponUpgradeTab1:showBottom(weaponVo)
    if self.updateBottomTb then
       for k,v in pairs(self.updateBottomTb) do
          v:removeAllChildrenWithCleanup(true)  
          v:removeFromParentAndCleanup(true)
       end
    end
    local btnY = 30
    local lbW = self.bgLayer:getContentSize().width/2
    self.updateBottomTb = {}

    local currentExp=alienWeaponVoApi:getExp()
    local maxLv,limitType,upLv,allExp,oneNeedExp=alienWeaponVoApi:canMaxUpLevel(self.weaponID)
    if tonumber(weaponVo.lv)<tonumber(maxLv) then
        if upLv>1 then
            local function upgradeWeapon()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                    self:sureGotoUpgrade(1)
                end
            end
            local oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",upgradeWeapon,nil,getlocal("hero_upgrade_x",{1}),G_t8)
            oneItem:setAnchorPoint(ccp(0.5,0))
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW-150,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.updateBottomTb, oneBtn)

            local numLb=GetTTFLabel(oneNeedExp,G_t11)
            numLb:setAnchorPoint(ccp(1,0.5))
            numLb:setPosition(oneItem:getContentSize().width/2,oneItem:getContentSize().height+20)
            oneItem:addChild(numLb)

            local bookSp=CCSprite:createWithSpriteFrameName("alienWeapon_expIcon.png")--用到的图片在alienWeaponMainDialog.lua中加载
            bookSp:setScale(40/bookSp:getContentSize().width)
            bookSp:setAnchorPoint(ccp(0,0.5))
            bookSp:setPosition(numLb:getContentSize().width+10,numLb:getContentSize().height/2)
            numLb:addChild(bookSp)

            local function upgradeWeaponMax()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                    self:sureGotoUpgrade(upLv)
                end
            end
            local XItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",upgradeWeaponMax,nil,getlocal("hero_upgrade_x",{upLv}),G_t8)
            XItem:setAnchorPoint(ccp(0.5,0))
            local XBtn=CCMenu:createWithItem(XItem);
            XBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            XBtn:setPosition(ccp(lbW+150,btnY))
            self.bgLayer:addChild(XBtn)
            table.insert(self.updateBottomTb, XBtn)

            local numLb=GetTTFLabel(allExp,G_t11)
            numLb:setAnchorPoint(ccp(1,0.5))
            numLb:setPosition(XItem:getContentSize().width/2,XItem:getContentSize().height+20)
            XItem:addChild(numLb)

            local bookSp=CCSprite:createWithSpriteFrameName("alienWeapon_expIcon.png")
            bookSp:setScale(40/bookSp:getContentSize().width)
            bookSp:setAnchorPoint(ccp(0,0.5))
            bookSp:setPosition(numLb:getContentSize().width+10,numLb:getContentSize().height/2)
            numLb:addChild(bookSp)
        else
            local function upgradeWeapon()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                    if upLv == 1 then -- 可升级
                        self:sureGotoUpgrade(1)
                    else -- 不可升级，提示经验获得
                        local function onConfirm()
                            alienWeaponExploreVoApi:showAlienWeaponExploreDialog(true)
                            if self.parent then
                                self.parent:closeParent()
                            end
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_need_exp"),nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"))
                    end
                end
            end
            local oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",upgradeWeapon,nil,getlocal("hero_upgrade_x",{1}),G_t8)
            oneItem:setAnchorPoint(ccp(0.5,0))
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.updateBottomTb, oneBtn)

            

            local numLb=GetTTFLabel(oneNeedExp,G_t11)
            numLb:setAnchorPoint(ccp(1,0.5))
            numLb:setPosition(oneItem:getContentSize().width/2,oneItem:getContentSize().height+20)
            oneItem:addChild(numLb)

            if upLv == 0 then
                -- oneItem:setEnabled(false)
                numLb:setColor(G_ColorRed)
            end

            local expSp=CCSprite:createWithSpriteFrameName("alienWeapon_expIcon.png")
            expSp:setScale(40/expSp:getContentSize().width)
            expSp:setAnchorPoint(ccp(0,0.5))
            expSp:setPosition(numLb:getContentSize().width+10,numLb:getContentSize().height/2)
            numLb:addChild(expSp)
        end
    elseif limitType then
      -- 已经升到顶级
        local maxStr
        if limitType == 0 then
            maxStr = getlocal("alienWeapon_upgradeMaxLv")
            btnY = btnY + 60
        else
            local function upgradeWeapon()
            end
            local oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",upgradeWeapon,nil,getlocal("hero_upgrade_x",{1}),G_t8)
            oneItem:setAnchorPoint(ccp(0.5,0))
            local oneBtn=CCMenu:createWithItem(oneItem);
            oneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
            oneBtn:setPosition(ccp(lbW,btnY))
            self.bgLayer:addChild(oneBtn)
            table.insert(self.updateBottomTb, oneBtn)

            oneItem:setEnabled(false)

            btnY = btnY + oneItem:getContentSize().height + 10

            maxStr = getlocal("alienWeapon_upgradeMaxLv2")
        end
        local maxLb=GetTTFLabelWrap(maxStr,G_t11,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        maxLb:setAnchorPoint(ccp(0.5,0))
        maxLb:setPosition(lbW,btnY)
        self.bgLayer:addChild(maxLb,1)
        maxLb:setColor(G_ColorRed)
        table.insert(self.updateBottomTb, maxLb)
    end
    
    if self.expLb then
        self.expLb:setString(getlocal("resourceOwned").." "..currentExp)
        self.expSp:setPosition(ccp(self.expLb:getPositionX() + self.expLb:getContentSize().width/2 + 5,self.expLb:getPositionY()))
    else
        local expBg=CCSprite:createWithSpriteFrameName("localWar_status_bg.png")
        expBg:setAnchorPoint(ccp(0.5,0.5))
        expBg:setPosition(ccp(lbW,200))
        self.bgLayer:addChild(expBg)

        self.expLb = GetTTFLabel(getlocal("resourceOwned").." "..currentExp,G_t11)
        self.expLb:setAnchorPoint(ccp(0.5,0.5))
        self.expLb:setPosition(getCenterPoint(expBg))
        expBg:addChild(self.expLb)

        self.expSp=CCSprite:createWithSpriteFrameName("alienWeapon_expIcon.png")
        self.expSp:setScale(40/self.expSp:getContentSize().width)
        self.expSp:setAnchorPoint(ccp(0,0.5))
        self.expSp:setPosition(ccp(self.expLb:getPositionX() + self.expLb:getContentSize().width/2 + 5,self.expLb:getPositionY()))
        expBg:addChild(self.expSp)
    end
    
end



function alienWeaponUpgradeTab1:sureGotoUpgrade(addLv)
    local function playAction()
        local scaleTo=CCScaleTo:create(0.2,1.2)
        local scaleTo1=CCScaleTo:create(0.2,1)
        local function stopStrongAc()
            if self.strongLb then
                self.strongLb:setScale(1)
                self.strongLb:stopAllActions()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_upgrade_success"),30)
            end
        end
        local callFunc=CCCallFuncN:create(stopStrongAc)

        local acArr=CCArray:create()
        acArr:addObject(scaleTo)
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo)
        acArr:addObject(scaleTo1)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        self.strongLb:runAction(seq)

        if self.parent and self.parent.playIconParticle then
            self.parent:playIconParticle()
        end
    end
    alienWeaponVoApi:weaponUpgrade(self.weaponID,addLv,playAction)
end

function alienWeaponUpgradeTab1:refresh()
    if self then
        local weaponVo = alienWeaponVoApi:getWeaponVoById(self.weaponID)
        if weaponVo then
            self.strongLb:setString(getlocal("superEquip_infoStrong",{alienWeaponVoApi:getWeaponStrong(self.weaponID)}))
            self.strongLb:setPosition(ccp(self.rightStartX + self.strongLb:getContentSize().width/2, self.strongLb:getPositionY()))
            self.lvLb:setString(G_LV()..weaponVo.lv)
            self:showBottom(weaponVo)
            local maxLv,limitType,upLv,allExp,oneNeedExp=alienWeaponVoApi:canMaxUpLevel(self.weaponID)
            if upLv and upLv > 0 then
                self.strongArrow:setPosition(ccp(self.strongLb:getPositionX() + self.strongLb:getContentSize().width/2+3, self.strongLb:getPositionY()))
                self.nextStrongLb:setString(alienWeaponVoApi:getWeaponStrong(self.weaponID,nil,true))
                self.nextStrongLb:setPosition(ccp(self.strongArrow:getPositionX() + self.strongArrow:getContentSize().width+3, self.strongLb:getPositionY()))
                self.strongArrow:setVisible(true)
                self.nextStrongLb:setVisible(true)
                
                self.lvArrow:setPosition(ccp(self.lvLb:getPositionX() + self.lvLb:getContentSize().width+3, self.lvLb:getPositionY()))
                self.nextLvLb:setString(G_LV()..(weaponVo.lv+1))
                self.nextLvLb:setPosition(ccp(self.lvArrow:getPositionX() + self.lvArrow:getContentSize().width+3, self.lvLb:getPositionY()))
                self.lvArrow:setVisible(true)
                self.nextLvLb:setVisible(true)
            else
                self.strongArrow:setVisible(false)
                self.nextStrongLb:setVisible(false)
                
                self.lvArrow:setVisible(false)
                self.nextLvLb:setVisible(false)
            end
        end

        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function alienWeaponUpgradeTab1:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWar3.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/localWar/localWar3.pvr.ccz")
    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil
    self.weaponID = nil
    self.strongLb = nil
    self.strongArrow = nil
    self.nextStrongLb = nil
    self.lvLb = nil
    self.lvArrow = nil
    self.nextLvLb = nil
    self.tv = nil
    self.updateBottomTb = nil
    self.expLb = nil
    self.expSp = nil
    self.rightStartX = nil
end


