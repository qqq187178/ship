acArmorshopTab1 ={}
function acArmorshopTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    G_addFlickerPlist()

    return nc;

end

function acArmorshopTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acArmorshopTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/acArmorshop.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setScaleY((G_VisibleSizeHeight-160-35)/bg:getContentSize().height)
    bg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160)
    bg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(bg)

    self.addH=-20
    if G_isIphone5()==false then
        self.addH=40
    end
    self:initTitle()
    self:initMid1()
    self:initMid2()

    self:updateUI()
end

function acArmorshopTab1:initTitle()
    local addY=0
    if G_isIphone5()==false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-170))
    self.bgLayer:addChild(backSprie,2)
    backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acArmorshopVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(ccc3(243,209,92))
    end

    -- local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_Armorshop_desc"),25,kCCTextAlignmentLeft)
    -- llb:setColor(ccc3(254,246,206))
    -- desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    -- desLabel:setMaxDisToBottomOrTop(70)
    -- desLabel:setAnchorPoint(ccp(0,0))
    -- desLabel:setPosition(ccp(10, 5))
    -- backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_armorshop_tab1_info3"),"\n",getlocal("ac_armorshop_tab1_info2"),"\n",getlocal("ac_armorshop_tab1_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acArmorshopTab1:initMid1()
    local vo=acArmorshopVoApi:getAcVo()
    local sy=G_VisibleSizeHeight-280+self.addH
    local backSprie =LuaCCSprite:createWithSpriteFrameName("acArmorshop_bkg1.png",function()end)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5, sy))
    self.backSprie=backSprie
    self.bgLayer:addChild(backSprie)

    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height

    local lab1 = CCLabelTTF:create(getlocal("ac_armorshop_lab1"),"Helvetica-Bold",20)
    lab1:setAnchorPoint(ccp(0.5,1))
    lab1:setColor(ccc3(174,255,0))
    lab1:setPosition(ccp(bkgW*0.5, bkgH-10))
    backSprie:addChild(lab1)

    local moneySp = CCSprite:createWithSpriteFrameName("acArmorshop_img.png");
    moneySp:setAnchorPoint(ccp(0.5,1));
    moneySp:setPosition(bkgW*0.5,lab1:getPositionY()-lab1:getContentSize().height-30)
    backSprie:addChild(moneySp)

    local astr1=getlocal("ac_armorshop_lab2")
    local astr2=getlocal("ac_armorshop_lab9")
    if G_getCurChoseLanguage()=="ar" then
        astr1=getlocal("ac_armorshop_lab9")
        astr2=getlocal("ac_armorshop_lab2")
    end

    local lab2 = GetTTFLabel(astr1,18)
    lab2:setAnchorPoint(ccp(0,0.5))
    lab2:setColor(ccc3(255,185,19))
    backSprie:addChild(lab2)
    self.lab2=lab2

    local lab21 = GetTTFLabel(getlocal("ac_armorshop_lab10",{vo.backRate*100}),18)
    lab21:setAnchorPoint(ccp(0,0.5))
    lab21:setColor(ccc3(140,221,255))
    backSprie:addChild(lab21)

    local lab22 = GetTTFLabel(astr2,18)
    lab22:setAnchorPoint(ccp(0,0.5))
    lab22:setColor(ccc3(255,185,19))
    backSprie:addChild(lab22)

    local totalW=lab2:getContentSize().width+lab21:getContentSize().width+lab22:getContentSize().width
    local lbSx=(bkgW-totalW)*0.5
    local lbSy=moneySp:getPositionY()-moneySp:getContentSize().height-30
    lab2:setPosition(ccp(lbSx,lbSy))
    lab21:setPosition(ccp(lab2:getPositionX()+lab2:getContentSize().width,lbSy))
    lab22:setPosition(ccp(lab21:getPositionX()+lab21:getContentSize().width,lbSy))

    local size3=28
    if G_isLongLanguage() then
        size3=22
    end
    local totalW=0

    local astr3=getlocal("ac_armorshop_lab3")
    local astr4=getlocal("ac_armorshop_lab4")
    if G_getCurChoseLanguage()=="ar" then
        astr3=getlocal("ac_armorshop_lab4")
        astr4=getlocal("ac_armorshop_lab3")
    end

    local lab3 = GetTTFLabel(astr3,size3)
    lab3:setAnchorPoint(ccp(0,0.5))
    lab3:setColor(ccc3(140,221,255))
    backSprie:addChild(lab3)
    self.lab3=lab3

    local lab4 = GetBMLabel(vo.dk,G_GoldFontSrc2,size3-2)
    lab4:setAnchorPoint(ccp(0,0.5))
    backSprie:addChild(lab4)
    self.lab4=lab4

    local lab5 = GetTTFLabel(astr4,size3)
    lab5:setAnchorPoint(ccp(0,0.5))
    lab5:setColor(ccc3(140,221,255))
    backSprie:addChild(lab5)
    self.lab5=lab5

    local totalW=lab3:getContentSize().width+lab4:getContentSize().width+lab5:getContentSize().width
    local lbSx=(bkgW-totalW)*0.5
    local lbSy=lab2:getPositionY()-lab2:getContentSize().height-30
    lab3:setPosition(ccp(lbSx,lbSy))
    lab4:setPosition(ccp(lab3:getPositionX()+lab3:getContentSize().width,lbSy))
    lab5:setPosition(ccp(lab4:getPositionX()+lab4:getContentSize().width,lbSy))
