acSgshopTab2 ={}
function acSgshopTab2:new()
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
function acSgshopTab2:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self.version = acSgshopVoApi:getVersion()
    self.switchTab,self.showIdx =acSgshopVoApi:getSwitchTab()   --目前是假数据     需要根据后台返回告知几个开启，具体开启是什么
    self:initAllDialog()


    local fsize = 35
    local fontSize = 25
    local kqsize=30
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        fsize=25
        fontSize = 18
        kqsize=25
    end
    local timePosW =260
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        timePosW = 190
    end

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),fontSize)
    acLabel:setAnchorPoint(ccp(0,1))
    acLabel:setPosition(ccp(70,self.bgLayer:getContentSize().height-180))
    acLabel:setColor(G_ColorYellow)
    self.bgLayer:addChild(acLabel,2)

    local acVo = acSgshopVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,fontSize)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setPosition(ccp(acLabel:getPositionX()+acLabel:getContentSize().width, acLabel:getPositionY()))
    self.bgLayer:addChild(messageLabel)

    local function touch33(...)
        local td=smallDialog:new()
      -- local openTimeTb=acSgshopVoApi:getStEdTime( )
      -- local tabTitle_1 = "activity_sgshop_tab1_v"..self.version
      -- local tabTitle_2 = "activity_sgshop_tab2_v"..self.version
      local tabStr = nil 
      tabStr ={"\n",getlocal("ac_sgshop_tab2_info4"),"\n",getlocal("ac_sgshop_tab2_info3"),"\n",getlocal("ac_sgshop_tab2_info2"),"\n",getlocal("ac_sgshop_tab2_info1"),"\n"}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
      sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-15)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-25,acLabel:getPositionY()+30))
    self.bgLayer:addChild(menuDesc,55)

    return self.bgLayer
end

