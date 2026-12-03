--组件位升级、升星、升阶成功小面板
tacticalUpSDialog=smallDialog:new()

function tacticalUpSDialog:new(posIndex,upType,callBack,lastData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.dialogWidth=600
	self.dialogHeight=550
    self.posIndex = posIndex
    self.upType = upType -- 1 升级 2 升星 3 升阶
    self.doCallBack = callBack
    self.lastData = lastData
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")--升级箭头
	return nc
end

function tacticalUpSDialog:init(layerNum)
	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.dialogHeight =self:showContent()
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local function close()
		PlayEffect(audioCfg.mouseClick)
        if self.doCallBack then
            self:doCallBack()
        end
		return self:close()
	end
	
    local titleStr
    if self.upType == 1 then
        titleStr = getlocal("alien_tech_upgrade_success")
    elseif self.upType == 2 then
        titleStr = getlocal("tactical_upStar_success")
    else
        titleStr = getlocal("tactical_upRank_success")
    end
	local titleLb=GetTTFLabel(titleStr,G_t4)
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
	dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

	local function clickBg()
        -- body
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),clickBg)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(G_VisibleSize)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end


function tacticalUpSDialog:showContent()
    local panelH = 120
    local lastLv,lastStar,lastRank = self.lastData[1],self.lastData[2],self.lastData[3]
    local function onClickFun()
        PlayEffect(audioCfg.mouseClick)
        if self.doCallBack then
            self:doCallBack()
        end
        self:close()
    end
    local confirmItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickFun,2,getlocal("confirm"),25)
    local confirmBtn=CCMenu:createWithItem(confirmItem)
    confirmBtn:setPosition(ccp(self.dialogWidth*0.5,60))
    confirmBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(confirmBtn)

    local curLv,curStar,curRank = tacticalVoApi:getCurBaseByPos(self.posIndex)
    
    local curStrong = tacticalVoApi:getStrongByLvStarRank(curLv,curStar,curRank)
    local lastStrong

    self.attBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    self.attBg:setAnchorPoint(ccp(0.5,0))
    self.attBg:setPosition(ccp(self.dialogWidth/2,panelH))
    self.bgLayer:addChild(self.attBg)

    local curValueTb = tacticalVoApi:getAddPosAttTb(curLv,curStar,curRank)
    local typeTbAfterSort = tacticalVoApi:getTypeTbBysortAddValueTb(curValueTb)

    local lastValueTb
    if self.upType == 1 and lastLv ~= nil then
        lastValueTb = tacticalVoApi:getAddPosAttTb(lastLv,curStar,curRank)
        lastStrong = tacticalVoApi:getStrongByLvStarRank(lastLv,curStar,curRank)
    elseif (self.upType == 2 or self.upType == 3) and lastStar ~= nil and lastRank ~= nil then
        lastValueTb = tacticalVoApi:getAddPosAttTb(curLv,lastStar,lastRank)
        lastStrong = tacticalVoApi:getStrongByLvStarRank(curLv,lastStar,lastRank)
    end

    if SizeOfTable(typeTbAfterSort) > 0 then
        self.attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,300))
        
        local singW = (self.dialogWidth - 40)/2
        local curValueStr,lastValueStr
        local iconSize = 60
        local posX = 20
        local posY = self.attBg:getContentSize().height - 20 - iconSize/2
        
        local curAttLb = GetTTFLabel(getlocal("tactical_attType"),G_t4)
        curAttLb:setAnchorPoint(ccp(0.5,0.5))
        self.attBg:addChild(curAttLb)
        curAttLb:setPosition(ccp(180,self.attBg:getContentSize().height - 30))


        local nextAttLb = GetTTFLabel(getlocal("tactical_attValue"),G_t4)
        nextAttLb:setAnchorPoint(ccp(0.5,0.5))
        self.attBg:addChild(nextAttLb)
        nextAttLb:setPosition(ccp(self.attBg:getContentSize().width - 200,self.attBg:getContentSize().height - 30))

        local isMoved=false
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return SizeOfTable(typeTbAfterSort)
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(self.attBg:getContentSize().width,80)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()
                
                local valueType = typeTbAfterSort[idx+1]
                local name,pic,picBg = tacticalVoApi:getAddValueInfo(valueType)
                local posY = 40

                local icon
                if picBg then
                    icon = CCSprite:createWithSpriteFrameName(picBg)
                    local addIcon = CCSprite:createWithSpriteFrameName(pic)
                    addIcon:setAnchorPoint(ccp(0.5,0.5))
                    addIcon:setPosition(getCenterPoint(icon))
                    icon:addChild(addIcon)
                else 
                    icon = CCSprite:createWithSpriteFrameName(pic)
                end
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setScale(iconSize/icon:getContentSize().width)
                icon:setPosition(ccp(60,posY))
                cell:addChild(icon)

                local nameLb = GetTTFLabel(getlocal(name),G_t6)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(curAttLb:getPositionX(),posY)
                cell:addChild(nameLb)

                if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                    lastValueStr=(lastValueTb[valueType] or 0)
                else
                    lastValueStr=((lastValueTb[valueType] or 0)*100).."%"
                end

                local valueLb = GetTTFLabel("+"..lastValueStr,G_t6)
                valueLb:setAnchorPoint(ccp(0.5,0.5))
                valueLb:setPosition(nextAttLb:getPositionX(),posY)
                cell:addChild(valueLb)

                local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
                upSp:setAnchorPoint(ccp(0.5,0.5))
                upSp:setPosition(ccp(nextAttLb:getPositionX(),valueLb:getPositionY()))
                cell:addChild(upSp)

                valueLb:setAnchorPoint(ccp(1,0.5))
                valueLb:setPositionX(upSp:getPositionX() - upSp:getContentSize().width/2 - 5)

                if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                    curValueStr=(curValueTb[valueType] or 0)
                else
                    curValueStr=((curValueTb[valueType] or 0)*100).."%"
                end

                local valueLbNext = GetTTFLabel("+"..curValueStr,G_t13)
                valueLbNext:setAnchorPoint(ccp(0,0.5))
                valueLbNext:setPosition(upSp:getPositionX() + upSp:getContentSize().width/2 + 5,valueLb:getPositionY())
                cell:addChild(valueLbNext)
                return cell
            elseif fn=="ccTouchBegan" then
                isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isMoved=true
            elseif fn=="ccTouchEnded"  then

            end
        end
        local hd= LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.attBg:getContentSize().width,self.attBg:getContentSize().height - 60),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        tv:setPosition(ccp(0,0))
        self.attBg:addChild(tv)
        tv:setMaxDisToBottomOrTop(80)
    else
        local noTip=GetTTFLabel(getlocal("tactical_pos_addAtt_no"),G_t15)

        self.attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,noTip:getContentSize().height+40))

        noTip:setAnchorPoint(ccp(0.5,0))
        noTip:setPosition(self.attBg:getContentSize().width/2, 20)
        self.attBg:addChild(noTip)
    end

    panelH = panelH + self.attBg:getContentSize().height + 10

    startX = 170

    local strongLb = GetTTFLabel(getlocal("tactical_pos_strong")..":",G_t4)
    strongLb:setAnchorPoint(ccp(0,0.5))
    strongLb:setPosition(ccp(startX, panelH + strongLb:getContentSize().height/2))
    self.bgLayer:addChild(strongLb)

    panelH = panelH + strongLb:getContentSize().height + 10

    local curStrongLb = GetTTFLabel(lastStrong,G_t5)
    curStrongLb:setAnchorPoint(ccp(0,0.5))
    curStrongLb:setPosition(ccp(strongLb:getPositionX() + strongLb:getContentSize().width + 2, strongLb:getPositionY()))
    self.bgLayer:addChild(curStrongLb)

    local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
    upSp:setAnchorPoint(ccp(0,0.5))
    upSp:setPosition(ccp(curStrongLb:getPositionX() + curStrongLb:getContentSize().width + 2, strongLb:getPositionY()))
    self.bgLayer:addChild(upSp)
    
    local upStrongLb = GetTTFLabel(curStrong,G_t13)
    upStrongLb:setAnchorPoint(ccp(0,0.5))
    upStrongLb:setPosition(ccp(upSp:getPositionX() + upSp:getContentSize().width + 2, strongLb:getPositionY()))
    self.bgLayer:addChild(upStrongLb)
    if self.upType == 1 then
        local lvLb = GetTTFLabel(getlocal("RankScene_level")..":",G_t4)
        lvLb:setAnchorPoint(ccp(0,0.5))
        lvLb:setPosition(ccp(startX, panelH + lvLb:getContentSize().height/2))
        self.bgLayer:addChild(lvLb)

        panelH = panelH + lvLb:getContentSize().height + 10

        local curLvLb = GetTTFLabel(G_LV()..lastLv,G_t5)
        curLvLb:setAnchorPoint(ccp(0,0.5))
        curLvLb:setPosition(ccp(lvLb:getPositionX() + lvLb:getContentSize().width + 2, lvLb:getPositionY()))
        self.bgLayer:addChild(curLvLb)

        local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
        upSp:setAnchorPoint(ccp(0,0.5))
        upSp:setPosition(ccp(curLvLb:getPositionX() + curLvLb:getContentSize().width + 2, lvLb:getPositionY()))
        self.bgLayer:addChild(upSp)
        
        local upLvLb = GetTTFLabel(G_LV()..curLv,G_t13)
        upLvLb:setAnchorPoint(ccp(0,0.5))
        upLvLb:setPosition(ccp(upSp:getPositionX() + upSp:getContentSize().width + 2, lvLb:getPositionY()))
        self.bgLayer:addChild(upLvLb)
    else
        local curStarLb = GetTTFLabel(getlocal("tactical_chip_starAndrank",{lastStar,lastRank}),G_t4)
        curStarLb:setAnchorPoint(ccp(0,0.5))
        curStarLb:setPosition(ccp(startX, panelH + curStarLb:getContentSize().height/2))
        self.bgLayer:addChild(curStarLb)

        panelH = panelH + curStarLb:getContentSize().height + 10

        local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
        upSp:setAnchorPoint(ccp(0,0.5))
        upSp:setPosition(ccp(curStarLb:getPositionX() + curStarLb:getContentSize().width + 2, curStarLb:getPositionY()))
        self.bgLayer:addChild(upSp)
        
        local upStarLb = GetTTFLabel(getlocal("tactical_chip_starAndrank",{curStar,curRank}),G_t13)
        upStarLb:setAnchorPoint(ccp(0,0.5))
        upStarLb:setPosition(ccp(upSp:getPositionX() + upSp:getContentSize().width + 2, curStarLb:getPositionY()))
        self.bgLayer:addChild(upStarLb)
    end

    local titleLb=GetTTFLabel(getlocal("tactical_pos",{self.posIndex}),G_t4)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(startX,panelH + titleLb:getContentSize().height/2))
    self.bgLayer:addChild(titleLb)

    panelH = panelH + titleLb:getContentSize().height + 60


    local startY = self.attBg:getPositionY() + self.attBg:getContentSize().height
    local posIcon = tacticalVoApi:getTacticalIconByPos(self.posIndex)
    posIcon:setAnchorPoint(ccp(0.5,0.5))
    posIcon:setPosition(ccp(startX*0.5,startY+(panelH - startY - 50)/2))
    self.bgLayer:addChild(posIcon)

    return panelH
end

function tacticalUpSDialog:tick()  
end

function tacticalUpSDialog:dispose()
	self.dialogWidth=nil
	self.dialogHeight=nil
    self.posIndex = nil
    self.upType = nil
	self = nil
end
