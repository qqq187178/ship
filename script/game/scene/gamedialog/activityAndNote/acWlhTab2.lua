acWlhTab2 = commonDialog:new()

function acWlhTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acWlhTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acWlhTab2:initTableView()
    local vo = acWlhVoApi:getAcVo()
    
    local bkgStr="public/acwlh_tab2_bkg.jpg"
    local bkgW=660
    local bkgH=270


    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    topforbidSp:setTouchPriority(-(self.layerNum-1)*20-4)
    topforbidSp:setAnchorPoint(ccp(0.5,1))
    topforbidSp:setContentSize(CCSize(bkgW,bkgH-50))
    topforbidSp:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    topforbidSp:setOpacity(0)
    self.bgLayer:addChild(topforbidSp)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite=CCSprite:create(bkgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    self.bgLayer:addChild(backSprite)
    self.bkg=backSprite
    
    local acVo = acWlhVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(bkgW*0.5,bkgH-3)
    backSprite:addChild(messageLabel)
    
    local giftStr=""
    if vo and vo.appear and vo.appear>1 then
        giftStr="_v"..vo.appear
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(390, 90), getlocal("ac_wlh_tab2_desc"..giftStr), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(160,140)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local hasLb = GetTTFLabel("",G_getLS(25,20))
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(20, 90)
    backSprite:addChild(hasLb)
    self.hasLb=hasLb

    G_addInfoBtn(backSprite, self.layerNum, ccp(bkgW - 45, bkgH - 30), 3, "ac_wlh_tab2_info")

    local cfg=vo.acCfg
    self.tvLen=#cfg.changeList
    self.tvH=160
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,G_VisibleSizeHeight-400), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 30)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acWlhTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        self:initCell(cell,idx)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acWlhTab2:initCell(cell,idx)
    local vo=acWlhVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=acWlhVoApi:getShopList()[idx+1]
    local item=FormatItem(info.r)[1]
    local costItem=FormatItem(info.cost)[1]
    
    local cellW=620
    local cellH=self.tvH
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(cellW, cellH))
    backSprie:setAnchorPoint(ccp(0.5, 0))
    backSprie:setPosition(G_VisibleSizeWidth*0.5,0)
    cell:addChild(backSprie)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local icon,iconScale=G_getItemIcon(item,iconW,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,50)
    backSprie:addChild(icon)
    -- local numLb=GetTTFLabel("x"..FormatNumber(item.num),20)
    -- numLb:setAnchorPoint(ccp(1,0))
    -- numLb:setScale(1/iconScale*0.5)
    -- numLb:setPosition(icon:getContentSize().width-5,5)
    -- icon:addChild(numLb)

    local nameLb=GetTTFLabelWrap(item.name,G_getLS(25,18),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(120,cellH-20)
    backSprie:addChild(nameLb)

    local lastNum=info.limit-vo.exc[info.index]
    local lastLb=GetTTFLabel(getlocal("ac_allianceshare_lab11",{lastNum,info.limit}),G_getLS(25,18))
    lastLb:setAnchorPoint(ccp(0,0))
    lastLb:setPosition(120,70)
    backSprie:addChild(lastLb)

    local bkgxx = CCSprite:createWithSpriteFrameName("ac_pfzm_0.png")
    bkgxx:setAnchorPoint(ccp(0,0))
    bkgxx:setPosition(5,5)
    backSprie:addChild(bkgxx)

    local function touchGaojisp(a,b,idxs)
        local str= acWlhVoApi:getCheckTb(info.index)
        local isV=false
        if str and str=="true" then
            isV=false
        else
            isV=true
        end   
        acWlhVoApi:setCheckTb(info.index,isV) 
        self:updateUI()
    end

    local ssp1 = CCSprite:createWithSpriteFrameName("ac_pfzm_4.png")
    ssp1:setAnchorPoint(ccp(0,0))
    ssp1:setPosition(5,5)
    ssp1:setScale(1.2)
    backSprie:addChild(ssp1)

    local ssp2 = LuaCCSprite:createWithSpriteFrameName("ac_pfzm_3.png",touchGaojisp)
    ssp2:setAnchorPoint(ccp(0,0))
    ssp2:setPosition(5,5)
    ssp2:setTag(idx+1)
    ssp2:setScale(1.2)
    ssp2:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(ssp2)

    local str= acWlhVoApi:getCheckTb(info.index)
    if str and str=="true" then
        ssp2:setVisible(true)
    else
        ssp2:setVisible(false)
    end

    local slb=GetTTFLabel(getlocal("ac_pfzm_lb5"),G_getLS(22,18))
    slb:setAnchorPoint(ccp(0,0))
    slb:setPosition(40,6)
    backSprie:addChild(slb)

    local bagNum=bagVoApi:getItemNumId(costItem.id)

    local function buyFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wlh then
                acWlhVoApi:updateData(sData.data.wlh)

                bagVoApi:useItemNumId(costItem.id,costItem.num*self.buyNum)
                G_dadian2("ac_wlh_ex_"..info.index,self.buyNum)

                FormatItem2(sData.data.wlh.reward,true,true)
                self:updateUI()
            end
        end
        local function sureFun(buyNum)
            self.buyNum=buyNum
            socketHelper:wlh_shop(info.index,buyNum,realSwitchSubTab)
        end

        local td = acWlhBuyDialog:new()
        local canBuyNum=math.floor(bagNum/costItem.num)
        local maxNum=math.min(canBuyNum,lastNum)
        td:init(self.layerNum+1,sureFun,1,maxNum,costItem.num,2)
    end
    local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",buyFun,nil,getlocal("activity_loversDay_tab2"),25)
    buyItem:setAnchorPoint(ccp(1,0))
    buyItem:setScale(0.8)
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setPosition(cellW-10,20)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyMenu)

    if lastNum<1 or bagNum<costItem.num then
        buyItem:setEnabled(false)
    else
        buyItem:setEnabled(true)
    end

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName(costItem.pic)
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setScale(0.5)
    goldIcon1:setPosition(buyItem:getContentSize().width/2+10,buyItem:getContentSize().height+goldIconAddH)
    buyItem:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(costItem.num, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem:getContentSize().width/2,buyItem:getContentSize().height+goldIconAddH))
    buyItem:addChild(costLb1)
    self.costLb1=costLb1
    