end

function acArmorshopTab1:initMid2()
    local vo=acArmorshopVoApi:getAcVo()
    local sy=G_VisibleSizeHeight-600+self.addH*2
    local backSprie =LuaCCSprite:createWithSpriteFrameName("acArmorshop_bkg2.png",function()end)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5, sy))
    self.bgLayer:addChild(backSprie)

    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height

    local lab1 = GetTTFLabel(getlocal("ac_armorshop_lab5"),20)
    lab1:setAnchorPoint(ccp(0,1))
    lab1:setColor(ccc3(243,209,92))
    backSprie:addChild(lab1)

    local lab11 = GetTTFLabel(getlocal("ac_armorshop_lab11",{vo.rechargeNum}),20)
    lab11:setAnchorPoint(ccp(0,1))
    lab11:setColor(ccc3(36,255,0))
    backSprie:addChild(lab11)

    local totalW=lab1:getContentSize().width+lab11:getContentSize().width
    local lbSx=(bkgW-totalW)*0.5
    local lbSY=bkgH-30
    lab1:setPosition(ccp(lbSx,lbSY))
    lab11:setPosition(ccp(lab1:getPositionX()+lab1:getContentSize().width,lbSY))

    local lab2 = GetTTFLabel(getlocal("ac_armorshop_lab6"),25)
    lab2:setAnchorPoint(ccp(0,0.5))
    lab2:setColor(ccc3(243,209,92))
    backSprie:addChild(lab2)

    local lab22 = GetTTFLabel(getlocal("ac_armorshop_lab12",{vo.discountRate*10}),25)
    lab22:setAnchorPoint(ccp(0,0.5))
    backSprie:addChild(lab22)

    local lab23 = GetTTFLabel(getlocal("ac_armorshop_lab13"),25)
    lab23:setAnchorPoint(ccp(0,0.5))
    lab23:setColor(ccc3(243,209,92))
    backSprie:addChild(lab23)

    local totalW=lab2:getContentSize().width+lab22:getContentSize().width+lab23:getContentSize().width
    local lbSx=(bkgW-totalW)*0.5
    local lbSy=lab1:getPositionY()-lab1:getContentSize().height-30
    lab2:setPosition(ccp(lbSx,lbSy))
    lab22:setPosition(ccp(lab2:getPositionX()+lab2:getContentSize().width,lbSy))
    lab23:setPosition(ccp(lab22:getPositionX()+lab22:getContentSize().width,lbSy))

    if G_getCurChoseLanguage()=="ar" then
        lab22:setPosition(ccp(lbSx,lbSy))
        lab23:setPosition(ccp(lab22:getPositionX()+lab22:getContentSize().width,lbSy))
        lab2:setPosition(ccp(lab23:getPositionX()+lab23:getContentSize().width,lbSy))
    end

    local gemSp =LuaCCSprite:createWithSpriteFrameName("acArmorshop_gem.png",function()end)
    gemSp:setAnchorPoint(ccp(0,0.5))
    gemSp:setScale(0.8)
    gemSp:setPosition(ccp(20, lab1:getPositionY()-lab1:getContentSize().height-80))
    backSprie:addChild(gemSp)

    local posY=bkgH
    local curNum=vo.gem%vo.rechargeNum
    local per=curNum/vo.rechargeNum*100
    local percentStr=curNum.."/"..vo.rechargeNum
    AddProgramTimer(backSprie,ccp(bkgW*0.5,lab1:getPositionY()-lab1:getContentSize().height-80),11,12,percentStr,"acArmorshop_pro2.png","acArmorshop_pro1.png",13,1,1)
    local timerSpriteLv=backSprie:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    self.proSp=timerSpriteLv
    self.prolb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    local timerSpriteBg=backSprie:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

    local sizef=28
    if G_isLongLanguage() then
        sizef=20
    end

    local astr1=getlocal("ac_armorshop_lab7",{vo.zk,3})
    local astr2=getlocal("ac_armorshop_lab12",{vo.discountRate*10})
    local astr3=getlocal("ac_armorshop_lab13")
    if G_getCurChoseLanguage()=="ar" then
        astr1="3/"..tostring(vo.zk)
        astr2=getlocal("ac_armorshop_lab12",{vo.discountRate*10})
        astr3=getlocal("ac_armorshop_lab13")
    end

    local lab3 = GetTTFLabel(astr1,sizef)
    lab3:setAnchorPoint(ccp(0,0.5))
    backSprie:addChild(lab3)

    local lab31 = GetTTFLabel(astr2,sizef+10)
    lab31:setAnchorPoint(ccp(0,0.5))
    backSprie:addChild(lab31)

    local lab32 = GetTTFLabel(astr3,sizef)
    lab32:setAnchorPoint(ccp(0,0.5))
    backSprie:addChild(lab32)

    self.lb=lab3
    self.lb2=lab31

    local totalW=lab3:getContentSize().width+lab31:getContentSize().width+lab32:getContentSize().width
    local lbSx=(bkgW-totalW)*0.5
    local lbSy=lab2:getPositionY()-lab2:getContentSize().height-110
    lab3:setPosition(ccp(lbSx,lbSy))
    lab31:setPosition(ccp(lab3:getPositionX()+lab3:getContentSize().width,lbSy))
    lab32:setPosition(ccp(lab31:getPositionX()+lab31:getContentSize().width,lbSy))

    if G_getCurChoseLanguage()=="ar" then
        local lab33 = GetTTFLabel(getlocal("ac_armorshop_lab7"),sizef)
        lab33:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(lab33)
        lab33:setPosition(ccp(lab32:getPositionX()+lab33:getContentSize().width,lbSy))
    end

    local lab4 = GetTTFLabelWrap(getlocal("ac_armorshop_lab8"),20,CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lab4:setAnchorPoint(ccp(0.5,0.5))
    lab4:setColor(ccc3(77,192,255))
    lab4:setPosition(ccp(G_VisibleSizeWidth*0.5,backSprie:getPositionY()-backSprie:getContentSize().height-35))
    self.bgLayer:addChild(lab4)

    local function goCharge()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    local goChargeBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge.png",goCharge,nil,getlocal("ac_anniversary2_btn_gocharge"),28,11)
    goChargeBtn:setAnchorPoint(ccp(0.5,0))
    local goChargeMenu=CCMenu:createWithItem(goChargeBtn)
    goChargeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    goChargeMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,55))
    self.bgLayer:addChild(goChargeMenu)
