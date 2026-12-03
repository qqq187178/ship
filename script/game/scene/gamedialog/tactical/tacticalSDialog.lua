--组件位小面板
tacticalSDialog=smallDialog:new()

function tacticalSDialog:new(posIndex,upType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.dialogWidth=600
	self.dialogHeight=550
    self.posIndex = posIndex
    self.upType = upType -- 1 升级 2 升星
    self.attBg = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")--升级箭头
	return nc
end

function tacticalSDialog:init(layerNum)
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
		return self:close()
	end

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(G_VisibleSize)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end


function tacticalSDialog:showContent()
    local panelH = 20
    local chipH = 200--芯片图标所占高度

    self.attBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    self.attBg:setAnchorPoint(ccp(0.5,0))
    self.attBg:setPosition(ccp(self.dialogWidth/2,panelH))
    self.bgLayer:addChild(self.attBg)

    local curLv,curStar,curRank = tacticalVoApi:getCurBaseByPos(self.posIndex)
    local upLv,upStar,upRank = tacticalVoApi:getUpBaseByPos(self.posIndex)
    local curStrong = tacticalVoApi:getStrongByLvStarRank(curLv,curStar,curRank)
    local upStrong

    local curValueTb = tacticalVoApi:getAddPosAttTb(curLv,curStar,curRank)
    local nextValueTb
    if self.upType == 1 and upLv ~= nil then
        nextValueTb = tacticalVoApi:getAddPosAttTb(upLv,curStar,curRank)
        upStrong = tacticalVoApi:getStrongByLvStarRank(upLv,curStar,curRank)
    elseif self.upType == 2 and upStar ~= nil and upRank ~= nil then
        nextValueTb = tacticalVoApi:getAddPosAttTb(curLv,upStar,upRank)
        upStrong = tacticalVoApi:getStrongByLvStarRank(curLv,upStar,upRank)
    end
    local typeTbAfterSort
    if curValueTb and SizeOfTable(curValueTb) > 0 then
        typeTbAfterSort = tacticalVoApi:getTypeTbBysortAddValueTb(curValueTb)
    elseif nextValueTb and SizeOfTable(nextValueTb) > 0 then
        typeTbAfterSort = tacticalVoApi:getTypeTbBysortAddValueTb(nextValueTb)
    end

    if SizeOfTable(typeTbAfterSort) > 0 then

        self.attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,chipH+300))
        
        local singW = (self.dialogWidth - 40)/2
        local curValueStr,nextValueStr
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
                
                if curValueTb[valueType] then
                    if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                        curValueStr=curValueTb[valueType]
                    else
                        curValueStr=(curValueTb[valueType]*100).."%"
                    end
                else
                    curValueStr = 0
                end

                local valueLb = GetTTFLabel("+"..curValueStr,G_t6)
                valueLb:setAnchorPoint(ccp(0.5,0.5))
                valueLb:setPosition(nextAttLb:getPositionX(),posY)
                cell:addChild(valueLb)
                if nextValueTb then
                    local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
                    upSp:setAnchorPoint(ccp(0.5,0.5))
                    upSp:setPosition(ccp(nextAttLb:getPositionX(),valueLb:getPositionY()))
                    cell:addChild(upSp)

                    valueLb:setAnchorPoint(ccp(1,0.5))
                    valueLb:setPositionX(upSp:getPositionX() - upSp:getContentSize().width/2 - 5)

                    if nextValueTb[valueType] then
                        if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                            nextValueStr = nextValueTb[valueType]
                        else
                            nextValueStr=(nextValueTb[valueType]*100).."%"
                        end
                    else
                        nextValueStr = 0
                    end

                    local valueLbNext = GetTTFLabel("+"..nextValueStr,G_t13)
                    valueLbNext:setAnchorPoint(ccp(0,0.5))
                    valueLbNext:setPosition(upSp:getPositionX() + upSp:getContentSize().width/2 + 5,valueLb:getPositionY())
                    cell:addChild(valueLbNext)
                else
                    local valueLbNext = GetTTFLabel("("..getlocal("tactical_lvToMax")..")",G_t13)
                    valueLbNext:setAnchorPoint(ccp(0,0.5))
                    valueLbNext:setPosition(valueLb:getPositionX() + valueLb:getContentSize().width/2 + 5,valueLb:getPositionY())
                    cell:addChild(valueLbNext)
                end
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then

            end
        end
        local hd= LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.attBg:getContentSize().width,self.attBg:getContentSize().height - 60 - chipH),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        tv:setPosition(ccp(0,chipH))
        self.attBg:addChild(tv)
        tv:setMaxDisToBottomOrTop(80)
    else
        local noTip=GetTTFLabel(getlocal("tactical_pos_addAtt_no"),G_t5)

        self.attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,chipH+noTip:getContentSize().height+40))

        noTip:setAnchorPoint(ccp(0.5,0.5))
        noTip:setPosition(self.attBg:getContentSize().width/2,chipH + 20 + noTip:getContentSize().height*0.5)
        self.attBg:addChild(noTip)
    end
    
    local lineSp=CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    lineSp:setPosition(ccp(self.attBg:getContentSize().width/2,chipH))
    self.attBg:addChild(lineSp)

    local startX = self.attBg:getContentSize().width/2 - 140
    local function clickChip(tag)
        print("~~~~~~点击芯片: ", tag)
        tacticalVoApi:showChipDetailDialog(self.layerNum+1,self.posIndex,tag)
    end
    for i=1,3 do
        local chipId,chipStatus = tacticalVoApi:getChipByPosAndIndex(self.posIndex,i)
        local chipSp = tacticalVoApi:getChipIconById(chipId,chipStatus,clickChip,-(self.layerNum-1)*20-3)
        if chipSp then
            chipSp:setTag(i)
            chipSp:setAnchorPoint(ccp(0.5,0.5))
            chipSp:setPosition(ccp(startX,chipH/2))
            self.attBg:addChild(chipSp)
        end
        startX = startX + 140
    end
    

    panelH = panelH + self.attBg:getContentSize().height + 10
    startX = 170
    local effectLb = GetTTFLabel(getlocal("tactical_effect_lb")..":",G_t4)
    effectLb:setAnchorPoint(ccp(0,0.5))
    effectLb:setPosition(ccp(startX, panelH + effectLb:getContentSize().height/2))
    self.bgLayer:addChild(effectLb)

    local curEffectLb = GetTTFLabelWrap(getlocal("tactical_pos_chipTitle",{self.posIndex}),G_t15,CCSize(self.dialogWidth - startX-effectLb:getContentSize().width-10, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    curEffectLb:setAnchorPoint(ccp(0,0.5))
    curEffectLb:setPosition(ccp(effectLb:getPositionX() + effectLb:getContentSize().width + 2, effectLb:getPositionY()))
    self.bgLayer:addChild(curEffectLb)

    panelH = panelH + curEffectLb:getContentSize().height + 10

    local strongLb = GetTTFLabel(getlocal("tactical_pos_strong")..":",G_t4)
    strongLb:setAnchorPoint(ccp(0,0.5))
    strongLb:setPosition(ccp(startX, panelH + strongLb:getContentSize().height/2))
    self.bgLayer:addChild(strongLb)

    panelH = panelH + strongLb:getContentSize().height + 10

    local curStrongLb = GetTTFLabel(curStrong,G_t5)
    curStrongLb:setAnchorPoint(ccp(0,0.5))
    curStrongLb:setPosition(ccp(strongLb:getPositionX() + strongLb:getContentSize().width + 2, strongLb:getPositionY()))
    self.bgLayer:addChild(curStrongLb)

    if upStrong then
        local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
        upSp:setAnchorPoint(ccp(0,0.5))
        upSp:setPosition(ccp(curStrongLb:getPositionX() + curStrongLb:getContentSize().width + 2, strongLb:getPositionY()))
        self.bgLayer:addChild(upSp)
        
        local upStrongLb = GetTTFLabel(upStrong,G_t13)
        upStrongLb:setAnchorPoint(ccp(0,0.5))
        upStrongLb:setPosition(ccp(upSp:getPositionX() + upSp:getContentSize().width + 2, strongLb:getPositionY()))
        self.bgLayer:addChild(upStrongLb)
    end
    if self.upType == 1 then
        local lvLb = GetTTFLabel(getlocal("upgradeBuild")..":",G_t4)
        lvLb:setAnchorPoint(ccp(0,0.5))
        lvLb:setPosition(ccp(startX, panelH + lvLb:getContentSize().height/2))
        self.bgLayer:addChild(lvLb)

        panelH = panelH + lvLb:getContentSize().height + 10

        local curLvLb = GetTTFLabel(G_LV()..curLv,G_t5)
        curLvLb:setAnchorPoint(ccp(0,0.5))
        curLvLb:setPosition(ccp(lvLb:getPositionX() + lvLb:getContentSize().width + 2, lvLb:getPositionY()))
        self.bgLayer:addChild(curLvLb)
        if upLv then
            local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
            upSp:setAnchorPoint(ccp(0,0.5))
            upSp:setPosition(ccp(curLvLb:getPositionX() + curLvLb:getContentSize().width + 2, lvLb:getPositionY()))
            self.bgLayer:addChild(upSp)
            
            local upLvLb = GetTTFLabel(G_LV()..upLv,G_t13)
            upLvLb:setAnchorPoint(ccp(0,0.5))
            upLvLb:setPosition(ccp(upSp:getPositionX() + upSp:getContentSize().width + 2, lvLb:getPositionY()))
            self.bgLayer:addChild(upLvLb)
        end

    else
        local curStarLb = GetTTFLabel(getlocal("tactical_chip_starAndrank",{curStar,curRank}),G_t4)
        curStarLb:setAnchorPoint(ccp(0,0.5))
        curStarLb:setPosition(ccp(startX, panelH + curStarLb:getContentSize().height/2))
        self.bgLayer:addChild(curStarLb)

        panelH = panelH + curStarLb:getContentSize().height + 10

        if upStar and upRank then
            local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
            upSp:setAnchorPoint(ccp(0,0.5))
            upSp:setPosition(ccp(curStarLb:getPositionX() + curStarLb:getContentSize().width + 2, curStarLb:getPositionY()))
            self.bgLayer:addChild(upSp)
            
            local upStarLb = GetTTFLabel(getlocal("tactical_chip_starAndrank",{upStar,upRank}),G_t13)
            upStarLb:setAnchorPoint(ccp(0,0.5))
            upStarLb:setPosition(ccp(upSp:getPositionX() + upSp:getContentSize().width + 2, curStarLb:getPositionY()))
            self.bgLayer:addChild(upStarLb)
        end
    end

    local startY = self.attBg:getPositionY() + self.attBg:getContentSize().height
    local posIcon = tacticalVoApi:getTacticalIconByPos(self.posIndex)
    posIcon:setAnchorPoint(ccp(0.5,0.5))
    posIcon:setPosition(ccp(startX*0.5,startY+(panelH - startY - 10)/2))
    self.bgLayer:addChild(posIcon)


    local titleLb=GetTTFLabel(getlocal("tactical_pos",{self.posIndex}),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,panelH + 23))
    self.bgLayer:addChild(titleLb)

    panelH = panelH + 46
    return panelH
end

function tacticalSDialog:tick()  
end

function tacticalSDialog:dispose()
	self.dialogWidth=nil
	self.dialogHeight=nil
    self.posIndex = nil
    self.upType = nil
    self.attBg = nil
	self = nil
end