function acSgshopTab2:initOtherBuy(cell)
    local vo=acSgshopVoApi:getAcVo()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg =CCSprite:create("public/acSgshopBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    bkg:setAnchorPoint(ccp(0.5,0))
    -- bkg:setTouchPriority(-(self.layerNum-1)*20-3)
    bkg:setPosition(ccp(self.tvW*0.5,0))
    cell:addChild(bkg)

    local groupSelf = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
    groupSelf:setPosition(ccp(self.tvW*0.5,self.tvH))
    groupSelf:setAnchorPoint(ccp(0.5,1))
    cell:addChild(groupSelf)

    local groupStr = GetTTFLabel(getlocal("ac_sgshop_lab1"),28)
    groupStr:setAnchorPoint(ccp(0.5,0.5))
    groupStr:setPosition(ccp(groupSelf:getPositionX(),groupSelf:getPositionY()-25))
    cell:addChild(groupStr)

    local itemData=acSgshopVoApi:getMiaoShaItem()
    local item=FormatItem(itemData.r)[1]
    local iconSp = G_getItemIcon(item,90,true,self.layerNum+1)
    iconSp:setAnchorPoint(ccp(0,1))
    iconSp:setTouchPriority(-(self.layerNum-1)*20-9)
    iconSp:setPosition(ccp(20,groupSelf:getPositionY()-60))
    cell:addChild(iconSp)

    local numLb = GetTTFLabel("x"..item.num,25)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition(ccp(iconSp:getContentSize().width-10,10))
    iconSp:addChild(numLb)

    local nsize=22
    local btnSize=25
    if G_isLongLanguage() then
        nsize=16
        btnSize=16
    end
    local nameLb = GetTTFLabelWrap(item.name,nsize,CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width+5, iconSp:getPositionY()))
    cell:addChild(nameLb)
    
    local lastNumLb = GetTTFLabel(getlocal("activity_sgshop_lastNums",{vo.ln or 0}),20)
    lastNumLb:setAnchorPoint(ccp(0,0))
    lastNumLb:setPosition(ccp(iconSp:getPositionX()+10,iconSp:getPositionY()-iconSp:getContentSize().height-20))
    cell:addChild(lastNumLb)

    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- goldIcon:setScale(0.8)
    goldIcon:setAnchorPoint(ccp(0,1))
    goldIcon:setPosition(ccp(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-15))
    cell:addChild(goldIcon,1)

    local costStr = GetTTFLabel(itemData.p or "",nsize)
    costStr:setAnchorPoint(ccp(0,0.5))
    costStr:setPosition(ccp(goldIcon:getPositionX()+35,goldIcon:getPositionY()))
    cell:addChild(costStr,1)
    costStr:setColor(G_ColorRed)

    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
    rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
    rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
    rline:setAnchorPoint(ccp(0,0.5))
    cell:addChild(rline,1)

    local costStr2 = GetTTFLabel(itemData.g or "",nsize+2)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()-25))
    cell:addChild(costStr2)

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
            PlayEffect(audioCfg.mouseClick)
            
            local function buyHandler(fn,data)
                local ret,sData=base:checkServerData(data)

                if ret==true and sData.data.sgshop then
                    acSgshopVoApi:getAcVo():updateSpecialData(sData.data.sgshop)
                    acSgshopVoApi:getAcVo():updateSpecialData(sData.data)
                    if sData.data.sgshop.buyshop then
                         acSgshopVoApi:setbuyShopNums(sData.data.sgshop.buyshop)
                    end

                    local usedGems=acSgshopVoApi:getMiaoShaItem().g
                    local diffGems = playerVoApi:getGems()-usedGems
                    playerVoApi:setValue("gems",diffGems)

                    self:updateUI()
                    if sData.data.reward then
                        FormatItem2(sData.data.reward,true,true)
                    end
                end
            end

        socketHelper:sgshopPanicBuying( buyHandler,"buyquick",nil,nil,nil,nil,vo.msItemId)
        -- local smallD=smallDialog:new()
        -- smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyCall,getlocal("dialog_title_prompt"),getlocal("prop_buy_tip",{vo.buyCostNum,getlocal("ac_wsjkh_tab1_lb3")}),nil,self.layerNum+1)
        end
    end

    local btnBkg=CCSprite:createWithSpriteFrameName("acSgshop_btnBkg.png")
    btnBkg:setAnchorPoint(ccp(1,1))
    btnBkg:setPosition(self.tvW-7,iconSp:getPositionY()-12)
    cell:addChild(btnBkg)

    local buyBtn=GetButtonItem("acSgshop_bnt1.png","acSgshop_btn2.png","acSgshop_btn2.png",touch,nil,getlocal("ac_sgshop_lab3"),btnSize)
    buyBtn:setAnchorPoint(ccp(1,1))
    -- buyBtn:setScale(0.8)
    local buyMenu=CCMenu:createWithItem(buyBtn)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    buyMenu:setPosition(ccp(self.tvW-15,iconSp:getPositionY()-20))
    cell:addChild(buyMenu)
  
    local lastTime_min,lastTime_sec=acSgshopVoApi:getCountdown2()
    local lastTimeLb = GetTTFLabel(getlocal("ac_sgshop_lab2",{lastTime_min,lastTime_sec}),20)
    lastTimeLb:setAnchorPoint(ccp(1,1))
    lastTimeLb:setPosition(ccp(self.tvW-20,iconSp:getPositionY()-90))
    -- lastTimeLb:setColor(ccc3(75,226,125))
    cell:addChild(lastTimeLb)
    self.lastTimeLb=lastTimeLb

    if vo.msflag==0 then
        buyBtn:setEnabled(true)
    else
        buyBtn:setEnabled(false)
    end
end

function acSgshopTab2:eventHandler( handler,fn,idx,cel)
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


