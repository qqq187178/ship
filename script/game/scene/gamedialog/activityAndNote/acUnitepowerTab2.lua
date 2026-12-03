acUnitepowerTab2 ={}
function acUnitepowerTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acUnitepowerTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end


function acUnitepowerTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.sendTime=10
    self:initTableView()
    return self.bgLayer
end

function acUnitepowerTab2:initTableView()
    self:initTitle()
end

function acUnitepowerTab2:initTitle()
    local vo = acUnitepowerVoApi:getAcVo()

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_unitepower_tab2.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_ColorBlue)
    timeLb2:setColor(G_attributeColor)

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "ac_unitepower_tab2_info",{touchNum=9, scale=1})

    local item=FormatItem({unitepower={{unitepower_a1=1, index=1},{unitepower_a2=1, index=2}}}, nil, true)
    local iconBkg_down = G_addSp(bannerBkg, ccp(bw-10, 10), "ac_jtzg_item_bkg.png", {anchorCcp=ccp(1,0)})
    local iconSp = G_addItem(iconBkg_down, self.layerNum, ccp(5, G_getH(iconBkg_down)*0.5), 40, item[1], {isNoBg=true,isShowNum=false,anchorCcp=ccp(0, 0.5)})
    self.leftLb = G_addLb(iconBkg_down, ccp(55, G_getH(iconBkg_down)*0.5), vo.jf_zj, 20, {anchorCcp=ccp(0,0.5)})

    local iconBkg_up = G_addSp(bannerBkg, ccp(bw-10, 50), "ac_jtzg_item_bkg.png", {anchorCcp=ccp(1,0)})
    local iconSp = G_addItem(iconBkg_up, self.layerNum, ccp(5, G_getH(iconBkg_up)*0.5), 40, item[2], {isNoBg=true,isShowNum=false,anchorCcp=ccp(0, 0.5)})
    self.rightLb = G_addLb(iconBkg_up, ccp(55, G_getH(iconBkg_up)*0.5), vo.jf_jt, 20, {anchorCcp=ccp(0,0.5)})

    local sy=G_VisibleSizeHeight-320
    local prBkg = G_addSp(self.bgLayer, ccp(5, sy), "ac_unitepower_tab2_bkg.png", {anchorCcp=ccp(0,1)})
    G_addLb(prBkg, ccp(G_getW(prBkg)*0.5, G_getH(prBkg)-30), getlocal("ac_unitepower_tab2_lb5"), 22, {anchorCcp=ccp(0.5,0.5)})


    --redbag

    sy=sy-270

    for i=1,3 do
        local function publicRedBagFun(isxxx,touch,tag)
            local function getRawardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.unitepower then
                    acUnitepowerVoApi:updata(sData.data.unitepower) 
                    self:updateUI()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab2_lb9",{sData.data.unitepower.getquan}),30)
                end
            end
            if vo.jf_zj<vo.scoreCost[i] then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb4"),30)
                do return end
            else
                if self.sendTime<5 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sgshape_five_error"),30)
                else
                    self.sendTime=0
                    self:daDian(tag)
                    socketHelper:unitepower_send(tag,getRawardCallback)
                end
            end
        end
        local ix=1
        if i==1 then
            ix=2
        elseif i==2 then
            ix=3
        end
        local redBagSp = LuaCCSprite:createWithSpriteFrameName("ac_unitepowe_redSp"..ix..".png",publicRedBagFun)
        redBagSp:setAnchorPoint(ccp(0.5,0))
        redBagSp:setTouchPriority(-(self.layerNum-1)*20-3)
        redBagSp:setPosition(ccp(120+(i-1)*200,20))
        redBagSp:setTag(i)
        prBkg:addChild(redBagSp)

        local redW=redBagSp:getContentSize().width
        local redH=redBagSp:getContentSize().height
        local str1=getlocal("ac_unitepower_tab1_lb1",{vo.bagValue[i],vo.bagNum[i]})
        local lb1=GetTTFLabel(str1,22)
        lb1:setAnchorPoint(ccp(0.5, 0.5))
        lb1:setPosition(ccp(redW*0.5,redH*0.5-15))
        redBagSp:addChild(lb1)
        lb1:setColor(ccc3(243,209,92))

        local quanSp = LuaCCSprite:createWithSpriteFrameName("acup_jf_zj.png",function()end)
        quanSp:setAnchorPoint(ccp(1,0.5))
        quanSp:setPosition(ccp(redW*0.45,redH*0.22))
        redBagSp:addChild(quanSp)
        quanSp:setScale(0.35)

        local costLb=GetTTFLabel(vo.scoreCost[i],22)
        costLb:setAnchorPoint(ccp(0, 0.5))
        costLb:setPosition(ccp(quanSp:getPositionX(),redH*0.22))
        redBagSp:addChild(costLb)
    end

    local listBkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_unitepower_tab2_bkg.png",CCRect(15,105,1,1),function () end)
    listBkg:setAnchorPoint(ccp(0,0))
    listBkg:setContentSize(CCSizeMake(630, sy-100))
    listBkg:setPosition(ccp(5, 100))
    self.bgLayer:addChild(listBkg)
    local listBkgW=listBkg:getContentSize().width
    local listBkgH=listBkg:getContentSize().height

    local function showRank()
        local dialog=acUnitepowerRankDialog:new()
        dialog:show(self.bgLayer,self.layerNum)
    end
    local rankSp = LuaCCSprite:createWithSpriteFrameName("ac_unitepower_rankBtn.png",showRank)
    rankSp:setAnchorPoint(ccp(0,1))
    rankSp:setTouchPriority(-(self.layerNum-1)*20-3)
    rankSp:setPosition(ccp(10,listBkgH))
    listBkg:addChild(rankSp)

    local numSp = LuaCCSprite:createWithSpriteFrameName("acup_redBkg.png",showRank)
    numSp:setAnchorPoint(ccp(1, 1))
    numSp:setPosition(ccp(listBkgW-15,rankSp:getPositionY()-5))
    listBkg:addChild(numSp)
    self.numSp=numSp
    -- numSp:setScale(1.2)

    local redNumLb=GetTTFLabel(vo.redNum,25)
    redNumLb:setAnchorPoint(ccp(0.5, 0.5))
    redNumLb:setPosition(ccp(numSp:getContentSize().width*0.5,numSp:getContentSize().height*0.5))
    numSp:addChild(redNumLb)
    self.redNumLb=redNumLb

    G_addLb(listBkg, ccp(G_getW(listBkg)*0.5, G_getH(listBkg)-30), getlocal("ac_unitepower_tab2_lb3"), 22, {anchorCcp=ccp(0.5,0.5)})

    local sy=sy-40
    self.cellLen=SizeOfTable(vo.redBagList)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(630,listBkgH-160),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,85))
    self.tv:setMaxDisToBottomOrTop(120)
    listBkg:addChild(self.tv)

    local function buyFun(tag,object)
        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.unitepower then
                acUnitepowerVoApi:updata(sData.data.unitepower) 
                self:updateUI()
                local quanNum=sData.data.unitepower.getquan
                if quanNum and quanNum>0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab2_lb1",{quanNum}),30)
                end
            end
        end
        socketHelper:unitepower_easygrab(getRawardCallback)
    end
    local sellBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",buyFun,nil,getlocal("ac_unitepower_tab2_lb8"),25,0)
    sellBtn:setAnchorPoint(ccp(0.5,0))
    -- sellBtn:setScale(0.8)
    local sellMenu=CCMenu:createWithItem(sellBtn)
    sellMenu:setAnchorPoint(ccp(0.5,0))
    sellMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,10))
    sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(sellMenu)
    self.sellBtn=sellBtn

    self:updateUI()
