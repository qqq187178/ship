acUnitepowerTab3 ={}
function acUnitepowerTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acUnitepowerTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acUnitepowerTab3:initTableView()
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "ac_unitepower_tab3_info",{touchNum=9, scale=1})
    self:initTitle()
end

function acUnitepowerTab3:initTitle()
    local vo = acUnitepowerVoApi:getAcVo()

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_unitepower_tab3.png", {anchorCcp=ccp(0.5,1),childNum=0, layerNum=self.layerNum, touchNum=5, callFun=function()end})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local sc=0.45
    local sy=G_SH-170
    local leftSp = LuaCCSprite:createWithSpriteFrameName("acup_jf_jt.png",function()end)
    leftSp:setAnchorPoint(ccp(0,0.5))
    leftSp:setPosition(ccp(100,sy))
    self.bgLayer:addChild(leftSp,30)
    leftSp:setScale(sc)

    local leftLb=GetTTFLabel("",20)
    leftLb:setAnchorPoint(ccp(0, 0.5))
    leftLb:setPosition(ccp(leftSp:getPositionX()+leftSp:getContentSize().width*sc+10, sy))
    self.bgLayer:addChild(leftLb)
    self.leftLb=leftLb

    local rightSp = LuaCCSprite:createWithSpriteFrameName("acup_quan.png",function()end)
    rightSp:setAnchorPoint(ccp(0,0.5))
    rightSp:setPosition(ccp(250,sy))
    self.bgLayer:addChild(rightSp,30)
    rightSp:setScale(sc)

    local rightLb=GetTTFLabel("",20)
    rightLb:setAnchorPoint(ccp(0, 0.5))
    rightLb:setPosition(ccp(rightSp:getPositionX()+rightSp:getContentSize().width*sc+5, sy))
    self.bgLayer:addChild(rightLb)
    self.rightLb=rightLb

    local goldSp = LuaCCSprite:createWithSpriteFrameName("IconGold.png",function()end)
    goldSp:setAnchorPoint(ccp(0,0.5))
    goldSp:setPosition(ccp(400,sy))
    self.bgLayer:addChild(goldSp,30)
    -- goldSp:setScale(sc)

    local goldLb=GetTTFLabel("",20)
    goldLb:setAnchorPoint(ccp(0, 0.5))
    goldLb:setPosition(ccp(goldSp:getPositionX()+goldSp:getContentSize().width+5, sy))
    self.bgLayer:addChild(goldLb)
    self.goldLb=goldLb

    G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, sy-60), getlocal("ac_unitepower_tab3_lb1"), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0.5),lbType="center", fColor=G_ColorYellow2})

    local function callBack(...)
      return self:eventHandler_top(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv_top=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,200),nil)
    self.tv_top:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.tv_top:setAnchorPoint(ccp(0,1))
    self.tv_top:setPosition(ccp(0,sy-260))
    self.bgLayer:addChild(self.tv_top)

    self.cellH=#vo.shopList*220
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_SH-380-25),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,25))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acUnitepowerTab3:eventHandler_top(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_SW, 200)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acUnitepowerVoApi:getAcVo()
    local sy = 100
    G_addSp(cell, ccp(5, sy), "ac_unitepower_tab3_pro.png", {anchorCcp=ccp(0,0.5),childNum=1})
    local proBkgSp = G_addSp(cell, ccp(G_SW-5, sy), "ac_unitepower_tab3_proBkg.png", {anchorCcp=ccp(1,0.5),childNum=2})

    local iconW=80
    local rdTb=FormatItem2(vo.gift)
    local sx=G_SW*0.5-((#rdTb)*iconW)*0.5+10
    
    for k1,v1 in pairs(rdTb) do
        local drawEd=vo.sgift[k1]==1
        local canDraw=(vo.jf_jt>=vo.scoreNeed1[k1])
        local function drawFun()
            if drawEd==true or canDraw==false then
                do return end
            end
            local function getRawardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.unitepower then
                    acUnitepowerVoApi:updata(sData.data.unitepower) 
                    FormatItem2(sData.data.unitepower.reward,true,true)
                    self:updateUI()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),30)
                end
            end
            self:daDian(k1+8)
            socketHelper:unitepower_sgift(k1,getRawardCallback)
            return false
        end
        local iconSp,iconScale1=G_getItemIcon(v1,iconW-20,true,self.layerNum,drawFun)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-7)
        iconSp:setAnchorPoint(ccp(0,0))
        iconSp:setPosition(sx+iconW*(k1-1),sy+15)
        cell:addChild(iconSp,5)
        -- if v1.type=="p" then
        --     G_showPropDetail2(v1.key,iconSp,nil,nil,self.layerNum, nil, 0)
        -- end
        if drawEd then
            local gouSp = CCSprite:createWithSpriteFrameName("monthlysignFreeGetIcon.png");
            gouSp:setAnchorPoint(ccp(0.5,0.5));
            gouSp:setPosition(ccp(iconSp:getContentSize().width*0.5,iconSp:getContentSize().height*0.5))
            iconSp:addChild(gouSp)
        end

        local numLb=GetTTFLabel("x"..FormatNumber(v1.num),25)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(iconSp:getContentSize().width-5,0)
        numLb:setScale(0.8/iconScale1)
        iconSp:addChild(numLb)

        local numLb2=GetTTFLabel(vo.scoreNeed1[k1],22)
        numLb2:setAnchorPoint(ccp(0.5,0))
        numLb2:setPosition(iconSp:getPositionX()+iconW*0.5-10,sy-36)
        cell:addChild(numLb2,5)

        G_addSp(cell, ccp(G_getPx(numLb2), sy), "ac_unitepower_tab3_hub"..(canDraw==true and 1 or 2)..".png", {anchorCcp=ccp(0.5,0.5),childNum=3})
        if canDraw==true then
            local scaleX = (G_getW(proBkgSp)-G_getPx(numLb2))/G_getW(proBkgSp)
            proBkgSp:setScaleX(scaleX)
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

function acUnitepowerTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_SW,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acUnitepowerVoApi:getAcVo()
    local bkgH=220
    local bkgW=622
    
    --shop
    for k,v in pairs(vo.shopList) do
        local bkg2 = G_addSp(cell, ccp(9, self.cellH-(k-1)*bkgH), "ac_unitepower_tab3_cellBkg.png", {anchorCcp=ccp(0,1),childNum=1})

        local zheNum=vo.discount[k]
        local needJFNum=vo.scoreNeed2[k]
        G_addWrapLb(bkg2, ccp(15, bkgH-30), getlocal("ac_unitepower_tab3_lb2",{needJFNum,zheNum*100}), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5)})

        self:getSell(bkg2,v[1],0,k)
        if v[2] then
            self:getSell(bkg2,v[2],1,k)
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

function acUnitepowerTab3:getSell(bkg,sellData,leftNum,idx)
    local cellBkg
    if leftNum==0 then
        cellBkg = G_addSp(bkg, ccp(10, G_getH(bkg)-50), "ac_unitepower_tab3_itemBkg.png", {anchorCcp=ccp(0,1),childNum=1})
    else
        cellBkg = G_addSp(bkg, ccp(G_getW(bkg)-10, G_getH(bkg)-50), "ac_unitepower_tab3_itemBkg.png", {anchorCcp=ccp(1,1),childNum=1})
    end

    local iconW=90
    local item=FormatItem2(sellData.reward)[1]
    local iconSp,iconScale = G_getItemIcon(item,iconW,true,self.layerNum)
    iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
    iconSp:setAnchorPoint(ccp(0,0))
    iconSp:setPosition(ccp(20,40))
    cellBkg:addChild(iconSp)
     if item.type=="p" and item.type ~= "minister" then
        G_showPropDetail2(item.key,iconSp,nil,nil,self.layerNum, nil, 0)
     end
    
    local numLb=GetTTFLabel("x"..FormatNumber(item.num),22)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition(iconSp:getContentSize().width-5,0)
    numLb:setScale(0.8/iconScale)
    iconSp:addChild(numLb)

    local vo=acUnitepowerVoApi:getAcVo()
    local zheNum=vo.discount[idx]
    local needJFNum=vo.scoreNeed2[idx]
    local curBuyNum=vo.shop[idx][leftNum+1]
    local maxNum=sellData.limit

    local numLb2=GetTTFLabel(getlocal("ac_redbagback_lb3",{curBuyNum,maxNum}),25)
    numLb2:setAnchorPoint(ccp(0.5,0))
    numLb2:setPosition(iconSp:getPositionX()+iconW*0.5,5)
    cellBkg:addChild(numLb2)

    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- goldIcon:setScale(0.8)
    goldIcon:setAnchorPoint(ccp(0,0.5))
    goldIcon:setPosition(ccp(170,cellBkg:getContentSize().height*0.75))
    cellBkg:addChild(goldIcon,1)

    local costStr = GetTTFLabel(sellData.yuanjia,22)
    costStr:setAnchorPoint(ccp(0,0.5))
    costStr:setPosition(ccp(goldIcon:getPositionX()+35,goldIcon:getPositionY()))
    cellBkg:addChild(costStr,1)
    costStr:setColor(G_ColorRed)

    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
    rline:setAnchorPoint(ccp(0,0.5))
    rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
    rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
    cellBkg:addChild(rline,1)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- goldIcon2:setScale(0.8)
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(ccp(goldIcon:getPositionX(),cellBkg:getContentSize().height*0.6))
    cellBkg:addChild(goldIcon2,1)

    local costStr2 = GetTTFLabel(sellData.price,22)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setColor(G_ColorYellow)
    costStr2:setPosition(ccp(costStr:getPositionX(),goldIcon2:getPositionY()))
    cellBkg:addChild(costStr2,1)

    local youhuiNum=0
    if vo.quan < math.ceil(sellData.price*zheNum) then
        youhuiNum = vo.quan
    else
        youhuiNum=math.ceil(sellData.price*zheNum)
    end
    local needGoldNum=sellData.price-math.ceil(youhuiNum)
    local function buyFun(tag,object)
        if playerVo.gems<needGoldNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem"),30)
            do return end
        end
        -- if curBuyNum>=maxNum then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab3_lb3"),30)
        --     do return end
        -- end

        local function panicBack()
            local function getRawardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.unitepower then
                    acUnitepowerVoApi:updata(sData.data.unitepower) 
                    FormatItem2(sData.data.unitepower.reward,true,true)
                    local diffGems = playerVoApi:getGems()-needGoldNum
                    playerVoApi:setValue("gems",diffGems)
                    self:updateUI()
                end
            end
            self:daDian((20+idx).."_"..(leftNum+1))
            socketHelper:unitepower_shop(idx,leftNum+1,getRawardCallback)
        end
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            -- local td=acUnitepowerSellDialog:new()
            -- td:init(panicBack,nil,false,sellData.price,youhuiNum,true,vo.quan,sceneGame,item,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true,nil,zheNum)

            local td = acUnitepowerSellDialog:new()
            local initData = {layerNum = self.layerNum+1, titleStr = getlocal("buy"), width = 530, height = 520, dataTb={
                callBack=panicBack,
                price=sellData.price,
                youhuiNum = youhuiNum,
                quanNum = vo.quan,
                item = item,
                zheNum=zheNum,
            }}
            td:init(initData)
        end
    end
    local sellBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",buyFun,nil,getlocal("buy"),25,0)
    sellBtn:setScale(0.9)
    sellBtn:setAnchorPoint(ccp(0,0))
    local sellMenu=CCMenu:createWithItem(sellBtn)
    sellMenu:setAnchorPoint(ccp(0,0))
    sellMenu:setPosition(ccp(150,10))
    sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    cellBkg:addChild(sellMenu)

    if curBuyNum>=maxNum then
        numLb2:setColor(G_ColorRed)
        sellBtn:setEnabled(false)
    end
    if vo.jf_jt<needJFNum then
        sellBtn:setEnabled(false)
    end
end

function acUnitepowerTab3:updateUI()
    local vo = acUnitepowerVoApi:getAcVo()
    if vo and self.leftLb and activityVoApi:isStart(vo) == true then
        self.leftLb:setString(vo.jf_jt or 0)
        self.rightLb:setString(vo.quan or 0)
        self.goldLb:setString(FormatNumber(playerVoApi:getGems()))

        if self.tv_top then
            self.tv_top:reloadData()
        end

        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acUnitepowerTab3:daDian(type)
    -- 领取军团阶段奖励次数1-N（ac_tuanjiezhili_9~N）
    -- 购买道具的次数N+1~M（ac_tuanjiezhili_N+1~M）
    local events={}
    events["ac_tuanjiezhili_"..type]={type=1,value=1}
    statisticsHelper:behaviorEvents(events)
end

function acUnitepowerTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
