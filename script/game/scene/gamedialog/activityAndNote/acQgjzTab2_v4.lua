acQgjzTab2_v4=commonDialog:new()

function acQgjzTab2_v4:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acQgjzTab2_v4:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acQgjzTab2_v4:initTableView()
    local vo=acQgjzVoApi:getAcVo()

    local titleW=596
    local titleH=353
    local bgStr = "ac_qgjzBkg_v"..vo.appear..".jpg"
    if vo.appear == 5 then
        bgStr = "ac_qgjzBkg_v4.jpg"
    end
    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgStr,CCRect(320,380,1,1),function () end)
    bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight-155 - 25))
    bottomBg:ignoreAnchorPointForPosition(false)
    bottomBg:setAnchorPoint(CCPointMake(0.5,1))
    bottomBg:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight-155)
    self.bgLayer:addChild(bottomBg, 1)

    local backSprie = LuaCCSprite:createWithSpriteFrameName(bgStr,function () end)
    local timeX = titleW*0.5 + 142
    local timeY = titleH + 10
    backSprie:setOpacity(0)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-155))
    self.bgLayer:addChild(backSprie, 2)

    local iBtnStr1, iBtnStr2 = "yellow_info_btn.png","yellow_info_btnDown.png" -- i 的按钮图标
    local iBtnX, iBtnY = titleW - 15, titleH + 20

    -- 时间和描述下面的背景板
    local descBg = CCSprite:createWithSpriteFrameName("ac_qgjz_topDescBg_v4.png")
    descBg:setAnchorPoint(ccp(1, 1))
    descBg:setPosition(backSprie:getContentSize().width - 20, backSprie:getContentSize().height - 10)
    backSprie:addChild(descBg, 1)
    local devideLine = CCSprite:createWithSpriteFrameName("ac_qgjz_topLine_v4.png")
    devideLine:setAnchorPoint(ccp(1, 1))
    devideLine:setPosition(descBg:getContentSize().width - 9, descBg:getContentSize().height - 60)
    descBg:addChild(devideLine, 1)

    local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLb=GetTTFLabel(timeStr,22)
    timeLb:setAnchorPoint(ccp(0.5,1))
    timeLb:setPosition(timeX, timeY)
    timeLb:setColor(ccc3(250, 235, 242))
    backSprie:addChild(timeLb,3)

    local desStr = getlocal("ac_qgjz_tab2_desc_v"..vo.appear,{vo.announceNum})
    local desW,desX = 260,315
    local descY,descH = titleH - 150, 120

    local desLabel,lbss = G_LabelTableView(CCSizeMake(desW,descH),desStr,22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0.5))
    desLabel:setPosition(ccp(desX, descY))
    backSprie:addChild(desLabel,5)
    lbss:setColor(ccc3(202, 119, 165))

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_qgjz_tab2_info4"),"\n",getlocal("ac_qgjz_tab2_info3",vo.scoreGet),"\n",getlocal("ac_qgjz_tab2_info2"),"\n",getlocal("ac_qgjz_tab2_info1")}
        if vo and vo.appear and vo.appear>1 then
            tabStr={"\n",getlocal("ac_qgjz_tab2_info4_v"..vo.appear),"\n",getlocal("ac_qgjz_tab2_info3_v"..vo.appear,vo.scoreGet),"\n",getlocal("ac_qgjz_tab2_info2"),"\n",getlocal("ac_qgjz_tab2_info1_v"..vo.appear)}
        end
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem(iBtnStr1, iBtnStr2, iBtnStr2,touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(iBtnX, iBtnY))
    backSprie:addChild(menuDesc,5) 

    self.tvH=G_VisibleSizeHeight-370-G_is5x(0,16)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600,G_VisibleSizeHeight-365-35),nil)
    self.tv:setPosition(20, 25)
    self.bgLayer:addChild(self.tv, 3)

    self:updateUI()
end

