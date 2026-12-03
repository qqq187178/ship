--战术组件同阶效果小面板
tacticalEffectSDialog=smallDialog:new()

function tacticalEffectSDialog:new(spType,spType2,callBack,disposeCallBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=600
    nc.dialogHeight=700
    nc.unlockIndex = nil--已解锁第几星
    nc.tv = nil
    return nc
end

function tacticalEffectSDialog:init(layerNum)
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    local function close()
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            return self:close()
        end
    end
    
    local titleLb=GetTTFLabel(getlocal("tactical_effect"),G_t4)
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
    dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    local descLb=GetTTFLabelWrap(getlocal("tactical_effect_desc"),G_t15,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(10,self.dialogHeight-60)
    dialogBg:addChild(descLb)
    
    self.unlockIndex = tacticalVoApi:getMyUnlockEffectIndex()

    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,descLb:getPositionY() - descLb:getContentSize().height-20))
    attBg:setAnchorPoint(ccp(0.5,0))
    attBg:setPosition(ccp(self.dialogWidth/2,10))
    dialogBg:addChild(attBg)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth - 40,attBg:getContentSize().height),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,attBg:getPositionY()))
    dialogBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function tacticalEffectSDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        -- return SizeOfTable(tacticalVoApi:getEffectCfg())
        return tacticalVoApi:getMaxStar()
    elseif fn=="tableCellSizeForIndex" then
        local effectIndex = idx+1
        local effectCfg = tacticalVoApi:getEffectCfgByIndex(effectIndex)
        local lineNum = math.ceil(SizeOfTable(effectCfg)/3)            
        return  CCSizeMake(self.dialogWidth - 40,40+lineNum * 60 + 30)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local effectIndex = idx+1
        local effectCfg = tacticalVoApi:getEffectCfgByIndex(effectIndex)
        local typeTbAfterSort = tacticalVoApi:getTypeTbBysortAddValueTb(effectCfg)
        local totalW = self.dialogWidth - 40
        local totalH = 40 + math.ceil(SizeOfTable(effectCfg)/3)*60 + 30

        local lbColor = tacticalVoApi:getEffectColorByIndex(effectIndex)
        if effectIndex ~= self.unlockIndex then
            lbColor = G_ColorGray
        end
        
        local lbName=GetTTFLabel(getlocal("tactical_effect_title",{effectIndex}),G_t5)
        lbName:setAnchorPoint(ccp(0,0.5))
        lbName:setPosition(10,totalH - 20)
        cell:addChild(lbName)
        lbName:setColor(lbColor)

        local iconSize = 30
        local posX,posY = lbName:getPositionX() + lbName:getContentSize().width,lbName:getPositionY()
        local starPic,starSp
        local maxNum = effectIndex --tacticalVoApi:getMaxStar()
        for s=1,maxNum do
            if effectIndex == self.unlockIndex then
                starPic = "tactical_star1.png"
            else
                starPic = "tactical_star2.png"
            end
            starSp = CCSprite:createWithSpriteFrameName(starPic)
            starSp:setAnchorPoint(ccp(0,0.5))
            starSp:setPosition(ccp(posX,posY))
            starSp:setScale((iconSize-2)/starSp:getContentSize().width)
            cell:addChild(starSp)
            posX = posX + iconSize
        end

        local unlockStr
        local unlockColor 
        if effectIndex > self.unlockIndex then
            unlockStr = getlocal("alien_tech_used_status_3")
            unlockColor = G_ColorRed
        elseif effectIndex == self.unlockIndex then
            unlockStr = getlocal("into_effect")
            unlockColor = G_ownedColor
        end
        if unlockStr then
            local unlockLb=GetTTFLabelWrap("("..unlockStr..")",20,CCSizeMake(totalW - posX - 10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            unlockLb:setAnchorPoint(ccp(0,0.5))
            unlockLb:setPosition(posX,posY)
            unlockLb:setColor(unlockColor)
            cell:addChild(unlockLb)
        end

        
        if SizeOfTable(typeTbAfterSort) > 0 then
            local curValueStr,nextValueStr
            iconSize = 60
            posX = lbName:getPositionX()
            posY = lbName:getPositionY()- 20 -  iconSize/2
            local singW = (totalW - posX * 2)/3
            for i=1,SizeOfTable(typeTbAfterSort) do
                local valueType = typeTbAfterSort[i]
                local name,pic,picBg = tacticalVoApi:getAddValueInfo(valueType)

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
                icon:setScale((iconSize-8)/icon:getContentSize().width)
                icon:setPosition(ccp(posX+iconSize/2,posY))
                cell:addChild(icon)

                local nameLb = GetTTFLabel(getlocal(name),20)
                nameLb:setAnchorPoint(ccp(0,0.5))
                nameLb:setPosition(posX+iconSize,posY+15)
                nameLb:setColor(G_ColorBlue)
                cell:addChild(nameLb)

                if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                    curValueStr=(effectCfg[valueType] or 0)
                else
                    curValueStr=((effectCfg[valueType] or 0)*100).."%"
                end

                local valueLb = GetTTFLabel("+"..curValueStr,20)
                valueLb:setAnchorPoint(ccp(0,0.5))
                valueLb:setPosition(nameLb:getPositionX(),posY-15)
                cell:addChild(valueLb)

                if i % 3 == 0 then
                    posX = lbName:getPositionX()
                    posY = posY - iconSize
                else
                    posX = posX + singW
                end
            end
        end

        local lineSp=CCSprite:createWithSpriteFrameName("aD_bgLight.png")
        lineSp:setAnchorPoint(ccp(0.5,0))
        lineSp:setPosition(ccp(totalW/2,0))
        cell:addChild(lineSp)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function tacticalEffectSDialog:dispose()
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.unlockIndex = nil
    self.tv = nil
    self = nil
end
