--战机过载选择过载装置强化消耗材料小面板
planeDeviceUpSelectDialog=smallDialog:new()

function planeDeviceUpSelectDialog:new(deviceId,posIndex,placeIndex,callBack,selectedList)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.deviceId = deviceId--待强化的过载装置
    nc.posIndex = posIndex
    nc.placeIndex=placeIndex
    nc.callBackFun = callBack
    nc.selectList = selectedList--已选中的消耗集合
    nc.newSelectList = {}--当前界面新选择的消耗集合
    nc.deviceType = nil--过载装置类型
    nc.deviceTb = nil--带消耗的过载装置集合
    nc.rankTable = nil
    nc.deviceSpTb = {}
    nc.selectDevice = nil--当前选中的过载装置
    nc.slider = nil
    nc.selectedNumLb = nil
	nc.dialogWidth=560
	nc.dialogHeight=800
	return nc
end

function planeDeviceUpSelectDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false

	local fontSize = G_getLS(24,20)

	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function close()
		self:close()
	end
	self.bgLayer=G_getNewDialogBg(self.bgSize,getlocal("plane2_select_deviceForUp"),fontSize,nil,self.layerNum,true,close)
	self.dialogLayer=CCLayer:create()
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:addChild(self.bgLayer,2)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	
    self:showContent()

	self:show()	
	local function closeHandler()
	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),closeHandler)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.dialogLayer:addChild(touchDialogBg,1)
	
	sceneGame:addChild(self.dialogLayer,layerNum)
	return self.dialogLayer
end