function acQgjzTab2_v4:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(600,self.tvH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:initTwo(cell)
    self:initPro(cell)
    self:initBottom(cell)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acQgjzTab2_v4:initTwo(cell)
    local vo=acQgjzVoApi:getAcVo()
    local leftBg = CCSprite:createWithSpriteFrameName("ac_qgjz_cellBgTop_v4.png")
    leftBg:setAnchorPoint(ccp(0, 1))
    leftBg:setPosition(5, self.tvH-G_is5x(40,10))
    cell:addChild(leftBg)
    local bgW=leftBg:getContentSize().width
    local bgH=leftBg:getContentSize().height
    
    local leftTitleLb = GetTTFLabel(getlocal("ac_qgjz_lb1", {vo.rose}), 20)
    leftTitleLb:setAnchorPoint(ccp(0.5,0.5))
    leftTitleLb:setPosition(bgW/2,bgH-20)
    leftTitleLb:setColor(ccc3(248, 237, 243))
    leftBg:addChild(leftTitleLb)
    
    local goldStr = "ac_qgjz_flower_v"..vo.appear..".png"
    if vo.appear == 5 then
        goldStr = "ac_qgjz_flower_v4.png"
    end

    local leftGoldSp = CCSprite:createWithSpriteFrameName(goldStr)
    leftGoldSp:setAnchorPoint(ccp(1, 0.5))
    leftGoldSp:setPosition(leftTitleLb:getPositionX()-leftTitleLb:getContentSize().width/2 - 5,leftTitleLb:getPositionY())
    leftGoldSp:setScale(0.8)
    leftBg:addChild(leftGoldSp)

    local leftLb1 = GetTTFLabel(getlocal("ac_qgjz_lb2"), 20)
    leftLb1:setAnchorPoint(ccp(0.5,1))
    leftLb1:setPosition(bgW*0.5,bgH-40)
    leftLb1:setColor(ccc3(152, 150, 151))
    leftBg:addChild(leftLb1)
    -- leftLb1:setColor(ccc3(211,211,211))

    local giverd1=vo.giverd[1]
    local function quickFun1(a,b,tag)
        self:showSendPanel_quick(giverd1[2],giverd1[1])
    end

    if giverd1 then
        local leftNameLb1 = GetTTFLabel(getlocal("ac_qgjz_lb8",{giverd1[2],giverd1[4]}), 18)
        leftNameLb1:setAnchorPoint(ccp(0,0.5))
        leftNameLb1:setPosition(15,bgH-80)
        leftBg:addChild(leftNameLb1)

        local leftNameLb11 = GetTTFLabel(getlocal("ac_qgjz_lb6"), 18)
        leftNameLb11:setAnchorPoint(ccp(1,0.5))
        leftNameLb11:setPosition(260,leftNameLb1:getPositionY()-20)
        leftNameLb11:setColor(ccc3(235, 151, 72))
        leftBg:addChild(leftNameLb11)

        local leftBtn1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),quickFun1)
        leftBtn1:setTouchPriority(-(self.layerNum-1)*20-2)
        leftBtn1:setContentSize(CCSizeMake(leftNameLb11:getContentSize().width,leftNameLb11:getContentSize().height))
        leftBtn1:setOpacity(0)
        leftBtn1:setTag(1)
        leftBtn1:setAnchorPoint(ccp(1,0.5))
        leftBtn1:setPosition(leftNameLb11:getPositionX(),leftNameLb11:getPositionY())
        leftBg:addChild(leftBtn1)
    end

    local giverd2=vo.giverd[2]
    local function quickFun2(a,b,tag)
        self:showSendPanel_quick(giverd2[2],giverd2[1])
    end
    if giverd2 then
        local leftNameLb2 = GetTTFLabel(getlocal("ac_qgjz_lb8",{giverd2[2],giverd2[4]}), 18)
        leftNameLb2:setAnchorPoint(ccp(0,0.5))
        leftNameLb2:setPosition(15,bgH-120)
        leftBg:addChild(leftNameLb2)

        local leftNameLb22 = GetTTFLabel(getlocal("ac_qgjz_lb6"), 18)
        leftNameLb22:setAnchorPoint(ccp(1,0.5))
        leftNameLb22:setPosition(260,leftNameLb2:getPositionY()-20)
        leftNameLb22:setColor(ccc3(235, 151, 72))
        leftBg:addChild(leftNameLb22)

        local leftBtn2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),quickFun2)
        leftBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
        leftBtn2:setContentSize(CCSizeMake(leftNameLb22:getContentSize().width,leftNameLb22:getContentSize().height))
        leftBtn2:setOpacity(0)
        leftBtn2:setTag(2)
        leftBtn2:setAnchorPoint(ccp(1,0.5))
        leftBtn2:setPosition(leftNameLb22:getPositionX(),leftNameLb22:getPositionY())
        leftBg:addChild(leftBtn2)
    end

    local function clk_send(fn,data)
        local vo=acQgjzVoApi:getAcVo()
        local teamTb,friendTb=acQgjzVoApi:getSendList()
        
        if #teamTb<1 and #friendTb<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb28"),30)
        else
            self:showSendPanel()
        end
    end

    local leftBtnItem=GetButtonItem("newYear_btn_yellow.png","newYear_btnDown_yellow.png","newYear_btnDown_yellow.png",clk_send,1,getlocal("ac_qgjz_lb4"),22)
    leftBtnItem:setAnchorPoint(ccp(0.5,0))
    local leftBtn=CCMenu:createWithItem(leftBtnItem);
    leftBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    leftBtn:setPosition(ccp(bgW*0.5, 10))
    leftBg:addChild(leftBtn)

    -------------------------------------------------------------------
    local rightBg = CCSprite:createWithSpriteFrameName("ac_qgjz_cellBgTop_v4.png")
    rightBg:setAnchorPoint(ccp(1, 1))
    rightBg:setPosition(595, self.tvH-G_is5x(40,10))
    cell:addChild(rightBg)
    
    local rightTitleLb = GetTTFLabel(getlocal("ac_qgjz_lb31", {vo.get}), 20)
    rightTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    rightTitleLb:setPosition(bgW/2, bgH-20)
    rightTitleLb:setColor(ccc3(248, 237, 243))
    rightBg:addChild(rightTitleLb)
    
    local rightGoldSp = CCSprite:createWithSpriteFrameName(goldStr)
    rightGoldSp:setAnchorPoint(ccp(1, 0.5))
    rightGoldSp:setPosition(leftTitleLb:getPositionX()-leftTitleLb:getContentSize().width/2 - 5,leftTitleLb:getPositionY())
    rightGoldSp:setScale(0.8)
    rightBg:addChild(rightGoldSp)

    local rightLb1 = GetTTFLabel(getlocal("ac_qgjz_lb3"), 20)
    rightLb1:setAnchorPoint(ccp(0.5,1))
    rightLb1:setPosition(bgW*0.5,bgH-40)
    rightLb1:setColor(ccc3(152, 150, 151))
    rightBg:addChild(rightLb1)
    -- rightLb1:setColor(ccc3(211,211,211))

    local getrd1=vo.getrd[1]
    local function quickFun3(a,b,tag)
        self:showSendPanel_quick(getrd1[2],getrd1[1])
    end
    if getrd1 then
        local rightNameLb1 = GetTTFLabel(getlocal("ac_qgjz_lb8",{getrd1[2],getrd1[4]}), 18)
        rightNameLb1:setAnchorPoint(ccp(0,0.5))
        rightNameLb1:setPosition(15,bgH-80)
        rightBg:addChild(rightNameLb1)

        local rightNameLb11 = GetTTFLabel(getlocal("ac_qgjz_lb7"), 18)
        rightNameLb11:setAnchorPoint(ccp(1,0.5))
        rightNameLb11:setPosition(260,rightNameLb1:getPositionY()-20)
        rightNameLb11:setColor(ccc3(235, 151, 72))
        rightBg:addChild(rightNameLb11)

        local rightBtn1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),quickFun3)
        rightBtn1:setTouchPriority(-(self.layerNum-1)*20-2)
        rightBtn1:setContentSize(CCSizeMake(rightNameLb11:getContentSize().width,rightNameLb11:getContentSize().height))
        rightBtn1:setOpacity(0)
        rightBtn1:setTag(3)
        rightBtn1:setAnchorPoint(ccp(1,0.5))
        rightBtn1:setPosition(rightNameLb11:getPositionX(),rightNameLb11:getPositionY())
        rightBg:addChild(rightBtn1)
    end

    local getrd2=vo.getrd[2]
    local function quickFun4(a,b,tag)
        self:showSendPanel_quick(getrd2[2],getrd2[1])
    end
    if getrd2 then
        local rightNameLb2 = GetTTFLabel(getlocal("ac_qgjz_lb8",{getrd2[2],getrd2[4]}), 18)
        rightNameLb2:setAnchorPoint(ccp(0,0.5))
        rightNameLb2:setPosition(15,bgH-120)
        rightBg:addChild(rightNameLb2)

        local rightNameLb22 = GetTTFLabel(getlocal("ac_qgjz_lb7"), 18)
        rightNameLb22:setAnchorPoint(ccp(1,0.5))
        rightNameLb22:setPosition(260,rightNameLb2:getPositionY()-20)
        rightNameLb22:setColor(ccc3(235, 151, 72))
        rightBg:addChild(rightNameLb22)

        local rightBtn2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),quickFun4)
        rightBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
        rightBtn2:setContentSize(CCSizeMake(rightNameLb22:getContentSize().width,rightNameLb22:getContentSize().height))
        rightBtn2:setOpacity(0)
        rightBtn2:setTag(4)
        rightBtn2:setAnchorPoint(ccp(1,0.5))
        rightBtn2:setPosition(rightNameLb22:getPositionX(),rightNameLb22:getPositionY())
        rightBg:addChild(rightBtn2)
    end

    local function clk_log(fn,data)
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.qgjz then
                    acQgjzVoApi:updata(sData.data.qgjz)
                end
                local log1=sData.data.report
                local log2=sData.data.report2
                if #log1<1 and #log2<1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb29"),30)
                else
                    self:showLogPanel(log1,log2)
                end
            end
        end
        socketHelper:qgjz_getReportLog(getRawardCallback)
    end

    local rightBtnItem=GetButtonItem("newYear_btn_yellow.png","newYear_btnDown_yellow.png","newYear_btnDown_yellow.png",clk_log,1,getlocal("ac_qgjz_lb5"),22)
    rightBtnItem:setAnchorPoint(ccp(0.5,0))
    local rightBtn=CCMenu:createWithItem(rightBtnItem);
    rightBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    rightBtn:setPosition(ccp(bgW*0.5, 10))
    rightBg:addChild(rightBtn)

    --分割线
    local devideLine = LuaCCScale9Sprite:createWithSpriteFrameName("ac_qgjz_topLine_v4.png",CCRect(60, 1, 100, 1),function()end)
    devideLine:setContentSize(CCSizeMake(580, 2))
    devideLine:setAnchorPoint(ccp(0.5, 1))
    devideLine:setPosition(300, rightBg:getPositionY() - bgH - 15)
    cell:addChild(devideLine)
