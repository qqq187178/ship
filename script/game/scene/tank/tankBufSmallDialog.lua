tankBufSmallDialog=smallDialog:new()

function tankBufSmallDialog:new(layerNum,tankId,curTankNums)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.tankId = tankId 
    self.curTankNums = curTankNums
    self.layerNum=layerNum
    self.wholeBgSp=nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.bgLayer=nil
    self.bgSize=nil
    self.dialogLayer=nil
    self.bufAllTb={}
    return nc
end

function tankBufSmallDialog:init(bufAllTb)
    self.dialogWidth=500
    self.dialogHeight=550
    self.bufAllTb =bufAllTb
    self.iconHeight = 100
    local buffList = self:formatBuffList(self.bufAllTb)
    self.dialogHeight = self:getDialogHeight(buffList)
    self.isTouch=nil
    local addW = 110
    local addH = 130
    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true)

    local bgSp =CCSprite:createWithSpriteFrameName(tankCfg[self.tankId].icon)--G_getItemIcon(tankCfg[self.tankId].icon,100,false,self.layerNum,nil)
    bgSp:setAnchorPoint(ccp(0,1))
    bgSp:setPosition(30, self.dialogHeight-40)
    bgSp:setScale(100/bgSp:getContentSize().width)
    dialogBg:addChild(bgSp)

    local tankData = {getlocal(tankCfg[self.tankId].name),getlocal("schedule_ship_num",{self.curTankNums})}
    for i=1,2 do

        local tankStrShow=GetTTFLabel(tankData[i],25)
        tankStrShow:setAnchorPoint(ccp(0,1))
        tankStrShow:setPosition(bgSp:getPositionX()+bgSp:getContentSize().width-15, bgSp:getPositionY()-(i-1)*50-5)
        dialogBg:addChild(tankStrShow,1)
    end

    local addW = 110
    local startPosY = bgSp:getPositionY()-140
    for buffType = 1, 2, 1 do
        if SizeOfTable(buffList[buffType]) > 0 then
            local lineSP =CCSprite:createWithSpriteFrameName("newUI_line5.png")
            local lineWidth = self.dialogWidth*0.9
            lineSP:setScaleX(lineWidth/lineSP:getContentSize().width)
            lineSP:setScaleY(2)
            lineSP:setPosition(self.dialogWidth*0.5,startPosY)
            dialogBg:addChild(lineSP,2)

            startPosY = startPosY - 10

            local buffTypeLb = GetTTFLabelWrap(getlocal("battleScene_buffType_"..buffType),20,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-Bold")
            buffTypeLb:setAnchorPoint(ccp(0,1))
            buffTypeLb:setPosition(lineSP:getPositionX()-lineWidth/2+5, startPosY)
            if buffType == 2 then
                buffTypeLb:setColor(G_notOwnedColor)
            else
                buffTypeLb:setColor(G_ownedColor)
            end
            dialogBg:addChild(buffTypeLb,2)

            startPosY = startPosY - buffTypeLb:getContentSize().height - 10 - self.iconHeight/2

            local buffIdx = 1
            for k, v in pairs(buffList[buffType]) do
                local aHeight = math.floor((v.idx-1)/4)
                local awidth = buffIdx%4
                buffIdx = buffIdx + 1
                if awidth==0 then
                    awidth=4
                end

                local bufSp
                local function clickBuffIcon()
                    G_showBattleBuffInfo({parent=dialogBg, layerNum=self.layerNum+1,nameStr=v.nameStr,descStr="tankSkill_desc_new_"..string.lower(v.key), x=bufSp:getPositionX(), y=bufSp:getPositionY()})
                end

                bufSp=LuaCCSprite:createWithSpriteFrameName(v.buffIcon,clickBuffIcon)
                bufSp:setPosition(80+addW*(awidth-1), startPosY-(self.iconHeight+10)*aHeight)
                bufSp:setScale(self.iconHeight/bufSp:getContentSize().width)
                bufSp:setTouchPriority(-(self.layerNum-1)*20-5)
                dialogBg:addChild(bufSp,2)

                if v.num then
                    local numBg = CCSprite:createWithSpriteFrameName("buffNumBg.png")
                    numBg:setAnchorPoint(ccp(1,0))
                    numBg:setPosition(ccp(bufSp:getContentSize().width-5,5))
                    bufSp:addChild(numBg)
                    numBg:setScale(bufSp:getContentSize().height*0.3/numBg:getContentSize().height)

                    local num = v.num
                    local numStr = GetTTFLabel(num,25)
                    numStr:setAnchorPoint(ccp(0.5,0.5))
                    numStr:setPosition(getCenterPoint(numBg))
                    numBg:addChild(numStr)
                    numStr:setScale(numBg:getContentSize().height/numStr:getContentSize().height)
                end
            end

            startPosY = startPosY - ((self.iconHeight+10) * math.floor(SizeOfTable(buffList[buffType])/4))

            startPosY = startPosY - (self.iconHeight / 2) - 10
        end
    end

    local function nilFunc2()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc2)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

-- 格式化buff列表，区分增益与减益
function tankBufSmallDialog:formatBuffList(buffList)
    local bRet = { [1] = {}, [2] = {} }
    for k,v in pairs(buffList) do
        if v.abilBufType == 1 then
            table.insert(bRet[2],v)
        else
            table.insert(bRet[1],v)
        end
    end
    return bRet
end

function tankBufSmallDialog:getDialogHeight(buffList)
    local needHeight = 220
    for buffType = 1, 2, 1 do
        local buffNum = SizeOfTable(buffList[buffType])
        if buffNum > 0 then
            needHeight = needHeight + 20 + 20
            needHeight = needHeight + (self.iconHeight+10)*math.ceil(buffNum/4) + 10
        end
    end
    return needHeight
end

function tankBufSmallDialog:dispose()
    self.id = nil
    self.checkSp = nil
    self.item = nil
    self.wholeBgSp=nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.bgLayer=nil
    self.bgSize=nil
    self.dialogLayer=nil
    self.bufAllTb=nil
end
function tankBufSmallDialog:close()

    self.id = nil
    self.checkSp = nil
    self.item = nil
    self.wholeBgSp=nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.bgLayer=nil
    self.bgSize=nil
    self.bufAllTb=nil
    if self and self.dialogLayer then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer=nil
    end
    -- if self and self.bgLayer then
    --     self.bgLayer:removeFromParentAndCleanup(true)
    --     self.bgLayer=nil
    -- end
    base:removeFromNeedRefresh(self)
end