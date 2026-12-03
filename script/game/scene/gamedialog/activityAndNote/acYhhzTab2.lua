acYhhzTab2=commonDialog:new()

function acYhhzTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acYhhzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acYhhzTab2:initTableView()
    local vo=acYhhzVoApi:getAcVo()
    local acVo=acYhhzVoApi:getAcVo()
    local cfg=vo.acCfg
    self.selectTb={}

    local function touchLuaSpr()
        self:stopEff()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local titleBkg=CCSprite:create("public/ac_yhhz_bkg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    titleBkg:setAnchorPoint(ccp(0.5,1))
    titleBkg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160)
    self.bgLayer:addChild(titleBkg)

    -- local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    -- timeTime:setAnchorPoint(ccp(0.5,1))
    -- timeTime:setColor(G_ColorYellow)
    -- timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    -- backSprie:addChild(timeTime,3)

    local bkgH=titleBkg:getContentSize().height
    local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLb=GetTTFLabel(timeStr,24)
    timeLb:setAnchorPoint(ccp(1,1))
    timeLb:setPosition(G_VisibleSizeWidth-90, bkgH - 5)
    titleBkg:addChild(timeLb,3)
    -- timeLb:setColor(G_ColorYellow)

    local desLabel = G_LabelTableView(CCSizeMake(310,90),getlocal("ac_yhhz_desc2"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(235, 15))
    titleBkg:addChild(desLabel)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local num1=cfg.decomposeRate[1]*100
        local num2=cfg.decomposeRate[2]*100
        local num3=cfg.decomposeRate[3]*100
        local num4=cfg.decomposeRate[4]*100
        local tabStr={"\n",getlocal("ac_yhhz_tab2_info2",{num1,num2,num3,num4}),"\n",getlocal("ac_yhhz_tab2_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 30, bkgH - 35))
    titleBkg:addChild(menuDesc,1)

    local descLb = GetTTFLabelWrap(getlocal("ac_yhhz_lb4"),G_getLS(22,14),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160-bkgH-10)
    descLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(descLb,2) 

    self.tvH=descLb:getPositionY()-descLb:getContentSize().height*0.5
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.tvH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,25))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv


    local btnY=G_is5x(60,30)
    local function addHalder(tag,object)
        local selTb={}
        local allTb,hasNum=medalVoApi:getAllBagTb()
        if hasNum<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yhhz_lb8"),30)
            do return end
        end
        self.selectTb={}
        local sortTb={}
        for k1,v1 in pairs(allTb) do
            for k2,v2 in pairs(v1) do
                for k3,v3 in pairs(v2) do
                    table.insert(sortTb,{k1,k2,k3,v3})
                    -- if #self.selectTb>=6 then
                    --     break
                    -- end
                    -- table.insert(self.selectTb,v3)
                end
            end
        end
        -- print("f..f.....f...")
        -- G_dayin(sortTb)
        local function sortFunc(a,b)
            if a and b then
                if a[1]~=b[1] then
                    return a[1]<b[1]
                elseif a[2]~=b[2] then
                    return a[2]<b[2]
                elseif a[3]~=b[3] then
                    return a[3]<b[3]
                end
                return false
            end
        end
        table.sort(sortTb,sortFunc)
        -- G_dayin(sortTb)

        for k,v in pairs(sortTb) do
            if #self.selectTb>=6 then
                break
            end
            table.insert(self.selectTb,sortTb[k][4])
        end
        if #self.selectTb>0 then
            self.fjBtn:setEnabled(true)
        else
            self.fjBtn:setEnabled(false)
        end
        self:updateUI()
    end

    local btnItem1=GetButtonItem("ac_common_btn1.png","ac_common_btn2.png","ac_common_btn1.png",addHalder,1,getlocal("ac_yhhz_lb5"),G_getLS(25,20))
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(G_VisibleSizeWidth*0.3,btnY)
    self.bgLayer:addChild(btn1)

    local function fjHandler(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.yhhz and self and self.bgLayer then
                acYhhzVoApi:updateData(sData.data.yhhz)
                self.rd=sData.data.reward
                self:playEff()
            end
        end
        local allTb={}
        local isTip=false
        for k,v in pairs(self.selectTb) do
            allTb[v.fid]=v.num
            if v.isTip==true then
                isTip=true
            end
        end
        local function callFun()
            socketHelper:yhhz_decompose(allTb,realSwitchSubTab)
        end
        if isTip==true then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_yhhz_lb9"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        else
            callFun()
        end
    end

    local btnItem1=GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn3.png",fjHandler,1,getlocal("ac_yhhz_lb6"),G_getLS(25,20))
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.fjBtn=btnItem1
    btnItem1:setEnabled(false)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(G_VisibleSizeWidth*0.7,btnY)
    self.bgLayer:addChild(btn1)

    self:updateUI()
end

function acYhhzTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acYhhzVoApi:getAcVo()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bkgSp=CCSprite:create("public/ac_yhhz_bkg.jpg")
    bkgSp:setAnchorPoint(ccp(0.5,1))
    bkgSp:setPosition(G_VisibleSizeWidth/2,self.tvH)
    cell:addChild(bkgSp)
    self.bkgSp=bkgSp

    local tankFireFrameName = "ac_yhhz_eff1_1.png"
    local tankFireSp = CCSprite:createWithSpriteFrameName(tankFireFrameName)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    tankFireSp:setBlendFunc(blendFunc)
    local fireArr = CCArray:create()
    for kk = 1, 10 do
        local nameStr = "ac_yhhz_eff1_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            fireArr:addObject(frame)
        end
    end
    local animation = CCAnimation:createWithSpriteFrames(fireArr)
    animation:setDelayPerUnit(0.07)
    local animate = CCAnimate:create(animation)
    tankFireSp:setAnchorPoint(ccp(0.5,0.5))
    tankFireSp:setPosition(bkgSp:getContentSize().width*0.5,bkgSp:getContentSize().height*0.5+30)
    bkgSp:addChild(tankFireSp)

    local acArr = CCArray:create()
    acArr:addObject(animate)
    local fseq = CCSequence:create(acArr)
    tankFireSp:runAction(CCRepeatForever:create(fseq))

    local posTb={ ccp(320.5, 539.5), ccp(502.5, 459.5), ccp(502.5, 216.5), ccp(320.5, 155.5), ccp(133.5, 216.5), ccp(133.5, 459.5) }

    local function selectHalder(showIdx)
        local function callFun(stb)
            self.selectTb=stb
            if #stb>0 then
                self.fjBtn:setEnabled(true)
            else
                self.fjBtn:setEnabled(false)
            end
            self:updateUI()
        end
        local allTb,hasNum=medalVoApi:getAllBagTb()
        if hasNum<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yhhz_lb8"),30)
            do return end
        end
        local td = acYhhzSelect2Dialog:new()
        td:init(self.layerNum+1,callFun,allTb,self.selectTb)
    end

    for k1=1,6 do
        local itemBkg=LuaCCSprite:createWithSpriteFrameName("ac_yhhz_item_bkg.png",selectHalder)
        itemBkg:setAnchorPoint(ccp(0.5,0.5))
        itemBkg:setPosition(posTb[k1])
        itemBkg:setTouchPriority(-(self.layerNum-1)*20-2)
        itemBkg:setTag(k1)
        bkgSp:addChild(itemBkg)

        local plusSp=CCSprite:createWithSpriteFrameName("ac_yhhz_plus.png")
        plusSp:setAnchorPoint(ccp(0.5,0.5))
        plusSp:setPosition(itemBkg:getContentSize().width*0.5,itemBkg:getContentSize().height*0.5)
        itemBkg:addChild(plusSp)

        if self.selectTb[k1] then
            local item=self.selectTb[k1]
            local icon,iconScale
            G_dayin(item)
            if item.eType=="mw" then
                icon=medalVoApi:getMedalIcon(item.fid,callFun,nil,true,true)
                iconScale=1
            else
                icon,iconScale=G_getItemIcon(item,100,false,self.layerNum+1,callFun)

                local numLb=GetTTFLabel("x"..item.num,25)
                numLb:setAnchorPoint(ccp(0,0))
                numLb:setScale(1/iconScale)
                numLb:setPosition(5,5)
                icon:addChild(numLb)
            end
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(itemBkg:getContentSize().width*0.5,itemBkg:getContentSize().height*0.5)
            itemBkg:addChild(icon)
        end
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

function acYhhzTab2:playEff()
    self.touchDialogBg:setPosition(0,0)

    local tankFireFrameName = "ac_yhhz_eff2_1.png"
    local tankFireSp = CCSprite:createWithSpriteFrameName(tankFireFrameName)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    tankFireSp:setBlendFunc(blendFunc)
    local fireArr = CCArray:create()
    for kk = 1, 14 do
        local nameStr = "ac_yhhz_eff2_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            fireArr:addObject(frame)
        end
    end
    local animation = CCAnimation:createWithSpriteFrames(fireArr)
    animation:setDelayPerUnit(0.07)
    local animate = CCAnimate:create(animation)
    tankFireSp:setAnchorPoint(ccp(0.5,0.5))
    tankFireSp:setPosition(self.bkgSp:getContentSize().width*0.5,self.bkgSp:getContentSize().height*0.5+30)
    self.bkgSp:addChild(tankFireSp)

    local function callFun2()
        self:stopEff()
    end

    local callFunc=CCCallFunc:create(callFun2)
    local acArr = CCArray:create()
    acArr:addObject(animate)
    acArr:addObject(callFunc)
    local fseq = CCSequence:create(acArr)
    tankFireSp:runAction(fseq)
    self.tankFireSp=tankFireSp
end

function acYhhzTab2:stopEff()
    if self.tankFireSp then
        self.tankFireSp:stopAllActions()
        self.tankFireSp:removeFromParentAndCleanup(treu)
        self.tankFireSp=nil
    end
    self.touchDialogBg:setPosition(9999,0)
    FormatItem2(self.rd,false,true)
    self.selectTb={}
    self:updateUI()
end

function acYhhzTab2:updateUI()
    local acVo = acYhhzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)

            if self.fjBtn and self.selectTb and #self.selectTb>0 then
                self.fjBtn:setEnabled(true)
            else
                self.fjBtn:setEnabled(false)
            end
        end
    end
end

function acYhhzTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
