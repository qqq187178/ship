--指挥官勋章主面板
medalDialog=commonDialog:new()

function medalDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.attContentBg = nil
    self.tvWidth = nil
    self.suitData = nil
    self.suitLbTb = nil
    self.noSuitLb = nil
    self.refreshListener = nil
    self.suitSpace = 5--套装名字和描述之间的间隔
    self.tipSp = nil
    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    return nc
end

function medalDialog:doUserHandler()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight-105))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,20))


    --图鉴
    local function suitHandler()
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      medalVoApi:showMedalSuitSmallDialog(self.layerNum+1)
    end
    local suitItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",suitHandler,nil,getlocal("superEquip_btn_book"),25)
    -- suitItem:setAnchorPoint(ccp(0.5,0.5))
    local suitMenu=CCMenu:createWithItem(suitItem)
    suitMenu:setPosition(ccp(G_VisibleSizeWidth*0.2,60))
    suitMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(suitMenu)  

    --前往获得
    local function getHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        medalVoApi:showMedalFuBenDialog(self.layerNum+1)
    end
    local getItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",getHandler,nil,getlocal("medal_gotoGet"),25)
    local getMenu=CCMenu:createWithItem(getItem)
    getMenu:setPosition(ccp(G_VisibleSizeWidth * 0.5 ,60))
    getMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(getMenu)


    self.tipSp=CCSprite:createWithSpriteFrameName("IconTip.png")
    self.tipSp:setPosition(getMenu:getPositionX()+getItem:getContentSize().width/2-10,getMenu:getPositionY()+getItem:getContentSize().height/2-10)
    self.tipSp:setScale(0.6)
    self.bgLayer:addChild(self.tipSp)
    if medalVoApi:getLeftFuBenNum() == 0 and medalVoApi:checkHasBoxR() == false then -- 挑战次数为零并且没有进度宝箱奖励
        self.tipSp:setVisible(false)
    end


    --前往背包
    local function bagHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function showBagFunc()
            medalVoApi:showMedalBagDialog(0,self.layerNum+1)
        end
        medalVoApi:getInitData(showBagFunc, showBagFunc)
    end
    local bagItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",bagHandler,nil,getlocal("medal_bag"),25)
    local bagMenu=CCMenu:createWithItem(bagItem)
    bagMenu:setPosition(ccp(G_VisibleSizeWidth * 0.8,60))
    bagMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(bagMenu)

    local function refreshListener(event,data)
        self:update()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("medal.data.refresh",refreshListener)
