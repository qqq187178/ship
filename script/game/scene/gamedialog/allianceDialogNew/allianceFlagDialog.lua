--tableviewLayer
local tableViewLayer = {
    
}

function tableViewLayer:new()
    local nc={
        layerNum = nil,
        bgLayer = nil ,
        size = nil,
        pos = nil,
        previousPos = nil,
        scrollLayer = nil,
        cellSize = nil,
        originX = 0,
        index = 0,
        cellNum = 0,
        cellInterval = 30,
        scale = 0,
        sType = 0,
        sprites = {},
        smooth=0.15,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 该控件只能使用左下角为锚点 pos:接收触摸事件的区域原点 res:通过节点图片获得触摸区域 type:1旗子类型 2旗子颜色 3图标类型 4 图标颜色
function tableViewLayer:initTableViewLayer(pos,res,scale,color,sType,touchPrior , layerNum )
    self.layerNum = layerNum
    -- self.size = {}
    self.pos = pos
    self.index = 1
    self.scale = scale
    self.sType = sType

    local picSize = CCSprite:createWithSpriteFrameName(res[1])
    self.cellInterval = 120 - picSize:getContentSize().width*self.scale
    self.size = CCSizeMake((picSize:getContentSize().width*self.scale+self.cellInterval)*#res,picSize:getContentSize().height*self.scale)
    self.cellSize = CCSizeMake(picSize:getContentSize().width*self.scale+self.cellInterval,picSize:getContentSize().height*self.scale)
    self.cellNum = #res

    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)
    self.scrollLayer:setContentSize(self.size)
    self.scrollLayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(tmpHandler,false,touchPrior,false)
    self.scrollLayer:setTouchPriority(touchPrior)
    self.scrollLayer:setPositionX(G_VisibleSizeWidth/2-self.cellSize.width/2)

    function temp( ... )
        -- body
    end

    for i=1,self.cellNum do
        local sprite = CCSprite:createWithSpriteFrameName(res[i])
        sprite:setPositionX((i-1)*self.cellSize.width+self.cellInterval/2)
        sprite:setAnchorPoint(ccp(0,0))
        sprite:setScale(self.scale)
        self.scrollLayer:addChild(sprite)
        sprite:setColor(color[i])
        self.sprites[i] = sprite
    end

    local infoBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),temp)
    infoBgSp:setContentSize(self.size)
    infoBgSp:setAnchorPoint(ccp(0,0))
    infoBgSp:setPosition(ccp(0,0))
    infoBgSp:setVisible(false)

    self.scrollLayer:addChild(infoBgSp)

    self.bgLayer = CCLayer:create()
    self.bgLayer:addChild(self.scrollLayer)

    local yPosOffset = 0
    local ySizeOffset = 0
    if G_isIphoneX() == true then
        yPosOffset = 15
        ySizeOffset = 30
    elseif(G_isIphone5()==true)then
        yPosOffset = 10
        ySizeOffset = 20
    end

    local frameHeightOff = 0
    if sType==2 or sType==4 then
        frameHeightOff = 10
    end

    local arrowFrame = LuaCCScale9Sprite:createWithSpriteFrameName("allianceFrame.png",CCRect(50, 32, 10, 10),temp)
    arrowFrame:setContentSize(CCSizeMake(110,self.size.height+15+ySizeOffset+frameHeightOff))
    arrowFrame:setAnchorPoint(ccp(0.5,0))
    arrowFrame:setPosition(ccp(G_VisibleSizeWidth/2,-5-yPosOffset-frameHeightOff))
    self.bgLayer:addChild(arrowFrame)

    -- local arrow = CCSprite:createWithSpriteFrameName("allianceArrow.png")
    -- arrow:setAnchorPoint(ccp(0.5,0))
    -- arrow:setPosition(ccp(G_VisibleSizeWidth/2,4-5-yPosOffset))
    -- self.bgLayer:addChild(arrow)

    return self.bgLayer
end

