acJzxlTab1 ={}
function acJzxlTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.sid=2
    self.curState=-1
    return nc;

end

function acJzxlTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.isToday=acJzxlVoApi:isFree()

    local function touchLuaSpr()
        if self.showReward then
            FormatItem2(self.showReward,nil,true)
            self.showReward=nil
        end
        self:updateUI()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    self:initTableView()
    return self.bgLayer
end

function acJzxlTab1:initTableView()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ship/tankRestraint.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBoat/boatBuffSkill.plist")
    --新版战斗图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage3.plist")

    if G_isPressedPkg()==true then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBoat/boat5Image.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBoat/boat9Image.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBoat/boat33Image.plist")
    else
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/boat/boat5Image.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/boat/boat9Image.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/boat/boat33Image.plist")

        -- if tid==3 or (tid>=11 and tid<=15) then
        -- end 
    end

    local addH=-30
    if G_isIphone5()==false then
        addH=30
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/acJzxlBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0,1))
    bg:setPosition(20,G_VisibleSizeHeight-320+addH)
    self.bgLayer:addChild(bg)

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(595,417),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(bg:getPositionX(),bg:getPositionY()-bg:getContentSize().height))
    self.bgLayer:addChild(self.tv)

    self.sid=2
    self:initShenHe()
    self:initTitle()
    self:initBtn()
    self:initSelectBtn()
    self:updateUI()
end

function acJzxlTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(595,417)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    if self.curState==1 then
        self:playEff1(cell,overHandler)
    elseif self.curState==2 then
        self:playEff2(cell,overHandler)
    elseif self.curState==3 then
        self:playEff3(cell,overHandler)
    else
        if self.sid==1 then
            self:playEff1(cell,function()end,true)
        elseif self.sid==2 then
            self:playEff2(cell,function()end,true)
        elseif self.sid==3 then
            self:playEff3(cell,function()end,true)
        end
        --clear
        return cell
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

function acJzxlTab1:setWarter(parent,pos)
    local mzArr=CCArray:create()
    local wave1 = CCSprite:createWithSpriteFrameName("newBoatDie_wave_1.png")
    for kk=1,10 do
        local nameStr="newBoatDie_wave_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        mzArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(mzArr)
    animation:setDelayPerUnit(0.08)
    local animate=CCAnimate:create(animation)
    wave1:runAction(CCRepeatForever:create(animate))
    wave1:setAnchorPoint(ccp(0.5,0.5))
    wave1:setScale(2)
    wave1:setPosition(pos)
    parent:addChild(wave1)

    return wave1
end

function acJzxlTab1:flyFont(cell,flyP,dealyNum)
    local vo=acJzxlVoApi:getAcVo()
    local fNum="+"..tostring(vo.score)
    local lab=GetBMLabel(fNum,G_FontSrc,20)
    lab:setAnchorPoint(ccp(0.5,0.5))
    lab:setPosition(flyP.x,flyP.y-100)
    cell:addChild(lab)
    lab:setVisible(false)

    local function callFun1()
        self:updateUI()
        if self.showReward then
            FormatItem2(self.showReward,nil,true)
            self.showReward=nil
        end
    end
    local function callFun2()
        lab:setVisible(true)
    end
    local call1= CCCallFunc:create(callFun1)
    local call2= CCCallFunc:create(callFun2)
    local delayTime = CCDelayTime:create(0.2);

    local moveTo1=CCMoveTo:create(0.3,CCPointMake(flyP.x,flyP.y))
    local scale1 = CCScaleTo:create(0.3,1)
    local carray1=CCArray:create()
    carray1:addObject(moveTo1)
    carray1:addObject(scale1)
    local spa1=CCSpawn:create(carray1)

    local move2=CCMoveTo:create(0.4,CCPointMake(flyP.x,flyP.y+100))
    local fade2=CCFadeTo:create(0.4,0)
    local carray2=CCArray:create()
    carray2:addObject(move2)
    carray2:addObject(fade2)
    local spa2=CCSpawn:create(carray2)

    local delayTime3 = CCDelayTime:create(dealyNum or 0.1);
    local acArr=CCArray:create()
    acArr:addObject(delayTime3)
    acArr:addObject(call2)
    acArr:addObject(spa1)
    acArr:addObject(delayTime)
    acArr:addObject(spa2)
    acArr:addObject(call1)
    local seq=CCSequence:create(acArr)
    lab:runAction(seq)
end

