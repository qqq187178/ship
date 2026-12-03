planeDeviceDialogTab2={}

function planeDeviceDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.allTabs = nil
    nc.selectedTabIndex = 0
    nc.bagTb = nil
    nc.tv = nil

    nc.noTip = nil
    nc.bulkSaleBtn = nil
    nc.equipBtn = nil


    nc.checkBg = nil
    nc.typeTb = nil

    return nc
end

function planeDeviceDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:startShow()
    return self.bgLayer
end

function planeDeviceDialogTab2:startShow()
    self.allTabs = {}
    local tabTb = {getlocal("plane2_bag1"),getlocal("plane2_bag2"),getlocal("plane2_bag3")}
    local tabBtn=CCMenu:create()
    local tabIndex=0
    local picName,picNameDown = G_getTabPicName(3)
    for k,v in pairs(tabTb) do
        local tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        local function tabClick(idx)
           return self:tabClickColor(idx)
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(20+tabBtnItem:getContentSize().width * (tabIndex+0.5),0)

        local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake((self.bgLayer:getContentSize().width-60)/SizeOfTable(tabTb),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        tabBtnItem:addChild(lb,1)
        lb:setTag(31)
        if tabIndex~=self.selectedTabIndex then
          lb:setColor(G_tabTitleColorUnselected)
        else
          lb:setColor(G_tabTitleColorSelected)
        end
        self.allTabs[k]=tabBtnItem
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(tabIndex)
        tabIndex=tabIndex+1
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,G_VisibleSizeHeight-190)
    self.bgLayer:addChild(tabBtn)
    
    self.checkBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
    self.checkBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,60))
    self.checkBg:setAnchorPoint(ccp(0,1))
    self.checkBg:setOpacity(0)
    self.checkBg:setPosition(0,G_VisibleSizeHeight-220)
    self.bgLayer:addChild(self.checkBg)

    local checkX,checkY = 20,self.checkBg:getContentSize().height*0.5
    self.typeTb = {}
    for i=1,2 do
        self.typeTb[i] = 1
        local checkIcon = CCSprite:createWithSpriteFrameName("plane_OL_checkBtn.png")--BtnCheck.png
        local function checkClick(hd,fn,idx)
            if checkIcon:isVisible()==true then
                checkIcon:setVisible(false)
                self.typeTb[idx] = 0
            else
                checkIcon:setVisible(true)
                self.typeTb[idx] = 1
            end
            self:updateBagTb()
            if self.tv then
                self.tv:reloadData()
            end
        end
        local checkBg = LuaCCSprite:createWithSpriteFrameName("plane_OL_checkBtnUn.png",checkClick)--BtnCheckBg.png
        checkBg:setAnchorPoint(ccp(0,0.5))
        checkBg:setTouchPriority(-(self.layerNum-1)*20-4)
        checkBg:setPosition(ccp(checkX,checkY))
        self.checkBg:addChild(checkBg)
        checkBg:setTag(i)

        checkIcon:setPosition(getCenterPoint(checkBg))
        checkBg:addChild(checkIcon)

        checkX = checkX + checkBg:getContentSize().width

        local checkLb=GetTTFLabel(getlocal("plane2_device_type"..i),G_t5)
        local maxW = G_VisibleSizeWidth * 0.5 - checkBg:getContentSize().width - 40
        if checkLb:getContentSize().width > maxW then
            checkLb = GetTTFLabelWrap(getlocal("plane2_device_type"..i),G_t5,CCSizeMake(maxW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        end
        checkLb:setAnchorPoint(ccp(0,0.5))
        checkLb:setPosition(checkX,checkY)
        self.checkBg:addChild(checkLb)

        checkX = checkX + checkLb:getContentSize().width + 40
    end

    self.checkBg:setVisible(false)
    
    self.tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), function () end)
    self.tvBg:setAnchorPoint(ccp(0.5, 0))
    self.tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, self.checkBg:getPositionY() - 120))
    self.tvBg:setPosition(G_VisibleSizeWidth / 2, 120)
    self.tvBg:setIsSallow(false)
    self.tvBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:addChild(self.tvBg)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,self.tvBg:getContentSize(),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,0))
    self.tv:setMaxDisToBottomOrTop(120)
    self.tvBg:addChild(self.tv)

    self.topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9,9,2,2), function()end)
    self.topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-self.tvBg:getPositionY()-self.tvBg:getContentSize().height))
    self.topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.topForbidSp:setAnchorPoint(ccp(0, 0))
    self.topForbidSp:setPosition(0,self.tvBg:getPositionY()+self.tvBg:getContentSize().height)
    self.topForbidSp:setVisible(false)
    self.bgLayer:addChild(self.topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9,9,2,2), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,120))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    bottomForbidSp:setAnchorPoint(ccp(0, 1))
    bottomForbidSp:setPosition(0,120)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    --一键分解
    local function onBulkSale()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.selectedTabIndex == 0 then--分解零件
            planeOverLoadVoApi:showDecomposeSDialog(1,self.layerNum+1)
        elseif self.selectedTabIndex == 1 then--分解碎片
            planeOverLoadVoApi:showDecomposeSDialog(2,self.layerNum+1)
        end
    end
    
    local bulkSaleItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onBulkSale,11,getlocal("bulksale"),G_t8)
    self.bulkSaleBtn=CCMenu:createWithItem(bulkSaleItem)
    self.bulkSaleBtn:setPosition(ccp(self.bgLayer:getContentSize().width * 0.5,60))
    self.bulkSaleBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.bulkSaleBtn)

    self:tabClickColor(self.selectedTabIndex)
