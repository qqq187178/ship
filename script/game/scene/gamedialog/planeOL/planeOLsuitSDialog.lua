--战机过载套装效果小面板
planeOLsuitSDialog=smallDialog:new()

function planeOLsuitSDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogWidth=550
	nc.dialogHeight=700
	return nc
end

function planeOLsuitSDialog:init(layerNum)
	self.layerNum=layerNum
	self.isTouch=nil
	self.isUseAmi=false

	local fontSize = G_getLS(24,20)
	self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	local function close()
		self:close()
	end
	self.bgLayer=G_getNewDialogBg(self.bgSize,getlocal("plane2_suit"),fontSize,nil,self.layerNum,true,close)
	self.dialogLayer=CCLayer:create()
	self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    local suitTipLb = GetTTFLabelWrap(getlocal("plane2_suit_tip"),G_t15,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    suitTipLb:setAnchorPoint(ccp(0.5,0))
    suitTipLb:setPosition(ccp(self.dialogWidth * 0.5, 110))
    self.bgLayer:addChild(suitTipLb)

	local tvY = suitTipLb:getPositionY()+suitTipLb:getContentSize().height + 10
    local tvHeight = self.dialogHeight - 66 - tvY
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(self.dialogWidth-4,tvHeight))
    tvBg:setPosition(ccp(self.dialogWidth/2,tvY))
    self.bgLayer:addChild(tvBg)
    tvBg:setOpacity(120)

    self.effectIndexTb = planeOverLoadVoApi:getEffectSuitTb()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth-4,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,0))
    self.tv:setMaxDisToBottomOrTop(120)
    tvBg:addChild(self.tv)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)


    local function confirmHandler()
        self:close()
    end
    local sureBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",confirmHandler,1,getlocal("ok"),fontSize)
    local sureMenu=CCMenu:createWithItem(sureBtn)
    sureMenu:setPosition(ccp(self.dialogWidth/2,60))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(sureMenu)

	self:show()	
	local function closeHandler()
	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),closeHandler)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.dialogLayer:addChild(touchDialogBg)
	
	sceneGame:addChild(self.dialogLayer,self.layerNum)
	return self.dialogLayer
end

function planeOLsuitSDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(planeOverLoadVoApi:getSuitCfg())
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.dialogWidth-4,self:getSuitTvHeight(idx)+30)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local classIndex = idx+1
        local suitTbCfg = planeOverLoadVoApi:getSuitCfgByIndex(classIndex)
        local fontSize = G_getLS(20,18)

        local posX
        local posY = 10
        
        local len
        for i=SizeOfTable(suitTbCfg),1,-1 do
            posX = 20
            local suitCfg = suitTbCfg[i]

            -- 效果
            local effectValue = GetTTFLabel(getlocal("effect"),fontSize)
            effectValue:setAnchorPoint(ccp(0,0))
            effectValue:setPosition(ccp(posX,posY))
            cell:addChild(effectValue)

            posX = posX+effectValue:getContentSize().width+10
            posY = posY + effectValue:getContentSize().height*0.5
            local baseLb1 = G_addLb(cell, ccp(posX,posY), "+(", fontSize, {anchorCcp=ccp(0, 0.5), childNum=2})

            posX = posX + G_getW(baseLb1)
            local value
            local attCount1 = #suitCfg.att
            for j=1,SizeOfTable(suitCfg.att) do
                if suitCfg.type == 4 then
                    local buffKey = G_getBuffKeyById(suitCfg.attType)
                    local attStr=planeOverLoadVoApi:getBuffDesc2(buffKey,suitCfg.att[j])
                    -- print("~~~~~~~~suitCfg.attType: ", suitCfg.attType, suitCfg.att[j])
                    -- print("~~~~~~~attStr: ", attStr[1], attStr[2])
                    value = tostring(attStr[2])
                else
                    value = (suitCfg.att[j] * 100).."%"
                end

                if j < attCount1 then
                    value = value.."/"
                end

                local needLb = GetTTFLabel(value,fontSize)
                needLb:setAnchorPoint(ccp(0,0.5))
                needLb:setPosition(ccp(posX,posY))
                cell:addChild(needLb)
                if self.effectIndexTb and self.effectIndexTb[classIndex][i] == j then
                    needLb:setColor(G_ownedColor)
                end
                posX = posX+G_getW(needLb)
            end
            local baseLb2 = G_addLb(cell, ccp(posX,posY), ")", fontSize, {anchorCcp=ccp(0, 0.5), childNum=2})
            
            -- 描述
            posX = 20
            posY = posY + effectValue:getContentSize().height*0.5 + 10
            local descStr = planeOverLoadVoApi:getSuitDescByCfg(suitCfg)
            local effectLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(self.dialogWidth-44,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            effectLb:setAnchorPoint(ccp(0,0))
            effectLb:setPosition(ccp(posX,posY))
            cell:addChild(effectLb)

            -- {1}件套
            posY = posY + effectLb:getContentSize().height + 10
            local descLb = GetTTFLabel(getlocal("plane2_suit_title"..classIndex,{suitCfg.needNum}),fontSize)
            if descLb:getContentSize().width > 300 then
                descLb = GetTTFLabelWrap(getlocal("plane2_suit_title"..classIndex,{suitCfg.needNum}),fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            end
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(ccp(posX,posY))
            cell:addChild(descLb)
            
            posX = posX+descLb:getContentSize().width+10
            posY = posY + descLb:getContentSize().height*0.5 
            local leftLb
            if G_isIOS()==false and G_getLS(0,1) == 1 then
                leftLb = GetTTFLabel("(         /         /         )",fontSize)
            else
                leftLb = GetTTFLabel("(       /       /       )",fontSize)
            end
            leftLb:setAnchorPoint(ccp(0,0.5))
            leftLb:setPosition(ccp(posX,posY))
            cell:addChild(leftLb)
            
            posX = posX + G_getLS(28,25)
            for j=1,SizeOfTable(suitCfg.enhanceNeed) do
                local needLb = GetTTFLabel("Lv."..suitCfg.enhanceNeed[j],fontSize)
                needLb:setAnchorPoint(ccp(0.5,0.5))
                needLb:setPosition(ccp(posX,posY))
                cell:addChild(needLb)
                posX = posX+G_getLS(43,40)
                if self.effectIndexTb and self.effectIndexTb[classIndex][i] == j then
                    needLb:setColor(G_ownedColor)
                end
            end

            -- 线
            posX = 20
            posY = posY + descLb:getContentSize().height*0.5

            if i ~= 1 then 
                local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
                lineSp:setAnchorPoint(ccp(0,0))
                lineSp:setScaleX((self.dialogWidth-24)/lineSp:getContentSize().width)
                lineSp:setPosition(ccp(10,posY))
                cell:addChild(lineSp)
            end
            posY = posY + 10
        end

        local titleBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        titleBg:setAnchorPoint(ccp(0, 1))
        titleBg:setPosition(10, posY+30)
        cell:addChild(titleBg)

        local tLb = GetTTFLabelWrap(getlocal("plane2_suit_type"..classIndex),fontSize,CCSizeMake(self.dialogWidth - 44,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        tLb:setAnchorPoint(ccp(0,0.5))
        tLb:setPosition(10,titleBg:getContentSize().height*0.5)
        titleBg:addChild(tLb)
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function planeOLsuitSDialog:getSuitTvHeight(idx)
    local cellHeight = 10
    local suitTbCfg = planeOverLoadVoApi:getSuitCfgByIndex(idx+1)
    if suitTbCfg then
        local fontSize = G_getLS(20,18)
        for i=SizeOfTable(suitTbCfg),1,-1 do
            local suitCfg = suitTbCfg[i]
            local descLb = GetTTFLabel(getlocal("plane2_suit_title"..(idx+1),{suitCfg.needNum}),fontSize)
            if descLb:getContentSize().width > 300 then
                descLb = GetTTFLabelWrap(getlocal("plane2_suit_title"..(idx+1),{suitCfg.needNum}),fontSize,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            end
            cellHeight = cellHeight + descLb:getContentSize().height + 10

            local descStr = planeOverLoadVoApi:getSuitDescByCfg(suitCfg)
            local effectLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(self.dialogWidth-44,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            cellHeight = cellHeight + effectLb:getContentSize().height + 10

            local effectValue = GetTTFLabel(getlocal("effect"),fontSize)
            cellHeight = cellHeight + effectValue:getContentSize().height + 10
        end
    end
    return cellHeight
end

function planeOLsuitSDialog:dispose()
	self.dialogWidth=nil
	self.dialogHeight=nil
end
