-- 伟大航线 小地图
greatRouteMiniMapSmallDialog=smallDialog:new()
function greatRouteMiniMapSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function greatRouteMiniMapSmallDialog:init(layerNum,parent,landId)

    self.layerNum = layerNum
    self.parent = parent

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/greatRoute/greatRouteMiniMap.jpg")
    local mapScale = 1.3
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self.dialogWidth = topBg:getContentSize().width*mapScale
    self.dialogHeight = topBg:getContentSize().height*mapScale

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:setOpacity(0)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setAnchorPoint(ccp(1,1))
    closeBtnItem:setPosition(self.dialogWidth+5,self.dialogHeight+5)
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn,2)

    topBg:setAnchorPoint(ccp(0.5,0.5))
    topBg:setPosition(self.dialogWidth/2,self.dialogHeight/2)
    topBg:setScale(mapScale)
    dialogBg:addChild(topBg,1)

    local startPosX = 30
    local startPosY = 70
    for k=1,6 do
        local nameLb = GetTTFLabelWrap(getlocal("greatRoute_island_name"..k),20,CCSizeMake(190,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(startPosX+((k+1)%2)*topBg:getContentSize().width/2+10,startPosY-math.floor((k-1)/2)*28)
        nameLb:setScale(1/mapScale)
        topBg:addChild(nameLb,2)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function greatRouteMiniMapSmallDialog:dispose()

    self = nil

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/greatRoute/greatRouteMiniMap.jpg")
end




