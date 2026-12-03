armorMatrixUpgradeSmallDialog=smallDialog:new()

function armorMatrixUpgradeSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function armorMatrixUpgradeSmallDialog:init(id,tankPos,layerNum,isShowBtn)

    self.layerNum=layerNum
    self.tankPos=tankPos
    self.id=id
    local mid,level=armorMatrixVoApi:getMidAndLevelById(id)
    local cfg=armorMatrixVoApi:getCfgByMid(mid)


    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=540,550
    -- if isShowBtn==true then
    --     bgWidth,bgHeight=550,450
    -- end
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    -- self:userHandler()

    local titleLb=GetTTFLabelWrap(getlocal("upgradeBuild"),22,CCSizeMake(bgWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(bgWidth/2,self.bgLayer:getContentSize().height-22))
    self.bgLayer:addChild(titleLb,1)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-10))
    self.bgLayer:addChild(self.closeBtn,2)

    local startH=self.bgSize.height-60
    local function touchIconFunc()
    end
    local iconSp=armorMatrixVoApi:getArmorMatrixIcon(mid,80,80,touchIconFunc,level)
    -- CCSprite:createWithSpriteFrameName("equipBg_blue.png")
    self.bgLayer:addChild(iconSp)
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(30,startH-60)
    self.iconSp=iconSp

    local nameStr=getlocal(cfg.name)
    local nameLb=GetTTFLabel(nameStr,22)
    nameLb:setAnchorPoint(ccp(0,0.5))
    iconSp:addChild(nameLb)
    nameLb:setPosition(120,iconSp:getContentSize().height/2+35)
    local color=armorMatrixVoApi:getColorByQuality(cfg.quality)
    nameLb:setColor(color)

    local attrStr,value=armorMatrixVoApi:getAttrAndValue(mid,level)
    local iconDesLb1=GetTTFLabel(attrStr,22)
    iconDesLb1:setAnchorPoint(ccp(0,0.5))
    iconDesLb1:setPosition(120,iconSp:getContentSize().height/2)
    iconSp:addChild(iconDesLb1)

    local valueLb=GetTTFLabel("+"..value.."%",22)
    valueLb:setAnchorPoint(ccp(0,0.5))
    valueLb:setPosition(ccp(iconDesLb1:getContentSize().width+10,iconDesLb1:getContentSize().height/2))
    iconDesLb1:addChild(valueLb,1)
    valueLb:setTag(10)
    self.iconDesLb1=iconDesLb1

    local iconDesLb2=GetTTFLabelWrap(getlocal("armorMatrix_deploy_des",{self.tankPos}),22,CCSizeMake(self.bgSize.width-220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    iconDesLb2:setAnchorPoint(ccp(0,0.5))
    iconDesLb2:setPosition(120,iconSp:getContentSize().height/2-35)
    iconSp:addChild(iconDesLb2)

    startH=startH-140

    local desBgH=120

    local desBgSp=G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2,startH), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.bgSize.width-40,desBgH+20), {anchorCcp=ccp(0.5,1)} )
    local mBkg2=G_addSp(desBgSp, ccp(G_getW(desBgSp)*0.5, G_getH(desBgSp)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("tactical_effect_lb"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    -- cfg
    local descStr=armorMatrixVoApi:getDescByMid(mid)
    local desLb=GetTTFLabelWrap(descStr,22,CCSizeMake(desBgSp:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    desLb:setAnchorPoint(ccp(0.5,0.5))
    desLb:setPosition(G_getW(desBgSp)*0.5, G_getH(desBgSp)*0.5-10)
    desBgSp:addChild(desLb)

    startH=startH-desBgH-10

    startH=startH

    local expBgH=110
    local function click(hd,fn,idx)
        
    end
    local expBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",CCRect(20, 20, 10, 10),click)
    expBgSp:setContentSize(CCSizeMake(self.bgSize.width-10,expBgH))
    expBgSp:ignoreAnchorPointForPosition(false)
    expBgSp:setAnchorPoint(ccp(0.5,0.5))
    expBgSp:setPosition(ccp(self.bgSize.width/2,startH-expBgH/2+10))
    self.bgLayer:addChild(expBgSp)
    expBgSp:setTouchPriority(-(layerNum-1)*20-2)
    expBgSp:setOpacity(0)
    self.expBgSp=expBgSp

    local armorMatrixInfo=armorMatrixVoApi:getArmorMatrixInfo()
    local sx=200
    local sy=G_getH(expBgSp)*0.5
    G_addLb(expBgSp, ccp(sx, sy), getlocal("armoorMatrix_has_exp"), G_getLS(20,18), {anchorCcp=ccp(1,0.5)})
    G_addSp(expBgSp, ccp(sx+10, sy), "armorMatrixExp.png", {anchorCcp=ccp(0, 0.5), scale=0.35})
    self.expLb=G_addLb(expBgSp, ccp(sx+50, sy), armorMatrixInfo.exp or 0, 20, {anchorCcp=ccp(0,0.5)})

    local function goAddExp()
       local function goBag()
            self:close()
            armorMatrixVoApi:showBagDialog(layerNum)
        end
        local function goRecruit()
            self:close()
            armorMatrixVoApi:showRecruitDialog(layerNum)
        end
        local function goElitePoint()
            self:close()
            armorMatrixVoApi:showElitePointDialog(layerNum)
        end
        local infoTb={
            {title=getlocal("armorMatrix_exp_way1"),des=getlocal("armorMatrix_exp_way1_des"),callback=goBag,picFalg=2},
            {title=getlocal("armorMatrix_exp_way2"),des=getlocal("armorMatrix_exp_way2_des"),callback=goRecruit,picFalg=1},
            {title=getlocal("armorMatrix_exp_way3"),des=getlocal("armorMatrix_exp_way3_des"),callback=goElitePoint,picFalg=1},
        }
        armorMatrixVoApi:showGetExpDialog(layerNum+1,getlocal("armorMatrix_get_exp_way"),infoTb,true)
    end
    local addSp = LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",goAddExp)
    addSp:setScale(1.3)
    addSp:setPosition(sx+180,sy)
    addSp:setTouchPriority(-(layerNum-1)*20-5)
    expBgSp:addChild(addSp)

    -- expBgH=60

    startH=startH-expBgH

    local lineSp3=CCSprite:createWithSpriteFrameName("newUI_line4.png")
    self.bgLayer:addChild(lineSp3)
    -- lineSp3:setAnchorPoint(ccp(0,0.5))
    lineSp3:setPosition(self.bgSize.width/2,startH+30)
    lineSp3:setScaleX((bgWidth-20)/lineSp3:getContentSize().width)

    
    local upgradeLevel,oneExp,totalExp=armorMatrixVoApi:canUpgradeMaxlevel(id)
    if not upgradeLevel then
        do return end
    end
    self.upgradeLevel=upgradeLevel
    self.oneExp=oneExp
    self.totalExp=totalExp

    -- hero_upgrade_x
    local menuPosY=60
    self.menuPosY=menuPosY
    menuItemTb={}
    local function upgradeFunc(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local oldNum=playerVoApi:getPlayerPower()

        local function refreshCalback()

            local newNum=playerVoApi:getPlayerPower()
            --G_showNumberChange(oldNum,newNum,true) -- 战斗力变化提示

            self.upgradeLevel,self.oneExp,self.totalExp=armorMatrixVoApi:canUpgradeMaxlevel(id)
            local mid,level=armorMatrixVoApi:getMidAndLevelById(id)

            local lb=tolua.cast(iconSp:getChildByTag(2001),"CCLabelTTF")
            if(lb)then
                lb:setString(getlocal("fightLevel",{level}))
            end
            local attrStr,value=armorMatrixVoApi:getAttrAndValue(mid,level)
            local valueLb=tolua.cast(self.iconDesLb1:getChildByTag(10),"CCLabelTTF")
            if valueLb then
                valueLb:setString("+"..value.."%")
            end
            

            self:refreshBtn()
            self:runUpgradeAc()

            -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("emblem_upgrade_success"),28)
           
        end
        local level=1
        if tag==1 then
            level=1
        else
            level=self.upgradeLevel
        end
        armorMatrixVoApi:armorUpgrade(id,level,refreshCalback)
    end
    local oneItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",upgradeFunc,1,getlocal("hero_upgrade_x",{1}),22)
    local oneMenu=CCMenu:createWithItem(oneItem)
    oneMenu:setTouchPriority(-(layerNum-1)*20-4)
    self.bgLayer:addChild(oneMenu,1)
    oneMenu:setPosition(self.bgSize.width/2,menuPosY)
    menuItemTb[1]=oneItem
    self.oneMenu=oneMenu

    local childH=oneItem:getContentSize().height+20
    local expIcon1=CCSprite:createWithSpriteFrameName("armorMatrixExp.png")
    oneItem:addChild(expIcon1)
    expIcon1:setPositionY(childH)
    expIcon1:setAnchorPoint(ccp(0.5,0.5))
    expIcon1:setTag(21)
    expIcon1:setScale(0.5)

    local iconLb1=GetTTFLabel(oneExp,G_t11)
    oneItem:addChild(iconLb1)
    iconLb1:setPositionY(childH)
    iconLb1:setAnchorPoint(ccp(0.5,0.5))
    iconLb1:setTag(22)
    self:setChildPosX(oneItem)


    if upgradeLevel==0 then
        oneItem:setEnabled(false)
    elseif upgradeLevel>1 then
        oneMenu:setPosition(self.bgSize.width/2-120,menuPosY)

        local xItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",upgradeFunc,2,getlocal("hero_upgrade_x",{upgradeLevel}),22,11)
        local xMenu=CCMenu:createWithItem(xItem)
        xMenu:setTouchPriority(-(layerNum-1)*20-4)
        self.bgLayer:addChild(xMenu,1)
        xMenu:setPosition(self.bgSize.width/2+120,menuPosY)
        menuItemTb[2]=xItem

        local expIcon2=CCSprite:createWithSpriteFrameName("armorMatrixExp.png")
        xItem:addChild(expIcon2)
        expIcon2:setPositionY(childH)
        expIcon2:setAnchorPoint(ccp(0.5,0.5))
        expIcon2:setTag(21)
        expIcon2:setScale(0.5)

        local iconLb2=GetTTFLabel(totalExp,G_t11)
        xItem:addChild(iconLb2)
        iconLb2:setPositionY(childH)
        iconLb2:setAnchorPoint(ccp(0.5,0.5))
        iconLb2:setTag(22)
        self:setChildPosX(xItem)
        self.xMenu=xMenu
    end
    self.menuItemTb=menuItemTb


    local function touchLuaSpr()
        -- if self.isTouch~=nil then
        --     PlayEffect(audioCfg.mouseClick)
        --     self:close()
        -- end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function armorMatrixUpgradeSmallDialog:refreshBtn()
    -- self.upgradeLevel,self.oneExp,self.totalExp
    local armorMatrixInfo=armorMatrixVoApi:getArmorMatrixInfo()
    self.expLb:setString(armorMatrixInfo.exp or 0)

    if not self.upgradeLevel then -- 满级处理
        local posY=self.oneMenu:getPositionY()
        -- self.bgSize.width/2
        self.oneMenu:removeFromParentAndCleanup(true)
        if self.xMenu then
            self.xMenu:removeFromParentAndCleanup(true)
        end
        local maxLb=GetTTFLabelWrap(getlocal("armorMatrix_upgrade_max"),G_t5,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        self.bgLayer:addChild(maxLb,2)
        maxLb:setPosition(self.bgSize.width/2,posY)
        -- maxLb:setColor(G_ColorYellowPro)
        return
    end
    if self.upgradeLevel<=1 then
        self.oneMenu:setPosition(self.bgSize.width/2,self.menuPosY)
        if self.upgradeLevel==0 then
            self.menuItemTb[1]:setEnabled(false)
        end
        if self.menuItemTb[2] then
            self.menuItemTb[2]:setEnabled(false)
            self.menuItemTb[2]:setVisible(false)
        end
    end
    if self.menuItemTb[1] then
        local costLb=tolua.cast(self.menuItemTb[1]:getChildByTag(22),"CCLabelTTF")
        if(costLb)then
            costLb:setString(self.oneExp)
        end
        self:setChildPosX(self.menuItemTb[1])
    end
    if self.menuItemTb[2] then
        local lb=tolua.cast(self.menuItemTb[2]:getChildByTag(11),"CCLabelTTF")
        if(lb)then
            lb:setString(getlocal("hero_upgrade_x",{self.upgradeLevel}))
        end
        local costLb=tolua.cast(self.menuItemTb[2]:getChildByTag(22),"CCLabelTTF")
        if(costLb)then
            costLb:setString(self.totalExp)
        end

        self:setChildPosX(self.menuItemTb[2])
    end
    
    
end

function armorMatrixUpgradeSmallDialog:runUpgradeAc()
    local iconSize=self.iconSp:getContentSize()
    local equipLine1 = CCParticleSystemQuad:create("public/hero/equipLine.plist")
    equipLine1:setPosition(ccp(iconSize.width/2,10))
    self.iconSp:addChild(equipLine1,3)
    local function removeLine1( ... )
        if equipLine1 then
            equipLine1:stopAllActions()
            equipLine1:removeFromParentAndCleanup(true)
            equipLine1=nil
            self.isPlaying=false
            if callback then
                callback()
            end
        end
    end
    local mvTo1=CCMoveTo:create(0.35,ccp(iconSize.width/2,100))
    local fc1= CCCallFunc:create(removeLine1)
    local carray1=CCArray:create()
    carray1:addObject(mvTo1)
    carray1:addObject(fc1)
    local seq1 = CCSequence:create(carray1)
    equipLine1:runAction(seq1)


    local equipStar1 = CCParticleSystemQuad:create("public/hero/equipStar.plist")
    equipStar1:setPosition(ccp(iconSize.width/2,10))
    self.iconSp:addChild(equipStar1,3)
    equipStar1:setAutoRemoveOnFinish(true) 

    local function removeLine2( ... )
        if equipStar1 then
            equipStar1:stopAllActions()
            equipStar1:removeFromParentAndCleanup(true)
            equipStar1=nil
            
        end
    end
    local mvTo2=CCMoveTo:create(0.5,ccp(iconSize.width/2,100))
    local fc2= CCCallFunc:create(removeLine2)
    local carray2=CCArray:create()
    carray2:addObject(mvTo2)
    carray2:addObject(fc2)
    local seq2 = CCSequence:create(carray2)
    equipStar1:runAction(seq2)

end

function armorMatrixUpgradeSmallDialog:setChildPosX(parent)
    local child1=parent:getChildByTag(21)
    local child2=parent:getChildByTag(22)
    local pwidth=parent:getContentSize().width/2
    local width1=child1:getContentSize().width*child1:getScaleX()
    local width2=child2:getContentSize().width*child2:getScaleX()
    child1:setPositionX(pwidth-width2/2)
    child2:setPositionX(pwidth+width1/2)
end

function armorMatrixUpgradeSmallDialog:dispose()
    self.upgradeLevel=nil
    self.oneExp=nil
    self.totalExp=nil
    self.menuItemTb=nil
end