end

function acQgjzTab2_v4:initPro(cell)
    local vo=acQgjzVoApi:getAcVo()

    local descLb = GetTTFLabel(getlocal("ac_qgjz_lb9_v4",{vo.scoreGet[1],vo.scoreGet[2]}), G_getLS(20,18))
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(15,self.tvH-G_is5x(335,250))
    cell:addChild(descLb)

    local fenLb = GetTTFLabel(getlocal("ac_qgjz_lb10",{vo.score}), G_getLS(20,18))
    fenLb:setAnchorPoint(ccp(0,0.5))
    fenLb:setPosition(15,descLb:getPositionY()-descLb:getContentSize().height)
    cell:addChild(fenLb)
    fenLb:setColor(ccc3(235, 151, 72))

    local proW=500
    local proSy=fenLb:getPositionY()-fenLb:getContentSize().height-10
    AddProgramTimer(cell, ccp(300, proSy), 101, 102, "", "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(cell:getChildByTag(101), "CCProgressTimer")
    local timerSpriteBg = tolua.cast(cell:getChildByTag(103), "CCProgressTimer")
    timerSprite:setScaleX(proW / timerSprite:getContentSize().width)
    timerSpriteBg:setScaleX(proW / timerSpriteBg:getContentSize().width)
    timerSprite:setScaleY(20 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleY(20 / timerSpriteBg:getContentSize().height)

    local function clkFun(a,b,tag)
        print(a,b,tag)
        if vo.step[tag]==1 then
            local function getRawardCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.qgjz then
                        acQgjzVoApi:updata(sData.data.qgjz)
                    end
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                    FormatItem2(sData.data.qgjz.r,true,true)

                    G_dadian2("ac_qgjz_e"..tag,1)
                end
            end
            socketHelper:qgjz_sreward(tag,getRawardCallback)
        else
            G_showReward(vo.stepGift[tag].r,self.layerNum+1,CCSizeMake(600,550),true,getlocal("ac_jjhd_award"),"")
        end
    end

    local len=#vo.scoreStep
    local midW=proW/len
    local maxNum=vo.scoreStep[len]
    local proNum=0


    local numBg = LuaCCSprite:createWithSpriteFrameName("ac_qgjz_box_lb_bkg.png", function()end)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setPosition(50,proSy-45)
    numBg:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(numBg)

    local numLb = GetTTFLabel("0", 25)
    numLb:setAnchorPoint(ccp(0.5,0.5))
    numLb:setPosition(50,proSy-45)
    cell:addChild(numLb)
    for k,v in pairs(vo.scoreStep) do
        local sx=50+k*midW

        local giftSp=LuaCCSprite:createWithSpriteFrameName("ac_qgjz_boxIcon_v4.png",clkFun)
        giftSp:setAnchorPoint(ccp(0.5,0.5))
        giftSp:setPosition(sx, proSy)
        giftSp:setTag(k)
        giftSp:setScale(0.8)
        giftSp:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(giftSp,2)

        if vo.step[k]==2 then
            local gouSp = CCSprite:createWithSpriteFrameName("monthlysignFreeGetIcon.png");
            gouSp:setAnchorPoint(ccp(0.5,0.5))
            gouSp:setPosition(sx, proSy)
            cell:addChild(gouSp,3)
        elseif vo.step[k]==0 then
            giftSp:setColor(ccc3(100,100,100))
        else
            giftSp:setColor(ccc3(255,255,255))
            G_addSp(cell,ccp(sx+20,proSy+20),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        end

        local numBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_qgjz_box_lb_bkg.png",CCRect(10,10,1,1),function()end)
        numBg:setAnchorPoint(ccp(0.5,0.5))
        numBg:setContentSize(CCSizeMake(70, 35))
        numBg:setPosition(sx,proSy-45)
        numBg:setTouchPriority(-(self.layerNum-1)*20-1)
        cell:addChild(numBg)

        

        local numLb = GetTTFLabel(FormatNumber(v), 20)
        numLb:setAnchorPoint(ccp(0.5,0.5))
        numLb:setPosition(sx,proSy-45)
        cell:addChild(numLb)
    end

    for k2,v2 in pairs(vo.scoreStep) do
        if vo.score>=v2 then
            proNum=math.min(100,proNum+midW/proW*100)
            timerSprite:setPercentage(proNum)
        else
            local preNum=vo.scoreStep[k2-1] and vo.scoreStep[k2-1] or 0
            proNum=proNum+(vo.score-preNum)/(v2-preNum)*midW/proW*100
            timerSprite:setPercentage(proNum)
            return
        end
    end
end

function acQgjzTab2_v4:initBottom(cell)
    local vo=acQgjzVoApi:getAcVo()

    local leftBg = CCSprite:createWithSpriteFrameName("ac_qgjz_cellBgBottom_v4.png")
    leftBg:setAnchorPoint(ccp(0, 0))
    leftBg:setPosition(5,G_is5x(30,0))
    cell:addChild(leftBg)

    local bgW=leftBg:getContentSize().width
    local bgH=leftBg:getContentSize().height
    local leftHasNum=vo.give
    local leftDrawEdNum=vo.rd[1]
    local leftMaxNum=vo.needNum[1]
    local leftCanDrawNum=math.floor((leftHasNum-leftDrawEdNum*leftMaxNum)/leftMaxNum)

    local desStr
    if vo and vo.appear and vo.appear>1 then
        desStr = getlocal("ac_qgjz_lb11_v"..vo.appear,{leftHasNum%leftMaxNum,leftMaxNum})
    else
        desStr = getlocal("ac_qgjz_lb11",{leftHasNum%leftMaxNum,leftMaxNum})
    end
    local lfetDescLb=GetTTFLabelWrap(desStr,G_getLS(22,18),CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lfetDescLb:setPosition(bgW*0.5,bgH-30)
    lfetDescLb:setColor(ccc3(204, 118, 167))
    leftBg:addChild(lfetDescLb,11)

    local item1=FormatItem(vo.giveGift)[1]
    local icon = G_getItemIcon(item1,80,true,self.layerNum,nil,nil,nil,nil,nil,true)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(bgW*0.5,bgH*0.5)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    leftBg:addChild(icon)

    local function leftDrawHandler()
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.qgjz then
                    acQgjzVoApi:updata(sData.data.qgjz)
                end
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                FormatItem2(sData.data.qgjz.r,true,true)
                G_dadian2("ac_qgjz_c1",leftCanDrawNum)
            end
        end
        socketHelper:qgjz_greward(leftCanDrawNum,1,getRawardCallback)
    end
    
    local leftItem=GetButtonItem("newYear_btn_yellow.png","newYear_btnDown_yellow.png","newYear_btnDown_yellow.png",leftDrawHandler,2,getlocal("ac_allianceshare_lab4",{leftCanDrawNum}),25)
    leftItem:setScale(0.8)
    local leftMenu=CCMenu:createWithItem(leftItem)
    leftMenu:setPosition(bgW*0.5,30)
    leftMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    leftBg:addChild(leftMenu)
    if leftCanDrawNum<1 then
        leftItem:setEnabled(false)
    end

    --------------------------------------------------------

    local rightBg = CCSprite:createWithSpriteFrameName("ac_qgjz_cellBgBottom_v4.png")
    rightBg:setAnchorPoint(ccp(1, 0))
    rightBg:setPosition(595,G_is5x(30,0))
    cell:addChild(rightBg)

    local bgW=rightBg:getContentSize().width
    local bgH=rightBg:getContentSize().height
    local rightHasNum=vo.get
    local rightDrawEdNum=vo.rd[2]
    local rightMaxNum=vo.needNum[2]
    local rightCanDrawNum=math.floor((rightHasNum-rightDrawEdNum*rightMaxNum)/rightMaxNum)

    local desStr
    if vo and vo.appear and vo.appear>1 then
        desStr = getlocal("ac_qgjz_lb12_v"..vo.appear,{rightHasNum%rightMaxNum,rightMaxNum})
    else
        desStr = getlocal("ac_qgjz_lb12",{rightHasNum%rightMaxNum,rightMaxNum})
    end
    local lfetDescLb=GetTTFLabelWrap(desStr,G_getLS(22,18),CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lfetDescLb:setPosition(bgW*0.5,bgH-30)
    lfetDescLb:setColor(ccc3(204, 118, 167))
    rightBg:addChild(lfetDescLb,11)

    local item1=FormatItem(vo.getGift)[1]
    local icon = G_getItemIcon(item1,80,true,self.layerNum,nil,nil,nil,nil,nil,true)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(bgW*0.5,bgH*0.5)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    rightBg:addChild(icon)

    local function rightDrawHandler()
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.qgjz then
                    acQgjzVoApi:updata(sData.data.qgjz)
                end
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                FormatItem2(sData.data.qgjz.r,true,true)
                G_dadian2("ac_qgjz_c2",rightCanDrawNum)
            end
        end
        socketHelper:qgjz_greward(rightCanDrawNum,2,getRawardCallback)
    end
    
    local rightItem=GetButtonItem("newYear_btn_yellow.png","newYear_btnDown_yellow.png","newYear_btnDown_yellow.png",rightDrawHandler,2,getlocal("ac_allianceshare_lab4",{rightCanDrawNum}),25)
    rightItem:setScale(0.8)
    local rightMenu=CCMenu:createWithItem(rightItem)
    rightMenu:setPosition(bgW*0.5,30)
    rightMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    rightBg:addChild(rightMenu)
    if rightCanDrawNum<1 then
        rightItem:setEnabled(false)
    end
end

function acQgjzTab2_v4:showLogPanel(cfg1,cfg2)
    local function closeFun()
        if self.sendPanelBkg then
            self.tv_send:removeFromParentAndCleanup(true)
            self.tv_send=nil
            self.tab1:removeFromParentAndCleanup(true)
            self.tab1=nil
            self.tab2:removeFromParentAndCleanup(true)
            self.tab2=nil
            self.tab3:removeFromParentAndCleanup(true)
            self.tab3=nil
            self.tab4:removeFromParentAndCleanup(true)
            self.tab4=nil
            self.sendPanelBkg:removeFromParentAndCleanup(true)
            self.sendPanelBkg=nil
        end
    end
    self.sendPanelBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun)
    self.sendPanelBkg:setTouchPriority(-(self.layerNum-1)*20-20)
    self.sendPanelBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.sendPanelBkg:setAnchorPoint(ccp(0,0))
    self.sendPanelBkg:setPosition(0,0)
    sceneGame:addChild(self.sendPanelBkg,5)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168,86,10,10),function()end)
    dialogBg:setContentSize(CCSizeMake(600,800))
    dialogBg:setAnchorPoint(ccp(0.5,0.5))
    dialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-21)
    self.sendPanelBkg:addChild(dialogBg)

    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",closeFun)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1)) 
    closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-24)
    closeBtn:setPosition(dialogBg:getContentSize().width,dialogBg:getContentSize().height)
    dialogBg:addChild(closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("ac_qgjz_lb22"),G_getLS(30,20))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(G_VisibleSizeWidth*G_getLS(0.5,0.4),dialogBg:getContentSize().height-40)
    dialogBg:addChild(titleLb)

    -------------------------------------------------------------------------------------
    local sy=titleLb:getPositionY()-85
    self.tvTb_send=cfg1
    self.sendIdx=0

    print("..sd.df.....")
    -- G_dayin(cfg1)
    -- G_dayin(cfg2)

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #self.tvTb_send
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(600,125)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local vo=acQgjzVoApi:getAcVo()
            local cfg=self.tvTb_send[idx+1]
            local bw=560
            local bh=120
            -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newLetterBgNoRead.png",CCRect(285, 100, 10, 5),function()end)
            -- backSprie:setContentSize(CCSizeMake(587,121))
            -- backSprie:setScaleX(bw/backSprie:getContentSize().width)
            -- backSprie:setScaleY(bh/backSprie:getContentSize().height)
            -- backSprie:setAnchorPoint(ccp(0,0));
            -- backSprie:setTouchPriority(-(self.layerNum-1)*20-30)
            -- cell:addChild(backSprie)

            local titleStr="ac_qgjz_lb25"
            local btnStr="ac_qgjz_lb6"
            if self.tvTb_send==cfg2 then
                titleStr="ac_qgjz_lb26"
                btnStr="ac_qgjz_lb7"
            end
            local reward=vo.itemNeed
            local desc=getlocal(titleStr,{cfg[2]})
            local timeStr=G_getDataTimeStr(cfg[3])
            
            local bgSprite=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
            bgSprite:setContentSize(CCSizeMake(bw,bh))
            bgSprite:setAnchorPoint(ccp(0,0))
            bgSprite:setPosition(ccp(0,0))
            cell:addChild(bgSprite)

            local fsize = G_getLS(20,16)
            local midH = G_getLS(15,5)
            local lb=GetTTFLabel(timeStr,G_t6)
            lb:setAnchorPoint(ccp(1,0))
            lb:setPosition(ccp(bgSprite:getContentSize().width-30,bh-40))
            bgSprite:addChild(lb)
            local promptLb,lbHeight=G_getRichTextLabel(desc,nil,22,bw-200,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
            promptLb:setAnchorPoint(ccp(0,1))
            bgSprite:addChild(promptLb)
            promptLb:setPosition(ccp(10,bh-midH))

            local item1=FormatItem(vo.itemNeed)[1]
            item1.num=cfg[4]
            local icon = G_getItemIcon(item1,60,true,self.layerNum+1,nil,nil,nil,nil,nil,true)
            icon:setAnchorPoint(ccp(0,0))
            icon:setPosition(10,10)
            icon:setTouchPriority(-(self.layerNum-1)*20-22)
            bgSprite:addChild(icon)

            local function aSendFun()
                closeFun()
                self:showSendPanel_quick(cfg[2],cfg[1])
            end
            local aSendBtn = LuaCCSprite:createWithSpriteFrameName("BtnOkSmall.png",aSendFun)
            aSendBtn:setAnchorPoint(ccp(1, 0))
            aSendBtn:setPosition(bw-20,10)
            aSendBtn:setTouchPriority(-(self.layerNum-1)*20-22)
            bgSprite:addChild(aSendBtn)
            aSendBtn:setScale(0.8)

            local btnLb=GetTTFLabel(getlocal(btnStr),G_getLS(25,20))
            btnLb:setAnchorPoint(ccp(0.5,0.5))
            btnLb:setPosition(aSendBtn:getContentSize().width*0.5,aSendBtn:getContentSize().height*0.5)
            aSendBtn:addChild(btnLb)

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end

    local function callBack(...)
      return tvCallBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv_send=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600,sy-100),nil)
    tv_send:setTableViewTouchPriority(-(self.layerNum-1)*20-23)
    tv_send:setMaxDisToBottomOrTop(120)
    tv_send:setPosition(20, 60)
    dialogBg:addChild(tv_send)
    self.tv_send=tv_send

    local noticeLb=GetTTFLabelWrap(getlocal("activity_xinchunhongbao_repordMax",{10}),G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0.5,0.5))
    noticeLb:setPosition(300,35)
    noticeLb:setColor(G_ColorRed)
    dialogBg:addChild(noticeLb)

    -------------------------------------------------------------------------------------
    
    local function tabFun1(a,b,tag)
        self.tvTb_send=cfg1
        self.tv_send:reloadData()
        self.tab1:setOpacity(255)
        self.tab2:setOpacity(0)
        self.tab3:setOpacity(0)
        self.tab4:setOpacity(255)
    end
    local function tabFun2(a,b,tag)
        self.tvTb_send=cfg2
        self.tv_send:reloadData()
        self.tab1:setOpacity(0)
        self.tab2:setOpacity(255)
        self.tab3:setOpacity(255)
        self.tab4:setOpacity(0)
    end
    local tab1 = LuaCCSprite:createWithSpriteFrameName("tabBtnBig_Selected.png",tabFun1)
    tab1:setAnchorPoint(ccp(0.5, 0.5))
    tab1:setPosition(10+tab1:getContentSize().width*0.5, sy)
    tab1:setTouchPriority(-(self.layerNum-1)*20-24)
    dialogBg:addChild(tab1)
    tab1:setScale(0.9)
    self.tab1=tab1

    local tab2 = LuaCCSprite:createWithSpriteFrameName("tabBtnBig.png",tabFun1)
    tab2:setAnchorPoint(ccp(0.5, 0.5))
    tab2:setPosition(tab1:getPositionX(),tab1:getPositionY())
    dialogBg:addChild(tab2)
    tab2:setTouchPriority(-(self.layerNum-1)*20-24)
    tab2:setScale(0.9)
    self.tab2=tab2
    tab2:setOpacity(0)

    local vo=acQgjzVoApi:getAcVo()
    local btnStr
    if vo and vo.appear and vo.appear>1 then
        btnStr = getlocal("ac_qgjz_lb23_v"..vo.appear)
    else
        btnStr = getlocal("ac_qgjz_lb23")
    end
    local btnLb=GetTTFLabelWrap(btnStr,G_getLS(22,18),CCSizeMake(135,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    btnLb:setAnchorPoint(ccp(0.5,0.5))
    btnLb:setPosition(tab1:getPositionX(),tab1:getPositionY())
    btnLb:setColor(G_ColorYellowPro)
    dialogBg:addChild(btnLb,2)

    -------------------------------------------------------------------------------------
    local tab3 = LuaCCSprite:createWithSpriteFrameName("tabBtnBig_Selected.png",tabFun2)
    tab3:setAnchorPoint(ccp(0.5, 0.5))
    tab3:setPosition(G_VisibleSizeWidth-50-tab1:getContentSize().width*0.5, sy)
    dialogBg:addChild(tab3)
    tab3:setTouchPriority(-(self.layerNum-1)*20-24)
    tab3:setScale(0.9)
    self.tab3=tab3
    tab3:setOpacity(0)

    local tab4 = LuaCCSprite:createWithSpriteFrameName("tabBtnBig.png",tabFun2)
    tab4:setAnchorPoint(ccp(0.5, 0.5))
    tab4:setPosition(tab3:getPositionX(),tab3:getPositionY())
    dialogBg:addChild(tab4)
    tab4:setTouchPriority(-(self.layerNum-1)*20-24)
    tab4:setScale(0.9)
    self.tab4=tab4
    
    if vo and vo.appear and vo.appear>1 then
        btnStr = getlocal("ac_qgjz_lb24_v"..vo.appear)
    else
        btnStr = getlocal("ac_qgjz_lb24")
    end
    local btnLb2=GetTTFLabelWrap(btnStr,G_getLS(22,18),CCSizeMake(135,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    btnLb2:setAnchorPoint(ccp(0.5,0.5))
    btnLb2:setPosition(tab3:getPositionX(),tab3:getPositionY())
    btnLb2:setColor(G_ColorYellowPro)
    dialogBg:addChild(btnLb2,2)
end

function acQgjzTab2_v4:showSendPanel()
    local vo=acQgjzVoApi:getAcVo()
    if vo.rose<1 then
        local tipStr
        if vo and vo.appear and vo.appear>1 then
            tipStr = getlocal("ac_qgjz_lb27_v"..vo.appear)
        else
            tipStr = getlocal("ac_qgjz_lb27")
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        return 
    end
    local function closeFun()
        if self.sendPanelBkg then
            self.tvTb_send=nil
            self.p_leftLb:removeFromParentAndCleanup(true)
            self.p_leftLb=nil
            self.selLb:removeFromParentAndCleanup(true)
            self.selLb=nil
            self.tv_send:removeFromParentAndCleanup(true)
            self.tv_send=nil
            self.tab1:removeFromParentAndCleanup(true)
            self.tab1=nil
            self.tab2:removeFromParentAndCleanup(true)
            self.tab2=nil
            self.tab3:removeFromParentAndCleanup(true)
            self.tab3=nil
            self.tab4:removeFromParentAndCleanup(true)
            self.tab4=nil
            self.sendPanelBkg:removeFromParentAndCleanup(true)
            self.sendPanelBkg=nil
            self.sendIdx=0
        end
    end
    self.sendPanelBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun)
    self.sendPanelBkg:setTouchPriority(-(self.layerNum-1)*20-20)
    self.sendPanelBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- self.sendPanelBkg:setOpacity(0)
    self.sendPanelBkg:setAnchorPoint(ccp(0,0))
    self.sendPanelBkg:setPosition(0,0)
    sceneGame:addChild(self.sendPanelBkg,5)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168,86,10,10),function()end)
    dialogBg:setContentSize(CCSizeMake(600,800))
    dialogBg:setAnchorPoint(ccp(0.5,0.5))
    dialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-21)
    self.sendPanelBkg:addChild(dialogBg)

    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",closeFun)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1)) 
    closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-40)
    closeBtn:setPosition(dialogBg:getContentSize().width,dialogBg:getContentSize().height)
    dialogBg:addChild(closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("ac_qgjz_lb16"),G_getLS(30,20))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(G_VisibleSizeWidth*G_getLS(0.5,0.4),dialogBg:getContentSize().height-40)
    dialogBg:addChild(titleLb)

    -------------------------------------------------------------------------------------
    local sy=titleLb:getPositionY()-85
    local teamTb,friendTb=acQgjzVoApi:getSendList()
    self.tvTb_send=teamTb
    self.sendIdx=0

    print("..sd.df.....")
    G_dayin(teamTb)
    G_dayin(friendTb)

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #self.tvTb_send
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(600,60)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cfg=self.tvTb_send[idx+1]
            print(idx+1)
            G_dayin(cfg)
            
            local bkgName="newLetterBgNoRead.png"
            if self.sendIdx==idx then
              bkgName="heroelection_newLetterBgNoRead2.png"
            end

            local function cellClick()
                self.sendIdx=idx
                local selCfg=self.tvTb_send[self.sendIdx+1]
                self.selLb:setString(getlocal("ac_qgjz_lb20",{selCfg.name or selCfg.nickname}))
                self.curSelectName=selCfg.name or selCfg.nickname

                local recordPoint=self.tv_send:getRecordPoint()
                self.tv_send:reloadData()
                self.tv_send:recoverToRecordPoint(recordPoint)
            end
            local bw=560
            local bh=60
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName(bkgName,CCRect(285, 100, 10, 5),cellClick)
            backSprie:setContentSize(CCSizeMake(587,121))
            backSprie:setScaleX(bw/backSprie:getContentSize().width)
            backSprie:setScaleY(bh/backSprie:getContentSize().height)
            backSprie:setAnchorPoint(ccp(0,0));
            backSprie:setTouchPriority(-(self.layerNum-1)*20-30)
            cell:addChild(backSprie)

            local nameLb=GetTTFLabel(cfg.name or cfg.nickname,G_getLS(25,20))
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(15,bh*0.5)
            cell:addChild(nameLb)

            local lvLb=GetTTFLabel(G_LV()..cfg.level,25)
            lvLb:setAnchorPoint(ccp(0,0.5))
            lvLb:setPosition(460,nameLb:getPositionY())
            cell:addChild(lvLb)

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end

    local function callBack(...)
      return tvCallBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv_send=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(600,sy-90-150),nil)
    tv_send:setTableViewTouchPriority(-(self.layerNum-1)*20-33)
    tv_send:setMaxDisToBottomOrTop(120)
    tv_send:setPosition(20, 200)
    dialogBg:addChild(tv_send)
    self.tv_send=tv_send

    self:addSendOtherPanel(closeFun,dialogBg)

    -------------------------------------------------------------------------------------
    
    local function tabFun1()
        self.sendIdx=0
        self.tvTb_send=teamTb
        local uname=self.tvTb_send[self.sendIdx+1] and self.tvTb_send[self.sendIdx+1].name or ""
        self.selLb:setString(getlocal("ac_qgjz_lb20",{uname}))
        self.curSelectName=uname
        self.tv_send:reloadData()
        local recordPoint=self.tv_send:getRecordPoint()
        self.tv_send:recoverToRecordPoint(recordPoint)
        self.tab1:setOpacity(255)
        self.tab2:setOpacity(0)
        self.tab3:setOpacity(0)
        self.tab4:setOpacity(255)
    end
    local function tabFun2()
        self.sendIdx=0
        self.tvTb_send=friendTb
        local uname=self.tvTb_send[self.sendIdx+1] and self.tvTb_send[self.sendIdx+1].nickname or ""
        self.selLb:setString(getlocal("ac_qgjz_lb20",{uname}))
        self.curSelectName=uname
        self.tv_send:reloadData()
        local recordPoint=self.tv_send:getRecordPoint()
        self.tv_send:recoverToRecordPoint(recordPoint)
        self.tab1:setOpacity(0)
        self.tab2:setOpacity(255)
        self.tab3:setOpacity(255)
        self.tab4:setOpacity(0)
    end
    local tab1 = LuaCCSprite:createWithSpriteFrameName("tabBtnBig_Selected.png",tabFun1)
    tab1:setAnchorPoint(ccp(0.5, 0.5))
    tab1:setPosition(10+tab1:getContentSize().width*0.5, sy)
    tab1:setTouchPriority(-(self.layerNum-1)*20-40)
    dialogBg:addChild(tab1)
    tab1:setScale(0.9)
    self.tab1=tab1

    local tab2 = LuaCCSprite:createWithSpriteFrameName("tabBtnBig.png",tabFun1)
    tab2:setAnchorPoint(ccp(0.5, 0.5))
    tab2:setPosition(tab1:getPositionX(),tab1:getPositionY())
    dialogBg:addChild(tab2)
    tab2:setTouchPriority(-(self.layerNum-1)*20-40)
    tab2:setScale(0.9)
    self.tab2=tab2
    tab2:setOpacity(0)

    local btnLb=GetTTFLabelWrap(getlocal("ac_qgjz_lb17"),G_getLS(22,18),CCSizeMake(135,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    btnLb:setAnchorPoint(ccp(0.5,0.5))
    btnLb:setPosition(tab1:getPositionX(),tab1:getPositionY())
    btnLb:setColor(G_ColorYellowPro)
    dialogBg:addChild(btnLb,2)

    -------------------------------------------------------------------------------------
    local tab3 = LuaCCSprite:createWithSpriteFrameName("tabBtnBig_Selected.png",tabFun2)
    tab3:setAnchorPoint(ccp(0.5, 0.5))
    tab3:setPosition(G_VisibleSizeWidth-50-tab1:getContentSize().width*0.5, sy)
    dialogBg:addChild(tab3)
    tab3:setTouchPriority(-(self.layerNum-1)*20-40)
    tab3:setScale(0.9)
    self.tab3=tab3
    tab3:setOpacity(0)

    local tab4 = LuaCCSprite:createWithSpriteFrameName("tabBtnBig.png",tabFun2)
    tab4:setAnchorPoint(ccp(0.5, 0.5))
    tab4:setPosition(tab3:getPositionX(),tab3:getPositionY())
    dialogBg:addChild(tab4)
    tab4:setTouchPriority(-(self.layerNum-1)*20-40)
    tab4:setScale(0.9)
    self.tab4=tab4

    local btnLb2=GetTTFLabelWrap(getlocal("ac_qgjz_lb18"),G_getLS(22,18),CCSizeMake(135,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    btnLb2:setAnchorPoint(ccp(0.5,0.5))
    btnLb2:setPosition(tab3:getPositionX(),tab3:getPositionY())
    btnLb2:setColor(G_ColorYellowPro)
    dialogBg:addChild(btnLb2,2)
end

function acQgjzTab2_v4:showSendPanel_quick(sendName,senduid)
    local vo=acQgjzVoApi:getAcVo()
    if vo.rose<1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb27"),30)
        return 
    end
    local function closeFun()
        if self.sendPanelBkg then
            self.tvTb_send=nil
            self.p_leftLb:removeFromParentAndCleanup(true)
            self.p_leftLb=nil
            self.selLb:removeFromParentAndCleanup(true)
            self.selLb=nil
            self.sendPanelBkg:removeFromParentAndCleanup(true)
            self.sendPanelBkg=nil
            self.sendIdx=0
        end
    end
    self.sendPanelBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeFun)
    self.sendPanelBkg:setTouchPriority(-(self.layerNum-1)*20-20)
    self.sendPanelBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.sendPanelBkg:setAnchorPoint(ccp(0,0))
    self.sendPanelBkg:setPosition(0,0)
    sceneGame:addChild(self.sendPanelBkg,5)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168,86,10,10),function()end)
    dialogBg:setContentSize(CCSizeMake(600,350))
    dialogBg:setAnchorPoint(ccp(0.5,0.5))
    dialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-21)
    self.sendPanelBkg:addChild(dialogBg)

    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",closeFun)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1)) 
    closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-22)
    closeBtn:setPosition(dialogBg:getContentSize().width,dialogBg:getContentSize().height)
    dialogBg:addChild(closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("ac_qgjz_lb16"),G_getLS(30,20))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(G_VisibleSizeWidth*G_getLS(0.5,0.4),dialogBg:getContentSize().height-40)
    dialogBg:addChild(titleLb)

    self:addSendOtherPanel(closeFun,dialogBg,sendName,senduid)