function tableViewLayer:touchEvent(fn,x,y,touch)
    local pos = self.pos
    local rect = self.size
    if fn=="began" then
        if(x>pos.x and y>pos.y and x<(pos.x+rect.width) and y<(pos.y+rect.height))then
            self.previousPos = ccp(x,y)
            self.scrollLayer:stopAllActions()
            self.scrollLayer:setPositionX(G_VisibleSizeWidth/2-self.cellSize.width/2-self.cellSize.width*(self.index-1))
            self.originX = self.scrollLayer:getPositionX()
            return true
        end
        return false
    elseif fn=="moved" then
        self.scrollLayer:setPosition(ccp(self.scrollLayer:getPositionX()+(x-self.previousPos.x),self.scrollLayer:getPositionY()--[[+(y-self.previousPos.y)]]))
        
        self.previousPos = ccp(x,y)
    elseif fn=="ended" then
        local moveDistance = self.scrollLayer:getPositionX()-self.originX
        local moveStep = G_roundOff(moveDistance/self.cellSize.width)

        if(moveDistance<5 and moveDistance>-5)then -- 点击而不是拖动
            if(x>G_VisibleSizeWidth*(3/5) and self.index+1<=self.cellNum)then -- 向左滑动一格
                self.index = self.index + 1
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth,ccp(self.originX-self.cellSize.width*1,self.scrollLayer:getPositionY())))
            elseif(x<G_VisibleSizeWidth*(2/5) and self.index-1>=1)then      -- 向右滑动一格
                self.index = self.index - 1
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth,ccp(self.originX+self.cellSize.width*1,self.scrollLayer:getPositionY())))
            else
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth,ccp(self.originX,self.scrollLayer:getPositionY())))
            end
        else
            if(self.index - moveStep>self.cellNum)then -- 向左拖动到头
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth,ccp(G_VisibleSizeWidth/2-self.size.width+self.cellSize.width/2,self.scrollLayer:getPositionY())))
                self.index = self.cellNum
            elseif(self.index - moveStep<1)then  -- 向右拖动到头
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth,ccp(G_VisibleSizeWidth/2-self.cellSize.width/2,self.scrollLayer:getPositionY())))
                self.index = 1
            else
                self.index = self.index - moveStep
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth,ccp(self.originX+self.cellSize.width*moveStep,self.scrollLayer:getPositionY())))
            end
        end
        
        -- print(moveStep,self.index)
        allianceFlagVoApi:setUI(self.sType,self.index)
    end
end

function tableViewLayer:setIndex(index)
    self.index = index
    self.scrollLayer:setPositionX(G_VisibleSizeWidth/2-self.cellSize.width/2-self.cellSize.width*(index-1))
end
function tableViewLayer:getIndex()
    return self.index
end
function tableViewLayer:setColor(color)
    for i=1,#self.sprites do
        self.sprites[i]:setColor(color)
    end
end


allianceFlagDialog=commonDialog:new()

function allianceFlagDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc;
end

