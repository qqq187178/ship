acCwdfsDialog=commonDialog:new()

function acCwdfsDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.pageNum=2
    self.pageInitNum = nil

    G_ap("public/acCwdfs/acCwdfsImage")
    G_ap("boatImage/mainUi/activity/acMonthlysign")
    return nc
end 

function acCwdfsDialog:initTableView()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bkgSp = CCSprite:create("public/acCwdfs/acCwdfs_bkg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkgSp:setAnchorPoint(ccp(0,1))
    bkgSp:setPosition(0,G_SH-85)
    self.bgLayer:addChild(bkgSp,0)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bkgSp2 = CCSprite:create("public/acCwdfs/acCwdfs_bkg2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkgSp2:setAnchorPoint(ccp(0.5,0))
    bkgSp2:setPosition(G_SW*0.5,G_SH-500)
    self.bgLayer:addChild(bkgSp2)

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.cwdfs then
            acCwdfsVoApi:updata(sData.data.cwdfs)
            
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:cwdfs_refresh(realSwitchSubTab)
end

function acCwdfsDialog:initTitle()
    
    local backSprie=G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-145), "acCwdfs_tipBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    local titleW = G_getW(backSprie)
    local titleH = G_getH(backSprie)

    local timeTime = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-95), getlocal("activity_timeLabel"), 20, {anchorCcp=ccp(0.5, 0.5),fColor=G_newColorBlue1})
    
    local vo=acCwdfsVoApi:getAcVo()
    if vo then
        local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
        G_addLb(self.bgLayer,ccp(G_SW*0.5,G_SH-120),timeStr,20,{anchorCcp=ccp(0.5,0.5)})

        local key="ac_cwdfs@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
        local keyValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
        if keyValue and keyValue ~= "" then
            local valueTable = Split(keyValue,"_")
            if tonumber(valueTable[1]) == vo.st then
                self.pageNum = tonumber(valueTable[2])
            end
        end
    end
    self.pageInitNum = self.pageNum

    local desLabel,lb = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_cwdfs_desc"),G_getLS(20,16),kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-11)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 10))
    backSprie:addChild(desLabel,5)

    local paramTb={}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-110), 3, "ac_cwdfs_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    self.tvH=G_SH-0
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,0)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv, 0)
end

function acCwdfsDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(G_SW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acCwdfsVoApi:getAcVo()
    local cfg=vo.acCfg

    local topBkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png",CCRect(10,10,1,1),function () end)
    topBkg:setAnchorPoint(ccp(0,1))
    topBkg:setContentSize(CCSizeMake(640, 280))
    topBkg:setPosition(0, self.tvH-265)
    topBkg:setOpacity(0)
    cell:addChild(topBkg)
    local bW=topBkg:getContentSize().width
    local bH=topBkg:getContentSize().height

    local iconW=80
    local rdTb=cfg.pointReward
    local centerY=bH*0.5+20
    local curNum=vo.score
    local prox=65
    local maxNum=cfg.pointReward[#cfg.pointReward].point

    local proBarSp = AddProgramTimer(topBkg,ccp(prox+251,centerY),11,12,nil,"acCwdfs_probkg.png","acCwdfs_pro.png",13,1,1)
    proBarSp:setPercentage(curNum/maxNum*100)

    local proW=G_getW(proBarSp)

    for k1,v1 in pairs(rdTb) do
        local posx=proW/8*k1+prox
        local posy=centerY+(k1%2==1 and 20 or -120)
        local item=FormatItem2(v1.reward)[1]
        local drawEd=vo.step[k1]==1
        local canDraw=vo.score>=v1.point

        local function drawFun()
            if drawEd==true or canDraw==false then
                do return end
            end
            local function getRawardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.cwdfs then
                    acCwdfsVoApi:updata(sData.data.cwdfs) 
                    FormatItem2(sData.data.cwdfs.r,true,true)
                    self:updateUI()
                    G_dadian2("ac_cwdfs_rd"..k1,1)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),30)
                end
            end
            socketHelper:cwdfs_reward(k1,getRawardCallback)
            return false
        end
        local iconSp,iconScale1=G_getItemIcon(item,100,true,self.layerNum,drawFun,nil,nil,nil,nil,true,nil,nil,nil,true)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
        iconSp:setAnchorPoint(ccp(0.5,0))
        iconSp:setScale(0.6)
        iconSp:setPosition(posx,posy+22)
        topBkg:addChild(iconSp,2)

        if drawEd then
            local gouSp = CCSprite:createWithSpriteFrameName("monthlysignFreeGetIcon.png");
            gouSp:setAnchorPoint(ccp(0.5,0.5));
            gouSp:setPosition(ccp(iconSp:getContentSize().width*0.5,iconSp:getContentSize().height*0.5))
            iconSp:addChild(gouSp)
        end

        if drawEd==false and canDraw==true then
            --可领取特效
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(iconSp:getPositionX(),iconSp:getPositionY()+30)
            topBkg:addChild(lightSp, 1)
            -- 缩放
            local lightScale = 100 / lightSp:getContentSize().width
            lightSp:setScale(lightScale)
            local acRotate = CCRotateBy:create(1, 90)
            local acForever = CCRepeatForever:create(acRotate)
            lightSp:runAction(acForever)
        end

        local by=-43+3
        local by2=23-3
        if k1%2==1 then
            by=20-3
            by2=30-3
        end
        local bstr="acCwdfs_numBkg.png"
        if canDraw==false then
            bstr="acCwdfs_numBkg2.png"
        end
        local numBkg = CCSprite:createWithSpriteFrameName(bstr);
        numBkg:setAnchorPoint(ccp(0.5,0));
        numBkg:setPosition(posx,centerY+by)
        numBkg:setFlipY(not (k1%2==1))
        topBkg:addChild(numBkg,3)

        local numLb2=GetTTFLabel(v1.point,20)
        numLb2:setAnchorPoint(ccp(0.5,0.5))
        numLb2:setPosition(G_getW(numBkg)*0.5,G_getH(numBkg)*0.5)
        numBkg:addChild(numLb2,3)

        if canDraw==false then
            numLb2:setColor(G_ColorRed)
        end

        local pointPic = "acCwdfs_point"..(canDraw==false and 1 or 2)..".png"
        G_addSp(proBarSp, ccp(proW/8*k1, G_getH(proBarSp)/2), pointPic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=100})
    end

    local scoreBgSp = G_addSp(topBkg, ccp(G_getW(topBkg)/2, G_getH(topBkg)+10), "acCwdfs_scoreTitle.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=100})

    local titleLb=G_addLb(scoreBgSp, ccp(G_getW(scoreBgSp)/2, G_getH(scoreBgSp)/2), getlocal("ac_cwdfs_lab1",{vo.score}), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})

    self:initMid(cell,topBkg:getPositionY()-topBkg:getContentSize().height)
    self:initBtn(cell)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end


