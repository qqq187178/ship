acArmamentsUpdateDialog=commonDialog:new()

function acArmamentsUpdateDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.normalHeight=nil
    self.cellHeight=nil
    self.cellHeight1=nil
    return nc
end

function acArmamentsUpdateDialog:initTableView()

    if G_isIphone5() or G_isIphoneX()then
        self.normalHeight=220
    else
        self.normalHeight=140
    end

    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,G_VisibleSize.height-95))

    local characterSp
    if platCfg.platCfgChangeGuideUI[G_curPlatName()] then
        characterSp = CCSprite:create("boatImage/guide/guide.png")
    else
        characterSp = CCSprite:createWithSpriteFrameName("GuideCharacter.png") --姑娘
    end
    characterSp:setAnchorPoint(ccp(0,1))
    characterSp:setPosition(ccp(20,self.bgLayer:getContentSize().height-120))
    self.bgLayer:addChild(characterSp,5)
    
    local function touch()
    end
    local capInSet = CCRect(20, 20, 10, 10)
    local descBg =LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",capInSet,touch)
    descBg:setContentSize(CCSizeMake(420,220))
    descBg:setAnchorPoint(ccp(0,1))
    descBg:setPosition(ccp(220-40,self.bgLayer:getContentSize().height-140))
    self.bgLayer:addChild(descBg,1)
    local function descCallBack(...)
       return self:eventHandler(...)
    end
    local deschd= LuaEventHandler:createHandler(descCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(deschd,CCSizeMake(350,200),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(80,10))
    descBg:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(50)

    self:initmaterialsSprite()
    self:initRefitSprie()

end
function acArmamentsUpdateDialog:initmaterialsSprite( ... )
    
end
function acArmamentsUpdateDialog:initRefitSprie( ... )
    
end
function acArmamentsUpdateDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local descLabel=GetTTFLabelWrap(getlocal("activity_armamentsUpdate_activityDesc"),25,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        if self.cellHeight==nil then
            self.cellHeight=descLabel:getContentSize().height+25
        end 
        if self.cellHeight <200 then
            self.cellHeight = 200
        end
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,self.cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        
        local descLabel=GetTTFLabelWrap(getlocal("activity_armamentsUpdate_activityDesc"),25,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        if self.cellHeight==nil then
            self.cellHeight=descLabel:getContentSize().height+25
        end 
        if self.cellHeight <200 then
            self.cellHeight = 200
        end
        descLabel:setAnchorPoint(ccp(0,0.5))
        descLabel:setPosition(ccp(0,self.cellHeight/2))
        cell:addChild(descLabel,1)
        descLabel:setColor(G_ColorGreen)

    
        return cell

    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acArmamentsUpdateDialog:tick()
        
end

function acArmamentsUpdateDialog:dispose()

end