end

function acWlhTab2:updateUI()
    local vo = acWlhVoApi:getAcVo()
    local cfg = vo.acCfg
    
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    
    local costItem=FormatItem(cfg.showItem)[1]
    local bagNum=bagVoApi:getItemNumId(costItem.id)
    self.hasLb:setString(getlocal("ac_pfzm_lb1",{bagNum}))

    local costItem2=FormatItem(cfg.showItem2)[1]
    local bagNum2=bagVoApi:getItemNumId(costItem2.id)
    if self.hasLb2 then
        self.hasLb2:setString(getlocal("ac_pfzm_lb1",{bagNum2}))
    end

    if self.hasIcon==nil then
        self.hasIcon = CCSprite:createWithSpriteFrameName(costItem.pic);
        self.hasIcon:setAnchorPoint(ccp(0,0.5));
        self.hasIcon:setScale(0.5)
        self.bkg:addChild(self.hasIcon)

        self.hasLb2 = GetTTFLabel(getlocal("ac_pfzm_lb1",{bagNum2}),G_getLS(25,20))
        self.hasLb2:setAnchorPoint(ccp(0,0.5))
        self.hasLb2:setPosition(G_VisibleSizeWidth-120, 90)
        self.bkg:addChild(self.hasLb2)

        self.hasIcon2 = CCSprite:createWithSpriteFrameName(costItem2.pic);
        self.hasIcon2:setAnchorPoint(ccp(0,0.5));
        self.hasIcon2:setScale(0.5)
        self.bkg:addChild(self.hasIcon2)
    end
    self.hasIcon:setPosition(self.hasLb:getPositionX()+self.hasLb:getContentSize().width,self.hasLb:getPositionY())
    self.hasLb2:setPosition(self.hasIcon:getPositionX()+self.hasIcon:getContentSize().width,self.hasLb:getPositionY())
    self.hasIcon2:setPosition(self.hasLb2:getPositionX()+self.hasLb2:getContentSize().width,self.hasLb:getPositionY())
end

function acWlhTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
