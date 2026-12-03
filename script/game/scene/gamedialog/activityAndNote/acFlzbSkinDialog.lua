acFlzbSkinDialog=smallDialog:new()

function acFlzbSkinDialog:new(skinIdTb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=540
    nc.dialogHeight=700
    self.skinIdTb=skinIdTb
    return nc
end

function acFlzbSkinDialog:init(layerNum,callback)
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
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
    
    local titleLb=GetTTFLabel("",G_t4)
    titleLb:setPosition(ccp(270,self.dialogHeight - 23))
    dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-3)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local mainBgSp = CCSprite:create("public/baseSkinBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mainBgSp:setAnchorPoint(ccp(0.5,1))
    mainBgSp:setScale((self.dialogWidth-4)/mainBgSp:getContentSize().width)
    mainBgSp:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight-46))
    self.bgLayer:addChild(mainBgSp)


    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,mainBgSp:getPositionY() - 410))
    attBg:setAnchorPoint(ccp(0.5,0))
    attBg:setPosition(ccp(self.dialogWidth/2,100))
    dialogBg:addChild(attBg)

    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if callback then
            callback()
        end
        self:close()
    end
    local sureItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureHandler,2,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.dialogWidth*0.5,50))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(sureMenu)

    -- self:showContent(self.skinIdTb[1])
    self:initLayer()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function acFlzbSkinDialog:initLayer()
    self.list={}
    self.dlist={}
    local num=#self.skinIdTb
    self.num=num
    for i=1,num do
        local atDialog=acFlzbPage:new(self)
        local layer=atDialog:init(self.layerNum,i)
        self.bgLayer:addChild(layer,1)

        layer:setPosition(ccp(0,0))

        self.list[i]=layer
        self.dlist[i]=atDialog
    end

    local function moveHalder()
        local i=self.page
        if self.dlist and self.dlist[i] and self.dlist[i].tv then
            if self.dlist[i].tv:getScrollEnable()==true and self.dlist[i].tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
    end

    require "luascript/script/componet/pageDialog"
    self.taskLayer=pageDialog:new()
    local page=1
    if page>num then
        self.page=1
    else
        self.page=page
    end
    
    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(topage)
        self.curTankTab=self.dlist[topage]
        self.page=topage
    end
    local posY=self.dialogHeight*0.66
    local leftBtnPos=ccp(40,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-40,posY)
    local pageLayer=self.taskLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum,self.page,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,moveHalder)
    self.curTankTab=self.dlist[1]
end

function acFlzbSkinDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/baseSkinBg.jpg")
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.layerNum=nil
    self = nil
end