end

function acQgjzTab2_v4:addSendOtherPanel(closeFun,bkg,sendName,senduid)
    local vo=acQgjzVoApi:getAcVo()
    self.curSelectNum=1
    self.curSelectName=""

    local function sendFun()
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.qgjz then
                    acQgjzVoApi:updata(sData.data.qgjz)
                end
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb21"),30)

                G_dadian2("ac_qgjz_b1",1)
                G_dadian2("ac_qgjz_b2",self.curSelectNum)

                if self.curSelectNum>=vo.announceNum then
                    G_dadian2("ac_qgjz_d",1)

                    --发送聊天公告
                    local keyStr
                    if vo and vo.appear and vo.appear>1 then
                        keyStr = "ac_qgjz_lb32_v"..vo.appear
                    else
                        keyStr = "ac_qgjz_lb32"
                    end
                    local msg={key=keyStr,param={playerVoApi:getPlayerName(),self.curSelectName,self.curSelectNum}}
                    chatVoApi:sendSystemMessage(msg)
                    msg.loopc=3
                    chatVoApi:sendUpdateMessage(1041,msg)
                end
                closeFun()
            end
        end
        if senduid==nil then
            if self.tvTb_send[self.sendIdx+1] and self.tvTb_send[self.sendIdx+1].uid then
                senduid=self.tvTb_send[self.sendIdx+1].uid
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qgjz_lb33"),30)
            end
        end
        socketHelper:qgjz_give(self.curSelectNum,senduid,getRawardCallback)
    end
    
    local sendItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sendFun,2,getlocal("ac_qgjz_lb19"),25)
    sendItem:setScale(0.8)
    local sendMenu=CCMenu:createWithItem(sendItem)
    sendMenu:setPosition(bkg:getContentSize().width*0.5,50)
    sendMenu:setTouchPriority(-(self.layerNum-1)*20-40)
    bkg:addChild(sendMenu)

    -------------------------------------------------------------------------------------
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.p_leftLb then
            self.curSelectNum=count
            self.p_leftLb:setString(getlocal("ac_redbagback_lb3",{count,vo.rose}))
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-35);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(1);
    slider:setMaximumValue(vo.rose);
    slider:setValue(1);
    slider:setPosition(ccp(bkg:getContentSize().width*0.5,135))
    bkg:addChild(slider)

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-30,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    minusSp:setScale(1.2)
    bkg:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-35);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+25,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    bkg:addChild(addSp)
    addSp:setScale(1.2)
    addSp:setTouchPriority(-(self.layerNum-1)*20-35);

    local plb1 = GetTTFLabel(getlocal("ac_redbagback_lb3",{self.curSelectNum,vo.rose}),22)
    plb1:setAnchorPoint(ccp(0.5,0.5))
    plb1:setPosition(ccp(bkg:getContentSize().width*0.5,105))
    bkg:addChild(plb1)
    self.p_leftLb=plb1

    if sendName==nil then
        if self.tvTb_send and self.tvTb_send[1] then
            sendName=self.tvTb_send[1].name
        else
            sendName=""
        end
    end
    local selLb = GetTTFLabel(getlocal("ac_qgjz_lb20",{sendName}),22)
    selLb:setAnchorPoint(ccp(0.5,0.5))
    selLb:setPosition(ccp(bkg:getContentSize().width*0.5,185))
    bkg:addChild(selLb)
    self.selLb=selLb
    self.curSelectName=sendName
end

function acQgjzTab2_v4:updateUI()
    local acVo = acQgjzVoApi:getAcVo()
    if acVo ~= nil then
        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acQgjzTab2_v4:dispose()
end