function acSgshopTab2:initAllDialog( )
    local function nilFun(hd,fn,idx)
    end
    local bigBg =LuaCCScale9Sprite:createWithSpriteFrameName("double11_bkg_tab2.png",CCRect(10,10,1,1),nilFun)
    bigBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, G_VisibleSizeHeight-280-235))
    bigBg:setAnchorPoint(ccp(0,0))
    bigBg:setPosition(ccp(30,30))
    self.bgLayer:addChild(bigBg)

    self.tvW=G_VisibleSizeWidth-80
    self.tvH=200
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-10)
    self.tv:setPosition(ccp(40,G_VisibleSizeHeight-220-self.tvH))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local maskBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
    maskBg2:setTouchPriority(-(self.layerNum-1)*20-20)
    local rect2=CCSizeMake(self.tvW,self.tvH)
    maskBg2:setContentSize(rect2)
    maskBg2:setOpacity(250)
    maskBg2:setAnchorPoint(ccp(0,0))
    maskBg2:setIsSallow(true) -- 点击事件透下去
    maskBg2:setPosition(ccp(40,G_VisibleSizeHeight-220-self.tvH))
    self.bgLayer:addChild(maskBg2,2)
    self.tvMask=maskBg2

    local maskLb = GetTTFLabel(getlocal("ac_sgshop_lab16"),26)
    maskLb:setAnchorPoint(ccp(0.5,0.5))
    maskLb:setPosition(ccp(maskBg2:getContentSize().width*0.5,maskBg2:getContentSize().height*0.5))
    maskLb:setColor(G_ColorRed)
    maskBg2:addChild(maskLb)

    -- local lineSp=CCSprite:createWithSpriteFrameName("acSgshop_line.png")
    -- lineSp:setAnchorPoint(ccp(0.5,0.5))
    -- lineSp:setPosition(G_VisibleSizeWidth*0.5,self.tv:getPositionY()-5)
    -- self.bgLayer:addChild(lineSp)

    for i=1,self.showIdx do
        local atDialog=acSgshopSellDialog:new(self)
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
    specialTb[3][1] ="sgshop"
    specialTb[3][2] =self.showIdx
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,nil,nil,specialTb)--iconStr = "sgshop_pic_"..k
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
function acSgshopTab2:tick( )
    if self.showIdx then
        for i=1,self.showIdx do
            if self.lList[i] then
                self.List[i]:tick()
            end
        end
    end
    local vo=acSgshopVoApi:getAcVo()
    if self.lastTimeLb then
        local min,sec,isIntime=acSgshopVoApi:getCountdown2()
        self.lastTimeLb:setString(getlocal("ac_sgshop_lab2",{min,sec}))

        if self.tv and self.tvMask then
            if isIntime==true then
                if self.tv:isVisible()==false then
                    self.tvMask:setVisible(false)
                    self.tvMask:setPosition(ccp(9999,G_VisibleSizeHeight-220-self.tvH))
                    self.tv:setVisible(true)
                end
            else
                if self.tv:isVisible()==true then
                    self.tvMask:setVisible(true)
                    self.tvMask:setPosition(ccp(40,G_VisibleSizeHeight-220-self.tvH))
                    self.tv:setVisible(false)
                end
            end
        end

        if tostring(min)=="59" and (tostring(sec)=="59" or tostring(sec)=="58") then
            local function getRawardCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.sgshop then
                        if sData.data.sgshop then
                            acSgshopVoApi:getAcVo():updateSpecialData(sData.data.sgshop)
                        end
                        if sData.data.sgshop.buyshop then
                             acSgshopVoApi:setbuyShopNums(sData.data.sgshop.buyshop)
                        end
                        self:updateUI()
                    end
                end
            end
            socketHelper:sgshopPanicBuying(getRawardCallback,"getbuyShop")
        end
    end
end

function acSgshopTab2:updateUI()
    if self.tv then
        local vo=acSgshopVoApi:getAcVo()
        self.tv:reloadData()
        local m,s,isIntime=acSgshopVoApi:getCountdown2()
        if isIntime==true then
            self.tvMask:setVisible(false)
            self.tvMask:setPosition(ccp(9999,G_VisibleSizeHeight-220-self.tvH))
            self.tv:setVisible(true)
        else
            self.tvMask:setVisible(true)
            self.tvMask:setPosition(ccp(40,G_VisibleSizeHeight-220-self.tvH))
            self.tv:setVisible(false)
        end
    end
end

function acSgshopTab2:dispose( )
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