function acJzxlTab1:playEff1(cell,overHandler,isStop)
    -- local tankIdTb={10054,10064,10074,10083}
    local vo=acJzxlVoApi:getAcVo()
    local idTb={10001,10002,10003,10074,10094}
    local sr=vo.score or 1
    local tankId=idTb[math.ceil(sr/2)]
    local tankIdTb={tankId,tankId,tankId}

    local posTb={ccp(100,100),ccp(120,220),ccp(220,120)}

    local boatNode=CCNode:create()
    boatNode:setAnchorPoint(ccp(0,0))
    boatNode:setPosition(ccp(-300,280))
    cell:addChild(boatNode)

    for k1=1,3 do
        self:setWarter(boatNode,posTb[k1])

        local pic = tankCfg[tankIdTb[k1]].iconBig
        local shipSp=LuaCCSprite:createWithSpriteFrameName(pic,function()end)
        shipSp:setAnchorPoint(ccp(0.5,0.5))
        shipSp:setFlipX(true)
        shipSp:setScale(0.3)
        shipSp:setPosition(posTb[k1])
        boatNode:addChild(shipSp)
    end

    local daoSp = LuaCCSprite:createWithSpriteFrameName("acJzxl_dao1.png",function()end)
    daoSp:setAnchorPoint(ccp(1,0.5))
    daoSp:setPosition(G_VisibleSizeWidth-80,280)
    cell:addChild(daoSp)

    local function callFun2()
        local centerP=ccp(daoSp:getPositionX()-daoSp:getContentSize().width*0.5,daoSp:getPositionY())
        --def
        self:addRestraintAni(1,ccp(centerP.x-50,centerP.y+50),cell)
        self:addRestraintAni(1,ccp(centerP.x+50,centerP.y-50),cell,0.3)
        self:addRestraintAni(1,centerP,cell,0.5)
        -- daoSp:initWithSpriteFrameName("acJzxl_dao2.png")
        -- daoSp:setAnchorPoint(ccp(1,0.5))
        -- daoSp:setPosition(G_VisibleSizeWidth-80,280)
        --piao
        self:flyFont(cell,centerP,0.6)
    end

    local function callFun1()
        --att
        self:addRestraintAni(2,ccp(posTb[1].x+30,posTb[1].y+10),cell)
        self:addRestraintAni(2,ccp(posTb[2].x+30,posTb[2].y+10),cell,0.3)
        self:addRestraintAni(2,ccp(posTb[3].x+30,posTb[3].y+10),cell,0.5)
        local acArr2 = CCArray:create()
        local delayTime2 = CCDelayTime:create(0.08*10+0.3)
        local callBackFun2 = CCCallFunc:create(callFun2)
        acArr2:addObject(delayTime2)
        acArr2:addObject(callBackFun2)
        local seq2 = CCSequence:create(acArr2)
        boatNode:runAction(seq2)
    end
    --move
    local acArr = CCArray:create()
    local callBackFun = CCCallFunc:create(callFun1)
    local moveTo = CCMoveTo:create(1,ccp(0,0))
    acArr:addObject(moveTo)
    acArr:addObject(callBackFun)
    local seq = CCSequence:create(acArr)
    if isStop==nil then
        boatNode:runAction(seq)
    end
end

