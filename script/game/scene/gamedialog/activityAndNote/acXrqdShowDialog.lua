acXrqdShowDialog = smallDialog:new()

function acXrqdShowDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acXrqdShowDialog:init(layerNum,callback,idx)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    self.idx=idx

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 680)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_xrqd_lab18"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    self.tvW=self.bgSize.width
    self.tvH=self.bgSize.height-50
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,0)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)

end

function acXrqdShowDialog:addCard(cell, idx)
    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkg1 = G_addSp_noPlist(cell, "public/acXrqdBkg"..idx..".png", ccp(10,self.tvH), {anchorCcp=ccp(0,1),scale=0.8})

    local function giftHandler(a,b,tag)
        local rdTb1=cfg.rankList1[idx]
        local rdTb2=cfg.rankList2[idx]
        local rd1=rdTb1[1].r
        local rd2=rdTb1[2].r
        local rd3=rdTb1[3].r
        local rd4=rdTb2.r
        local tlb1=getlocal("ac_xrqd_lab7",{1})
        local tlb2=getlocal("ac_xrqd_lab7",{2})
        local tlb3=getlocal("ac_xrqd_lab7",{3})
        local tlb4=getlocal("ac_xrqd_lab8")
        local titleTb={tlb1, tlb2, tlb3, tlb4}
        local rdTb={rd1, rd2, rd3, rd4}
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 650), nil, nil, titleTb, rdTb)
    end

    local tsp1 = G_addSp(bkg1, ccp(0,bkg1:getContentSize().height), "acXrqd_labBkg"..idx..".png", {anchorCcp=ccp(0,1)})
    G_addLb(tsp1, ccp(10,tsp1:getContentSize().height*0.5), getlocal("ac_xrqd_lab"..idx), 22)

    local gift1 = G_addSp(bkg1, ccp(bkg1:getContentSize().width+10,bkg1:getContentSize().height+10), "acXrqd_gift.png", {anchorCcp=ccp(1,1), layerNum=self.layerNum, callFun=giftHandler})

    local tbkg1 = G_addSp(bkg1, ccp(0,0), "achdwy_descBkg.png")
    tbkg1:setScaleX(200/tbkg1:getContentSize().width)
    tbkg1:setScaleY(60/tbkg1:getContentSize().height)

    local scoreStr=getlocal("ac_xrqd_lab25",{vo.poolscore[idx],cfg.maxScore})
    G_addWrapLb(bkg1, ccp(5,28), scoreStr, 22, tsp1:getContentSize().width-10,{childNum=2})
end