end
--设置对话框里的tableView
function medalDialog:initTableView()
    local posY = G_VisibleSizeHeight-84

    -- ship 背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg = CCSprite:create("public/medal/medalBigBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(upBg)

    local boxAdd,attAdd,attSpace = 180,200,50
    if(G_isIphone5() == true or G_isIphoneX() == true)then
        boxAdd = 140
        attAdd = 100
        attSpace =  60
    end

    local boxX,boxY = G_VisibleSizeWidth/2 - 200,posY - upBg:getContentSize().height/2 + boxAdd
    --点击空白位置弹出当前位置可装配勋章列表
    local function clickMedalHandler(hd,fn,idx)
        local pos = idx-100
        local medalId = medalVoApi:getMedalIDByPos(pos)
        if medalId and medalId ~= 0 then
            medalVoApi:showMedalInfoDialog(medalId,self.layerNum+1)
        else
            medalVoApi:showMedalPosDialog(pos,self.layerNum+1)
        end
    end
    for i=1,6 do
        local posBox = LuaCCSprite:createWithSpriteFrameName("medal_pos_box.png",clickMedalHandler)
        posBox:setAnchorPoint(ccp(0.5,0.5))
        posBox:setPosition(boxX,boxY)
        self.bgLayer:addChild(posBox)
        posBox:setTag(100+i)
        posBox:setTouchPriority(-(self.layerNum-1)*20-5)

        --添加可装配图标（表示玩家拥有可装配到该位置的徽章）
        local hadSp = CCSprite:createWithSpriteFrameName("NumBg.png")
        hadSp:setAnchorPoint(ccp(0.5,0.5))
        posBox:addChild(hadSp)
        hadSp:setPosition(posBox:getContentSize().width-25,posBox:getContentSize().height-25)
        hadSp:setTag(2)
        if medalVoApi:checkIfHadMedalInPos(i) == true then
            hadSp:setVisible(true)
        else
            hadSp:setVisible(false)
        end
        
        local medalId = medalVoApi:getMedalIDByPos(i)
        if medalId and medalId ~= 0 then
            local medalIcon = medalVoApi:getMedalIcon(medalId)
            if medalIcon then
                medalIcon:setAnchorPoint(ccp(0.5,0.5))
                medalIcon:setPosition(getCenterPoint(posBox))
                posBox:addChild(medalIcon)
                medalIcon:setTag(1)

                hadSp:setVisible(false)
            end
        end

        local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..i..".png")
        posIcon:setAnchorPoint(ccp(0.5,1))
        posIcon:setPosition(ccp(boxX,boxY - posBox:getContentSize().height/2 - 2))
        self.bgLayer:addChild(posIcon)
        
        if i % 3 == 0 then
            boxX = G_VisibleSizeWidth/2 - 200
            boxY = boxY - 150
        else
            boxX = boxX + 200
        end
    end

    posY = posY - upBg:getContentSize().height + attAdd

    
    local attBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")

    -- 属性加成 背景
    self.attContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    self.attContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,attBg:getContentSize().height+attSpace*3+10))
    self.attContentBg:setAnchorPoint(ccp(0.5,1))
    self.attContentBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(self.attContentBg)

    
    attBg:setAnchorPoint(ccp(0.5,1))
    attBg:setPosition(self.attContentBg:getContentSize().width/2,self.attContentBg:getContentSize().height)
    self.attContentBg:addChild(attBg)

    -- 属性加成
    local attLb = GetTTFLabel(getlocal("allianceDomain_main_add"),G_t11)
    attLb:setAnchorPoint(ccp(0.5,0.5))
    attLb:setPosition(attBg:getContentSize().width/2,attBg:getContentSize().height/2+5)
    attBg:addChild(attLb)

    local attTb = medalVoApi:getEquipedAttr()
    local iconSize = 45
    local attX,attY = 40,self.attContentBg:getContentSize().height - attBg:getContentSize().height - attSpace/2
    for i=1,SizeOfTable(attTb) do
        local attrStr,pic = medalVoApi:getAttrByType(i)
        local value = 0
        if attTb and attTb[i] then
            value=attTb[i] * 100
        end

        local sp=CCSprite:createWithSpriteFrameName(pic)
        local iconScale=iconSize/sp:getContentSize().width
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(attX,attY)
        self.attContentBg:addChild(sp)
        sp:setScale(iconScale)

        local lb=GetTTFLabelWrap(attrStr..":",G_t11,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0,0.5))
        lb:setPosition(ccp(attX+iconSize/2+5,attY))
        self.attContentBg:addChild(lb)

        local valuelb=GetTTFLabel(value > 0 and ("+"..string.format("%.2f",value).."%") or tostring(value),20)
        valuelb:setAnchorPoint(ccp(0,0.5))
        valuelb:setPosition(ccp(lb:getPositionX()+125,attY))
        valuelb:setTag(i)
        self.attContentBg:addChild(valuelb)
        if value == 0 then
            valuelb:setColor(G_ColorWhite)
        else
            valuelb:setColor(G_ownedColor)
        end

        if i % 2 == 0 then
            attX = 40
            attY = attY - attSpace
        else
            attX = G_VisibleSizeWidth/2
        end
    end


    posY = posY - self.attContentBg:getContentSize().height - 5

    -- 套装 背景
    local suitContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    suitContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,posY-100))
    suitContentBg:setAnchorPoint(ccp(0.5,0))
    suitContentBg:setPosition(G_VisibleSizeWidth/2,100)
    self.bgLayer:addChild(suitContentBg)

    local attTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    attTitleBg:setAnchorPoint(ccp(0.5,1))
    attTitleBg:setPosition(suitContentBg:getContentSize().width/2,suitContentBg:getContentSize().height)
    suitContentBg:addChild(attTitleBg)

    -- 套装属性
    local attTitleLb = GetTTFLabel(getlocal("medal_suit_att"),G_t11)
    attTitleLb:setAnchorPoint(ccp(0.5,0.5))
    attTitleLb:setPosition(attTitleBg:getContentSize().width/2,attTitleBg:getContentSize().height/2+5)
    attTitleBg:addChild(attTitleLb)

    self.tvWidth = suitContentBg:getContentSize().width
    self.suitData = medalVoApi:getSuit()
    -- 套装tv
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(suitContentBg:getContentSize().width,suitContentBg:getContentSize().height-10-attTitleBg:getContentSize().height),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,5))
    suitContentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    self.noSuitLb = GetTTFLabelWrap(getlocal("medal_suit_noTip"),G_t5,CCSizeMake(suitContentBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noSuitLb:setAnchorPoint(ccp(0.5,0.5))
    self.noSuitLb:setPosition(ccp(suitContentBg:getContentSize().width/2,(suitContentBg:getContentSize().height-50)/2))
    suitContentBg:addChild(self.noSuitLb)
    if self.suitData and SizeOfTable(self.suitData) > 0 then
        self.noSuitLb:setVisible(false)   
    end  
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function medalDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.suitData then
            return SizeOfTable(self.suitData)
        end
        return 0 
    elseif fn=="tableCellSizeForIndex" then
        local tvHeight = self:getSuitCellHeight(idx+1)
        return  CCSizeMake(self.tvWidth,tvHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.suitLbTb then
            local lbData = self.suitLbTb[idx+1]
            local nameLb = lbData[1]
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(10,lbData[3]))
            cell:addChild(nameLb)

            local descLb = lbData[2]
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(ccp(20,self.suitSpace))
            cell:addChild(descLb)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function medalDialog:getSuitCellHeight(cellIndex)
    local cellH = 0
    local suit = self.suitData[cellIndex]
    if suit then
        local nameStr = medalVoApi:getMedalSuitName(suit[1],suit[2])
        local nameLb=GetTTFLabelWrap(nameStr,G_t4,CCSizeMake(self.tvWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

        local descStr = medalVoApi:getMedalSuitDesc(suit[2])
        local descLb=GetTTFLabelWrap(descStr,G_t5,CCSizeMake(self.tvWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        
        cellH = nameLb:getContentSize().height + descLb:getContentSize().height + self.suitSpace*2
        if self.suitLbTb == nil then
            self.suitLbTb = {}
        end
        self.suitLbTb[cellIndex] = {nameLb,descLb,cellH}
    end
    return cellH
end

function medalDialog:update()
    for i=1,6 do
        local posBox = tolua.cast(self.bgLayer:getChildByTag(100+i),"LuaCCSprite")
        if posBox then
            local medalIcon = tolua.cast(posBox:getChildByTag(1),"LuaCCSprite")
            if medalIcon then
                medalIcon:removeFromParentAndCleanup(true)
                medalIcon = nil
            end
            local hadSp = tolua.cast(posBox:getChildByTag(2),"CCSprite")
            if hadSp then
                if medalVoApi:checkIfHadMedalInPos(i) == true then
                    hadSp:setVisible(true)
                else
                    hadSp:setVisible(false)
                end
            end

            local medalId = medalVoApi:getMedalIDByPos(i)
            if medalId and medalId ~= 0 then
                medalIcon = medalVoApi:getMedalIcon(medalId)
                if medalIcon then
                    medalIcon:setAnchorPoint(ccp(0.5,0.5))
                    medalIcon:setPosition(getCenterPoint(posBox))
                    posBox:addChild(medalIcon)
                    medalIcon:setTag(1)
                    if hadSp then
                        hadSp:setVisible(false)
                    end
                end
            end
        end
    end
    if self and self.attContentBg then
        local attTb = medalVoApi:getEquipedAttr()
        for i=1,SizeOfTable(attTb) do
            local value = 0
            if attTb and attTb[i] then
                value=attTb[i] * 100
            end
            local lb = tolua.cast(self.attContentBg:getChildByTag(i),"CCLabelTTF")
            if lb then
                lb:setString(value > 0 and ("+"..string.format("%.2f",value).."%") or tostring(value))
                if value == 0 then
                    lb:setColor(G_ColorWhite)
                else
                    lb:setColor(G_ownedColor)
                end
            end
        end
    end
    self.suitData = medalVoApi:getSuit()
    self.suitLbTb = {}
    if self.suitData and SizeOfTable(self.suitData) > 0 then
        self.noSuitLb:setVisible(false)  
    else
        self.noSuitLb:setVisible(true) 
    end 
    if self.tv then
        self.tv:reloadData()
    end

    if self.tipSp then
        if medalVoApi:getLeftFuBenNum() == 0 and medalVoApi:checkHasBoxR() == false then
            self.tipSp:setVisible(false)
        else
            self.tipSp:setVisible(true)
        end
    end
end


function medalDialog:tick()
    
end

function medalDialog:dispose()
    eventDispatcher:removeEventListener("medal.data.refresh",self.refreshListener)
    self.refreshListener = nil
    self.attContentBg = nil
    self.tvWidth = nil
    self.suitData = nil
    self.suitLbTb = nil
    self.noSuitLb = nil
    self.suitSpace = nil
    self.tv = nil
    self.tipSp = nil
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/medal/medalBigBg.jpg")
    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")
end




