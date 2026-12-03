acHqwyDialog=commonDialog:new()

function acHqwyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.selectIdx=acHqwyVoApi:getNumDayOfActive()
    return nc
end

function acHqwyDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.hqwy then
            acHqwyVoApi:updata(sData.data.hqwy)
            self:initLayer()
            self:updateUI()
        end
    end
    socketHelper:hqwy_refresh(realSwitchSubTab)
end

function acHqwyDialog:initLayer()
    local vo = acHqwyVoApi:getAcVo()
    local cfg = vo.acCfg

    local bgPath = "public/achdwyBkg.jpg"
    local boxPicStr = "achdwy_box.png"
    if cfg and cfg.version and cfg.version == 2 then
        bgPath = "public/achdwyBkg_v"..cfg.version..".png"
        boxPicStr = "achdwy_box_v"..cfg.version..".png"
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create(bgPath)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-90)
    self.bgLayer:addChild(towerBg,3)
    self.towerBg=towerBg

    local bkgW=towerBg:getContentSize().width
    local bkgH=towerBg:getContentSize().height

    local cx=bkgW-148
    local cy=170

    local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    lightSp:setPosition(ccp(cx,cy))
    towerBg:addChild(lightSp)
    -- lightSp:setScale(0.8)

    local acRotate = CCRotateBy:create(1,90)
    local acForever = CCRepeatForever:create(acRotate)
    lightSp:runAction(acForever)

    local function showFun()
        local td = acHqwySelectDialog:new()
        td:init(self.layerNum+1)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName(boxPicStr,showFun)
    boxSp:setTouchPriority(-(self.layerNum-1)*20-5)
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition(cx,cy)
    towerBg:addChild(boxSp)

    local boxLb = GetTTFLabel(getlocal("ac_hqwy_lab6"),G_getLS(22,18))
    boxLb:setAnchorPoint(ccp(0.5,1))
    boxLb:setPosition(boxSp:getPositionX()+5,boxSp:getPositionY()-boxSp:getContentSize().height*0.5+5)
    towerBg:addChild(boxLb,3)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr
        if vo and vo.version and (vo.version==3 or vo.version==5 or vo.version==7 or vo.version==8) then
            tabStr = {"\n",getlocal("ac_hqwy_info5"),"\n",getlocal("ac_hqwy_info4",{cfg.exchangeLimit,cfg.pointNeed}),"\n",getlocal("ac_hqwy_info3_v2"),"\n",getlocal("ac_hqwy_info2_v2"),"\n",getlocal("ac_hqwy_info1_v2"),"\n"}
        elseif vo and vo.version and vo.version == 19 then
            tabStr = {"\n",getlocal("ac_hqwy_info5"),"\n",getlocal("ac_hqwy_info4",{cfg.exchangeLimit,cfg.pointNeed}),"\n",getlocal("ac_hqwy_info3_v3"),"\n",getlocal("ac_hqwy_info2_v3"),"\n",getlocal("ac_hqwy_info1_v3"),"\n"}
        else
            tabStr = {"\n",getlocal("ac_hqwy_info5"),"\n",getlocal("ac_hqwy_info4",{cfg.exchangeLimit,cfg.pointNeed}),"\n",getlocal("ac_hqwy_info3"),"\n",getlocal("ac_hqwy_info2"),"\n",getlocal("ac_hqwy_info1"),"\n"}
        end
        
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(bkgW-10,bkgH-10)
    towerBg:addChild(menuDesc)

    local titleBkg = CCSprite:createWithSpriteFrameName("achdwy_tbkg.png");
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(0, bkgH)
    titleBkg:setScaleX(3)
    towerBg:addChild(titleBkg)
    self.towerBg=towerBg

    local titleLb = GetTTFLabelWrap(getlocal("ac_hqwy_lab1"),G_getLS(25,20),CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,1))
    titleLb:setPosition(5,bkgH-5)
    towerBg:addChild(titleLb)

    local titleLb2 = GetTTFLabelWrap(getlocal("ac_hqwy_lab3",{cfg.pointNeed}),G_getLS(22,18),CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb2:setAnchorPoint(ccp(0,1))
    titleLb2:setPosition(5,bkgH-40)
    titleLb2:setColor(ccc3(243,209,92))
    towerBg:addChild(titleLb2)

    local descBkg = CCSprite:createWithSpriteFrameName("achdwy_descBkg.png");
    descBkg:setAnchorPoint(ccp(0,0))
    descBkg:setPosition(0, 0)
    descBkg:setScaleX(600/descBkg:getContentSize().width)
    descBkg:setScaleY(90/descBkg:getContentSize().height)
    towerBg:addChild(descBkg)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLb = GetTTFLabelWrap(getlocal("activity_timeLabel").."\n"..timeStr, 18,CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0, 0))
    timeLb:setPosition(5,46)
    towerBg:addChild(timeLb)

    local descLb = GetTTFLabelWrap(getlocal("ac_hqwy_lab2",{cfg.dayLimit}),18,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0))
    descLb:setPosition(5,0)
    descLb:setColor(ccc3(243,209,92))
    towerBg:addChild(descLb)

    local function exFun()
        local six,exNum=self:getExNum()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.hqwy then
                acHqwyVoApi:updata(sData.data.hqwy)
                FormatItem2(sData.data.hqwy.r,true,true)
                self:updateUI()
                G_dadian2("ac_hqwy_dh",exNum)
            end
        end
        local function exFun()
            socketHelper:hqwy_exchange(realSwitchSubTab)
        end

        local td = acHqwySureDialog:new()
        local rdTb=FormatItem(cfg.specialAward[six][1].reward)
        td:init(self.layerNum+1,exFun,rdTb)
    end
    local exchangeBtn = LuaCCSprite:createWithSpriteFrameName("achdwy_btn4.png",exFun)
    exchangeBtn:setAnchorPoint(ccp(1,0))
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    exchangeBtn:setPosition(bkgW-10, 2)
    towerBg:addChild(exchangeBtn)
    self.exBtn=exchangeBtn

    local btnLb = GetTTFLabel(getlocal("activity_loversDay_tab2"),G_getLS(22,18))
    btnLb:setAnchorPoint(ccp(0.5,0.5))
    btnLb:setPosition(exchangeBtn:getContentSize().width*0.5,exchangeBtn:getContentSize().height*0.5)
    exchangeBtn:addChild(btnLb)

    local jfLb = GetTTFLabel("x"..vo.score,25)
    jfLb:setAnchorPoint(ccp(0,0))
    jfLb:setPosition(200,120)
    towerBg:addChild(jfLb)
    self.jfLb=jfLb  

    local titleBkg2 = CCSprite:createWithSpriteFrameName("achdwy_tbkg2.png");
    titleBkg2:setAnchorPoint(ccp(0,1))
    titleBkg2:setPosition(0,0)
    towerBg:addChild(titleBkg2)

    local vStr=getlocal("ac_hqwy_lab4")
    if vo.ver==3 or vo.version==7 or vo.version==8 then
        vStr=getlocal("ac_hqwy_lab4_v2")
    elseif vo.version == 19 then
        vStr=getlocal("ac_hqwy_lab4_v3")
    end
    local titleLb2 = GetTTFLabel(vStr,G_getLS(22,16))
    titleLb2:setAnchorPoint(ccp(0.5,0.5))
    titleLb2:setPosition(titleBkg2:getContentSize().width*0.5,titleBkg2:getContentSize().height*0.5)
    titleBkg2:addChild(titleLb2)    

    self.tvH=100
    local tvCellW=600
    local tvLen=#cfg.taskList
    self.tvW=tvLen*(tvCellW+5)
    local msy=towerBg:getPositionY()-towerBg:getContentSize().height-self.tvH-60

    -- local tvBkg = CCSprite:createWithSpriteFrameName("achdwy_eff.png");
    -- tvBkg:setAnchorPoint(ccp(0.5,1))
    -- tvBkg:setPosition(G_VisibleSizeWidth*0.5,msy-80)
    -- self.bgLayer:addChild(tvBkg)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(600,self.tvH), nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setPosition(ccp(20, msy+20))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,towerBg:getPositionY()-msy))
    maskBkg:setOpacity(0)
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setPosition(0,msy)
    self.bgLayer:addChild(maskBkg, 2);

    self.tvH2=160
    self.tvLen2=#cfg.taskList[self.selectIdx]
    local function callBack2(...)
        return self:eventHandler2(...)
    end
    local hd2 = LuaEventHandler:createHandler(callBack2)
    self.tv2 = LuaCCTableView:createWithEventHandler(hd2, CCSizeMake(600,msy-20), nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv2:setPosition(ccp(20, 30))
    self.tv2:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv2)