function acXrqdShowDialog:initSlider(cell,maxNum,sy,idx)
    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg
    local minNum=0
    self["curBuyNum"..idx]=minNum

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self["costLb"..idx] then
            self["curBuyNum"..idx]=count
            self["costLb"..idx]:setString(count)

            local num=self.curBuyNum1*cfg.getScore[1] + self.curBuyNum2*cfg.getScore[2]
            self.btnStr:setString(num)

            self:refreshDrawBtn()
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue( maxNum );
    slider:setValue(minNum);
    slider:setPosition(ccp(self.bgSize.width*0.5+90,sy))
    cell:addChild(slider,2)
    slider:setScaleX(0.8)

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
    minusSp:setPosition(dx-dw*0.5+10,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    cell:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    cell:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local goldIcon = CCSprite:createWithSpriteFrameName("acXrqd_item"..idx..".png")
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setScale(0.5)
    goldIcon:setPosition(5,dy)
    cell:addChild(goldIcon)

    local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
    bgSp:setAnchorPoint(ccp(0,0.5));
    bgSp:setPosition(65,dy);
    cell:addChild(bgSp);

    local costLb = GetTTFLabel(minNum, 25)
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:addChild(costLb)
    costLb:setPosition(60, bgSp:getContentSize().height*0.5)
    self["costLb"..idx]=costLb
end

function acXrqdShowDialog:tvHandler(cell,idx,cellH)
    local vo = acXrqdVoApi:getAcVo()
    for sidx=1,3 do
        local info=vo.rankingList["r"..self.idx] and vo.rankingList["r"..self.idx][sidx] or {}
        local bkgStr="acXrqd_titleBkg"..sidx..".png"
        local titleBkg = LuaCCSprite:createWithSpriteFrameName(bkgStr,function()end)
        titleBkg:setAnchorPoint(ccp(0,1))
        titleBkg:setPosition(0,cellH-(sidx-1)*80)
        cell:addChild(titleBkg)

        local tW = self.tvW2
        local tH = titleBkg:getContentSize().height
        G_addLb(titleBkg, ccp(5,tH*0.5), getlocal("ac_xrqd_lab5",{sidx,""}), 22)

        local sp1 = G_addSp(titleBkg, ccp(tW-135,tH*0.5), "acXrqd_item4.png", {anchorCcp=ccp(0,0.5)})
        sp1:setScale(0.5)
        G_addLb(titleBkg, ccp(sp1:getPositionX()+50,sp1:getPositionY()), info[3] or "0", 22)

        G_addLb(cell, ccp(5,cellH-sidx*80+10), info[4] or getlocal("ac_xrqd_lab14"), 22, {anchorCcp=ccp(0,0), fColor=ccc3(101,227,254)})
    end
end

function acXrqdShowDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acXrqdVoApi:getAcVo()
    local cfg=vo.acCfg

    self:addCard(cell, self.idx)

    local lineSp = G_addSp(cell, ccp(self.bgSize.width*0.5,310), "ac_ryml_img3.png", {anchorCcp=ccp(0.5,0)})
    lineSp:setScale(self.bgSize.width/lineSp:getContentSize().width)

    local sp1 = G_addSp(cell, ccp(10,340), "acXrqd_item4.png", {anchorCcp=ccp(0,0.5)})
    sp1:setScale(0.5)
    local lb1 = G_addLb(cell, ccp(sp1:getPositionX()+50,sp1:getPositionY()), getlocal("ac_xrqd_lab17",{cfg.rLimit}), G_getLS(22,16))
    lb1:setColor(ccc3(243,209,92))

    self.tvW2=320
    self.tvH2=245
    local function callFun(cell2,idx2,cellH2)
        self:tvHandler(cell2,idx2,self.tvH2)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(cell, ccp(250,376), nil, CCSizeMake(self.tvW2, self.tvH2), callFun, callFun2, self.tvH2, 1)

    local function findSid()
        local list=vo.rankingList["r"..self.idx] or {}
        for k,v in pairs(list) do
            if v[2]==playerVoApi:getPlayerAid() then
                return k
            end
        end
        return 0
    end
    local fSid = findSid()
    local rankStr=fSid
    if fSid==0 then
        if vo.score[self.idx]<cfg.rLimit then
            rankStr=getlocal("ac_xrqd_lab16")
        else
            rankStr=getlocal("ac_xrqd_lab19")
        end
    end
    G_addLb(cell, ccp(10,280), getlocal("ac_xrqd_lab15",{rankStr}), G_getLS(22,18))

    local sp1 = G_addSp(cell, ccp(self.bgSize.width-135,280), "acXrqd_item4.png", {anchorCcp=ccp(0,0.5)})
    sp1:setScale(0.5)
    G_addLb(cell, ccp(sp1:getPositionX()+50,sp1:getPositionY()), vo.score[self.idx], 22)

    self:initSlider(cell, vo.xrqd_a1, 220, 1)
    self:initSlider(cell, vo.xrqd_a2, 160, 2)

    local function btnClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xrqd then
                acXrqdVoApi:updateData(sData.data.xrqd) 

                FormatItem2(sData.data.xrqd.reward, true ,true)
                if self.callback then
                    self.callback()
                end
                self:close()
            end
        end
        socketHelper:xrqd_donate(self.curBuyNum1,self.curBuyNum2,self.idx,realSwitchSubTab)
    end

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,getlocal("ac_xrqd_lab18"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(self.bgSize.width*0.5,10))
    cell:addChild(btn1)

    local goldIcon = CCSprite:createWithSpriteFrameName("acXrqd_item4.png")
    goldIcon:setScale(0.5)
    goldIcon:setAnchorPoint(ccp(1,0.5))
    goldIcon:setPosition(self.bgSize.width*0.5,100)
    cell:addChild(goldIcon)

    local btnStr = GetTTFLabel("0",25)
    btnStr:setAnchorPoint(ccp(0,0.5))
    btnStr:setPosition(goldIcon:getPositionX(),goldIcon:getPositionY())
    cell:addChild(btnStr)
    self.btnStr=btnStr

    self:refreshDrawBtn()
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acXrqdShowDialog:refreshDrawBtn( ... )
    if (self.curBuyNum1>0 or self.curBuyNum2>0) and acXrqdVoApi:isOver()==false then
        self.btnItem1:setEnabled(true)
    else
        self.btnItem1:setEnabled(false)
    end
end
