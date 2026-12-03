-- 联合军演 副本玩法介绍
unionDrillGameIntroduceSD=smallDialog:new()

function unionDrillGameIntroduceSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.loadPlist = {}

    require "luascript/script/componet/pageDialog"
    return nc
end

function unionDrillGameIntroduceSD:init(layerNum,params)

    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(550,700)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self:show()

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("unionDrill_gameIntroduce"),G_t5)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    dialogBg:addChild(titleLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height-210))
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setPosition(self.bgSize.width/2,self.bgSize.height-60)
    self.bgLayer:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    local pointSpTb = {}
    local pageNum = #params.pageData
    local posXTb = G_getIconSequencePosx(2,30,bgWidth/2,pageNum)
    for k,v in pairs(params.pageData) do
        local pointBg = CCSprite:createWithSpriteFrameName("unionDrill_pointBg.png")
        pointBg:setPosition(posXTb[k],-40)
        blackBg:addChild(pointBg,2)

        local pointIcon = CCSprite:createWithSpriteFrameName("unionDrill_pointIcon.png")
        pointIcon:setPosition(pointBg:getPosition())
        blackBg:addChild(pointIcon,3)

        pointSpTb[k] = pointIcon
        if k~=1 then
            pointIcon:setVisible(false)
        end
    end

    local leftFlagSp = CCSprite:createWithSpriteFrameName("unionDrill_rightBtn.png")
    leftFlagSp:setPosition(40,bgHeight-160)
    leftFlagSp:setFlipX(true)
    blackBg:addChild(leftFlagSp,4)

    local rightFlagSp = CCSprite:createWithSpriteFrameName("unionDrill_rightBtn.png")
    rightFlagSp:setPosition(bgWidth-40,bgHeight-160)
    blackBg:addChild(rightFlagSp,4)

    if params.bottomDesc then
        local descLb = GetTTFLabelWrap(params.bottomDesc,G_t15,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(bgWidth/2,50)
        dialogBg:addChild(descLb)
    end

    local function getPageLayer(infoData)

        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(bgWidth,bgHeight))

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bgSp = CCSprite:create(infoData.pic)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bgSp:setAnchorPoint(ccp(0.5,1))
        bgSp:setPosition(bgWidth/2,bgHeight-10)
        layer:addChild(bgSp)
        table.insert(self.loadPlist,infoData.pic)

        if infoData.topDesc then
            local descLb = GetTTFLabelWrap(infoData.topDesc,G_getLS(22,16),CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            descLb:setAnchorPoint(ccp(0.5,1))
            descLb:setPosition(bgWidth/2,bgHeight-20)
            layer:addChild(descLb)
        end

        if infoData.centerDesc then
            local descLb = GetTTFLabelWrap(infoData.centerDesc,G_getLS(22,16),CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0.5,0.5))
            descLb:setPosition(bgWidth/2,(bgHeight-10-bgSp:getContentSize().height)/2)
            layer:addChild(descLb)
        end

        return layer
    end

    local function callBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(bgWidth,bgHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local layerList = {}
            for k,v in pairs(params.pageData) do
                local layer = getPageLayer(v)
                layer:setPosition(0,0)
                cell:addChild(layer,1)
                layerList[k]=layer
            end
            local pageTd=pageDialog:new()
            local function onPage(topage)
                for k,v in pairs(pointSpTb) do
                    if k==topage then
                        v:setVisible(true)
                    else
                        v:setVisible(false)
                    end
                end
            end
            pageTd:create("panelItemBg.png",CCSizeMake(bgWidth,bgHeight),CCRect(20, 20, 10, 10),blackBg,ccp(0,0),layerNum,1,layerList,false,false,onPage)

            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local pageTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,bgHeight),nil)
    pageTv:setPosition(0,0)
    pageTv:setMaxDisToBottomOrTop(0)
    blackBg:addChild(pageTv,1)
    
    
    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
end

function unionDrillGameIntroduceSD:dispose()

    for k,v in pairs(self.loadPlist) do
        spriteController:removeTexture(v)
    end

    self.bgLayer = nil
    self = nil


end
