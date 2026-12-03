acHyhxTab2 ={}
function acHyhxTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acHyhxTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHyhxTab2:initTableView()
    local titleW = G_VisibleSizeWidth-40
    local titleH = G_is5x(150,130)
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    local vo = acHyhxVoApi:getAcVo()
    if vo then
      local timeStr=acHyhxVoApi:getTimeStr()
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,G_is5x(60,40)),getlocal("ac_hyhx_tab2_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_hyhx_tab2_info4"),"\n",getlocal("ac_hyhx_tab2_info3"),"\n",getlocal("ac_hyhx_tab2_info2"),"\n",getlocal("ac_hyhx_tab2_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    self.tvH=G_VisibleSizeHeight-G_is5x(350,325)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.tvH),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,35))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-180))
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setPosition(ccp(9999,20))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg,30)
    maskBkg:setTouchPriority(-(self.layerNum-1)*20-15)
    maskBkg:setIsSallow(true)
    self.maskBkg=maskBkg

    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width*0.5,maskBkg:getContentSize().height*0.5))
    maskBkg:addChild(maskLb)

    self:updateUI()
    self:initFightEff()
end

function acHyhxTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acHyhxVoApi:getAcVo()
    local sy=self.tvH-20

    local jfLb = GetTTFLabel(getlocal("ac_hyhx_lab10",{vo.hyhx_a1}),G_getLS(22,18))
    jfLb:setAnchorPoint(ccp(0.5,0.5))
    jfLb:setPosition(G_VisibleSizeWidth*0.5+20,sy)
    cell:addChild(jfLb)

    local jfSp = CCSprite:createWithSpriteFrameName("acHyhx_item.png")
    jfSp:setAnchorPoint(ccp(1,0.5))
    jfSp:setScale(0.5)
    jfSp:setPosition(jfLb:getPositionX()-jfLb:getContentSize().width*0.5,jfLb:getPositionY())
    cell:addChild(jfSp)

    sy=sy-25
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create("public/acHyhxBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5, sy))
    cell:addChild(backSprie)
    local bkgScale = G_is5x(1.2,0.9)
    backSprie:setScaleY(bkgScale)
    self.jpgH=backSprie:getContentSize().height*bkgScale

    self:initLeft(cell,sy)
    self:initRight(cell,sy)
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

function acHyhxTab2:initLeft(cell,sy)
    local vo=acHyhxVoApi:getAcVo()
    local jfLb = GetTTFLabel(getlocal("ac_hyhx_lab11",{vo.n}),G_getLS(25,20))
    jfLb:setAnchorPoint(ccp(0.5,1))
    jfLb:setPosition(220,sy-G_is5x(12,8))
    cell:addChild(jfLb)

    local jlLb = GetTTFLabel(getlocal("ac_hyhx_lab12",{vo.steps}),G_getLS(22,18))
    jlLb:setAnchorPoint(ccp(0.5,1))
    jlLb:setPosition(220,sy-G_is5x(50,40))
    cell:addChild(jlLb)

    ------------
    local leftX=25
    local leftY=sy-self.jpgH+G_is5x(50,0)
    local posTb_bkg={ccp(58.5, 69), ccp(110.5, 122), ccp(177.5, 179), ccp(220.5, 231), ccp(287.5, 278), ccp(316.5, 335), ccp(361.5, 409)}
    local posTb_boat={ccp(33.5, 130.5), ccp(74.5, 168.5), ccp(129.5, 208.5), ccp(160.5, 258.5), ccp(223.5, 301.5), ccp(253.5, 352.5), ccp(287.5, 422.5)}
    local posTb_noOpen={ccp(55.5, 77), ccp(109.5, 137), ccp(175, 185.5), ccp(219.5, 248), ccp(284, 285.5 ), ccp(316.5, 353), ccp(356.5, 416.5)}
    local posTb_open={ccp(61.5, 90), ccp(109.5, 137), ccp(181, 197), ccp(219.5, 248), ccp(291.5, 299.5), ccp(316.5, 353), ccp(360.5, 428)}

    local boatPos=posTb_boat[vo.index]
    local boatBkgSp = CCSprite:createWithSpriteFrameName("acHyhx_bot2.png")
    boatBkgSp:setAnchorPoint(ccp(0.5,0.5))
    boatBkgSp:setPosition(boatPos.x+leftX,boatPos.y+leftY)
    cell:addChild(boatBkgSp,2)

    local boatSp = CCSprite:createWithSpriteFrameName("acHyhx_bot.png")
    boatSp:setAnchorPoint(ccp(0.5,0.5))
    boatSp:setPosition(boatPos.x+leftX,boatPos.y+leftY)
    cell:addChild(boatSp,3)

    for i=1,7 do
        local bkgSp = CCSprite:createWithSpriteFrameName("acHyhx_cell_bkg"..(i%2+1)..".png")
        bkgSp:setAnchorPoint(ccp(0.5,0.5))
        bkgSp:setPosition(posTb_bkg[i].x+leftX,posTb_bkg[i].y+leftY)
        cell:addChild(bkgSp,1)

        local cfg=vo.cells[i]
        local boxSpStr
        local showTb={}
        --1箱子 2boss
        if cfg[1]==1 then
            -- 0未打开 1--已打开
            if i==1 then
                showTb[1]=vo.pool1
                boxSpStr=cfg[2]==0 and "acHyhx_box1.png" or "acHyhx_box11.png"
            elseif i==3 then
                showTb[1]=vo.pool2
                boxSpStr=cfg[2]==0 and "acHyhx_box2.png" or "acHyhx_box21.png"
            elseif i==5 then
                showTb[1]=vo.pool3
                boxSpStr=cfg[2]==0 and "acHyhx_box3.png" or "acHyhx_box31.png"
            elseif i==7 then
                showTb[1]=vo.pool4
                boxSpStr=cfg[2]==0 and "acHyhx_box4.png" or "acHyhx_box41.png"
            end
        else
            showTb={vo.pool5,getlocal("ac_hyhx_lab13"),getlocal("ac_hyhx_lab14"),vo.pool6}
            if cfg[3]>0 then
                boxSpStr="acHyhx_boss1.png"
            else
                boxSpStr="acHyhx_boss2.png"
            end
        end
        local function showRdFun()
            G_showReward2(showTb[1],self.layerNum+1,CCSizeMake(600,650),true,showTb[2] or getlocal("ac_jjhd_award"),nil,nil,nil,showTb[3],showTb[4])
        end
        local boxSp=LuaCCSprite:createWithSpriteFrameName(boxSpStr,showRdFun)
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
        local boxPos=cfg[2]==0 and posTb_noOpen[i] or posTb_open[i]
        boxSp:setPosition(boxPos.x+leftX,boxPos.y+leftY)
        cell:addChild(boxSp,2)

        if cfg[1]==2 and cfg[3]>0 then
            local bossHpLb = GetTTFLabel(math.ceil(cfg[3]/cfg[2]*100).."%",22)
            bossHpLb:setAnchorPoint(ccp(0.5,0))
            bossHpLb:setPosition(boxSp:getContentSize().width*0.5,boxSp:getContentSize().height)
            boxSp:addChild(bossHpLb)
        end
    end
end

function acHyhxTab2:initRight(cell,sy)
    local vo=acHyhxVoApi:getAcVo()

    local bkgW=200
    local bkgH=self.jpgH
    local bkgSp = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function()end)
    bkgSp:setContentSize(CCSizeMake(bkgW,bkgH))
    bkgSp:setPosition(430,sy)
    bkgSp:setOpacity(0)
    bkgSp:setAnchorPoint(ccp(0,1))
    cell:addChild(bkgSp)

    local rdLb = GetTTFLabelWrap(getlocal("ac_hyhx_lab7"), G_getLS(22,18),CCSizeMake(bkgW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rdLb:setAnchorPoint(ccp(0.5,0.5))
    rdLb:setPosition(bkgW*0.5,bkgH-G_is5x(25,20))
    bkgSp:addChild(rdLb)

    ------
    sy=rdLb:getPositionY()-rdLb:getContentSize().height-G_is5x(15,5)
    local boxLb = GetTTFLabelWrap(getlocal("ac_hyhx_lab8"), G_getLS(22,18),CCSizeMake(bkgW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    boxLb:setAnchorPoint(ccp(0.5,1))
    boxLb:setPosition(bkgW*0.5,sy)
    bkgSp:addChild(boxLb)

    sy=sy-boxLb:getContentSize().height-G_is5x(5,0)
    local iconW=80
    local posTb={ccp(25+iconW*0.5,sy),ccp(bkgW*0.5+iconW*0.5,sy),ccp(25+iconW*0.5,sy-iconW),ccp(bkgW*0.5+iconW*0.5,sy-iconW)}
    for i=1,4 do
        local boxSp = CCSprite:createWithSpriteFrameName("acHyhx_box"..i..".png");
        boxSp:setAnchorPoint(ccp(0.5,1));
        boxSp:setPosition(posTb[i])
        bkgSp:addChild(boxSp)

        local boxSpLb = GetTTFLabel("x" ..vo.rightTb[i],25)
        boxSpLb:setAnchorPoint(ccp(0.5,1))
        boxSpLb:setPosition(boxSp:getPositionX()-5,boxSp:getPositionY()-iconW*0.5-5)
        bkgSp:addChild(boxSpLb)
    end

    ------
    sy=sy-(iconW+10)*2-G_is5x(10,0)
    local attLb = GetTTFLabelWrap(getlocal("ac_hyhx_lab9"), G_getLS(22,18),CCSizeMake(bkgW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    attLb:setAnchorPoint(ccp(0.5,1))
    attLb:setPosition(bkgW*0.5,sy)
    bkgSp:addChild(attLb)

    sy=sy-attLb:getContentSize().height-10
    local posTb2={ccp(25+iconW*0.5,sy),ccp(bkgW*0.5+iconW*0.5,sy)}
    for j=1,2 do
        local attSp = CCSprite:createWithSpriteFrameName("acHyhx_box"..(j+4)..".png");
        attSp:setAnchorPoint(ccp(0.5,1));
        attSp:setScale(0.8)
        attSp:setPosition(posTb2[j])
        bkgSp:addChild(attSp)

        local attSpLb = GetTTFLabel("x" ..vo.rightTb[j+4],25)
        attSpLb:setAnchorPoint(ccp(0.5,1))
        attSpLb:setPosition(attSp:getPositionX()-5,attSp:getPositionY()-iconW*0.5-15)
        bkgSp:addChild(attSpLb)
    end

    local function drawFun(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if self and self.bgLayer and ret==true and sData.data.hyhx then
                acHyhxVoApi:updata(sData.data.hyhx) 
                FormatItem2(sData.data.hyhx.reward,true,true)
                self:updateUI()
            end
        end
        socketHelper:hyhx_boxreward(realSwitchSubTab)
    end

    local drawBtn=GetButtonItem("acHyhx_btn_green1.png","acHyhx_btn_green2.png","acHyhx_btn_green2.png",drawFun,1,getlocal("superEquipLimit_tab1_drawBtn"),25)
    drawBtn:setAnchorPoint(ccp(0.5,0))
    local drawMenu=CCMenu:createWithItem(drawBtn);
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    drawMenu:setPosition(ccp(bkgW*0.5,G_is5x(25,15)))
    bkgSp:addChild(drawMenu)

    drawBtn:setEnabled(false)
    for k,v in pairs(vo.rightTb) do
        if v>0 then
            drawBtn:setEnabled(true)
        end
    end
end

function acHyhxTab2:initBtn(cell)
    local vo=acHyhxVoApi:getAcVo()
    local cfg=vo.cells[vo.index]

    local function goFun(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if self and self.bgLayer and ret==true and sData.data.hyhx then
                acHyhxVoApi:updata(sData.data.hyhx)
                self:updateUI()
            end
        end
        socketHelper:hyhx_move(vo.index+1,realSwitchSubTab)
    end

    local goBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",goFun,1,getlocal("ac_hyhx_lab4"),25)
    goBtn:setAnchorPoint(ccp(0.5,0))
    goBtn:setScaleX(147/goBtn:getContentSize().width)
    goBtn:setScaleY(62/goBtn:getContentSize().height)
    local goMenu=CCMenu:createWithItem(goBtn);
    goMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    goMenu:setPosition(ccp(G_VisibleSizeWidth*0.2,0))
    cell:addChild(goMenu)

    local costIcon1 = CCSprite:createWithSpriteFrameName("acHyhx_item.png");
    costIcon1:setScale(0.5)
    costIcon1:setAnchorPoint(ccp(1,0.5));
    costIcon1:setPosition(G_VisibleSizeWidth*0.2-5,80)
    cell:addChild(costIcon1)

    local costLb1 = GetTTFLabel(self:getGoCost(),25)
    costLb1:setAnchorPoint(ccp(0.5,0.5))
    costLb1:setPosition(costIcon1:getPositionX()+10,costIcon1:getPositionY())
    cell:addChild(costLb1)

    if self:getGoCost()>vo.hyhx_a1 then
        costLb1:setColor(G_ColorRed)
        goBtn:setEnabled(false)
    end
    -------

    local function fightFun(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if self and self.bgLayer and ret==true and sData.data.hyhx then
                acHyhxVoApi:updata(sData.data.hyhx)
                self:showFightEff()
            end
        end
        socketHelper:hyhx_attack(vo.index,vo.n,realSwitchSubTab)
    end

    local fightBtn=GetButtonItem("acHyhx_btn_red1.png","acHyhx_btn_red2.png","acHyhx_btn_red2.png",fightFun,1,getlocal("ac_hyhx_lab5"),22)
    fightBtn:setAnchorPoint(ccp(0.5,0))
    local fightMenu=CCMenu:createWithItem(fightBtn);
    fightMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    fightMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
    cell:addChild(fightMenu)

    if cfg[1]==2 and cfg[3]>0 then
        local attNum=1
        if vo.bi==vo.index and vo.bn==vo.n then
            attNum=0--打过了
            fightBtn:setEnabled(false)
        end
        local fightLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{attNum,1}),22)
        fightLb:setAnchorPoint(ccp(0.5,1))
        fightLb:setPosition(G_VisibleSizeWidth*0.5,90)
        cell:addChild(fightLb)
    else
        fightBtn:setEnabled(false)
    end
    --------

    local function openFun(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if self and self.bgLayer and ret==true and sData.data.hyhx then
                acHyhxVoApi:updata(sData.data.hyhx)
                self:updateUI()
            end
        end
        local costNum=self:getOpenCost()
        socketHelper:hyhx_open(costNum,vo.index,realSwitchSubTab)
    end

    local openBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",openFun,1,getlocal("ac_hyhx_lab6"),25)
    openBtn:setAnchorPoint(ccp(0.5,0))
    openBtn:setScaleX(147/goBtn:getContentSize().width)
    openBtn:setScaleY(62/goBtn:getContentSize().height)
    local openMenu=CCMenu:createWithItem(openBtn);
    openMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    openMenu:setPosition(ccp(G_VisibleSizeWidth*0.8,0))
    cell:addChild(openMenu)

    local costIcon2 = CCSprite:createWithSpriteFrameName("acHyhx_item.png");
    costIcon2:setScale(0.5)
    costIcon2:setAnchorPoint(ccp(1,0.5));
    costIcon2:setPosition(G_VisibleSizeWidth*0.8-5,80)
    cell:addChild(costIcon2)

    local costLb2 = GetTTFLabel(self:getOpenCost(),25)
    costLb2:setAnchorPoint(ccp(0.5,0.5))
    costLb2:setPosition(costIcon2:getPositionX()+10,costIcon2:getPositionY())
    cell:addChild(costLb2)

    if self:getOpenCost()>vo.hyhx_a1 then
        costLb2:setColor(G_ColorRed)
        openBtn:setEnabled(false)
    end

    local isOver=false
    if cfg[1]==1 and cfg[2]==1 then
        isOver=true
    elseif cfg[1]==2 and cfg[3]<=0 then
        isOver=true
    end

    --如果结束，只能前进
    if isOver==true then
        openBtn:setEnabled(false)
    else
        goBtn:setEnabled(false)
    end

    --非团长，前进和开宝箱
    if tonumber(allianceVoApi:getSelfAlliance().role)~=2 then
        goBtn:setEnabled(false)
        openBtn:setEnabled(false)
    else
        if cfg[1]==2 then
            openBtn:setEnabled(false)
        end
    end
end

function acHyhxTab2:getOpenCost()
    local vo=acHyhxVoApi:getAcVo()
    local costNum=vo.cost2+(vo.n-1)*vo.costUp
    return costNum
end

function acHyhxTab2:initFightEff()
    local fightEffBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    fightEffBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    fightEffBkg:setAnchorPoint(ccp(0,0))
    fightEffBkg:setPosition(ccp(9999,0))
    fightEffBkg:setOpacity(0)
    self.bgLayer:addChild(fightEffBkg,20)
    self.fightEffBkg=fightEffBkg

    local function overFun()
        self:hideFightEff()
    end
    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),overFun)
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setPosition(ccp(0,0))
    blackBkg:setOpacity(200)
    fightEffBkg:addChild(blackBkg)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-10)
    blackBkg:setIsSallow(true)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg =CCSprite:create("public/acHyhx_Fight_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight*0.5))
    fightEffBkg:addChild(bkg)

    local lineSp = CCSprite:createWithSpriteFrameName("acHyhx_light_line.png");
    lineSp:setAnchorPoint(ccp(0.5,0.5));
    lineSp:setPosition(G_VisibleSizeWidth*0.5,bkg:getPositionY()-bkg:getContentSize().height*0.5)
    fightEffBkg:addChild(lineSp)

    ------

    self.fightBoatBigSp=CCSprite:createWithSpriteFrameName("acHyhx_light_1.png")
    self.fightBoatBigSp:setAnchorPoint(ccp(0.5,0.5))
    self.fightBoatBigSp:setPosition(166, 173)
    bkg:addChild(self.fightBoatBigSp)

    self.fightBoatSmallSp=CCSprite:createWithSpriteFrameName("acHyhx_light_2.png")
    self.fightBoatSmallSp:setAnchorPoint(ccp(0.5,0.5))
    self.fightBoatSmallSp:setPosition(508.5, 171.5)
    bkg:addChild(self.fightBoatSmallSp)

    self.fightBoatPaoSp1=CCSprite:createWithSpriteFrameName("acHyhx_light_3.png")
    self.fightBoatPaoSp1:setAnchorPoint(ccp(0.5,0.5))
    self.fightBoatPaoSp1:setPosition(164.5, 153.5)
    bkg:addChild(self.fightBoatPaoSp1)

    self.fightBoatPaoSp2=CCSprite:createWithSpriteFrameName("acHyhx_light_4.png")
    self.fightBoatPaoSp2:setAnchorPoint(ccp(0.5,0.5))
    self.fightBoatPaoSp2:setPosition(216, 132)
    bkg:addChild(self.fightBoatPaoSp2)  

    -----

    local fightScale=1.5
    self.fightEffSp1=CCSprite:createWithSpriteFrameName("acHyhx_att_1.png")
    self.fightEffSp1:setAnchorPoint(ccp(0.5,0.5))
    self.fightEffSp1:setScale(fightScale)
    self.fightEffSp1:setPosition(209, 170)
    bkg:addChild(self.fightEffSp1)

    self.fightEffSp2=CCSprite:createWithSpriteFrameName("acHyhx_attEd_1.png")
    self.fightEffSp2:setAnchorPoint(ccp(0.5,0.5))
    self.fightEffSp2:setScale(0.5)
    self.fightEffSp2:setPosition(507.5, 176)
    bkg:addChild(self.fightEffSp2)

    self.fightEffSp3=CCSprite:createWithSpriteFrameName("acHyhx_att_1.png")
    self.fightEffSp3:setAnchorPoint(ccp(0.5,0.5))
    self.fightEffSp3:setScale(fightScale)
    self.fightEffSp3:setPosition(272, 153)
    bkg:addChild(self.fightEffSp3)

    self.fightEffSp4=CCSprite:createWithSpriteFrameName("acHyhx_attEd_1.png")
    self.fightEffSp4:setAnchorPoint(ccp(0.5,0.5))
    self.fightEffSp4:setScale(0.5)
    self.fightEffSp4:setPosition(542.5, 166)
    bkg:addChild(self.fightEffSp4)


    self.fightEffSp5=CCSprite:createWithSpriteFrameName("acHyhx_att_1.png")
    self.fightEffSp5:setAnchorPoint(ccp(0.5,0.5))
    self.fightEffSp5:setScale(0.5)
    self.fightEffSp5:setPosition(523, 182)
    bkg:addChild(self.fightEffSp5)

    self.fightEffSp6=CCSprite:createWithSpriteFrameName("acHyhx_attEd_1.png")
    self.fightEffSp6:setAnchorPoint(ccp(0.5,0.5))
    self.fightEffSp6:setScale(fightScale)
    self.fightEffSp6:setPosition(77.5, 197)
    bkg:addChild(self.fightEffSp6)
    
    self.fightEffSp7=CCSprite:createWithSpriteFrameName("acHyhx_att_1.png")
    self.fightEffSp7:setAnchorPoint(ccp(0.5,0.5))
    self.fightEffSp7:setScale(0.5)
    self.fightEffSp7:setPosition(539, 179)
    bkg:addChild(self.fightEffSp7)

    self.fightEffSp8=CCSprite:createWithSpriteFrameName("acHyhx_attEd_1.png")
    self.fightEffSp8:setAnchorPoint(ccp(0.5,0.5))
    self.fightEffSp8:setScale(fightScale)
    self.fightEffSp8:setPosition(134.5, 171)
    bkg:addChild(self.fightEffSp8)

end

function acHyhxTab2:showFightEff()
    if self.fightEffBkg==nil then
        do return end
    end

    self.fightEffBkg:setPosition(0,0)
    local speedNum=0.05
    local hideSpeed=2

    local function showFun8()
        local seaArr=CCArray:create()
        for i=1,18 do
            local nameStr="acHyhx_attEd_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(speedNum)
        local animate=CCAnimate:create(animation)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        local seq = CCSequence:create(acArr)
        self.fightEffSp8:runAction(seq)

        local function callFun()
            self.fightBoatBigSp:setVisible(false)
        end
        local acCallFunc = CCCallFunc:create(callFun)
        local acDelay = CCDelayTime:create(hideSpeed*speedNum)

        local function callFun2()
            self:hideFightEff()
        end
        local acCallFunc2 = CCCallFunc:create(callFun2)
        local acDelay2 = CCDelayTime:create(18*speedNum)

        local acArr2 = CCArray:create()
        acArr2:addObject(acDelay)
        acArr2:addObject(acCallFunc)
        acArr2:addObject(acDelay2)
        acArr2:addObject(acCallFunc2)
        local seq2 = CCSequence:create(acArr2)
        self.fightEffSp8:runAction(seq2)

        self.fightEffSp8:setVisible(true)
        self.fightBoatBigSp:setVisible(true)
    end

    local function showFun7()
       local seaArr=CCArray:create()
        for i=1,18 do
            local nameStr="acHyhx_att_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(speedNum)
        local animate=CCAnimate:create(animation)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        local seq = CCSequence:create(acArr)
        self.fightEffSp7:runAction(seq)

        local function callFun()
            showFun8()
        end
        local acCallFunc2 = CCCallFunc:create(callFun)
        local acDelay2 = CCDelayTime:create(hideSpeed*speedNum)
        local acArr2 = CCArray:create()
        acArr2:addObject(acDelay2)
        acArr2:addObject(acCallFunc2)
        local seq2 = CCSequence:create(acArr2)
        self.fightEffSp7:runAction(seq2)
        self.fightEffSp7:setVisible(true)

        self.fightBoatBigSp:setVisible(false)
    end

    local function showFun6()
        local seaArr=CCArray:create()
        for i=1,18 do
            local nameStr="acHyhx_attEd_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(speedNum)
        local animate=CCAnimate:create(animation)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        local seq = CCSequence:create(acArr)
        self.fightEffSp6:runAction(seq)

        local function callFun()
            showFun7()
        end
        local acCallFunc2 = CCCallFunc:create(callFun)
        local acDelay2 = CCDelayTime:create(hideSpeed*speedNum)
        local acArr2 = CCArray:create()
        acArr2:addObject(acDelay2)
        acArr2:addObject(acCallFunc2)
        local seq2 = CCSequence:create(acArr2)
        self.fightEffSp6:runAction(seq2)

        self.fightEffSp6:setVisible(true)
        self.fightBoatBigSp:setVisible(true)
    end

    local function showFun5()
       local seaArr=CCArray:create()
        for i=1,18 do
            local nameStr="acHyhx_att_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(speedNum)
        local animate=CCAnimate:create(animation)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        local seq = CCSequence:create(acArr)
        self.fightEffSp5:runAction(seq)

        local function callFun()
            showFun6()
        end
        local acCallFunc2 = CCCallFunc:create(callFun)
        local acDelay2 = CCDelayTime:create(hideSpeed*speedNum)
        local acArr2 = CCArray:create()
        acArr2:addObject(acDelay2)
        acArr2:addObject(acCallFunc2)
        local seq2 = CCSequence:create(acArr2)
        self.fightEffSp5:runAction(seq2)
        self.fightEffSp5:setVisible(true)
    end

    local function showFun4()
        local seaArr=CCArray:create()
        for i=1,18 do
            local nameStr="acHyhx_attEd_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(speedNum)
        local animate=CCAnimate:create(animation)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        local seq = CCSequence:create(acArr)
        self.fightEffSp4:runAction(seq)

        local function callFun()
            self.fightBoatSmallSp:setVisible(false)
        end
        local acCallFunc = CCCallFunc:create(callFun)
        local acDelay = CCDelayTime:create(hideSpeed*speedNum)

        local function callFun2()
            showFun5()
        end
        local acCallFunc2 = CCCallFunc:create(callFun2)
        local acDelay2 = CCDelayTime:create(18*speedNum)

        local acArr2 = CCArray:create()
        acArr2:addObject(acDelay)
        acArr2:addObject(acCallFunc)
        acArr2:addObject(acDelay2)
        acArr2:addObject(acCallFunc2)
        local seq2 = CCSequence:create(acArr2)
        self.fightEffSp4:runAction(seq2)

        self.fightEffSp4:setVisible(true)
        self.fightBoatSmallSp:setVisible(true)
        self.fightBoatPaoSp2:setVisible(false)
    end

    local function showFun3()
        local seaArr=CCArray:create()
        for i=1,18 do
            local nameStr="acHyhx_att_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(speedNum)
        local animate=CCAnimate:create(animation)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        local seq = CCSequence:create(acArr)
        self.fightEffSp3:runAction(seq)

        local function callFun()
            showFun4()
        end
        local acCallFunc2 = CCCallFunc:create(callFun)
        local acDelay2 = CCDelayTime:create(hideSpeed*speedNum)
        local acArr2 = CCArray:create()
        acArr2:addObject(acDelay2)
        acArr2:addObject(acCallFunc2)
        local seq2 = CCSequence:create(acArr2)
        self.fightEffSp3:runAction(seq2)

        self.fightEffSp3:setVisible(true)
        self.fightBoatPaoSp2:setVisible(true)
        self.fightBoatSmallSp:setVisible(false)
    end

    local function showFun2()
        local seaArr=CCArray:create()
        for i=1,18 do
            local nameStr="acHyhx_attEd_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(speedNum)
        local animate=CCAnimate:create(animation)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        local seq = CCSequence:create(acArr)
        self.fightEffSp2:runAction(seq)

        local function callFun()
            showFun3()
        end
        local acCallFunc2 = CCCallFunc:create(callFun)
        local acDelay2 = CCDelayTime:create(hideSpeed*speedNum)
        local acArr2 = CCArray:create()
        acArr2:addObject(acDelay2)
        acArr2:addObject(acCallFunc2)
        local seq2 = CCSequence:create(acArr2)
        self.fightEffSp2:runAction(seq2)

        self.fightEffSp2:setVisible(true)
        self.fightBoatSmallSp:setVisible(true)
        self.fightBoatPaoSp1:setVisible(false)
    end

    local function showFun()
        local seaArr=CCArray:create()
        for i=1,18 do
            local nameStr="acHyhx_att_"..i..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(speedNum)
        local animate=CCAnimate:create(animation)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        local seq = CCSequence:create(acArr)
        self.fightEffSp1:runAction(seq)

        local function callFun()
            showFun2()
        end
        local acCallFunc2 = CCCallFunc:create(callFun)
        local acDelay2 = CCDelayTime:create(hideSpeed*speedNum)
        local acArr2 = CCArray:create()
        acArr2:addObject(acDelay2)
        acArr2:addObject(acCallFunc2)
        local seq2 = CCSequence:create(acArr2)
        self.fightEffSp1:runAction(seq2)

        self.fightEffSp1:setVisible(true)
        self.fightBoatPaoSp1:setVisible(true)
    end

    self.fightEffSp1:setVisible(false)
    self.fightEffSp2:setVisible(false)
    self.fightEffSp3:setVisible(false)
    self.fightEffSp4:setVisible(false)
    self.fightEffSp5:setVisible(false)
    self.fightEffSp6:setVisible(false)
    self.fightEffSp7:setVisible(false)
    self.fightEffSp8:setVisible(false)

    self.fightBoatBigSp:setVisible(false)
    self.fightBoatSmallSp:setVisible(false)
    self.fightBoatPaoSp1:setVisible(false)
    self.fightBoatPaoSp2:setVisible(false)

    showFun()
end

function acHyhxTab2:hideFightEff()
    if self.fightEffBkg then
        self.fightEffBkg:stopAllActions()
        self.fightEffSp1:stopAllActions()
        self.fightEffSp2:stopAllActions()
        self.fightEffSp3:stopAllActions()
        self.fightEffSp4:stopAllActions()
        self.fightEffSp5:stopAllActions()
        self.fightEffSp6:stopAllActions()
        self.fightEffSp7:stopAllActions()
        self.fightEffSp8:stopAllActions()
        self.fightEffBkg:setPosition(9999,0)
    end
    self:updateUI()
end

function acHyhxTab2:getGoCost()
    local vo=acHyhxVoApi:getAcVo()
    return vo.cost1
end

function acHyhxTab2:updateUI()
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local isStop=acHyhxVoApi:isOver()
        if isStop==true then
            self.maskBkg:setPosition(ccp(0,20))
        else
            self.maskBkg:setPosition(ccp(9999,20))
        end
    end
end

function acHyhxTab2:dispose()
    self.sLeftId=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end