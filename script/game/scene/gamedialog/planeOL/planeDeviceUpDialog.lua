--战机过载强化面板
planeDeviceUpDialog=commonDialog:new()

function planeDeviceUpDialog:new(deviceId,posIndex,placeIndex)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.deviceId = deviceId--待强化的过载装置
    nc.posIndex = posIndex
    nc.placeIndex=placeIndex
    nc.deviceType = nil--过载装置类型
    nc.selectList = {}--选中的消耗集合

    spriteController:addPlist("public/mergedShopImages.plist")
    spriteController:addTexture("public/mergedShopImages.pvr.ccz")
	return nc
end

function planeDeviceUpDialog:initTableView()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight - 105))
    self.panelLineBg:setAnchorPoint(ccp(0,0))
    self.panelLineBg:setPosition(ccp(10,20))

    local topBg=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10),function ( ) end)
    topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,150))
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth / 2,G_VisibleSizeHeight - 100)
    self.bgLayer:addChild(topBg)

    local deviceVo = planeOverLoadVoApi:getDeviceVoById(self.deviceId)
    self.deviceType = deviceVo:getType()
    
    local fontSize = G_getLS(20,18)
    local posY = topBg:getPositionY() - topBg:getContentSize().height * 0.5
    local dIcon = deviceVo:getIcon()
    dIcon:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(dIcon)
    dIcon:setPosition(ccp(80,posY))

    local nameX = dIcon:getPositionX()+dIcon:getContentSize().width*0.5+10
    local maxW = G_VisibleSizeWidth - nameX - 210
    local deviceName = GetTTFLabel(deviceVo:getName(),fontSize)
    if deviceName:getContentSize().width > maxW then
        deviceName = GetTTFLabelWrap(deviceVo:getName(),fontSize,CCSizeMake(maxW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    end
    deviceName:setAnchorPoint(ccp(0,1))
    deviceName:setColor(planeOverLoadVoApi:getNameColorByIndex(deviceVo:getColor()))
    deviceName:setPosition(nameX,posY+dIcon:getContentSize().height*0.5)
    self.bgLayer:addChild(deviceName)

    maxW = 200
    local valueTypeLb = GetTTFLabel(getlocal("plane2_part_rank"),fontSize)
    if valueTypeLb:getContentSize().width > maxW then
        valueTypeLb = GetTTFLabelWrap(getlocal("plane2_part_rank"),fontSize,CCSizeMake(maxW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    end
    valueTypeLb:setAnchorPoint(ccp(0,0.5))
    valueTypeLb:setPosition(nameX,posY)
    self.bgLayer:addChild(valueTypeLb)
    
    local curValueLb = GetTTFLabel(tostring(deviceVo:getRank()),fontSize)
    curValueLb:setAnchorPoint(ccp(0,0.5))
    curValueLb:setPosition(valueTypeLb:getPositionX()+ valueTypeLb:getContentSize().width + 10,posY)
    self.bgLayer:addChild(curValueLb)

    local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
    arrowSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(arrowSp)
    arrowSp:setPosition(curValueLb:getPositionX()+ curValueLb:getContentSize().width + 10,posY)

    local nextValueLb = GetTTFLabel(tostring(deviceVo:getRank()+1),fontSize)
    nextValueLb:setAnchorPoint(ccp(0,0.5))
    nextValueLb:setPosition(arrowSp:getPositionX()+ arrowSp:getContentSize().width + 10,posY)
    self.bgLayer:addChild(nextValueLb)
    nextValueLb:setTag(111)
    nextValueLb:setColor(G_ownedColor)
    
    posY = posY - dIcon:getContentSize().height*0.5
    local expLb = GetTTFLabel(getlocal("sample_general_exp"),fontSize)
    expLb:setAnchorPoint(ccp(0,0))
    expLb:setPosition(ccp(nameX,posY))
    self.bgLayer:addChild(expLb)

    local expValueLb = GetTTFLabel("",fontSize)
    expValueLb:setAnchorPoint(ccp(0,0.5))
    expValueLb:setPosition(nameX+ expLb:getContentSize().width + 10,posY+expLb:getContentSize().height*0.5)
    self.bgLayer:addChild(expValueLb)
    expValueLb:setTag(110)

    local expNextLb = GetTTFLabel("",fontSize)
    expNextLb:setAnchorPoint(ccp(0,0.5))
    expNextLb:setPosition(expValueLb:getPositionX()+ expValueLb:getContentSize().width + 10,expValueLb:getPositionY())
    self.bgLayer:addChild(expNextLb)
    expNextLb:setTag(112)

    self:updateExp()

    --[[local function gotoSelect()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local exp = deviceVo:getUpRankCostExp()
        local selectExp = planeOverLoadVoApi:getDeviceExpByType(self.deviceType)
        local deviceTb = planeOverLoadVoApi:getDeviceListForUp(self.deviceType)
        local newSelectList = {}
        if selectExp < exp and deviceTb then
            for i=1,SizeOfTable(deviceTb) do
                if deviceTb[i] then
                    local dVo = planeOverLoadVoApi:getDeviceVoById(deviceTb[i][1])
                    selectExp = selectExp + dVo:getScoreGet() * deviceTb[i][2]
                    table.insert(newSelectList,deviceTb[i])
                    if selectExp >= exp then
                        break
                    end
                end
            end
        end
        if selectExp < exp then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_notEnoughtForUp_tip"),30)
            do return end
        end

        self.selectList = newSelectList
        if self.tv then
            self.tv:reloadData()
        end
        self:updateExp()
    end]]
    local function gotoSelect()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local deviceVo = planeOverLoadVoApi:getDeviceVoById(self.deviceId)
        if deviceVo:checkIfCanUpRank() == 0 then
            do return end
        end
        local maxExp = deviceVo:getUpMaxRankCostExp()--升到最大级所需要的经验
        -- print("~~~~~~~~~`maxExp: ",maxExp)
        local selectExp = planeOverLoadVoApi:getDeviceExpByType(self.deviceType)
        local newSelectList
        if selectExp < maxExp then
            local deviceTb = planeOverLoadVoApi:getDeviceListForUp(self.deviceType)
            if deviceTb and SizeOfTable(deviceTb) > 0 then
                newSelectList = {}
                for i=1,SizeOfTable(deviceTb) do
                    if deviceTb[i] then
                        local dVo = planeOverLoadVoApi:getDeviceVoById(deviceTb[i][1])
                        local oneScore = dVo:getScoreGet()
                        local dNum = deviceTb[i][2]
                        if selectExp + oneScore * dNum > maxExp then
                            for j=dNum,1,-1 do
                                if selectExp + oneScore * j < maxExp then
                                    break
                                end
                                dNum = j
                            end                          
                        end
                        selectExp = selectExp + oneScore * dNum
                        table.insert(newSelectList,{deviceTb[i][1],dNum})
                        if selectExp >= maxExp then
                            break
                        end
                    end
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_notDeviceForUp_tip"),30)
                do return end
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_expEnought_upToMax_tip"),30)
            do return end
        end
        
        if newSelectList and SizeOfTable(newSelectList) > 0 then
            self.selectList = newSelectList
            if self.tv then
                self.tv:reloadData()
            end
            self:updateExp()
        end
    end
    local selectItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",gotoSelect,nil,getlocal("tender_task_do_oneKey"),G_t8)
    
    local function upRankCallBack(newId)
        self.deviceId =  newId
        local deviceVo = planeOverLoadVoApi:getDeviceVoById(self.deviceId)
        if deviceVo and deviceVo:checkIfCanUpRank() == 1 then
            local newRank = deviceVo:getRank()
            self.selectList = {}
            local rankBg = tolua.cast(dIcon:getChildByTag(10),"CCSprite")
            if rankBg then
                local rankLb = tolua.cast(rankBg:getChildByTag(1),"CCLabelTTF")
                if rankLb then
                    rankLb:setString(newRank)
                end
            end
            curValueLb:setString(newRank)

            if self.tv then
                self.tv:reloadData()
            end
            self:updateExp()
        else
            self:close()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30432"),30)
        end
    end

    local function gotoUp()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local deviceVo = planeOverLoadVoApi:getDeviceVoById(self.deviceId)
        local exp = deviceVo:getUpRankCostExp()
        local selectExp = planeOverLoadVoApi:getDeviceExpByType(self.deviceType)
        local highRankFlag = false
        local selectedList = {}
        if selectExp < exp then
            if self.selectList then
                for k,v in pairs(self.selectList) do
                    if v then
                        local dVo = planeOverLoadVoApi:getDeviceVoById(v[1])
                        if dVo:getRank() > 3 then
                            highRankFlag = true
                        end
                        selectExp = selectExp + dVo:getScoreGet() * v[2]
                        selectedList[v[1]] = v[2]
                    end
                end
            end
        end
        if selectExp < exp then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_device_upError"),30)
            do return end
        end
        local upLv = deviceVo:getUpRankByExp(selectExp)
        local function sureToUp()
            planeOverLoadVoApi:deviceUpRank(deviceVo:getId(),selectedList,upLv,self.posIndex,self.placeIndex,upRankCallBack)
        end
        if highRankFlag == true then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToUp,getlocal("dialog_title_prompt"),getlocal("plane2_select_deviceTip",{3}),nil,self.layerNum+1)
            -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),getlocal("plane2_select_deviceTip",{3}),nil,self.layerNum+1,nil,nil,sureToUp,getlocal("confirm"),getlocal("cancel"))
        else
            sureToUp()
        end
    end
    local upItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",gotoUp,nil,getlocal("upgrade"),G_t8)
    
    local upBtn=CCMenu:createWithItem(selectItem)
    upBtn:addChild(upItem)
    upBtn:alignItemsHorizontallyWithPadding(120)
    upBtn:setPosition(ccp(G_VisibleSizeWidth*0.5,70))
    upBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(upBtn)


    local function selectCallFun(list)
        if list then
            for k,v in pairs(list) do
                if v > 0 then
                    local had = false
                    for k1,v1 in pairs(self.selectList) do
                        if v1 and v1[1] == k then
                            v1[2] = v1[2] + v
                            had = true
                        end
                    end
                    if had == false then
                        table.insert(self.selectList, {k,v})
                    end
                end
            end

            local function sortFunc(a,b)
                if a and b then
                    local aVo = planeOverLoadVoApi:getDeviceVoById(a[1])
                    local bVo = planeOverLoadVoApi:getDeviceVoById(b[1])
                    if aVo and bVo then
                        if aVo:getColor() == bVo:getColor() then
                            if aVo:getRank() == bVo:getRank() then
                                return tonumber(RemoveFirstChar(aVo:getAttType()))<tonumber(RemoveFirstChar(bVo:getAttType()))
                            end
                            return aVo:getRank()<bVo:getRank()
                        end
                        return aVo:getColor()<bVo:getColor()
                    end
                end
                return true
            end

            table.sort(self.selectList,sortFunc)

            if self.tv then
                self.tv:reloadData()
            end
            self:updateExp()
        end
    end

    local function selectHandler( ... )
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local selectedList = {}
        for k,v in pairs(self.selectList) do
            if v then
                selectedList[v[1]] = v[2]
            end
        end
        local deviceTb = planeOverLoadVoApi:getDeviceListForUp(self.deviceType,nil,selectedList)
        if deviceTb and SizeOfTable(deviceTb) > 0 then
            planeOverLoadVoApi:showDeviceUpSelectSDialog(self.deviceId,self.posIndex,self.placeIndex,self.layerNum+1,selectCallFun,selectedList)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_notDeviceForUp_tip"),30)
        end
    end
    local selectBtn = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge.png", selectHandler, nil, getlocal("plane2_select_deviceForUp"),fontSize)
    local selectMenu = CCMenu:createWithItem(selectBtn)
    selectMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    selectMenu:setPosition(G_VisibleSizeWidth*0.5, 180)
    self.bgLayer:addChild(selectMenu)

    local tvY = selectMenu:getPositionY() + 60

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5, 0))
    bgSp:setPosition(ccp(G_VisibleSizeWidth*0.5,tvY))
    self.bgLayer:addChild(bgSp)
    bgSp:setScale((G_VisibleSizeWidth-44)/bgSp:getContentSize().width)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png", CCRect(24, 24, 2, 2),function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,topBg:getPositionY()-topBg:getContentSize().height-10- tvY))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(G_VisibleSizeWidth*0.5,tvY))
    self.bgLayer:addChild(tvBg)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,tvBg:getContentSize(),nil)
    tvBg:addChild(self.tv)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setMaxDisToBottomOrTop(20)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,0))
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function planeDeviceUpDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.selectList then
            return math.ceil(SizeOfTable(self.selectList)/4)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth-40,180)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function deleteFun(object,fn,tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                local deviceIndex = (tag - 3)/1000
                -- print("~~~~~~~~~~deleteFun: ", tag, deviceIndex)
                table.remove(self.selectList,deviceIndex)
                if self.tv then
                    self.tv:reloadData()
                end
                self:updateExp()
            end
        end
        local showIndex
        local id,num
        local spaceW = (G_VisibleSizeWidth-40)/4
        for i=1,4 do
            showIndex = idx * 4 + i
            if showIndex <= SizeOfTable(self.selectList) then
                id = self.selectList[showIndex][1]
                num = self.selectList[showIndex][2]
                local deviceVo = planeOverLoadVoApi:getDeviceVoById(id)
                if deviceVo then
                    local iconBg = planeOverLoadVoApi:getDeviceIcon(deviceVo:getCfgId(),deviceVo:getRank(),nil,nil,true)
                    iconBg:setAnchorPoint(ccp(0.5,1))
                    cell:addChild(iconBg)
                    iconBg:setTag(showIndex)
                    iconBg:setPosition(ccp(spaceW * (i-0.5),175))

                    local soldiersLbName = GetTTFLabelWrap(deviceVo:getName(), G_getLS(18,16), CCSizeMake(G_textSize * 9, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                    soldiersLbName:setAnchorPoint(ccp(0.5, 1))
                    soldiersLbName:setPosition(iconBg:getContentSize().width/2,-5)
                    iconBg:addChild(soldiersLbName)
                    
                    local numSprie = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png", CCRect(15, 15, 1, 1), function()end)
                    numSprie:setContentSize(CCSizeMake(spaceW-10, 36))
                    numSprie:setAnchorPoint(ccp(0.5, 1))
                    numSprie:setPosition(soldiersLbName:getPositionX(),soldiersLbName:getPositionY()-soldiersLbName:getContentSize().height*soldiersLbName:getScale()-5)
                    iconBg:addChild(numSprie)

                    local soldiersLbNum = GetTTFLabel(tostring(num), G_textSize)
                    soldiersLbNum:setAnchorPoint(ccp(0.5, 0.5))
                    soldiersLbNum:setPosition(numSprie:getPositionX(),numSprie:getPositionY()-numSprie:getContentSize().height*numSprie:getScale()/2)
                    iconBg:addChild(soldiersLbNum)

                    local delBtn = LuaCCSprite:createWithSpriteFrameName("IconFault.png",deleteFun)
                    delBtn:setAnchorPoint(ccp(1,1))
                    delBtn:setScale(0.8)
                    iconBg:addChild(delBtn)
                    delBtn:setPosition(ccp(iconBg:getContentSize().width+4,iconBg:getContentSize().height+4))
                    delBtn:setTag(1000*showIndex + 3)
                    delBtn:setTouchPriority(-(self.layerNum-1)*20-3)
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
        if newGuidMgr:isNewGuiding()==true then
            return 0
        else
            return 1
        end
    end
end


function planeDeviceUpDialog:updateExp()
    local selectExp = planeOverLoadVoApi:getDeviceExpByType(self.deviceType)
    if self.selectList then
        for k,v in pairs(self.selectList) do
            if v then
                local dVo = planeOverLoadVoApi:getDeviceVoById(v[1])
                selectExp = selectExp + dVo:getScoreGet() * v[2]
            end
        end
    end
    local deviceVo = planeOverLoadVoApi:getDeviceVoById(self.deviceId)
    local curRank = deviceVo:getRank()
    local upRank,maxRank = deviceVo:getUpRankByExp(selectExp)
    if upRank < 1 then
        upRank = 1
    end
    local upCost = deviceVo:getUpRankCostExp(upRank)
    local expValueLb = tolua.cast(self.bgLayer:getChildByTag(110),"CCLabelTTF")
    if expValueLb then
        expValueLb:setString(selectExp.."/"..upCost)
        if selectExp < upCost then
            expValueLb:setColor(G_notOwnedColor)
        else
            expValueLb:setColor(G_ownedColor)
        end
    end

    local expNextLb = tolua.cast(self.bgLayer:getChildByTag(112),"CCLabelTTF")
    if expNextLb then
        if selectExp >= upCost and curRank + upRank < maxRank then
            local upNextCost = deviceVo:getUpRankCostExp(upRank+1)
            expNextLb:setPositionX(expValueLb:getPositionX() + expValueLb:getContentSize().width+10)
            expNextLb:setString("("..upNextCost..")")
            expNextLb:setVisible(true)
        else
            expNextLb:setVisible(false)
        end
    end

    local nextValueLb = tolua.cast(self.bgLayer:getChildByTag(111),"CCLabelTTF")
    if nextValueLb then
        nextValueLb:setString(curRank + upRank)
    end
end

function planeDeviceUpDialog:dispose()
    spriteController:removePlist("public/mergedShopImages.plist")
    spriteController:removeTexture("public/mergedShopImages.pvr.ccz")

    self.deviceId = nil--待强化的过载装置
    self.posIndex = nil
    self.placeIndex=nil
    self.deviceType = nil--过载装置类型
    self.selectList = nil--选中的消耗集合
end