function acCwdfsDialog:initMid(cell,sy)
    local vo=acCwdfsVoApi:getAcVo()
    local cfg=vo.acCfg
    local cellW=G_SW
    local cellH=sy-30

    local midTitleBg = CCSprite:createWithSpriteFrameName("acCwdfs_rwdTitle.png")
    midTitleBg:setPosition(cellW*0.5,sy)
    midTitleBg:setAnchorPoint(ccp(0.5, 1))
    cell:addChild(midTitleBg)

    local titleLb=GetTTFLabel(getlocal("ac_cwdfs_lab2"),G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(midTitleBg:getContentSize().width*0.5,midTitleBg:getContentSize().height*0.5)
    midTitleBg:addChild(titleLb)
    titleLb:setColor(ccc3(251,233,173))

    sy=sy-midTitleBg:getContentSize().height

    local function rewardRecordsHandler()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then 
                if sData.data.report ==nil or #sData.data.report ==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end
                local td = acCwdfsLogDialog:new()
                td:init(self.layerNum+1,nil,sData.data.report)
            end
        end
        socketHelper:cwdfs_getReportLog(callback)
    end
    local recordBtn=GetButtonItem6("adj_icon_record.png",rewardRecordsHandler,nil,nil,11)
    recordBtn:setAnchorPoint(ccp(0,1))
    local recordMenu=CCMenu:createWithItem(recordBtn)
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    recordMenu:setPosition(20,sy+15)
    cell:addChild(recordMenu)

    local function jfClkFun()
        local td = acCwdfsJFDialog:new()
        td:init(self.layerNum+1,nil,cfg.taskList)
    end

    local propNumBgSp = G_addSp(cell, ccp(cellW-40, sy+15-G_getH(recordBtn)/2), "newUI_numBkg.png", {layerNum=self.layerNum, touchNum=6, callFun=jfClkFun, anchorCcp=ccp(1,0.5), childNum=10})

    G_addSp(propNumBgSp, ccp(0, G_getH(propNumBgSp)/2), "acCwdfs_jf.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.5})

    G_addLb(propNumBgSp, ccp(G_getW(propNumBgSp)/2, G_getH(propNumBgSp)/2), vo.point, 20, {anchorCcp=ccp(0.5, 0.5)})

    G_addSp(propNumBgSp, ccp(G_getW(propNumBgSp), G_getH(propNumBgSp)/2), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=jfClkFun, anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})

    sy=sy-180
    local info,idxTb=acCwdfsVoApi:getCurList(self.pageNum)
    local posTb={ccp(cellW*0.2,sy), ccp(cellW*0.5,sy+50), ccp(cellW*0.8,sy)}
    local scaleTb={0.7, 0.9, 0.7}
    local rdTb={FormatItem(info[1].reward)[1], FormatItem(info[2].reward)[1], FormatItem(info[3].reward)[1]}

    for ii=1,3 do
        local itemBkg = CCSprite:createWithSpriteFrameName("acCwdfs_itemBkg.png")
        local itemBkgW=itemBkg:getContentSize().width
        local itemBkgH=itemBkg:getContentSize().height
        itemBkg:setAnchorPoint(ccp(0.5,0.5))
        -- itemBkg:setOpacity(255*0.7)
        itemBkg:setPosition(posTb[ii])
        itemBkg:setScale(scaleTb[ii])
        cell:addChild(itemBkg)

        local item1,scale1=G_getItemIcon(rdTb[ii],100,true,self.layerNum,nil,nil,nil,nil,nil,true)
        item1:setAnchorPoint(ccp(0.5,0.5))
        item1:setPosition(itemBkgW*0.5,itemBkgH-80)
        item1:setTouchPriority(-(self.layerNum-1)*20-2);
        itemBkg:addChild(item1)

        local bigr=vo.bigrd[idxTb[ii]]
        local itemProStr=""
        if bigr[2]==1 then
            itemProStr=getlocal("ac_cwdfs_lab10")
        else
            itemProStr=getlocal("ac_cwdfs_lab9",{bigr[1],cfg.powerList[idxTb[ii]].maxPower})
        end
        local itemProLb=GetTTFLabelWrap(itemProStr,G_getLS(22,16),CCSize(itemBkgW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        itemProLb:setAnchorPoint(ccp(0.5,0))
        itemProLb:setPosition(itemBkgW*0.5,15)
        itemBkg:addChild(itemProLb)
    end


    local len=#cfg.powerList
    local function leftPageHandler()
        self.pageNum=self.pageNum-1
        print("r......",self.pageNum)
        if self.pageNum<1 then
            self.pageNum=len
        end
        self:updateUI()
    end

    local leftBtn=GetButtonItem6("newUI_arrow_left.png",leftPageHandler)
    leftBtn:setAnchorPoint(ccp(0.5,0.5))
    local leftMenu=CCMenu:createWithItem(leftBtn)
    leftMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    leftMenu:setPosition(30,sy)
    cell:addChild(leftMenu)

    local posX,posY=leftMenu:getPosition()
    local posX2=posX+5

    local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
    local fadeIn=CCFadeIn:create(0.5)
    local carray=CCArray:create()
    carray:addObject(mvTo)
    carray:addObject(fadeIn)
    local spawn=CCSpawn:create(carray)

    local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
    local fadeOut=CCFadeOut:create(0.5)
    local carray2=CCArray:create()
    carray2:addObject(mvTo2)
    carray2:addObject(fadeOut)
    local spawn2=CCSpawn:create(carray2)

    local seq=CCSequence:createWithTwoActions(spawn2,spawn)
    leftMenu:runAction(CCRepeatForever:create(seq))

    local function rightPageHandler()
        print("l.....",self.pageNum)
        self.pageNum=self.pageNum+1
        if self.pageNum>len then
            self.pageNum=1
        end
        self:updateUI()
    end
    local rightBtn=GetButtonItem6("newUI_arrow_left.png",rightPageHandler)
    rightBtn:setRotation(180)
    rightBtn:setAnchorPoint(ccp(0.5,0.5))
    local rightMenu=CCMenu:createWithItem(rightBtn)
    rightMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(rightMenu)
    rightMenu:setPosition(ccp(cellW-30,leftMenu:getPositionY()))

    local posX,posY=rightMenu:getPosition()
    local posX2=posX-5

    local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
    local fadeIn=CCFadeIn:create(0.5)
    local carray=CCArray:create()
    carray:addObject(mvTo)
    carray:addObject(fadeIn)
    local spawn=CCSpawn:create(carray)

    local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
    local fadeOut=CCFadeOut:create(0.5)
    local carray2=CCArray:create()
    carray2:addObject(mvTo2)
    carray2:addObject(fadeOut)
    local spawn2=CCSpawn:create(carray2)

    local seq=CCSequence:createWithTwoActions(spawn2,spawn)
    rightMenu:runAction(CCRepeatForever:create(seq))
    
end

function acCwdfsDialog:initBtn(cell)
    local vo=acCwdfsVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=acCwdfsVoApi:getCurList(self.pageNum)[2]
    local cost1,cost2=info.cost1,info.cost2
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local cost= tag==1 and cost1 or cost2

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.cwdfs then
                    acCwdfsVoApi:updata(sData.data.cwdfs)
                    self:addFly(sData.data.cwdfs.lk)

                    FormatItem2(sData.data.cwdfs.r,true,true)
                    G_dadian2("ac_cwdfs_"..self.pageNum,tag==1 and 1 or 10)
                end
                
                self:updateUI()
            end
        end

        socketHelper:cwdfs_enery(self.pageNum,tag,getRawardCallback)
    end

    local btnY=G_is5x(50,0)
    local btnItem1=GetButtonItem6("acCwdfs_btn1.png",btnClick,getlocal("ac_cwdfs_btn1"),G_getLS(22,18),nil,nil,nil,nil,G_ColorBlack)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    btnItem1:setTag(1)
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,btnY))
    cell:addChild(btn1)

    local goldIconAddH=0
    local goldIcon1 = CCSprite:createWithSpriteFrameName("acCwdfs_jf.png")
    goldIcon1:setAnchorPoint(ccp(1,0.5))
    goldIcon1:setScale(0.35)
    goldIcon1:setPosition(btnItem1:getContentSize().width/2-10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(cost1, 22)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)

    local curMaxNum=cfg.powerList[self.pageNum].maxPower-vo.bigrd[self.pageNum][1]
    if cost1>vo.point or curMaxNum<cost1 then
        btnItem1:setEnabled(false)
    end

    local btnItem2=GetButtonItem6("acCwdfs_btn2.png",btnClick,getlocal("ac_cwdfs_btn2"),G_getLS(22,18),nil,nil,nil,nil,G_ColorBlack)
    btnItem2:setTag(2)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,btnY))
    cell:addChild(btn2)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("acCwdfs_jf.png")
    goldIcon2:setAnchorPoint(ccp(1,0.5))
    goldIcon2:setScale(0.35)
    goldIcon2:setPosition(btnItem2:getContentSize().width/2-10,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(cost2, 22)
    costLb2:setAnchorPoint(ccp(0,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)

    if cost2>vo.point or curMaxNum<cost2 then
        btnItem2:setEnabled(false)
    end
end

function acCwdfsDialog:addFly(num)
    local function flyFun()
        if self.flyLb then
            self.flyLb:removeFromParentAndCleanup(true)
            self.flyLb=nil
        end
        if num<1 then
            return
        end
        num=num-1
        local titleLb=GetTTFLabel("x2",35)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(G_VisibleSizeWidth*0.5,200)
        self.bgLayer:addChild(titleLb)
        titleLb:setColor(G_ColorYellow)
        self.flyLb=titleLb

        local callFunc=CCCallFunc:create(flyFun)
        local moveby=CCMoveBy:create(0.5,CCPointMake(0,100))
        local acArr=CCArray:create()
        acArr:addObject(moveby)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        titleLb:runAction(seq)

        local fadeOut=CCFadeOut:create(0.5)
        local acArr2=CCArray:create()
        acArr2:addObject(fadeOut)
        local seq2=CCSequence:create(acArr2)
        titleLb:runAction(seq2)
    end
    flyFun()
end

function acCwdfsDialog:updateUI()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acCwdfsDialog:doSendOnClose()
    local vo=acCwdfsVoApi:getAcVo()
    if vo and self.pageInitNum and self.pageNum ~= self.pageInitNum then
        local key="ac_cwdfs@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
        CCUserDefault:sharedUserDefault():setStringForKey(key,vo.st.."_"..self.pageNum)
        CCUserDefault:sharedUserDefault():flush()
    end
    self.pageInitNum = nil
end

function acCwdfsDialog:dispose() 
    if self.flyLb then
        self.flyLb:stopAllActions()
        self.flyLb:removeFromParentAndCleanup(true)
        self.flyLb=nil
    end
    G_rp("public/acCwdfs/acCwdfsImage")
    G_rp("boatImage/mainUi/activity/acMonthlysign")
end
