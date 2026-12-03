armorMatrixDescSmallDialog=smallDialog:new()

function armorMatrixDescSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function armorMatrixDescSmallDialog:init(layerNum)
    self.layerNum=layerNum

    local bgWidth,bgHeight=550,350
    local labelWidth=bgWidth-110
    local strLb={}
    for i=1,4 do
        local descStr=getlocal("armorMatrix_info_desc"..i)
        local lb=GetTTFLabelWrap(descStr,G_t5,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        bgHeight=bgHeight+lb:getContentSize().height+5
        strLb[i]=lb
    end

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    -- self:userHandler()


    local posy=bgHeight-50
    local titleLb = GetTTFLabel(getlocal("armorMatrix_info_title"),G_t9)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bgWidth/2-30,posy))
    self.bgLayer:addChild(titleLb,1)
    -- titleLb:setColor(G_ColorYellowPro)
    local titleBgHeight=titleLb:getContentSize().height+30
    local titleBg=CCSprite:createWithSpriteFrameName("groupSelf.png")
    titleBg:setPosition(ccp(bgWidth/2+20,posy-0))
    titleBg:setScaleY(titleBgHeight/titleBg:getContentSize().height)
    titleBg:setScaleX(bgWidth/titleBg:getContentSize().width)
    self.bgLayer:addChild(titleBg)
    posy=posy-titleBgHeight/2
    -- local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    -- lineSp:setScale((bgWidth-100)/lineSp:getContentSize().width)
    -- lineSp:setPosition(ccp(bgWidth/2,posy))
    -- self.bgLayer:addChild(lineSp)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- "closeBtn.png","closeBtn_Down.png"
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width-50, G_getPy(titleLb)), "", "newUI_closeBtn.png", "newUI_closeBtn.png", close, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4})


    posy=posy-10
    local bottomBgWidth,bottomBgHeight=bgWidth-80,250
    local bottomScale=0.8
    local spacey=5
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local bottomBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
    bottomBg:setContentSize(CCSizeMake(bottomBgWidth,bottomBgHeight))
    bottomBg:ignoreAnchorPointForPosition(false)
    bottomBg:setAnchorPoint(ccp(0.5,1))
    bottomBg:setIsSallow(false)
    bottomBg:setTouchPriority(-(self.layerNum-1)*20-1)
    bottomBg:setPosition(ccp(bgWidth/2,posy))
    self.bgLayer:addChild(bottomBg,1)
    bottomBg:setScale(bottomScale)
    bottomBg:setOpacity(0)

    -- local clipper=CCClippingNode:create()
    -- clipper:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
    -- clipper:setAnchorPoint(ccp(0,0))
    -- clipper:setPosition(ccp(0,0))
    -- local stencil=CCDrawNode:getAPolygon(CCSizeMake(bottomBgWidth,bottomBgHeight),1,1)
    -- stencil:setAnchorPoint(ccp(0,0))
    -- stencil:setPosition(ccp(40,posy-bottomBgHeight*bottomScale))
    -- clipper:setStencil(stencil) --遮罩
    -- self.bgLayer:addChild(clipper)
    -- local gridSize=170
    -- local xTab=G_getIconSequencePosx(2,gridSize,self.bgLayer:getContentSize().width/2,3)
    -- for k=1,2 do
    --     for i=1,3 do
    --         local spBg=CCSprite:createWithSpriteFrameName("amMainBg.png")
    --         spBg:setScale(gridSize/spBg:getContentSize().width)
    --         local px,py=xTab[i],posy-gridSize/2-(k-1)*gridSize
    --         spBg:setPosition(ccp(xTab[i],py))
    --         clipper:addChild(spBg)
    --     end
    -- end

    -- local amChangeBg1=CCSprite:createWithSpriteFrameName("amChangeBg.png")
    -- amChangeBg1:setScaleX(bottomBgWidth*(1/bottomScale)/amChangeBg1:getContentSize().width)
    -- amChangeBg1:setScaleY(bottomBgHeight/2/amChangeBg1:getContentSize().height)
    -- amChangeBg1:setAnchorPoint(ccp(0.5,1))
    -- amChangeBg1:setPosition(ccp(bottomBgWidth/2,bottomBgHeight))
    -- bottomBg:addChild(amChangeBg1)
    -- local amChangeBg2=CCSprite:createWithSpriteFrameName("amChangeBg.png")
    -- amChangeBg2:setRotation(180)
    -- amChangeBg2:setScaleX(bottomBgWidth*(1/bottomScale)/amChangeBg2:getContentSize().width)
    -- amChangeBg2:setScaleY(bottomBgHeight/2/amChangeBg2:getContentSize().height)
    -- amChangeBg2:setAnchorPoint(ccp(0.5,1))
    -- amChangeBg2:setPosition(ccp(bottomBgWidth/2,0))
    -- bottomBg:addChild(amChangeBg2)

    -- local amTankPosBg=CCSprite:createWithSpriteFrameName("amTankPosBg.png")
    -- amTankPosBg:setPosition(ccp(bottomBgWidth/2,116+spacey))
    -- bottomBg:addChild(amTankPosBg)
    -- amTankPosBg:setOpacity(100)

    -- local bottomLineSp=CCSprite:createWithSpriteFrameName("amBottomLine.png")
    -- bottomLineSp:setPosition(ccp(bottomBgWidth/2,3))
    -- bottomBg:addChild(bottomLineSp,1)

    -- 背景
    local downBgSp = CCSprite:create("public/armorMatrix/armor_bottom_bg.jpg")
    downBgSp:setAnchorPoint(ccp(0.5,0))
    downBgSp:setPosition(ccp(bottomBg:getContentSize().width/2,0))
    downBgSp:setScaleX(0.9)
    downBgSp:setScaleY(0.72)
    bottomBg:addChild(downBgSp)

    -- 背景框
    local downBgBorderSp=LuaCCScale9Sprite:createWithSpriteFrameName("amBottomBorder.png",CCRect(89,53,2,2),function()end)
    downBgBorderSp:setContentSize(CCSizeMake(downBgSp:getContentSize().width*0.9+16,downBgSp:getContentSize().height*0.72+16))
    downBgBorderSp:setAnchorPoint(ccp(0.5,0))
    downBgBorderSp:setPosition(ccp(bottomBg:getContentSize().width/2,-7))
    bottomBg:addChild(downBgBorderSp)

    local posTab = { ccp(287.5, 184),ccp(373.5, 133),ccp(459.5, 82),ccp(83.5, 165),ccp(169.5, 115),ccp(255.5, 65) }
    local tankScale = 0.8
    for i=1,6 do
        local posSp=CCSprite:createWithSpriteFrameName("amTankPosBtn.png")
        local posSp2=CCSprite:createWithSpriteFrameName("amTankPosBtn_Down.png")
        posSp:setPosition(posTab[i])
        posSp2:setPosition(getCenterPoint(posSp))
        posSp2:setTag(101)
        posSp:addChild(posSp2,1)
        local orderNum=7-i
        posSp:setScale(tankScale)
        downBgBorderSp:addChild(posSp,orderNum)

        posSp2:setVisible(i==1)

        local numSp=CCSprite:createWithSpriteFrameName("amNum"..i..".png")
        numSp:setPosition(ccp(posTab[i].x, posTab[i].y-39))
        downBgBorderSp:addChild(numSp,12)
        numSp:setScale(tankScale)
    end

    posy=posy-bottomBgHeight*bottomScale-20
    local labelWidth=bgWidth-120
    for i=1,4 do
        -- local acPointSp=CCSprite:createWithSpriteFrameName("amPointCircle.png")
        -- acPointSp:setPosition(ccp(50,posy-15))
        -- self.bgLayer:addChild(acPointSp,1)
        local descStr=getlocal("armorMatrix_info_desc"..i)
        if strLb[i] then
            local lb=tolua.cast(strLb[i],"CCLabelTTF")
            if lb then
                lb:setAnchorPoint(ccp(0,1))
                lb:setPosition(ccp(55,posy))
                self.bgLayer:addChild(lb,1)
                -- lb:setColor(G_ColorYellowPro)
                posy=posy-lb:getContentSize().height-5
            end
        end
    end


    local function touchLuaSpr()
        -- PlayEffect(audioCfg.mouseClick)
        -- self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