function acJzxlTab1:playEff2(cell,overHandler,isStop)
    -- local tankIdTb={10054,10064,10074,10083}
    
    local tankIdTb={"t5_2.png","t33_2.png","t9_2.png"}
    local tankIdTb2={"t5_1.png","t33_1.png","t9_1.png"}

    local posTb={ccp(100,100),ccp(120,220),ccp(220,100)}

    local boatNode=CCNode:create()
    boatNode:setAnchorPoint(ccp(0,0))
    boatNode:setPosition(ccp(150,20))
    cell:addChild(boatNode)

    local shipSpTb={}
    local warterTb={}
    for k1=1,3 do
        warterTb[k1]=self:setWarter(boatNode,posTb[k1])

        local pic = tankIdTb[k1]
        local shipSp=LuaCCSprite:createWithSpriteFrameName(pic,function()end)
        shipSp:setAnchorPoint(ccp(0.5,0.5))
        -- shipSp:setFlipX(true)
        shipSp:setScale(0.7)
        shipSp:setPosition(posTb[k1])
        boatNode:addChild(shipSp)
        shipSpTb[k1]=shipSp
    end

    local function callFun2()
        local centerP=ccp(300,300)
        --piao
        self:flyFont(cell,centerP)
    end

    local function callFun1()
        local vo=acJzxlVoApi:getAcVo()
        local moveP=ccp(220-35*vo.score,100+16*vo.score)
        shipSpTb[3]:setPosition(moveP)
        warterTb[3]:setPosition(moveP)
        boatNode:setPosition(ccp(500,-200))
        shipSpTb[1]:initWithSpriteFrameName(tankIdTb2[1])
        shipSpTb[2]:initWithSpriteFrameName(tankIdTb2[2])
        shipSpTb[3]:initWithSpriteFrameName(tankIdTb2[3])
        --move2
        local acArr2 = CCArray:create()
        local callBackFun2 = CCCallFunc:create(callFun2)
        local moveTo2 = CCMoveTo:create(1,ccp(300,0))
        local delayTime2 = CCDelayTime:create(0.2)
        local moveTo22 = CCMoveTo:create(1,ccp(-200,400))
        acArr2:addObject(moveTo2)
        acArr2:addObject(delayTime2)
        acArr2:addObject(moveTo22)
        acArr2:addObject(callBackFun2)
        local seq2 = CCSequence:create(acArr2)
        boatNode:runAction(seq2)
    end
    --move1
    local acArr = CCArray:create()
    local callBackFun = CCCallFunc:create(callFun1)
    -- local moveTo1 = CCMoveTo:create(1,ccp(200,100))
    -- local delayTime1 = CCDelayTime:create(0.2)
    local moveTo11 = CCMoveTo:create(1,ccp(600,-200))
    local delayTime11 = CCDelayTime:create(0.2)
    -- acArr:addObject(moveTo1)
    -- acArr:addObject(delayTime1)
    acArr:addObject(moveTo11)
    acArr:addObject(delayTime11)
    acArr:addObject(callBackFun)
    local seq = CCSequence:create(acArr)
    if isStop==nil then
        boatNode:runAction(seq)
    end
end

function acJzxlTab1:playEff3(cell,overHandler,isStop)
    -- local tankIdTb={10054,10064,10074,10083}
    local vo=acJzxlVoApi:getAcVo()
    local idTb={{"t5_1.png","t33_1.png","t9_1.png"},{"t9_1.png","t5_1.png","t33_1.png"},{"t9_1.png","t5_1.png","t33_1.png"}}
    local sr=vo.score or 1
    local tankIdTb=idTb[math.ceil(sr/4)]
    local tankIdTb2={"t5_2.png","t33_2.png","t9_2.png"}

    local posTb={ccp(80,100),ccp(100,220),ccp(150,130)}

    local boatNode=CCNode:create()
    boatNode:setAnchorPoint(ccp(0,0))
    boatNode:setPosition(ccp(600,-200))
    cell:addChild(boatNode)

    for k1=1,3 do
        self:setWarter(boatNode,posTb[k1])

        local pic = tankIdTb[k1]
        local shipSp=LuaCCSprite:createWithSpriteFrameName(pic,function()end)
        shipSp:setAnchorPoint(ccp(0.5,0.5))
        -- shipSp:setFlipX(true)
        shipSp:setScale(0.7)
        shipSp:setPosition(posTb[k1])
        boatNode:addChild(shipSp)
    end

    for k2=1,3 do
        self:setWarter(cell,posTb[k2])

        local pic = tankIdTb2[k2]
        local shipSp=LuaCCSprite:createWithSpriteFrameName(pic,function()end)
        shipSp:setAnchorPoint(ccp(0.5,0.5))
        shipSp:setScale(0.7)
        shipSp:setPosition(posTb[k2])
        cell:addChild(shipSp)
    end

    local function callFun2()
        local centerP=ccp(100,150)
        --def
        self:addRestraintAni(1,ccp(posTb[1].x+380,posTb[2].y+30),cell)
        self:addRestraintAni(1,ccp(posTb[2].x+340,posTb[2].y-100),cell,0.3)
        self:addRestraintAni(1,ccp(posTb[3].x+350,posTb[2].y-65),cell,0.5)
        --piao
        self:flyFont(cell,ccp(posTb[2].x+340,posTb[2].y),0.6)
    end

    local function callFun1()
        --att
        self:addRestraintAni(2,ccp(posTb[1].x+30,posTb[1].y+10),cell)
        self:addRestraintAni(2,ccp(posTb[2].x+30,posTb[2].y+10),cell,0.3)
        self:addRestraintAni(2,ccp(posTb[3].x+30,posTb[3].y+10),cell,0.5)
        local acArr2 = CCArray:create()
        local delayTime2 = CCDelayTime:create(0.08*10+0.3)
        local callBackFun2 = CCCallFunc:create(callFun2)
        acArr2:addObject(delayTime2)
        acArr2:addObject(callBackFun2)
        local seq2 = CCSequence:create(acArr2)
        boatNode:runAction(seq2)
    end
    --move
    local acArr = CCArray:create()
    local callBackFun = CCCallFunc:create(callFun1)
    local moveTo = CCMoveTo:create(1,ccp(350,0))
    acArr:addObject(moveTo)
    acArr:addObject(callBackFun)
    local seq = CCSequence:create(acArr)
    if isStop==nil then
        boatNode:runAction(seq)
    end