end

function acUnitepowerTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(630,105)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local bkgW=610
    local bkgH=100
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_bbw_rank_bkg4.png",CCRect(10, 10, 1, 1),function () end)
    bkg:setContentSize(CCSizeMake(bkgW,bkgH))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setPosition(ccp(10,0))
    bkg:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(bkg)

    local vo=acUnitepowerVoApi:getAcVo()
    local cfg=vo.redBagList[idx+1]
    local playerName=cfg[1]
    local curNum=cfg[4]
    local maxNum=cfg[5]
    local playerPhotoId=cfg[2]

    -- local playerSp = playerVoApi:getPlayerPhotoSpById(playerPhotoId)
    -- playerSp:setAnchorPoint(ccp(0,0.5))
    -- playerSp:setScale(0.5)
    -- playerSp:setPosition(ccp(20,bkgH*0.5))
    -- bkg:addChild(playerSp)

    local picX = 20
    local picY = bkgH*0.5+36
    local params = {}
    params.posX = picX
    params.headWidth = 70
    params.posY = picY
    params.parent = bkg
    params.pic = cfg[2] or 201
    params.border = cfg[9] or ""
    params.add = cfg[10] or ""
    G_addPhotoCommon(params)

    local tlb1 = GetTTFLabelWrap(getlocal("ac_unitepower_tab1_lb2",{playerName}),G_getLS(20,16),CCSizeMake(380,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    tlb1:setAnchorPoint(ccp(0,0.5))
    tlb1:setPosition(ccp(50,bkgH*0.5))
    local btnId = 1
    bkg:addChild(tlb1)
    if cfg[3]==3 then
        btnId = 1
        tlb1:setColor(ccc3(226,57,57))
    elseif cfg[3]==1 then
        btnId = 2
        tlb1:setColor(ccc3(103,237,113))
    else
        btnId = 3
        tlb1:setColor(ccc3(77,192,255))
    end

    local tlb2 = GetTTFLabel(getlocal("ac_redbagback_lb3",{curNum,maxNum}),22)
    tlb2:setAnchorPoint(ccp(0.5,0.5))
    tlb2:setPosition(ccp(bkgW-50,bkgH*0.5))
    bkg:addChild(tlb2)

    local function buyFun(tag,object)
        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.unitepower then
                acUnitepowerVoApi:updata(sData.data.unitepower) 
                self:updateUI(true)
                self:openRedBag(sData.data.unitepower,cfg[8]==0)
            end
        end
        socketHelper:unitepower_grab(cfg[7],getRawardCallback)
    end
    local sellBtn
    local btnStr = ""
    if cfg[8]==0 then
        btnStr = "ac_unitepowe_redSp"..btnId..".png"
        sellBtn=GetButtonItem(btnStr,btnStr,btnStr,buyFun,nil,getlocal(""),25,0)
    else
        btnStr = "ac_unitepowe_redSp"..btnId..btnId..".png"
        sellBtn=GetButtonItem(btnStr,btnStr,btnStr,buyFun,nil,getlocal(""),25,0)
    end
    sellBtn:setScale(0.5)
    sellBtn:setAnchorPoint(ccp(1,0.5))
    local sellMenu=CCMenu:createWithItem(sellBtn)
    sellMenu:setAnchorPoint(ccp(1,0.5))
    sellMenu:setPosition(ccp(bkgW-80,bkgH*0.5-3))
    sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(sellMenu)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acUnitepowerTab2:openRedBag(info,isFirst)
    local data=info.rbinfo
    local id = data[1]
    local uid = data[3]
    local name = data[4]
    local pic = data[5]
    local ulist = data[7]
    local curPro = #ulist
    local maxPro = data[9]
    local aid = data[11]
    local bid = data[12]
    local goldNum=0

    local function sgshopFun()
        local quanNum=info.getquan
        if quanNum and quanNum>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab2_lb1",{quanNum}),30)
        end

        local sd=acUnitepowerRedBagDialog:new(self.layerNum+1)
        local dialog=sd:init(id,uid,curPro,maxPro,name,goldNum,ulist,false,pic,aid,bid)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    if isFirst then
        local maskBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
        maskBg2:setTouchPriority(-(self.layerNum-1)*20-20)
        local rect2=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
        maskBg2:setContentSize(rect2)
        maskBg2:setOpacity(150)
        maskBg2:setAnchorPoint(ccp(0,0))
        maskBg2:setIsSallow(true) -- 点击事件透下去
        maskBg2:setPosition(ccp(0,0))
        sceneGame:addChild(maskBg2,self.layerNum)
        
        local spEff
        local isClk=false
        local function openFun()
            if isClk==true then
                do return end
            end
            isClk=true
            spEff:stopAllActions()
            spEff:setRotation(0)

            local dustArr=CCArray:create()
            local function callfun2()
                maskBg2:removeFromParentAndCleanup(true)
                maskBg2=nil
                spEff:removeFromParentAndCleanup(true)
                spEff=nil
                sgshopFun()
            end
            local callBackFun2 = CCCallFunc:create(callfun2)

            for i=1,16 do
                local nameStr="ac_unitepowe_eff"..i..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                dustArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(dustArr)
            animation:setDelayPerUnit(0.05)
            local animate=CCAnimate:create(animation)
            local acArr2=CCArray:create()
            local delayTime2 = CCDelayTime:create(0.5)
            acArr2:addObject(animate)
            acArr2:addObject(delayTime2)
            acArr2:addObject(callBackFun2)
            local seq2=CCSequence:create(acArr2)
            spEff:runAction(seq2)
        end
        spEff=LuaCCSprite:createWithSpriteFrameName("ac_unitepowe_eff1.png",openFun)
        spEff:setTouchPriority(-(self.layerNum-1)*20-22)
        -- spEff:setScale(1.5)
        spEff:setAnchorPoint(ccp(0.5,0.5))
        spEff:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
        sceneGame:addChild(spEff,self.layerNum+1)

        local rotateBy1 = CCRotateBy:create(0.2,-30)
        local rotateBy2 = CCRotateBy:create(0.2,60)
        local rotateBy3 = CCRotateBy:create(0.2,-60)
        local rotateBy4 = CCRotateBy:create(0.2,30)
        local delayTime2 = CCDelayTime:create(0.5)
        local acArr=CCArray:create()
        acArr:addObject(rotateBy1)
        acArr:addObject(rotateBy2)
        acArr:addObject(rotateBy3)
        acArr:addObject(rotateBy4)
        acArr:addObject(delayTime2)
        local seq=CCSequence:create(acArr)
        spEff:runAction(CCRepeatForever:create(seq))
        -- 
    else
        sgshopFun()
    end
end

function acUnitepowerTab2:updateUI(isNoResetTv)
    local vo=acUnitepowerVoApi:getAcVo()
    self.leftLb:setString(vo.jf_zj or 0)
    self.rightLb:setString(vo.jf_jt or 0)
    if vo.redNum>0 then
        self.sellBtn:setEnabled(true)
    else
        self.sellBtn:setEnabled(false)
    end
    if vo.redNum>0 then
        self.numSp:setVisible(true)
        self.redNumLb:setVisible(true)
        self.redNumLb:setString(vo.redNum)
    else
        self.numSp:setVisible(false)
        self.redNumLb:setVisible(false)
    end
    if self.tv then
        self.cellLen=SizeOfTable(vo.redBagList)
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        if isNoResetTv then
        else
            recordPoint.y=0
        end
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acUnitepowerTab2:tick()
    self.sendTime=self.sendTime+1
end

function acUnitepowerTab2:daDian(type)
    -- 红包发送数量1-3（ac_tuanjiezhili_6~8）
    local events={}
    type=type+5
    events["ac_tuanjiezhili_"..type]={type=1,value=1}
    statisticsHelper:behaviorEvents(events)
end