function allianceFlagDialog:initTableView()
	self.panelLineBg:setVisible(false)

    local yPosOffset = 0
    local ySizeOffset = 0
    if G_isIphoneX() == true then
        yPosOffset = 15
        ySizeOffset = 100
    elseif(G_isIphone5()==true)then
        yPosOffset = 10
        ySizeOffset = 70
    end

    local topBg = CCSprite:createWithSpriteFrameName("allianceFlagViewBg.png")
    topBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-82)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setScaleX((G_VisibleSizeWidth-16)/topBg:getContentSize().width)
    topBg:setScaleY((390+yPosOffset-85)/topBg:getContentSize().height)
    self.bgLayer:addChild(topBg,1)

    local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
    pole:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-106)
    pole:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(pole,3)

    local flagType = allianceFlagVoApi:getCurFlagType()

    local allianceFlag = CCSprite:createWithSpriteFrameName("alliance_Flag_".. flagType[1] ..".png")
    allianceFlag:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-126+8)
    allianceFlag:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(allianceFlag,4)
    allianceFlag:setColor(ccc3(allianceFlagCfg.list[2][flagType[2]].col[1],allianceFlagCfg.list[2][flagType[2]].col[2],allianceFlagCfg.list[2][flagType[2]].col[3]))

    local allianceIcon = CCSprite:createWithSpriteFrameName("alliance_Icon_".. flagType[3] ..".png")
    allianceIcon:setPosition(G_VisibleSizeWidth/2,allianceFlag:getPositionY()-allianceFlag:getContentSize().height/2+15)
    allianceIcon:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(allianceIcon,5)
    allianceIcon:setColor(ccc3(allianceFlagCfg.list[4][flagType[4]].col[1],allianceFlagCfg.list[4][flagType[4]].col[2],allianceFlagCfg.list[4][flagType[4]].col[3]))
    -- allianceIcon:setVisible(true)
    allianceIcon:setOpacity(255*0.75)
    allianceFlagVoApi:addParticle(flagType[3],allianceIcon)
    allianceIcon:setScale(1.2)
    
    allianceFlagVoApi:setUIObj(allianceFlag,allianceIcon)

    local bgParticle = CCParticleSystemQuad:create("public/allianceFlag/allianceFlagLight_2.plist")
    bgParticle:setPositionType(kCCPositionTypeGrouped)
    bgParticle:setPosition(ccp(allianceFlag:getPositionX(),allianceFlag:getPositionY()-allianceFlag:getContentSize().height+30))
    bgParticle:setAutoRemoveOnFinish(true)
    self.bgLayer:addChild(bgParticle,2)
    bgParticle:resetSystem()

    local function tmpFunc()
    end
    local panelLineBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("allianceFlagBorder.png",CCRect(24, 24, 2, 2),tmpFunc)
    panelLineBg1:setContentSize(CCSizeMake(G_VisibleSize.width-20,220+230+20+ySizeOffset+ySizeOffset))
    panelLineBg1:setAnchorPoint(ccp(0.5 , 1))
    panelLineBg1:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSizeHeight-390-yPosOffset))
    self.bgLayer:addChild(panelLineBg1 , 2)

    local cellBgSp1 = CCSprite:createWithSpriteFrameName("allianceFlagBg.png")
    cellBgSp1:setScaleX(panelLineBg1:getContentSize().width/cellBgSp1:getContentSize().width)
    cellBgSp1:setScaleY((230+20+ySizeOffset)/cellBgSp1:getContentSize().height)
    cellBgSp1:setAnchorPoint(ccp(0.5,1))
    cellBgSp1:setPosition(ccp(panelLineBg1:getPositionX(),panelLineBg1:getPositionY()-4))
    self.bgLayer:addChild(cellBgSp1,1)

    local cellBgSp2 = CCSprite:createWithSpriteFrameName("allianceFlagBg.png")
    cellBgSp2:setScaleX(panelLineBg1:getContentSize().width/cellBgSp2:getContentSize().width)
    cellBgSp2:setScaleY((220+ySizeOffset-10)/cellBgSp2:getContentSize().height)
    cellBgSp2:setAnchorPoint(ccp(0.5,0))
    cellBgSp2:setPosition(ccp(panelLineBg1:getPositionX(),panelLineBg1:getPositionY()-panelLineBg1:getContentSize().height+4))
    self.bgLayer:addChild(cellBgSp2,1)

    -- clipper距离世界坐标原点的位置(因为控件从self.bgLayer的子节点变为clipper的子节点,所以需要根据clipper的位置向回调整控件显示坐标,触摸区域坐标不变)
    local clipperSizeOffset = CCSizeMake(panelLineBg1:getPositionX()-panelLineBg1:getContentSize().width/2+8,panelLineBg1:getPositionY()-panelLineBg1:getContentSize().height+8)

    local clipper=CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setInverted(false)
    local stencilLeft=CCDrawNode:getAPolygon(CCSizeMake(panelLineBg1:getContentSize().width-16,panelLineBg1:getContentSize().height-16), 1 , 1)
    clipper:setStencil(stencilLeft) --遮罩
    clipper:setPosition(ccp(clipperSizeOffset.width,clipperSizeOffset.height))
    self.bgLayer:addChild(clipper , 11)

    local res = {}
    local color = {}
    for i=1,#allianceFlagCfg.list[1] do
        table.insert(res,allianceFlagCfg.list[1][i].pic)
        table.insert(color,ccc3(allianceFlagCfg.list[2][flagType[2]].col[1],allianceFlagCfg.list[2][flagType[2]].col[2],allianceFlagCfg.list[2][flagType[2]].col[3]))
    end

    local pos = ccp(0,G_VisibleSizeHeight-530-10-ySizeOffset/2-yPosOffset/2+yPosOffset)
    local tbLayer1 = tableViewLayer:new()
    local cellLayer = tbLayer1:initTableViewLayer(pos,res,0.5,color,1,-(self.layerNum-1)*20-4 , self.layerNum )
    cellLayer:ignoreAnchorPointForPosition(false)
    cellLayer:setAnchorPoint(ccp(0, 0))
    cellLayer:setPosition(pos.x-clipperSizeOffset.width,pos.y-clipperSizeOffset.height)
    clipper:addChild(cellLayer)
    tbLayer1:setIndex(flagType[1])
    -- tbLayer1:setColor(allianceFlagColor[flagType[1]])

    -- 横线
    local lineSp1=CCSprite:createWithSpriteFrameName("allianceFlag_line.png")
    lineSp1:setScaleX(G_VisibleSizeWidth/lineSp1:getContentSize().width)
    lineSp1:setAnchorPoint(ccp(0.5,0.5))
    lineSp1:setPosition(ccp(G_VisibleSizeWidth/2+clipperSizeOffset.width-10,cellLayer:getPositionY()-10+clipperSizeOffset.height-yPosOffset*1.5))
    self.bgLayer:addChild(lineSp1,1)

    local res = {}
    local color = {}
    for i=1,#allianceFlagCfg.list[2] do
        table.insert(res,"allianceColorBall.png")
        table.insert(color,ccc3(allianceFlagCfg.list[2][i].col[1],allianceFlagCfg.list[2][i].col[2],allianceFlagCfg.list[2][i].col[3]))
    end

    local pos = ccp(0,G_VisibleSizeHeight-610-15-ySizeOffset/2-yPosOffset/2-yPosOffset*2)
    local tbLayer2 = tableViewLayer:new()
    local cellLayer = tbLayer2:initTableViewLayer(pos,res,1,color,2,-(self.layerNum-1)*20-4 , self.layerNum )
    cellLayer:ignoreAnchorPointForPosition(false)
    cellLayer:setAnchorPoint(ccp(0, 0))
    cellLayer:setPosition(pos.x-clipperSizeOffset.width,pos.y-clipperSizeOffset.height)
    clipper:addChild(cellLayer)
    tbLayer2:setIndex(flagType[2])

    local res = {}
    local color = {}
    for i=1,#allianceFlagCfg.list[3] do
        table.insert(res,allianceFlagCfg.list[3][i].pic)
        table.insert(color,ccc3(allianceFlagCfg.list[4][flagType[4]].col[1],allianceFlagCfg.list[4][flagType[4]].col[2],allianceFlagCfg.list[4][flagType[4]].col[3]))
    end

    local pos = ccp(0,G_VisibleSizeHeight-740-10-ySizeOffset-yPosOffset-ySizeOffset/2+yPosOffset)
    local tbLayer3 = tableViewLayer:new()
    local cellLayer = tbLayer3:initTableViewLayer(pos,res,0.7,color,3,-(self.layerNum-1)*20-4 , self.layerNum )
    cellLayer:ignoreAnchorPointForPosition(false)
    cellLayer:setAnchorPoint(ccp(0, 0))
    cellLayer:setPosition(pos.x-clipperSizeOffset.width,pos.y-clipperSizeOffset.height)
    clipper:addChild(cellLayer)
    tbLayer3:setIndex(flagType[3])
    -- tbLayer3:setColor(allianceIconColor[flagType[3]])

    -- 横线
    local lineSp2=CCSprite:createWithSpriteFrameName("allianceFlag_line.png")
    lineSp2:setScaleX(G_VisibleSizeWidth/lineSp2:getContentSize().width)
    lineSp2:setAnchorPoint(ccp(0.5,0.5))
    local line2PosYOff = -6
    if G_VisibleSizeHeight<1136 then
        line2PosYOff = -13
    end
    lineSp2:setPosition(ccp(G_VisibleSizeWidth/2+clipperSizeOffset.width-10,cellLayer:getPositionY()+line2PosYOff+clipperSizeOffset.height-yPosOffset*2))
    self.bgLayer:addChild(lineSp2,1)

    local res = {}
    local color = {}
    for i=1,#allianceFlagCfg.list[4] do
        table.insert(res,"allianceColorBall.png")
        table.insert(color,ccc3(allianceFlagCfg.list[4][i].col[1],allianceFlagCfg.list[4][i].col[2],allianceFlagCfg.list[4][i].col[3]))
    end

    local pos = ccp(0,G_VisibleSizeHeight-840-ySizeOffset-yPosOffset-ySizeOffset/2-yPosOffset*2)
    local tbLayer4 = tableViewLayer:new()
    local cellLayer = tbLayer4:initTableViewLayer(pos,res,1,color,4,-(self.layerNum-1)*20-4 , self.layerNum )
    cellLayer:ignoreAnchorPointForPosition(false)
    cellLayer:setAnchorPoint(ccp(0, 0))
    cellLayer:setPosition(pos.x-clipperSizeOffset.width,pos.y-clipperSizeOffset.height)
    clipper:addChild(cellLayer)
    tbLayer4:setIndex(flagType[4])

    local maskSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("allianceMask.png",CCRect(50, 15, 20, 10),function()end)
    maskSp1:setContentSize(CCSizeMake(maskSp1:getContentSize().width,panelLineBg1:getContentSize().height-8))
    maskSp1:setAnchorPoint(ccp(0.5,0.5))
    maskSp1:setPosition(ccp(panelLineBg1:getPositionX()+panelLineBg1:getContentSize().width/2-maskSp1:getContentSize().width/2-4,panelLineBg1:getPositionY()-panelLineBg1:getContentSize().height/2))
    self.bgLayer:addChild(maskSp1,11)

    local maskSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("allianceMask.png",CCRect(50, 15, 20, 10),function()end)
    maskSp2:setContentSize(CCSizeMake(maskSp2:getContentSize().width,panelLineBg1:getContentSize().height-8))
    maskSp2:setAnchorPoint(ccp(0.5,0.5))
    maskSp2:setRotation(180)
    maskSp2:setPosition(ccp(panelLineBg1:getPositionX()-panelLineBg1:getContentSize().width/2+maskSp2:getContentSize().width/2+4,panelLineBg1:getPositionY()-panelLineBg1:getContentSize().height/2))
    self.bgLayer:addChild(maskSp2,11)

    local function onBuy()
        local function gotoClose()
            self:originClose()
        end
        local function gotoBuy()
            self:buy()
        end
        if(allianceVoApi:isHasAlliance())then
            if(allianceFlagVoApi:isFlagChange())then
                -- 首次设置军团旗帜
                if allianceFlagVoApi:isFirstSetFlag()==true then
                    self:buy(true)
                else
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoBuy,getlocal("dialog_title_prompt"),getlocal("alliance_flag_change",{allianceFlagCfg.changeCost}),nil,self.layerNum+1)
                end
            else
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_flag_nochange"),nil,self.layerNum+1,nil,gotoClose)
            end
        else
            allianceFlagVoApi:hideTextTip()
            allianceFlagVoApi:setUIAtAllianceInfo()
            self:originClose()
        end
    end
    local fontSize = 25
    local buyBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onBuy,nil,getlocal("collect_border_save"),fontSize)
    local buyBtnMenu=CCMenu:createWithItem(buyBtn)
    buyBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    buyBtnMenu:setAnchorPoint(ccp(0.5,0.5))
    buyBtnMenu:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-925-yPosOffset*2-ySizeOffset*2))
    self.bgLayer:addChild(buyBtnMenu,1)
    
    local goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setPosition(ccp(G_VisibleSizeWidth/2-40,G_VisibleSizeHeight-890-yPosOffset*2-ySizeOffset*2))
    self.bgLayer:addChild(goldSp,2)
    goldSp:setAnchorPoint(ccp(0,0))
    goldSp:setScale(1)

    local costLb=GetTTFLabel(tostring(allianceFlagCfg.changeCost),fontSize)
    costLb:setAnchorPoint(ccp(0,0))
    costLb:setPosition(ccp(30,5))
    goldSp:addChild(costLb,1)

    local freeLb=GetTTFLabelWrap(getlocal("daily_lotto_tip_2"),fontSize,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    freeLb:setAnchorPoint(ccp(0.5,0))
    freeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-890-yPosOffset*2-ySizeOffset*2))
    self.bgLayer:addChild(freeLb,1)
    freeLb:setVisible(false)

    allianceFlagVoApi:setUIObj(allianceFlag,allianceIcon,tbLayer1,tbLayer3,goldSp)

    if(playerVoApi:getGems()<allianceFlagCfg.changeCost and allianceVoApi:isHasAlliance()==true and allianceFlagVoApi:isFirstSetFlag()==false) then
        costLb:setColor(G_ColorRed)
        buyBtn:setEnabled(false)
    else
        costLb:setColor(G_ColorWhite)
        buyBtn:setEnabled(true)
    end

    if(allianceVoApi:isHasAlliance() and allianceFlagVoApi:isFirstSetFlag()==false)then
        allianceFlagVoApi:setDiamondHide()
        freeLb:setVisible(false)
    else
        goldSp:setVisible(false)
        freeLb:setVisible(true)
    end

    local function showFlagInfo()
        local td=smallDialog:new()
        local str1 = getlocal("alliance_info_desc_1")
        local str2 = getlocal("alliance_info_desc_2")
        local str3 = getlocal("alliance_info_desc_3")
        local tabStr = {" ",str3,str2,str1," "}
        local colorTb = nil
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,colorTb)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showFlagInfo)
    local menu = CCMenu:createWithItem(menuItem)
    menu:setPosition(ccp(G_VisibleSizeWidth-60,G_VisibleSizeHeight-130))
    menu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(menu,3)