end

--添加攻击防御特效 area==1
function acJzxlTab1:addRestraintAni(area,pos,cell,dealyNum)
    local sp=CCSprite:createWithSpriteFrameName("newDestory"..area.."_1.png")
    local pzArr=CCArray:create()

    if area == 1 then
        for kk=1,27 do
            local nameStr="newDestory2_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
    else
        for kk=1,20 do
            local nameStr="newFire1_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        sp:setFlipX(true)
    end

    

    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.08)
    local animate=CCAnimate:create(animation)
    sp:setPosition(pos)
    cell:addChild(sp)
    sp:setVisible(false)
    local  function callFun()
        sp:setVisible(true)
    end 
    local  subfunc=CCCallFunc:create(callFun);
    local aniArr=CCArray:create()
    local delayTime = CCDelayTime:create(dealyNum or 0.1);
    aniArr:addObject(delayTime)
    aniArr:addObject(subfunc)
    aniArr:addObject(animate)
    local seq=CCSequence:create(aniArr)
    sp:runAction(seq)
end

function acJzxlTab1:initTitle()
    local addY=0
    if G_isIphone5()==false and G_isIphoneX() == false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acJzxlVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_jzxl_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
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

function acJzxlTab1:initBtn()
    local vo=acJzxlVoApi:getAcVo()

    --two btn
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local isFree=acJzxlVoApi:isFree() and 1 or 0
        local num=tag==1 and 1 or 10
        local costNum=0
        if tag==1 then
            costNum=vo.cost1[self.sid]
        else
            costNum=vo.cost2[self.sid]
        end

        if (isFree==0 or (isFree==1 and self.sid~=2)) and costNum>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,costNum-playerVoApi:getGems(),self.layerNum+1,costNum,nil)
            return
        end

        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jzxl then
                acJzxlVoApi:updateData(sData.data.jzxl)

                local showReward=sData.data.jzxl.reward
                if isFree==0 or (isFree==1 and self.sid~=2) then
                    local playerGem=playerVoApi:getGems()
                    local costNum=(tag==1 and vo.cost1[self.sid] or vo.cost2[self.sid])
                    playerVoApi:setGems(playerGem-costNum)
                end

                if base.harmonyversion==1  and sData.data.jzxl.hReward then
                    local rd2=FormatItem(sData.data.jzxl.hReward[1])
                    local rd=rd2[1]
                    table.insert(showReward,sData.data.jzxl.hReward[1])
                end

                FormatItem2(showReward,true,nil)--添加,不显示
                self.showReward=showReward
                if self.touchDialogBg then
                    self.touchDialogBg:setPosition(0,0)
                end
                if self.bgLayer and self.tv then
                    self.tv:reloadData()
                end
                -- self:playEff()
                -- self:updateUI()
            end
        end
        self.curState=self.sid
        if self.sid~=2 then
            isFree=0
        end
        socketHelper:jzxl_lottery(num,isFree,self.sid,getRawardCallback)
    end 

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,22,11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,40))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=18
    local cost1=vo.cost1[self.sid]
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel(cost1, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,22)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,40))
    self.bgLayer:addChild(btn2)

    local cost2=vo.cost2[self.sid]
    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(cost2, 25)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)
    self.costLb2=costLb2

    local addH=-30
    if G_isIphone5()==false then
        addH=0
    end

    --history
    -- 添加抽奖记录
    local function callback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("acdsvr_history.png","acdsvr_history.png","acdsvr_history.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(30,G_VisibleSizeHeight-400+addH))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))

    --reward
    local PosY2 = 20
    local function rewardShowHandler()
        local vo=acJzxlVoApi:getAcVo()
        local award=vo.pool_g1
        local award2=vo.pool_g2
        local award3=vo.pool_g3
        local titleStr=getlocal("ac_jzxl_lab4",{getlocal("ac_jzxl_lab1")})
        local titleStr2=getlocal("ac_jzxl_lab4",{getlocal("ac_jzxl_lab2")})
        local titleStr3=getlocal("ac_jzxl_lab4",{getlocal("ac_jzxl_lab3")})
        G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"",nil,nil,titleStr2,award2,titleStr3,award3)
    end
    local rewardShowBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",rewardShowHandler,11,nil,nil)
    rewardShowBtn:setScale(0.6)
    rewardShowBtn:setAnchorPoint(ccp(0.5,0))
    local rewardShowMenu=CCMenu:createWithItem(rewardShowBtn)
    rewardShowMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    rewardShowMenu:setPosition(ccp(G_VisibleSizeWidth-80,G_VisibleSizeHeight-409+addH))
    self.bgLayer:addChild(rewardShowMenu)
    local rewardShowLb=GetTTFLabelWrap(getlocal("award"),20,CCSize(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardShowLb:setPosition(G_VisibleSizeWidth-85,G_VisibleSizeHeight-400+addH)
    rewardShowLb:setAnchorPoint(ccp(0.5,1))
    rewardShowLb:setColor(ccc3(12,255,0))
    self.bgLayer:addChild(rewardShowLb)
end

function acJzxlTab1:initSelectBtn()
    local spH = 310
    local addY=15
    if(G_isIphone5() == true or G_isIphoneX() == true)then
        spH = 380
        addY=0
    end
    local function touchGaojisp(hd,fn,idx)
        if self.sid==1 then
            return
        else
            self.sid = 1
            self:updateUI()
        end
    end

    local jzxlFz=25
    if G_isLongLanguage()==true then
        jzxlFz=18
    end

    local gaojiLabel = GetTTFLabel(getlocal("ac_jzxl_lab1"),jzxlFz)
    gaojiLabel:setPosition(ccp(G_VisibleSizeWidth*0.2,spH-80))
    self.bgLayer:addChild(gaojiLabel)

    local checkGaoji = LuaCCSprite:createWithSpriteFrameName("BtnCheckBg.png",touchGaojisp)
    checkGaoji:setAnchorPoint(ccp(0.5,0.5))
    checkGaoji:setTouchPriority(-(self.layerNum-1)*20-4)
    checkGaoji:setPosition(ccp(gaojiLabel:getPositionX(),gaojiLabel:getPositionY()-50+addY))
    self.bgLayer:addChild(checkGaoji,2)

    self.checkBtn1 = CCSprite:createWithSpriteFrameName("BtnCheck.png")
    self.checkBtn1:setPosition(getCenterPoint(checkGaoji))
    checkGaoji:addChild(self.checkBtn1,1)

    local function touchzhongjiSp(hd,fn,idx)
         if self.sid==2 then
            return
        else
            self.sid = 2
            self:updateUI()
        end
    end

    local zhongjiLabel = GetTTFLabel(getlocal("ac_jzxl_lab2"),jzxlFz)
    zhongjiLabel:setPosition(ccp(G_VisibleSizeWidth*0.5,gaojiLabel:getPositionY()))
    self.bgLayer:addChild(zhongjiLabel)

    local checkZhongji = LuaCCSprite:createWithSpriteFrameName("BtnCheckBg.png",touchzhongjiSp)
    checkZhongji:setAnchorPoint(ccp(0.5,0.5))
    checkZhongji:setTouchPriority(-(self.layerNum-1)*20-4)
    checkZhongji:setPosition(ccp(zhongjiLabel:getPositionX(),zhongjiLabel:getPositionY()-50+addY))
    self.bgLayer:addChild(checkZhongji,2)

    self.checkBtn2 = CCSprite:createWithSpriteFrameName("BtnCheck.png")
    self.checkBtn2:setPosition(getCenterPoint(checkZhongji))
    checkZhongji:addChild(self.checkBtn2,1)

    local function touchchujiSp(hd,fn,idx)
         if self.sid==3 then
            return
        else
            self.sid = 3
            self:updateUI()
        end
    end
    local chujiLabel = GetTTFLabel(getlocal("ac_jzxl_lab3"),jzxlFz)
    chujiLabel:setPosition(ccp(G_VisibleSizeWidth*0.8,gaojiLabel:getPositionY()))
    self.bgLayer:addChild(chujiLabel)

    local checkChuji = LuaCCSprite:createWithSpriteFrameName("BtnCheckBg.png",touchchujiSp)
    checkChuji:setAnchorPoint(ccp(0.5,0.5))
    checkChuji:setTouchPriority(-(self.layerNum-1)*20-4)
    checkChuji:setPosition(ccp(chujiLabel:getPositionX(),chujiLabel:getPositionY()-50+addY))
    self.bgLayer:addChild(checkChuji,2)

    self.checkBtn3 = CCSprite:createWithSpriteFrameName("BtnCheck.png")
    self.checkBtn3:setPosition(getCenterPoint(checkChuji))
    checkChuji:addChild(self.checkBtn3,1)

    if G_isIphone5()==false then
        gaojiLabel:setScale(0.8)
        checkGaoji:setScale(0.8)
        self.checkBtn1:setScale(0.8)

        zhongjiLabel:setScale(0.8)
        checkZhongji:setScale(0.8)
        self.checkBtn2:setScale(0.8)

        chujiLabel:setScale(0.8)
        checkChuji:setScale(0.8)
        self.checkBtn3:setScale(0.8)
    end
end

function acJzxlTab1:recordHandler()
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
                  if v[3] and v[3]==1 then
                    desc=self.btnLab1
                  else
                    desc=self.btnLab2
                  end
                  desc=desc..getlocal("ac_jzxl_lab5",{v[6]})
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                end
                  for m,n in pairs(v[2]) do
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
    socketHelper:jzxl_getReportLog(callback)
end

function acJzxlTab1:initShenHe()
    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acJzxlVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_active_Tankjianianhua_btnLab",{10})
        self.shenheLb=getlocal("sh_ac_jzxl_shenHeDesc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,150))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_jzxl_info4",{reward.name}),"\n",getlocal("sh_ac_jzxl_info3",{reward.name}),"\n",getlocal("sh_ac_jzxl_info2",{reward.name}),getlocal("sh_ac_jzxl_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("ac_jzxl_btn1")
        self.btnLab2=getlocal("ac_jzxl_btn2")
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {"\n",getlocal("ac_jzxl_info3"),getlocal("ac_jzxl_info2"),getlocal("ac_jzxl_info1"),"\n"}
    end
end

function acJzxlTab1:tick()
    local acVo = acJzxlVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.isToday~=acJzxlVoApi:isFree() then
                self.isToday=acJzxlVoApi:isFree()
                self:checkFreeBtn()
            end
        end
    end
end

function acJzxlTab1:checkFreeBtn()
    if self.btnItem1 then
        if self.sid==2 then
            if acJzxlVoApi:isFree()==true then
                tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
                self.costLb1:setVisible(false)
                self.goldIcon1:setVisible(false)
                self.btnItem2:setEnabled(false)
            else
                tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
                self.goldIcon1:setVisible(true)
                self.costLb1:setVisible(true)
                self.btnItem2:setEnabled(true)
            end
        end
    end
end

function acJzxlTab1:updateUI()
    local vo = acJzxlVoApi:getAcVo()
    local acVo = acJzxlVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            if self.btnItem1 then
                self.btnItem1:setEnabled(true)
                tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
                self.goldIcon1:setVisible(true)
                self.costLb1:setVisible(true)
                self.btnItem2:setEnabled(true)

                self.costLb1:setString(vo.cost1[self.sid])
                self.costLb2:setString(vo.cost2[self.sid])

                if self.sid==2 then
                    if acJzxlVoApi:isFree()==true then
                        tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
                        self.costLb1:setVisible(false)
                        self.goldIcon1:setVisible(false)
                        self.btnItem2:setEnabled(false)
                    else
                        tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
                        self.goldIcon1:setVisible(true)
                        self.costLb1:setVisible(true)
                        self.btnItem2:setEnabled(true)
                    end
                end
                for i=1,3 do
                    if self.sid==i then
                        self["checkBtn"..i]:setVisible(true)
                    else
                        self["checkBtn"..i]:setVisible(false)
                    end
                end
            end
            if self.tv then
                self.curState=-1
                self.tv:reloadData()
                self.touchDialogBg:setPosition(9999,0)
            end
        end
    end
end

-- function acJzxlTab1:daDian(type)
--     -- 单次抽奖次数。（ac_haidikantan_1）
--     -- 连续抽奖次数。（ac_ haidikantan_2）
--     local events={}
--     if type==1 then
--         events={ac_haidikantan_1={type=1,value=1}}
--     elseif type==2 then
--         events={ac_haidikantan_2={type=1,value=1}}
--     end
--     statisticsHelper:behaviorEvents(events)
-- end

function acJzxlTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