end

function acHqwyDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo = acHqwyVoApi:getAcVo()
    local cfg = vo.acCfg
    local btnScale=1

    local len=5
    local sx=-20
    --策划再三要写死，不是5就是7，不做通用处理
    if #cfg.taskList>5 then
        len=7
        sx=-60
    end

    local mW=20
    if len==7 then
        len=5
    end
    for k,v in pairs(cfg.taskList) do
        local isLock=k>acHqwyVoApi:getNumDayOfActive()
        local function clkFun(a,b,c)
            local tag=c
            if tag==self.selectIdx or isLock==true then
                return
            end
            self.selectIdx=tag
            self:updateUI()
        end

        local btnPic=""
        local fcolor=ccc3(255,255,255)
        local btnLby=0
        if isLock==true then
            btnPic="achdwy_btn3.png"
            fcolor=ccc3(107,116,121)
        else
            if k==self.selectIdx then
                btnLby=8
                btnPic="achdwy_btn2.png"
                fcolor=ccc3(255,255,255)
            else
                btnPic="achdwy_btn1.png"
                fcolor=ccc3(47,135,212)
            end
        end
        local btn = LuaCCSprite:createWithSpriteFrameName(btnPic,clkFun)
        local btnW=85
        local btnX=k*(btnW+mW)+sx
        btn:setAnchorPoint(ccp(0.5,0))
        btn:setTag(k)
        btn:setScaleX(btnScale)
        btn:setTouchPriority(-(self.layerNum-1)*20-4)
        btn:setPosition(btnX, 0)
        cell:addChild(btn)

        local btnLb = GetTTFLabel(getlocal("ac_hqwy_lab8",{k}),G_getLS(20,16))
        btnLb:setAnchorPoint(ccp(0.5,0))
        btnLb:setPosition(btn:getPositionX(),25+btnLby)
        btnLb:setColor(fcolor)
        cell:addChild(btnLb,2)

        local canDraw,canDrawTb=acHqwyVoApi:getCanDrawTb()

        local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
        tipSp:setAnchorPoint(CCPointMake(0,1))
        tipSp:setScale(0.6)
        tipSp:setPosition(btnX-40,80)
        cell:addChild(tipSp)
        tipSp:setVisible(canDrawTb[k]>0)

        local lockSp = CCSprite:createWithSpriteFrameName("achdwy_lock.png")
        lockSp:setAnchorPoint(CCPointMake(1,1))
        lockSp:setPosition(btnX+40,80)
        cell:addChild(lockSp)
        lockSp:setVisible(isLock)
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