end

function allianceFlagDialog:buy(isFree)
    local function saveCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            -- 不是免费的次数，扣钻石
            if isFree~=true then
                playerVoApi:setGems(playerVoApi:getGems()-allianceFlagCfg.changeCost)
            end
            allianceFlagVoApi:setUIAtAllianceInfo()
            self:originClose()
            worldScene:removeAllianceSp()
            worldScene:addAllianceSp()
            worldScene:changeAllianceSp()
        end
    end
    local flagType = allianceFlagVoApi:getCurFlagTypeForAllianceEdit()
    local allianceVo=allianceVoApi:getSelfAlliance()
    socketHelper:allianceEdit(allianceVo.aid,allianceVo.notice,allianceVo.desc,allianceVo.level_limit,allianceVo.fight_limit,allianceVo.type,flagType,saveCallback)
end

function allianceFlagDialog:close()
    -- local function gotoClose()
    --     self:originClose()
    -- end
    -- local function gotoBuy()
    --     self:buy()
    -- end
    -- local function gotoSave()
    --     local smallD=smallDialog:new()
    --     smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoBuy,getlocal("dialog_title_prompt"),getlocal("prop_buy_tip",{allianceFlagCfg.changeCost,getlocal("alliance_flag_change")}),nil,self.layerNum+1,nil,nil,gotoClose)
    -- end
    -- if(allianceVoApi:isHasAlliance())then
    --     if(playerVoApi:getGems()>=allianceFlagCfg.changeCost and allianceFlagVoApi:isFlagChange())then
    --         local smallD=smallDialog:new()
    --         smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoSave,getlocal("dialog_title_prompt"),getlocal("alliance_flag_needsave"),nil,self.layerNum+1,nil,nil,gotoClose)
    --     else
    --         self:originClose()
    --     end
    -- else
        self:originClose()
    -- end
