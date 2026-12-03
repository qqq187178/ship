acLphmTab1 ={}
function acLphmTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.boomPos={}
    self.boomPosMulti={{},{},{},{},{}}
    return nc;

end

function acLphmTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local function touchLuaSpr()
        self:stopEff(true)
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    self:initTableView()
    return self.bgLayer
end

function acLphmTab1:initTableView()
    self:initTitle()

    self.tvH=G_is5x(780,730)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-320-35),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    self.bgLayer:addChild(self.tv)

    if G_is5x(1,0)==0 then
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setMaxDisToBottomOrTop(80)
    end

    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
    maskSp:setTouchPriority(-(self.layerNum-1)*20-10)
    maskSp:setAnchorPoint(ccp(0,0))
    maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    maskSp:setOpacity(0)
    maskSp:setPosition(9999,0)
    self.bgLayer:addChild(maskSp,10)
    self.maskSp=maskSp

    self:updateUI()
end

function acLphmTab1:initTitle()
    local titleW = G_VisibleSizeWidth
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(0, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acLphmVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_lphm_tab1_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_lphm_tab1_info3"),getlocal("ac_lphm_tab1_info2"),getlocal("ac_lphm_tab1_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acLphmTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.tvH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/aclphmBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0,1))
    -- bg:setScaleY((G_VisibleSizeHeight-310-30)/bg:getContentSize().height)
    bg:setPosition(0,self.tvH)
    cell:addChild(bg)

    self:init1(cell)
    self:init2(cell)
    self:init3(cell)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acLphmTab1:init1(cell)
    local vo=acLphmVoApi:getAcVo()
    local function clickBoxHandler()
        G_showReward2(vo.pool, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("ac_jjhd_award"))
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(80, self.tvH - 100)
    cell:addChild(boxSp, 1)
    boxSp:setScale(0.8)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    cell:addChild(awardLb, 1)
    awardLb:setPosition(ccp(80, boxSp:getPositionY()))
    
    local function callback()
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("ac_common_log.png","ac_common_log.png","ac_common_log.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(1,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(G_VisibleSizeWidth-50,self.tvH-100))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    cell:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()-heroInfoItem:getContentSize().width*0.5,heroMenu:getPositionY()))
    cell:addChild(lastLb2)

    local lbBkgH=80
    local lbBkg =LuaCCScale9Sprite:createWithSpriteFrameName("ac_lphm_bkg.png",CCRect(34, 34, 1, 1),function()end)
    lbBkg:setAnchorPoint(ccp(0.5,1))
    lbBkg:setContentSize(CCSizeMake(G_getLS(200,350), lbBkgH))
    lbBkg:setPosition(G_VisibleSizeWidth*0.5,self.tvH-20)
    cell:addChild(lbBkg)

    local titleLb=GetTTFLabel(getlocal("ac_lphm_lab2"),G_getLS(22,16))
    titleLb:setAnchorPoint(ccp(0.5,1))
    titleLb:setPosition(lbBkg:getContentSize().width*0.5,lbBkgH-10)
    lbBkg:addChild(titleLb)

    local titleLb2=GetTTFLabel(vo.sscore,22)
    titleLb2:setAnchorPoint(ccp(0.5,0))
    titleLb2:setPosition(lbBkg:getContentSize().width*0.5,10)
    titleLb2:setColor(G_ColorYellow)
    lbBkg:addChild(titleLb2)
end

function acLphmTab1:init2(cell)
    local vo=acLphmVoApi:getAcVo()
    local item={lphm={{lphm_a1=1,index=1},{lphm_a2=1,index=2},{lphm_a3=1,index=3}}}
    local rd=FormatItem(item)
    local sy=self.tvH-450

    for k,v in pairs(rd) do
        local icon,iconScale=G_getItemIcon(v,100,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(G_VisibleSizeWidth*0.25*k-icon:getContentSize().width*0.5,sy+20)
        cell:addChild(icon,10)
        local numLb=GetTTFLabel("x"..FormatNumber(vo["lphm_a"..k]),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end

    local function onClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lphm then
                local function xx()
                    G_dadian2("ac_lphm_lx_"..(tag==1 and 1 or 2),1)
                    self.maskSp:setPosition(9999,0)
                    FormatItem2(sData.data.lphm.reward,true,true)
                    acLphmVoApi:updata(sData.data.lphm)
                    self:updateUI()
                end
                self:playFireworks(tag==1,xx)
            end
        end
        socketHelper:lphm_lottery(tag,realSwitchSubTab)
    end
    local buyItem1 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",onClick,1,getlocal("ac_lphm_lab11",{1}),25)
    -- buyItem1:setScale(0.8)
    local buyBtn1 = CCMenu:createWithItem(buyItem1)
    buyBtn1:setAnchorPoint(ccp(0.25,0))
    buyBtn1:setPosition(G_VisibleSizeWidth*0.25,sy-G_is5x(100,80))
    buyBtn1:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(buyBtn1)
    buyItem1:setEnabled(false)

    local buyItem2 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",onClick,10,getlocal("ac_lphm_lab11",{10}),25)
    -- buyItem2:setScale(0.8)
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setAnchorPoint(ccp(0.75,0))
    buyBtn2:setPosition(G_VisibleSizeWidth*0.75,sy-G_is5x(100,80))
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(buyBtn2)
    buyItem2:setEnabled(false)

    if vo.lphm_a1>0 and vo.lphm_a2>0 and vo.lphm_a3>0 then
        buyItem1:setEnabled(true)
    end
    if vo.lphm_a1>9 and vo.lphm_a2>9 and vo.lphm_a3>9 then
        buyItem2:setEnabled(true)
    end

    local descWlb = GetTTFLabelWrap(getlocal("ac_lphm_lab14"), 20,CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descWlb:setAnchorPoint(ccp(0.5, 0.5))
    cell:addChild(descWlb)
    descWlb:setPosition(G_VisibleSizeWidth*0.5, sy-G_is5x(35,25))
end

function acLphmTab1:init3(cell)
    local bkgH=160
    local vo=acLphmVoApi:getAcVo()
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(20, 20, 10, 10),function () end)
    bkg:setContentSize(CCSizeMake(630,bkgH))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setPosition(5,0)
    cell:addChild(bkg)

    local titleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("acPdd_title_bg1.png", CCRect(134, 2, 1, 24), function () end)
    titleBgSp:setContentSize(CCSizeMake(G_getLS(200,500), 31))
    titleBgSp:setAnchorPoint(ccp(0, 1))
    titleBgSp:setPosition(5,bkgH-5)
    bkg:addChild(titleBgSp)

    local titleLb=GetTTFLabel(getlocal("ac_lphm_lab10",{vo.giftLimit-vo.gn,vo.giftLimit}),22)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(10,titleBgSp:getContentSize().height*0.5+3)
    titleBgSp:addChild(titleLb)

    local vo=acLphmVoApi:getAcVo()
    local rd=FormatItem(vo.gift)

    for k,v in pairs(rd) do
        local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(20+100*(k-1),15)
        bkg:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end

    local function onClick2(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lphm then
                G_dadian2("ac_lphm_gm",1)
                acLphmVoApi:updata(sData.data.lphm)
                playerVoApi:setGems(playerVoApi:getGems()-vo.giftCost)
                FormatItem2(sData.data.lphm.reward,true,true)
                self:updateUI()
            end
        end
        local function gotoPayHandler()
            G_goToDialog("gb", self.layerNum + 1, true)
        end
        local function gotoBuy()
            socketHelper:lphm_buygift(realSwitchSubTab)
        end
        if playerVoApi:getGems()<vo.giftCost then 
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        else
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoBuy,getlocal("dialog_title_prompt"),getlocal("ac_jhxg_lb4",{vo.giftCost}),nil,self.layerNum+1)
        end
    end
    local buyItem2 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",onClick2,1,getlocal("buy"),25)
    buyItem2:setScale(0.8)
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setAnchorPoint(ccp(1,0))
    buyBtn2:setPosition(bkg:getContentSize().width-80,50)
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(buyBtn2)

    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(buyItem2:getContentSize().width/2+10,buyItem2:getContentSize().height+20)
    buyItem2:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(vo.giftCost, 28)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem2:getContentSize().width/2,buyItem2:getContentSize().height+20))
    buyItem2:addChild(costLb1)
end

function acLphmTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report and #sData.data.report==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  local desc=getlocal("ac_lphm_lab11",{v[5]})
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                  end
                  for m,n in pairs(v[3]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:lphm_getReportLog(callback)
end

function acLphmTab1:playFireworks(isOne,callback)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960+100
    end

    self.maskSp:setPosition(0,0)

    local uptime=0.5
    if isOne==true then
        for i=1,4 do
            local function play()
                self:playFirework(i,i)
            end

            local fireball = CCParticleSystemQuad:create("public/fashe.plist")
            fireball:setPositionType(kCCPositionTypeFree)
            self.bgLayer:addChild(fireball,10)
            fireball:setPosition(ccp(188+(i-1)*90,G_VisibleSizeHeight-788-yPosOffset))
            fireball:setTag(i+200)
            fireball:setScale(0.01)
            
            local function fplay()
                fireball:removeFromParentAndCleanup(true)
            end

            self.boomPos[i]=G_VisibleSizeHeight-510-math.random(630-510+yPosOffset)-30

            local fdelay=CCDelayTime:create(uptime*(i-1))
            local move=CCMoveTo:create(uptime,ccp(188+(i-1)*90,self.boomPos[i]))
            local fcallFunc=CCCallFuncN:create(fplay)
            local facArr=CCArray:create()
            facArr:addObject(fdelay)
            facArr:addObject(move)
            facArr:addObject(fcallFunc)
            local fseq=CCSequence:create(facArr)
            fireball:runAction(fseq)

            local delay=CCDelayTime:create(uptime*i)
            local callFunc=CCCallFuncN:create(play)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
        end

        local delay=CCDelayTime:create(uptime*4)
        local callFunc2=CCCallFuncN:create(callback)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    else
        for i=1,5 do
            local function play()
                for j=1,4 do
                    self:playFirework(j,j,i,j)
                end

                local levelUpParticle = CCParticleSystemQuad:create("public/manping.plist")
                levelUpParticle:setPositionType(kCCPositionTypeGrouped)
                levelUpParticle:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-590))
                levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
                self.bgLayer:addChild(levelUpParticle,10)
            end

            for j=1,4 do
                local fireball = CCParticleSystemQuad:create("public/fashe.plist")
                fireball:setPositionType(kCCPositionTypeFree)
                self.bgLayer:addChild(fireball,10)
                fireball:setPosition(ccp(188+(j-1)*90,G_VisibleSizeHeight-788-yPosOffset))
                fireball:setTag(i+j+200)
                fireball:setScale(0.01)

                local function fplay()
                    fireball:removeFromParentAndCleanup(true)
                end

                self.boomPosMulti[i][j]=G_VisibleSizeHeight-510-math.random(630-510+yPosOffset)-30

                local fdelay=CCDelayTime:create(uptime*(i-1))
                local move=CCMoveTo:create(uptime,ccp(188+(j-1)*90,self.boomPosMulti[i][j]))
                local fcallFunc=CCCallFuncN:create(fplay)
                local facArr=CCArray:create()
                facArr:addObject(fdelay)
                facArr:addObject(move)
                facArr:addObject(fcallFunc)
                local fseq=CCSequence:create(facArr)
                fireball:runAction(fseq)
            end

            local delay=CCDelayTime:create(uptime*i)
            local callFunc=CCCallFuncN:create(play)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
        end

        local delay=CCDelayTime:create(uptime*5)
        local callFunc2=CCCallFuncN:create(callback)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end
end

function acLphmTab1:playFirework(idx,color,i,j)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local particles={"lanse","lvse","zise","hongse","huangse"}
    local levelUpParticle = CCParticleSystemQuad:create("public/".. particles[color] ..".plist")
    levelUpParticle:setPositionType(kCCPositionTypeGrouped)
    if(i and j)then
        levelUpParticle:setPosition(ccp(188+(idx-1)*90,self.boomPosMulti[i][j]))
    else
        levelUpParticle:setPosition(ccp(188+(idx-1)*90,self.boomPos[idx]))
    end
    levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
    self.bgLayer:addChild(levelUpParticle,10)
end

function acLphmTab1:updateUI()
    local vo = acLphmVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.tv then
              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acLphmTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