end

function planeDeviceDialogTab2:updateBagTb()
    if self.selectedTabIndex == 0 then
        self.bagTb = planeOverLoadVoApi:getPartListForBag(nil,true)
    elseif self.selectedTabIndex == 1 then
        self.bagTb = planeOverLoadVoApi:getPartFragmentListForBag(true)
    else
        self.bagTb = planeOverLoadVoApi:getDeviceListForBag(self.typeTb)
    end
    if self.selectedTabIndex == 0 then
        if self.bagTb and SizeOfTable(self.bagTb) > 0 then
            if self.noTip then
                self.noTip:setVisible(false)
            end
        else
            if self.noTip == nil then
                self.noTip = GetTTFLabel(getlocal("serverWarLocal_noData"),G_t5)
                self.noTip:setPosition(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height/2)
                self.bgLayer:addChild(self.noTip)
            else
                self.noTip:setVisible(true)
            end
        end
    else
        if self.noTip then
            self.noTip:setVisible(false)
        end
    end
end

function planeDeviceDialogTab2:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_tabTitleColorSelected)
        else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_tabTitleColorUnselected)
        end
    end
    self:updateBagTb()
    self:updateBtnOneKey()
    local tvH = self.checkBg:getPositionY()
    local tvY = 30
    if self.selectedTabIndex == 2 then
        self.checkBg:setVisible(true)
        tvH = tvH - self.checkBg:getContentSize().height
    else
        tvY = 120
        self.checkBg:setVisible(false)
    end
    tvH = tvH - tvY
    if self.tv then
        self.tvBg:setPositionY(tvY)
        self.tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,tvH))

        self.topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-self.tvBg:getPositionY()-self.tvBg:getContentSize().height))
        self.topForbidSp:setPosition(0,self.tvBg:getPositionY()+self.tvBg:getContentSize().height)
        self.tv:setViewSize(self.tvBg:getContentSize())
        self.tv:reloadData()
    end
end

function planeDeviceDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.selectedTabIndex == 0 then
            if self.bagTb then
                return math.ceil(SizeOfTable(self.bagTb)/5)
            end
        else
            if self.bagTb then
                local maxNum
                if self.selectedTabIndex == 1 then
                    maxNum = 1
                    if planeOverLoadVoApi:getE1Num() > 0 then
                        maxNum = maxNum + 1
                    end
                else
                    maxNum = 2
                end
                return math.ceil((maxNum+SizeOfTable(self.bagTb))/5)
            else
                return 1
            end            
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.tvBg:getContentSize().width,120)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = G_VisibleSizeWidth
        local cellHeight = 120
        local showIndex
        local num = 5
        local oneSpaceX = self.tvBg:getContentSize().width / num
        if self.selectedTabIndex == 0 then --零件
            local function clickPartIcon(tag)
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    planeOverLoadVoApi:showPartInfoSDialog(self.bagTb,tag,nil,self.layerNum+1)
                end
            end
            for i=1,num do
                showIndex = idx * num + i
                if showIndex <= SizeOfTable(self.bagTb) then
                    local pId = self.bagTb[showIndex]
                    local pVo = planeOverLoadVoApi:getPartVoById(pId)
                    if pVo then
                        local pIcon = pVo:getIcon(clickPartIcon,true)
                        if pIcon then
                            pIcon:setAnchorPoint(ccp(0.5,0.5))
                            cell:addChild(pIcon)
                            pIcon:setPosition(ccp(oneSpaceX * (i - 0.5),60))
                            pIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                            pIcon:setTag(showIndex)
                        end
                    end
                end
            end
            
        elseif self.selectedTabIndex == 1 then--碎片
            local function clickPartFIcon(tag)
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    planeOverLoadVoApi:showPartFInfoSDialog(self.bagTb,tag,nil,self.layerNum+1)
                end
            end
            local propMaxNum = 1
            if planeOverLoadVoApi:getE1Num() > 0 then
                propMaxNum = propMaxNum + 1
            end
            local maxNum = propMaxNum
            if self.bagTb then
                maxNum =  maxNum + SizeOfTable(self.bagTb)
            end
            for i=1,num do
                showIndex = idx * num + i
                if showIndex <= maxNum then
                    if showIndex <= propMaxNum then
                        local itemReward,hadNum
                        if showIndex == 1 then
                            hadNum = planeOverLoadVoApi:getPartExp()
                            itemReward = {overload={{exp=hadNum}}}
                        -- elseif showIndex == 2 then
                        --     hadNum = planeOverLoadVoApi:getDeviceExpByType(1)
                        --     itemReward = {overload={{wexp=hadNum}}}
                        -- elseif showIndex == 3 then
                        --     hadNum = planeOverLoadVoApi:getDeviceExpByType(2)
                        --     itemReward = {overload={{bexp=hadNum}}}
                        else
                            hadNum = planeOverLoadVoApi:getE1Num()
                            itemReward = {overload={{e1=hadNum}}}
                        end
                        local item = FormatItem(itemReward)[1]
                        local pIcon = G_getItemIcon(item,100,true,self.layerNum)
                        if pIcon then
                            pIcon:setAnchorPoint(ccp(0.5,0.5))
                            cell:addChild(pIcon)
                            pIcon:setPosition(ccp(oneSpaceX * (i - 0.5),60))
                            pIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                        end

                        local numLb = GetTTFLabel("x"..FormatNumber(hadNum),G_t5)
                        numLb:setAnchorPoint(ccp(1,0))
                        numLb:setPosition(ccp(pIcon:getContentSize().width-5,5))
                        pIcon:addChild(numLb)
                    else
                        showIndex = showIndex - propMaxNum
                        local pfId = self.bagTb[showIndex]
                        local pfVo = planeOverLoadVoApi:getPartFragmentVoById(pfId)
                        if pfVo then
                            local pfIcon = pfVo:getIcon(clickPartFIcon)
                            if pfIcon then
                                pfIcon:setAnchorPoint(ccp(0.5,0.5))
                                cell:addChild(pfIcon)
                                pfIcon:setPosition(ccp(oneSpaceX * (i - 0.5),60))
                                pfIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                                pfIcon:setTag(showIndex)
                            end
                        end
                    end
                end
            end
        else--过载装置
            local function clickDeviceIcon(tag)
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    planeOverLoadVoApi:showDevicePageSDialog(self.bagTb,tag,nil,nil,self.layerNum+1)
                end
            end
            local maxNum = 2
            if self.bagTb then
                maxNum =  maxNum + SizeOfTable(self.bagTb)
            end
            for i=1,num do
                showIndex = idx * num + i
                if showIndex <= maxNum then
                    if showIndex <= 2 then
                        local itemReward,hadNum
                        if showIndex == 1 then
                            hadNum = planeOverLoadVoApi:getDeviceExpByType(1)
                            itemReward = {overload={{wexp=hadNum}}}
                        else
                            hadNum = planeOverLoadVoApi:getDeviceExpByType(2)
                            itemReward = {overload={{bexp=hadNum}}}
                        end
                        local item = FormatItem(itemReward)[1]
                        local pIcon = G_getItemIcon(item,100,true,self.layerNum)
                        if pIcon then
                            pIcon:setAnchorPoint(ccp(0.5,0.5))
                            cell:addChild(pIcon)
                            pIcon:setPosition(ccp(oneSpaceX * (i - 0.5),60))
                            pIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                        end

                        local numLb = GetTTFLabel("x"..FormatNumber(hadNum),G_t5)
                        numLb:setAnchorPoint(ccp(1,0))
                        numLb:setPosition(ccp(pIcon:getContentSize().width-5,5))
                        pIcon:addChild(numLb)
                    else
                        showIndex = showIndex - 2

                        local dId = self.bagTb[showIndex][1]
                        local num = self.bagTb[showIndex][2]
                        local dVo = planeOverLoadVoApi:getDeviceVoById(dId)
                        if dVo then
                            local dIcon = planeOverLoadVoApi:getDeviceIcon(dVo:getCfgId(),dVo:getRank(),num,clickDeviceIcon,true,dVo:isLock())
                            if dIcon then
                                dIcon:setAnchorPoint(ccp(0.5,0.5))
                                cell:addChild(dIcon)
                                dIcon:setPosition(ccp(oneSpaceX * (i - 0.5),60))
                                dIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                                dIcon:setTag(showIndex)
                            end
                        end
                    end
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    elseif fn=="ccScrollEnable" then
    end
end

function planeDeviceDialogTab2:updateBtnOneKey()
    if self.bulkSaleBtn== nil then
        do return end
    end
    if self.selectedTabIndex ~= 2 then
        self.bulkSaleBtn:setVisible(true)
        local bulkSaleItem = tolua.cast(self.bulkSaleBtn:getChildByTag(11),"CCMenuItemSprite")
        if self.bagTb and SizeOfTable(self.bagTb) > 0 then
            bulkSaleItem:setEnabled(true)
        else
            bulkSaleItem:setEnabled(false)
        end
    else
        self.bulkSaleBtn:setVisible(false)
    end
end

function planeDeviceDialogTab2:update(updateType)
    self:updateBagTb()
    if self.tv then
        self.tv:reloadData()
    end
end

function planeDeviceDialogTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.layerNum=nil
    self.parent=nil
    self.allTabs = nil
    self.selectedTabIndex = 0
    self.bagTb = nil    
    self.tv = nil

    self.noTip = nil
    self.bulkSaleBtn = nil
    
    self.checkBg = nil
    self.tvBg = nil
    self.topForbidSp = nil

    self = nil
end