function planeDeviceUpSelectDialog:showContent()
    local deviceVo = planeOverLoadVoApi:getDeviceVoById(self.deviceId)
    self.deviceType = deviceVo:getType()

    local posY = self.dialogHeight - 70
    local fontSize = G_getLS(20,18)

    local nameX = 20
    local valueTypeLb = GetTTFLabel(getlocal("plane2_part_rank"),fontSize)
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
    
    posY = posY - 30
    local expLb = GetTTFLabel(getlocal("sample_general_exp"),fontSize)
    expLb:setAnchorPoint(ccp(0,0.5))
    expLb:setPosition(ccp(nameX,posY))
    self.bgLayer:addChild(expLb)

    local expValueLb = GetTTFLabel("",fontSize)
    expValueLb:setAnchorPoint(ccp(0,0.5))
    expValueLb:setPosition(nameX+ expLb:getContentSize().width + 10,posY)
    self.bgLayer:addChild(expValueLb)
    expValueLb:setTag(110)

    local expNextLb = GetTTFLabel("",fontSize)
    expNextLb:setAnchorPoint(ccp(0,0.5))
    expNextLb:setPosition(expValueLb:getPositionX()+ expValueLb:getContentSize().width + 10,expValueLb:getPositionY())
    self.bgLayer:addChild(expNextLb)
    expNextLb:setTag(112)

    self:updateExp()

    local maxRank = planeOverLoadVoApi:getMaxEnhance()
    local spaceW,spaceH = (self.dialogWidth - 40)/5 ,40
    local iconX = 20
    local iconY = posY - 20 - spaceH * 0.5
    self.rankTable = {}
    for i=1,maxRank+1 do
        self.rankTable[i] = 1
        local checkIcon = CCSprite:createWithSpriteFrameName("plane_OL_checkBtn.png")--BtnCheck.png
        local function checkClick(hd,fn,idx)
            if checkIcon:isVisible()==true then
                checkIcon:setVisible(false)
                self.rankTable[idx] = 0
            else
                checkIcon:setVisible(true)
                self.rankTable[idx] = 1
            end
            self.deviceTb = planeOverLoadVoApi:getDeviceListForUp(self.deviceType,self.rankTable,self.selectList)
            if self.tv then
                self.tv:reloadData()
            end
        end
        local checkBg = LuaCCSprite:createWithSpriteFrameName("plane_OL_checkBtnUn.png",checkClick)--BtnCheckBg.png
        checkBg:setAnchorPoint(ccp(0,0.5))
        checkBg:setTouchPriority(-(self.layerNum-1)*20-4)
        checkBg:setPosition(ccp(iconX,iconY))
        self.bgLayer:addChild(checkBg)
        checkBg:setTag(i)

        checkIcon:setPosition(getCenterPoint(checkBg))
        checkBg:addChild(checkIcon)

        local checkLb=GetTTFLabel(G_LV()..(i-1),G_t5)
        checkLb:setAnchorPoint(ccp(0,0.5))
        checkLb:setPosition(iconX+checkBg:getContentSize().width,iconY)
        self.bgLayer:addChild(checkLb)
        if i % 5 == 0 then
            iconX = 20
            iconY = iconY - spaceH
        else
            iconX = iconX + spaceW
        end
    end

    self.deviceTb = planeOverLoadVoApi:getDeviceListForUp(self.deviceType,nil,self.selectList)
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    tvBg:setContentSize(CCSizeMake(self.dialogWidth-4,posY-30- spaceH * math.ceil((maxRank+1)/5) - 160))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.dialogWidth*0.5,160))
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

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if count>=0 then
            if self.selectedNumLb then
                self.selectedNumLb:setString(count)
            end
            if self.selectDevice then
                local id = self.deviceTb[self.selectDevice][1]
                local num = self.deviceTb[self.selectDevice][2]
                local touchSp = self.deviceSpTb[self.selectDevice]
                if touchSp then
                    local selectNumBg = tolua.cast(touchSp:getChildByTag(1101),"CCSprite")
                    if selectNumBg then
                        local selectNumLb = tolua.cast(selectNumBg:getChildByTag(1102),"CCLabelTTF")
                        if selectNumLb then
                            selectNumLb:setString(count)
                        end
                    end
                    local numLb = tolua.cast(touchSp:getChildByTag(2),"CCLabelTTF")
                    if numLb then
                        numLb:setString(num-count)
                    end
                end
                self:updateExp()
            end
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    self.slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    self.slider:setTouchPriority(-(self.layerNum-1)*20-5)
    self.slider:setIsSallow(true)
    self.slider:setPosition(ccp(self.dialogWidth/2+70,120))
    self.bgLayer:addChild(self.slider)
    self.slider:setMinimumValue(0)

    self:resetSlider()

    local function resetSliderValue(valueNum)
      if valueNum and valueNum >= 0 then
        self.slider:setValue(valueNum)
      end
    end
    
    local function touchNumBg(object,name,tag)
        if self.selectDevice then
            if self.deviceTb[self.selectDevice] and self.deviceTb[self.selectDevice][2] > 0 then
              local numLen = string.len(self.deviceTb[self.selectDevice][2])
              smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("dailyAnswer_tab1_btn"),getlocal("tactical_input_title"))
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("task_tab3_fb_lab9"),28)
        end
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-4)
    numBg:setPosition(10,self.slider:getPositionY())
    self.bgLayer:addChild(numBg)

    self.selectedNumLb=GetTTFLabel(self.selectDevice and self.deviceTb[self.selectDevice][2] or "0",G_t5)
    self.selectedNumLb:setPosition(getCenterPoint(numBg))
    numBg:addChild(self.selectedNumLb)


    local function touchAdd()
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      self.slider:setValue(self.slider:getValue()+1)
    end

    local function touchMinus()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.slider:getValue()-1>=0 then
            self.slider:setValue(self.slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(self.dialogWidth/2 + 185+70,self.slider:getPositionY()))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(ccp(self.dialogWidth/2-185+70,self.slider:getPositionY()))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3)


    local function sureFun()
        PlayEffect(audioCfg.mouseClick)
        if self.selectDevice then
            local id = self.deviceTb[self.selectDevice][1]
            self.newSelectList[id] = math.floor(self.slider:getValue())
            self.callBackFun(self.newSelectList)
        end
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureFun,nil,getlocal("confirm"),G_t8)
    local sureBtn=CCMenu:createWithItem(sureItem)
    sureBtn:setPosition(ccp(self.dialogWidth*0.5,50))
    sureBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(sureBtn)
end