function acHqwyDialog:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen2
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(600,self.tvH2)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo = acHqwyVoApi:getAcVo()
    local cfg = vo.acCfg
    local taskCfg=cfg.taskList[self.selectIdx][idx+1]
    local taskInfo=vo.tasks[self.selectIdx][idx+1]

    local cellW=600
    local cellH=self.tvH2-5
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(cellW, cellH))
    backSprie:setAnchorPoint(ccp(0, 0))
    backSprie:setPosition(0,5)
    cell:addChild(backSprie)

    local titleBkg = LuaCCSprite:createWithSpriteFrameName("achdwy_titleBkg.png",function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(2,cellH-2)
    backSprie:addChild(titleBkg)

    local maxNum=taskCfg.num
    local curNum=taskInfo[1] or 0
    if idx==0 then
        if taskCfg.type=="xf" then
            curNum=vo.gold
        else
            curNum=vo.gems
        end
    end
    curNum=math.min(curNum,maxNum)
    local taskName=G_getTaskName(taskCfg.type,{curNum,maxNum})
    local titleLb = GetTTFLabelWrap(taskName,G_getLS(22,16),CCSizeMake(580,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(10,titleBkg:getContentSize().height*0.5)
    -- titleLb:setColor(ccc3(101,227,254))
    titleBkg:addChild(titleLb)

    local rdTb=FormatItem(taskCfg.reward,true,true)
    for x,y in pairs(rdTb) do
        if y.type=="hqwy" then
            y.index=-1
        end
    end
    local function sortAsc(a, b)
        if a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(rdTb,sortAsc)

    for k,v in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)--, nil,nil,nil,nil,nil,true)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10+(k-1)*90,15)
        cell:addChild(icon)

        local numLabel=GetTTFLabel("x"..FormatNumber(v.num),25)
        numLabel:setAnchorPoint(ccp(1,0))
        numLabel:setPosition(icon:getContentSize().width-10,0)
        icon:addChild(numLabel,1)
        numLabel:setScaleX(0.8/iconScale)
        numLabel:setScaleY(0.8/iconScale)
    end

    local function drawFun()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.hqwy then
                acHqwyVoApi:updata(sData.data.hqwy)
                FormatItem2(sData.data.hqwy.r,true,true)
                self:updateUI()
                G_dadian2("ac_hqwy_"..self.selectIdx.."_"..(idx+1),1)
            end
        end
        socketHelper:hqwy_reward(self.selectIdx,idx+1,taskCfg.type,realSwitchSubTab)
    end
    local function gotoFun()
        G_goToDialog(taskCfg.type,self.layerNum+1,true)
    end
    local drawBtn
    if taskInfo[2]==1 then
        drawBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",drawFun,3,getlocal("backstage30309"),25)
        drawBtn:setEnabled(false)
    elseif taskInfo[2]==0 and curNum>=maxNum then
        drawBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",drawFun,3,getlocal("ac_anniversary2_btn_get"),25)
    else
        drawBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",gotoFun,3,getlocal("ac_lighttower_tab1_btn2"),25)
    end
    drawBtn:setAnchorPoint(ccp(1,0))
    drawBtn:setScale(0.8)
    local drawMenu=CCMenu:createWithItem(drawBtn);
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    drawMenu:setPosition(cellW-20,25)
    cell:addChild(drawMenu)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acHqwyDialog:updateUI()
    local vo = acHqwyVoApi:getAcVo()
    local cfg = vo.acCfg

    if self.jfLb==nil then
        return
    end

    -- print("updateUI.......",vo.exchange,vo.score,vo.exchange>=cfg.exchangeLimit,vo.score<cfg.specialAward[1][1].point,acHqwyVoApi:getNumDayOfActive()<cfg.dayLimit)
    if vo.exchange>=cfg.exchangeLimit or vo.score<cfg.specialAward[1][1].point or acHqwyVoApi:getNumDayOfActive()<cfg.dayLimit then
        if vo.exchange>=cfg.exchangeLimit then
            local drawLb = GetTTFLabel(getlocal("ac_anniversary2_btn_got"),G_getLS(20,16))
            drawLb:setAnchorPoint(ccp(1,0))
            drawLb:setPosition(self.exBtn:getPositionX(),self.exBtn:getPositionY()+10)
            self.towerBg:addChild(drawLb)
        end
        self.exBtn:setPosition(9999, 2)
    else
        self.exBtn:setPosition(self.towerBg:getContentSize().width-10, 2)
    end

    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    self.tvLen2=#cfg.taskList[self.selectIdx]
    self.tv2:reloadData()

    self.jfLb:setString("x"..vo.score)

    -- if self.itemLb then
    --     self.itemLb:removeFromParentAndCleanup(true)
    --     self.itemLb=nil
    -- end

    -- local six,exNum=self:getExNum()
    -- local itemLb = GetTTFLabel("x"..exNum,25)
    -- itemLb:setAnchorPoint(ccp(1,1))
    -- itemLb:setPosition(520,135)
    -- self.towerBg:addChild(itemLb,1)
    -- self.itemLb=itemLb
end

function acHqwyDialog:getExNum()
    local vo = acHqwyVoApi:getAcVo()
    local cfg = vo.acCfg
    local function findIdx()
        local ixs=1
        for k,v in pairs(cfg.specialAward) do
            if vo.score>=v[1].point then
                ixs=k
            end
        end
        return ixs
    end

    local six=findIdx()
    local exNum=math.floor(vo.score/cfg.specialAward[six][1].point)
    return six,exNum
end

function acHqwyDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end