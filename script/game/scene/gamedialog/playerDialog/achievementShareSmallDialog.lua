--成就系统分享页面
achievementShareSmallDialog=smallDialog:new()

function achievementShareSmallDialog:new()
	local nc={
        avtLayer=nil,
	}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function achievementShareSmallDialog:initLayer(share,layerNum)
   	self.isUseAmi=true
    self.isTouch=true
	local scale=0.8
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(0,0)

    self.bgLayer=CCLayer:create()

    local function close()
    	self:close()
    end
    local bgSizeHeightAdd = 0
    if G_isIphoneX() == true then
        bgSizeHeightAdd = 210
    elseif G_isIphone5()==true then
        bgSizeHeightAdd = 100
    end
    local bgSize=CCSizeMake(G_VisibleSize.width*scale,G_VisibleSize.height*scale-bgSizeHeightAdd)
	local dialog=G_getNewDialogBg(bgSize,getlocal("achievement_name"),30,nil,layerNum,true,close)
    dialog:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2+bgSizeHeightAdd/2)
    self.bgLayer:addChild(dialog)

    self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:ignoreAnchorPointForPosition(false)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,1)


    local clipperContent = CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    local contentClipper=CCClippingNode:create()
    contentClipper:setContentSize(clipperContent)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(bgSize.width-4,bgSize.height),1,1)
    contentClipper:setStencil(stencil)
    stencil:setPosition(ccp((G_VisibleSizeWidth - bgSize.width + 4)/2,(G_VisibleSizeHeight - bgSize.height)/2+bgSizeHeightAdd/2))
    self.bgLayer:addChild(contentClipper)
    
    require "luascript/script/game/scene/gamedialog/playerDialog/achievementLayer"
    self.avtLayer=achievementLayer:new()
    local detailLayer=self.avtLayer:initLayer(layerNum,share,self.bgLayer)
    detailLayer:setScale(scale)
    contentClipper:addChild(detailLayer)

    self:show()

    local function touchLuaSpr()
    end
    local touchDialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0.7*255)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)

    sceneGame:addChild(self.dialogLayer,layerNum)
end

function achievementShareSmallDialog:dispose()
    if self.avtLayer and self.avtLayer.dispose then
        self.avtLayer:dispose()
        self.avtLayer=nil
    end
end