function planeDeviceUpSelectDialog:resetSlider()
    local maxNum=0
    if self.selectDevice then
        maxNum = self.deviceTb[self.selectDevice][2]
    end
    if maxNum > 0 then
        self.slider:setMaximumValue(maxNum)
        self.slider:setValue(maxNum)
    else
        self.slider:setMaximumValue(0)
        self.slider:setValue(0)
    end
    if self.selectedNumLb then
        self.selectedNumLb:setString(tostring(maxNum))
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function planeDeviceUpSelectDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
    	if self.deviceTb then
            return math.ceil(SizeOfTable(self.deviceTb)/4)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.dialogWidth,186)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function clickCallBack(tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                -- if G_checkClickEnable()==false then
                --     do return end
                -- else
                --     base.setWaitTime=G_getCurDeviceMillTime()
                -- end
                PlayEffect(audioCfg.mouseClick)
                print("~~~~~~clickCallBack: ", tag, self.selectDevice)
                if (self.selectDevice == nil or self.selectDevice ~= tag) and self.deviceTb[tag] then
                    local id,num
                    if self.selectDevice then
                        id = self.deviceTb[self.selectDevice][1]
                        num = self.deviceTb[self.selectDevice][2]

                        local count = math.floor(self.slider:getValue())
                        self.newSelectList[id] = count

                        local showIcon = tolua.cast(self.deviceSpTb[self.selectDevice],"CCSprite")
                        local numLb = tolua.cast(showIcon:getChildByTag(2), "CCLabelTTF")
                        if numLb then
                            numLb:setString(num-count) 
                        end

                        if count == 0 then
                            local selectNumBg = tolua.cast(showIcon:getChildByTag(1101),"CCSprite")
                            if selectNumBg then
                                selectNumBg:setVisible(false)
                            end
                            local selectBorderSp = tolua.cast(showIcon:getChildByTag(1103),"CCSprite")
                            if selectBorderSp then
                                selectBorderSp:setVisible(false)
                            end
                        end
                    end
                    id = self.deviceTb[tag][1]
                    num = self.deviceTb[tag][2]
                    local touchSp = tolua.cast(self.deviceSpTb[tag],"CCSprite")
                    local selectNumBg = tolua.cast(touchSp:getChildByTag(1101),"CCSprite")
                    local selectBorderSp = tolua.cast(touchSp:getChildByTag(1103),"CCSprite")
                    if selectBorderSp and selectNumBg then
                        selectBorderSp:setVisible(true)
                        selectNumBg:setVisible(true)
                    end
                    self.selectDevice = tag
                    self:resetSlider()
                end
            end
        end
        local showIndex
        local id,num
        local spaceW = self.dialogWidth/4
        for i=1,4 do
            showIndex = idx * 4 + i
            if showIndex <= SizeOfTable(self.deviceTb) then
                id = self.deviceTb[showIndex][1]
                num = self.deviceTb[showIndex][2]
                local deviceVo = planeOverLoadVoApi:getDeviceVoById(id)
                if deviceVo then
                    local iconBg = planeOverLoadVoApi:getDeviceIcon(deviceVo:getCfgId(),deviceVo:getRank(),nil,clickCallBack,true)
                    iconBg:setAnchorPoint(ccp(0.5,1))
                    cell:addChild(iconBg)
                    iconBg:setTag(showIndex)
                    iconBg:setPosition(ccp(spaceW * (i-0.5),175))
                    iconBg:setTouchPriority(-(self.layerNum-1)*20-2)

                    self.deviceSpTb[showIndex] = iconBg

                    -- 显示选择圈
                    local selectBorderSp = CCSprite:createWithSpriteFrameName("plane_OL_deviceSelect.png")
                    selectBorderSp:setAnchorPoint(ccp(0.5,0.5))
                    selectBorderSp:setPosition(getCenterPoint(iconBg))
                    iconBg:addChild(selectBorderSp)
                    selectBorderSp:setVisible(false)
                    selectBorderSp:setTag(1103)


                    local selectNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBgSelected.png",CCRect(15, 15, 1, 1),function()end)
                    selectNumBg:setContentSize(CCSizeMake(spaceW-10, 36))
                    selectNumBg:setAnchorPoint(ccp(0.5, 0))
                    selectNumBg:setPosition(iconBg:getContentSize().width/2,5)
                    iconBg:addChild(selectNumBg)
                    selectNumBg:setVisible(false)
                    selectNumBg:setTag(1101)

                    local selectNumLb = GetTTFLabel("",G_t15)
                    selectNumLb:setAnchorPoint(ccp(0.5,0.5))
                    selectNumBg:addChild(selectNumLb)
                    selectNumLb:setPosition(ccp(selectNumBg:getContentSize().width * 0.5,selectNumBg:getContentSize().height * 0.5))
                    selectNumLb:setTag(1102)

                    local soldiersLbName = GetTTFLabelWrap(deviceVo:getName(), G_getLS(18,16), CCSizeMake(spaceW-4, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                    soldiersLbName:setAnchorPoint(ccp(0.5, 0.5))
                    soldiersLbName:setPosition(iconBg:getContentSize().width/2,-25)
                    iconBg:addChild(soldiersLbName)
                    
                    local numSprie = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png", CCRect(15, 15, 1, 1), function()end)
                    numSprie:setContentSize(CCSizeMake(spaceW-10, 36))
                    numSprie:setAnchorPoint(ccp(0.5, 1))
                    numSprie:setPosition(soldiersLbName:getPositionX(),-50)
                    iconBg:addChild(numSprie)

                    local soldiersLbNum = GetTTFLabel(tostring(num), G_textSize)
                    soldiersLbNum:setAnchorPoint(ccp(0.5, 0.5))
                    soldiersLbNum:setPosition(numSprie:getPositionX(),numSprie:getPositionY()-numSprie:getContentSize().height*numSprie:getScale()/2)
                    iconBg:addChild(soldiersLbNum)
                    soldiersLbNum:setTag(2)

                    if self.newSelectList[id] and self.newSelectList[id] > 0 then
                        local count = self.newSelectList[id]
                        selectNumBg:setVisible(true)
                        selectNumLb:setString(tostring(count))

                        soldiersLbNum:setString(tostring(num-count))
                    end

                    -- local function showInfoHandler(tag,object)
                    --     if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    --         if G_checkClickEnable() == false then
                    --             do return end
                    --         else
                    --             base.setWaitTime = G_getCurDeviceMillTime()
                    --         end
                    --         PlayEffect(audioCfg.mouseClick)
                    --         local id = self.deviceTb[tag][1]
                    --         local num = self.deviceTb[tag][2]
                    --         -- print("~~~~~~~~`showInfoHandler: ", id, num)
                    --         planeOverLoadVoApi:showDevicePageSDialog2(id,num,self.layerNum+1)
                    --     end
                    -- end
                    -- local tipItem = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", showInfoHandler,showIndex)
                    -- tipItem:setScale(0.8)
                    -- local tipMenu = CCMenu:createWithItem(tipItem)
                    -- tipItem:setPosition(0,180 - tipItem:getContentSize().height * 0.8 * 0.5)
                    -- tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    -- cell:addChild(tipMenu)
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

function planeDeviceUpSelectDialog:updateExp()
    local selectExp = planeOverLoadVoApi:getDeviceExpByType(self.deviceType)
    if self.selectList then
        for k,v in pairs(self.selectList) do
            if v then
                local dVo = planeOverLoadVoApi:getDeviceVoById(k)
                selectExp = selectExp + dVo:getScoreGet() * v
            end
        end
    end
    if self.selectDevice then
        local id = self.deviceTb[self.selectDevice][1]
        self.newSelectList[id] = math.floor(self.slider:getValue())
    end 

    if self.newSelectList then
        for k,v in pairs(self.newSelectList) do
            if v and v > 0 then
                local dVo = planeOverLoadVoApi:getDeviceVoById(k)
                selectExp = selectExp + dVo:getScoreGet() * v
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

function planeDeviceUpSelectDialog:dispose()
    self.deviceId = nil--待强化的过载装置
    self.posIndex = nil
    self.placeIndex=nil
    self.deviceType = nil--过载装置类型
    self.deviceTb = nil--带消耗的过载装置集合
    self.rankTable = nil
    self.deviceSpTb = nil
    self.selectList = nil--选中的消耗集合
    self.selectDevice = nil--当前选中的过载装置
    self.slider = nil
    self.selectedNumLb = nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.callBackFun = nil
    self.newSelectList = nil
end
