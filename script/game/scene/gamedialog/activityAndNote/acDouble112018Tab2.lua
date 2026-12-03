acDouble112018Tab2 ={}
function acDouble112018Tab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.tv = nil
    self.showIdx =nil
    self.lList={}
    self.List={}
    self.switchTab={}
    self.upLayer=nil
    self.curSellTab={}
    self.pageFlagPosXTb={}
    self.curPageFlag=nil
    self.version =1
    return nc;

end
function acDouble112018Tab2:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self.version = acDouble112018VoApi:getVersion()
    self.switchTab,self.showIdx =acDouble112018VoApi:getSwitchTab()   --目前是假数据     需要根据后台返回告知几个开启，具体开启是什么
    self:initAllDialog()

    return self.bgLayer
end

function acDouble112018Tab2:initOtherBuy(cell)
    --todo 
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    -- local bkg=CCSprite:create("public/ac_double112018_bkg.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- bkg:setScaleX(self.tvW/bkg:getContentSize().width)
    -- bkg:setScaleY(self.tvH/bkg:getContentSize().height)
    -- bkg:setAnchorPoint(ccp(0,0))
    -- cell:addChild(bkg)

    local fsize = G_getLS(35,25)
    local fontSize = G_getLS(25,18)
    local kqsize=G_getLS(30,25)
    local timePosW = G_getLS(190,260)

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),fontSize)
    acLabel:setAnchorPoint(ccp(0,1))
    acLabel:setPosition(ccp(70,self.tvH-15))
    acLabel:setColor(ccc3(101,227,254))
    cell:addChild(acLabel,2)

    local acVo = acDouble112018VoApi:getAcVo()
    local timeStr=acDouble112018VoApi:getEndStr()
    local messageLabel=GetTTFLabel(timeStr,fontSize)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setColor(ccc3(101,227,254))
    messageLabel:setPosition(ccp(acLabel:getPositionX()+acLabel:getContentSize().width, acLabel:getPositionY()))
    cell:addChild(messageLabel)

    -- local acLabel2 = GetTTFLabel(getlocal("ac_double112018_lb1"),fontSize)
    -- acLabel2:setAnchorPoint(ccp(0,1))
    -- acLabel2:setPosition(ccp(70,self.tvH-35))
    -- acLabel2:setColor(ccc3(101,227,254))
    -- cell:addChild(acLabel2,2)

    -- local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    -- local messageLabel2=GetTTFLabel(timeStr,fontSize)
    -- messageLabel2:setAnchorPoint(ccp(0,1))
    -- messageLabel2:setColor(ccc3(101,227,254))
    -- messageLabel2:setPosition(ccp(acLabel2:getPositionX()+acLabel2:getContentSize().width, acLabel2:getPositionY()))
    -- cell:addChild(messageLabel2)

    local function touch33(...)
        local td=smallDialog:new()
      local tabStr = nil 
      tabStr ={"\n",getlocal("ac_double112018_tab2_info5"),"\n",getlocal("ac_double112018_tab2_info4"),"\n",getlocal("ac_double112018_tab2_info3"),"\n",getlocal("ac_double112018_tab2_info2"),"\n",getlocal("ac_double112018_tab2_info1"),"\n"}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
      sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-15)
    menuDesc:setPosition(self.tvW-5,self.tvH-5)
    cell:addChild(menuDesc,55)

    local fs2 = G_getLS(22,16)
    local leftSp=CCSprite:createWithSpriteFrameName("ac_double112018_bkg1.png")
    leftSp:setAnchorPoint(ccp(0,1))
    leftSp:setPosition(10,self.tvH-70)
    cell:addChild(leftSp)

    local leftLb = GetTTFLabel(getlocal("ac_double112018_lb2"),fs2)
    leftLb:setAnchorPoint(ccp(0.5,0.5))
    leftLb:setPosition(leftSp:getContentSize().width*0.5,leftSp:getContentSize().height-15)
    leftLb:setColor(ccc3(205,253,255))
    leftSp:addChild(leftLb,2)

    local leftLb2 = GetTTFLabel(acVo.aPoint,fontSize)
    leftLb2:setAnchorPoint(ccp(0.5,0.5))
    leftLb2:setPosition(leftSp:getContentSize().width*0.5+15,15)
    leftSp:addChild(leftLb2,2)

    local leftGoldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    leftGoldSp:setAnchorPoint(ccp(1,0.5))
    leftGoldSp:setPosition(leftLb2:getPositionX()-leftLb2:getContentSize().width*0.5,leftLb2:getPositionY())
    leftSp:addChild(leftGoldSp)

    local rightSp=CCSprite:createWithSpriteFrameName("ac_double112018_bkg1.png")
    rightSp:setAnchorPoint(ccp(1,1))
    rightSp:setPosition(self.tvW-10,self.tvH-70)
    cell:addChild(rightSp)

    local rightLb = GetTTFLabel(getlocal("ac_double112018_lb3"),fs2)
    rightLb:setAnchorPoint(ccp(0.5,0.5))
    rightLb:setPosition(rightSp:getContentSize().width*0.5,rightSp:getContentSize().height-15)
    rightLb:setColor(ccc3(205,253,255))
    rightSp:addChild(rightLb,2)

    local rightLb2 = GetTTFLabel(acVo.ugm1,fontSize)
    rightLb2:setAnchorPoint(ccp(0.5,0.5))
    rightLb2:setPosition(rightSp:getContentSize().width*0.5+15,15)
    rightSp:addChild(rightLb2,2)

    local rightGoldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    rightGoldSp:setAnchorPoint(ccp(1,0.5))
    rightGoldSp:setPosition(rightLb2:getPositionX()-rightLb2:getContentSize().width*0.5,rightLb2:getPositionY())
    rightSp:addChild(rightGoldSp)


    local descBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    descBkg:setContentSize(CCSizeMake(self.tvW-20,35))
    descBkg:setAnchorPoint(ccp(0.5,0.5))
    descBkg:setPosition(self.tvW*0.5,120)
    descBkg:setOpacity(100)
    cell:addChild(descBkg)

    local descLb = GetTTFLabelWrap(getlocal("ac_double112018_lb6"),fs2,CCSizeMake(self.tvW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(descBkg:getPositionX(),descBkg:getPositionY())
    descLb:setColor(ccc3(112,150,163))
    cell:addChild(descLb)
    ------

    local proW=458
    local zuanTb=acVo.rebateStep
    local biTb=acVo.rebateRate
    AddProgramTimer(cell, ccp(self.tvW*0.5+56, 60), 401, 402, "", "ac_double112018_proBkg.png", "ac_double112018_pro.png", 403)
    local timerSprite = tolua.cast(cell:getChildByTag(401), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(402), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(cell:getChildByTag(403), "CCProgressTimer")

    local maxN=zuanTb[#zuanTb]*1.2
    local curPro=acVo.aPoint/maxN
    timerSprite:setPercentage(curPro*100)

    local curB=0
    for k,v in pairs(zuanTb) do
        if acVo.aPoint>=v then
            curB=math.floor(biTb[k]*acVo.ugm1)
        end

        local sx=proW*(v/maxN)
        local plb_up = GetTTFLabel(getlocal("ac_double112018_lb4",{biTb[k]*100}),fs2)
        plb_up:setAnchorPoint(ccp(0.5,0))
        plb_up:setPosition(sx,10)
        timerSpriteBg:addChild(plb_up)

        local plb_down = GetTTFLabel(v,22)
        plb_down:setAnchorPoint(ccp(0.5,1))
        plb_down:setPosition(sx,-20)
        timerSpriteBg:addChild(plb_down)

        local sp_down=CCSprite:createWithSpriteFrameName("ac_germancard_a1.png")
        sp_down:setAnchorPoint(ccp(0.5,1))
        sp_down:setScaleY(-1)
        sp_down:setPosition(sx,plb_down:getPositionY()-5)
        timerSpriteBg:addChild(sp_down)
    end

    local curLb = GetTTFLabelWrap(getlocal("ac_double112018_lb5",{curB}),fs2,CCSizeMake(90,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    curLb:setAnchorPoint(ccp(0,0.5))
    curLb:setPosition(5,50)
    curLb:setColor(ccc3(75,226,125))
    cell:addChild(curLb)
end

function acDouble112018Tab2:eventHandler( handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvW, self.tvH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        self:initOtherBuy(cell)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end


function acDouble112018Tab2:initAllDialog( )
    local function nilFun(hd,fn,idx)
    end
    local bigBg =LuaCCScale9Sprite:createWithSpriteFrameName("double11_bkg_tab2.png",CCRect(10,10,1,1),nilFun)
    bigBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, G_VisibleSizeHeight-280-235))
    bigBg:setAnchorPoint(ccp(0,0))
    bigBg:setPosition(ccp(30,30))
    self.bgLayer:addChild(bigBg)

    self.tvW=G_VisibleSizeWidth-60
    self.tvH=265
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-10)
    self.tv:setPosition(ccp(30,G_VisibleSizeHeight-160-self.tvH))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    for i=1,self.showIdx do
        local atDialog=acDouble112018SellDialog:new(self)
        local layer=atDialog:init(self.layerNum,i,1)
        self.bgLayer:addChild(layer,1)

        layer:setPosition(ccp(0,0))

        self.lList[i]=layer
        self.List[i]=atDialog
    end

    require "luascript/script/componet/pageDialog"
    self.upLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=false
    local function onPage(topage)
        self.curSellTab=self.List[topage]
    end
    local posY = G_VisibleSizeHeight*0.4
    local leftBtnPos=ccp(40,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-40,posY)
    local specialTb = {}
    specialTb[1] =true
    specialTb[2] =2
    specialTb[3] ={}
    specialTb[3][1] ="double112018"
    specialTb[3][2] =self.showIdx
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,nil,nil,specialTb)--iconStr = "Double112018_pic_"..k
    self.curSellTab=self.List[1]

    local maskSpHeight=self.bgLayer:getContentSize().height-133
    for k=1,3 do
        local leftMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
        leftMaskSp:setAnchorPoint(ccp(0,0))
        leftMaskSp:setPosition(0,38)
        leftMaskSp:setScaleY(maskSpHeight/leftMaskSp:getContentSize().height)
        self.bgLayer:addChild(leftMaskSp,6)

        local rightMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
        rightMaskSp:setFlipX(true)
        rightMaskSp:setAnchorPoint(ccp(0,0))
        rightMaskSp:setPosition(self.bgLayer:getContentSize().width-rightMaskSp:getContentSize().width,38)
        rightMaskSp:setScaleY(maskSpHeight/rightMaskSp:getContentSize().height)
        self.bgLayer:addChild(rightMaskSp,6)
    end
end
function acDouble112018Tab2:tick( )
    if self.showIdx then
        for i=1,self.showIdx do
            if self.lList[i] then
                self.List[i]:tick()
            end
        end
    end
    if acDouble112018VoApi.needUpdate then
        self:updateUI()
        acDouble112018VoApi.needUpdate=false
        print("double112018 update.......")
    end
end

function acDouble112018Tab2:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

function acDouble112018Tab2:dispose( )
    self.bgLayer=nil
    self.layerNum=nil
    self.tv = nil
    self.showIdx =nil
    self.lList={}
    self.List={}
    self.switchTab={}
    self.upLayer=nil
    self.curSellTab={}
    self.pageFlagPosXTb={}
    self.curPageFlag=nil
    self.version =nil
end