end

function allianceFlagDialog:originClose()

    allianceFlagVoApi:closeFlagUI() --临时

    if self.isCloseing==true then
        do return end
    end
    if self.isCloseing==false then
        self.isCloseing=true
    end

    if hasAnim==nil then
        hasAnim=true
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog-1
    for k,v in pairs(base.commonDialogOpened_WeakTb) do
         if v==self then
             v=nil
             base.commonDialogOpened_WeakTb[k]=nil
         end
    end
    if base.allShowedCommonDialog<0 then
        base.allShowedCommonDialog=0
    end
    local function realClose()
        return self:realClose()
    end
    if (base.allShowedCommonDialog==0 and storyScene.isShowed==false and battleScene.isBattleing==false) or mainUI.ifHasOpenUpDialog==true then
        if portScene.clayer~=nil then
            if sceneController.curIndex==0 then
                portScene:setShow()
            elseif sceneController.curIndex==1 then
                mainLandScene:setShow()
            elseif sceneController.curIndex==2 then
                worldScene:setShow()
            end
            mainUI:setShow()
        end
    end
    base:removeFromNeedRefresh(self) --停止刷新
    self:realClose()
end

function allianceFlagDialog:tick()
end

--用户处理特殊需求,没有可以不写此方法
function allianceFlagDialog:doUserHandler()
end

function allianceFlagDialog:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
	self=nil
end