end

function acArmorshopTab1:updateUI()
    local vo = acArmorshopVoApi:getAcVo()
    local acVo = acArmorshopVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            if self.prolb then
                local curNum=vo.gem%vo.rechargeNum
                local per=curNum/vo.rechargeNum*100
                local percentStr=curNum.."/"..vo.rechargeNum
                self.prolb:setString(percentStr)
                self.proSp:setPercentage(per)
                self.lb:setString(getlocal("ac_armorshop_lab7",{vo.zk,3}))
                self.lb2:setString(getlocal("ac_armorshop_lab12",{vo.discountRate*10}))
                if G_getCurChoseLanguage()=="ar" then
                    self.lb:setString("3/"..tostring(vo.zk))
                end
                
                self.lab4:setString(vo.dk)
                local bkgW=self.backSprie:getContentSize().width
                local bkgH=self.backSprie:getContentSize().height
                local totalW=self.lab3:getContentSize().width+self.lab4:getContentSize().width+self.lab5:getContentSize().width
                local lbSx=(bkgW-totalW)*0.5
                local lbSy=self.lab2:getPositionY()-self.lab2:getContentSize().height-30
                self.lab3:setPosition(ccp(lbSx,lbSy))
                self.lab4:setPosition(ccp(self.lab3:getPositionX()+self.lab3:getContentSize().width,lbSy))
                self.lab5:setPosition(ccp(self.lab4:getPositionX()+self.lab4:getContentSize().width,lbSy))
            end
        end
    end
end

function acArmorshopTab1:dispose()
    G_removeFlickerPlist()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
